const ALLOWED_ORIGINS = new Set([
  "https://4d-a11y.github.io",
  "http://localhost:4173",
  "http://127.0.0.1:4173"
]);

const JOB_ID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const ASSET_ID = JOB_ID;
const MAX_WORKFLOW_BYTES = 2 * 1024 * 1024;
const MAX_ASSET_BYTES = 20 * 1024 * 1024;

function cors(origin) {
  return {
    "Access-Control-Allow-Origin": origin,
    "Access-Control-Allow-Credentials": "true",
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, Idempotency-Key",
    "Access-Control-Max-Age": "86400",
    "Vary": "Origin"
  };
}

function json(data, status, origin) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      ...(origin ? cors(origin) : {})
    }
  });
}

function resolveRoute(url) {
  const path = url.pathname;
  if (path === "/api/comfy/jobs" && url.search === "") {
    return { upstream: "/api/v2/jobs", method: "POST", kind: "workflow" };
  }
  if (path === "/api/comfy/assets" && url.search === "") {
    return { upstream: "/api/v2/assets", method: "POST", kind: "asset" };
  }
  let match = path.match(/^\/api\/comfy\/jobs\/([^/]+)$/);
  if (match && JOB_ID.test(match[1]) && url.search === "") {
    return { upstream: `/api/v2/jobs/${match[1]}`, method: "GET", kind: "read" };
  }
  match = path.match(/^\/api\/comfy\/jobs\/([^/]+)\/cancel$/);
  if (match && JOB_ID.test(match[1]) && url.search === "") {
    return { upstream: `/api/v2/jobs/${match[1]}/cancel`, method: "POST", kind: "cancel" };
  }
  match = path.match(/^\/api\/comfy\/assets\/([^/]+)$/);
  if (match && ASSET_ID.test(match[1]) && url.search === "") {
    return { upstream: `/api/v2/assets/${match[1]}`, method: "GET", kind: "read" };
  }
  match = path.match(/^\/api\/comfy\/assets\/([^/]+)\/content$/);
  if (match && ASSET_ID.test(match[1]) && url.search === "") {
    return { upstream: `/api/v2/assets/${match[1]}/content`, method: "GET", kind: "content" };
  }
  return null;
}

function getUpstreamBase(env) {
  const base = new URL(env.COMFY_API_BASE || "https://cloud.comfy.org");
  const validHost = base.hostname === "cloud.comfy.org" ||
    (base.hostname.endsWith(".run.comfy.app") && base.hostname.length > ".run.comfy.app".length);
  if (base.protocol !== "https:" || !validHost || base.pathname !== "/" || base.search || base.hash) {
    throw new Error("Invalid COMFY_API_BASE");
  }
  return base;
}

export default {
  async fetch(request, env) {
    const origin = request.headers.get("Origin") || "";
    if (request.method === "OPTIONS") {
      if (!ALLOWED_ORIGINS.has(origin)) return new Response(null, { status: 403 });
      return new Response(null, { status: 204, headers: cors(origin) });
    }
    if (!ALLOWED_ORIGINS.has(origin)) return json({ error: "origin_not_allowed" }, 403);

    // Put a Cloudflare Access application in front of this Worker hostname.
    // Access validates the session and injects this assertion before the request
    // reaches the Worker. CORS alone is not an authentication boundary.
    if (!request.headers.get("Cf-Access-Jwt-Assertion")) {
      return json({ error: "cloudflare_access_required" }, 401, origin);
    }

    const route = resolveRoute(new URL(request.url));
    if (!route) return json({ error: "route_not_allowed" }, 404, origin);
    if (request.method !== route.method) return json({ error: "method_not_allowed" }, 405, origin);
    if (!env.COMFY_API_KEY) return json({ error: "gateway_not_configured" }, 503, origin);

    let body;
    if (route.kind === "workflow") {
      const contentType = request.headers.get("Content-Type") || "";
      if (!contentType.toLowerCase().includes("application/json")) {
        return json({ error: "json_required" }, 415, origin);
      }
      const length = Number(request.headers.get("Content-Length") || 0);
      if (length > MAX_WORKFLOW_BYTES) return json({ error: "payload_too_large" }, 413, origin);
      body = await request.text();
      if (new TextEncoder().encode(body).byteLength > MAX_WORKFLOW_BYTES) {
        return json({ error: "payload_too_large" }, 413, origin);
      }
      try {
        const payload = JSON.parse(body);
        if (!payload || typeof payload !== "object" ||
            !payload.workflow || typeof payload.workflow !== "object" ||
            Array.isArray(payload.workflow)) {
          return json({ error: "workflow_object_required" }, 400, origin);
        }
      } catch {
        return json({ error: "invalid_json" }, 400, origin);
      }
    } else if (route.kind === "asset") {
      const contentType = request.headers.get("Content-Type") || "";
      if (!contentType.toLowerCase().startsWith("multipart/form-data;")) {
        return json({ error: "multipart_required" }, 415, origin);
      }
      const length = Number(request.headers.get("Content-Length") || 0);
      if (length > MAX_ASSET_BYTES) return json({ error: "payload_too_large" }, 413, origin);
      body = await request.arrayBuffer();
      if (body.byteLength > MAX_ASSET_BYTES) return json({ error: "payload_too_large" }, 413, origin);
    }

    let base;
    try {
      base = getUpstreamBase(env);
    } catch {
      return json({ error: "invalid_gateway_configuration" }, 500, origin);
    }
    const upstream = new URL(route.upstream, base);
    const headers = new Headers({
      "Authorization": `Bearer ${env.COMFY_API_KEY}`,
      "Accept": request.headers.get("Accept") || "application/json"
    });
    if (route.kind === "workflow") headers.set("Content-Type", "application/json");
    if (route.kind === "asset") headers.set("Content-Type", request.headers.get("Content-Type"));
    const idempotencyKey = request.headers.get("Idempotency-Key");
    if (idempotencyKey && /^[A-Za-z0-9._:-]{8,128}$/.test(idempotencyKey)) {
      headers.set("Idempotency-Key", idempotencyKey);
    }

    let upstreamResponse;
    try {
      upstreamResponse = await fetch(upstream, {
        method: request.method,
        headers,
        body,
        redirect: "manual",
        signal: AbortSignal.timeout(60000)
      });
    } catch {
      return json({ error: "comfy_cloud_unreachable" }, 502, origin);
    }

    const responseHeaders = new Headers({
      "Cache-Control": "no-store",
      "X-Content-Type-Options": "nosniff",
      ...(origin ? cors(origin) : {})
    });
    for (const name of ["Content-Type", "Retry-After", "Location", "Content-Range", "Accept-Ranges"]) {
      const value = upstreamResponse.headers.get(name);
      if (value) responseHeaders.set(name, value);
    }
    return new Response(upstreamResponse.body, {
      status: upstreamResponse.status,
      headers: responseHeaders
    });
  }
};
