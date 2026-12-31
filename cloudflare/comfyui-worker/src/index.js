const ALLOWED_ORIGINS = new Set([
  "https://4d-a11y.github.io",
  "http://localhost:4173",
  "http://127.0.0.1:4173"
]);

const MAX_BODY_BYTES = 1024 * 1024;
const ID_RE = /^[a-f0-9-]{8,80}$/i;

function corsHeaders(origin) {
  return {
    "Access-Control-Allow-Origin": origin,
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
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
      ...(origin ? corsHeaders(origin) : {})
    }
  });
}

function allowedOrigin(request) {
  const origin = request.headers.get("Origin") || "";
  return ALLOWED_ORIGINS.has(origin) ? origin : null;
}

function getSafePath(url) {
  const path = url.pathname.replace(/^\/api\/comfyui/, "");
  if (path === "/system_stats" || path === "/queue") return path;
  if (path === "/prompt" && url.search === "") return path;
  const history = path.match(/^\/history\/([^/]+)$/);
  if (history && ID_RE.test(history[1])) return path;
  const view = path === "/view";
  if (view) {
    const filename = url.searchParams.get("filename") || "";
    const type = url.searchParams.get("type") || "output";
    const subfolder = url.searchParams.get("subfolder") || "";
    if (!filename || filename.length > 180 || /[\\/]/.test(filename) ||
        !["output", "temp", "input"].includes(type) ||
        subfolder.length > 120 || subfolder.includes("..") ||
        subfolder.startsWith("/") || subfolder.includes("\\")) return null;
    return path;
  }
  return null;
}

export default {
  async fetch(request, env) {
    const origin = allowedOrigin(request);
    if (request.method === "OPTIONS") {
      if (!origin) return new Response(null, { status: 403 });
      return new Response(null, { status: 204, headers: corsHeaders(origin) });
    }
    if (!origin) return json({ error: "origin_not_allowed" }, 403);

    const incoming = new URL(request.url);
    const path = getSafePath(incoming);
    if (!path) return json({ error: "route_not_allowed" }, 404);

    const methodAllowed =
      (["/system_stats", "/queue", "/history/", "/view"].some(p => path === p || path.startsWith(p)) && request.method === "GET") ||
      (path === "/prompt" && request.method === "POST");
    if (!methodAllowed) return json({ error: "method_not_allowed" }, 405);

    const upstream = new URL(path, env.COMFYUI_ORIGIN);
    if (path === "/view") {
      for (const key of ["filename", "type", "subfolder"]) {
        const value = incoming.searchParams.get(key);
        if (value !== null) upstream.searchParams.set(key, value);
      }
    }

    const headers = new Headers();
    headers.set("Accept", request.headers.get("Accept") || "application/json");
    if (env.CF_ACCESS_CLIENT_ID && env.CF_ACCESS_CLIENT_SECRET) {
      headers.set("CF-Access-Client-Id", env.CF_ACCESS_CLIENT_ID);
      headers.set("CF-Access-Client-Secret", env.CF_ACCESS_CLIENT_SECRET);
    } else {
      return json({ error: "gateway_not_configured" }, 503);
    }

    let body;
    if (request.method === "POST") {
      const contentType = request.headers.get("Content-Type") || "";
      if (!contentType.toLowerCase().includes("application/json")) {
        return json({ error: "json_required" }, 415, origin);
      }
      const declaredLength = Number(request.headers.get("Content-Length") || 0);
      if (declaredLength > MAX_BODY_BYTES) return json({ error: "payload_too_large" }, 413, origin);
      body = await request.text();
      if (new TextEncoder().encode(body).byteLength > MAX_BODY_BYTES) {
        return json({ error: "payload_too_large" }, 413, origin);
      }
      try {
        const payload = JSON.parse(body);
        if (!payload || typeof payload !== "object" || !payload.prompt || typeof payload.prompt !== "object") {
          return json({ error: "invalid_comfy_prompt" }, 400, origin);
        }
      } catch {
        return json({ error: "invalid_json" }, 400, origin);
      }
      headers.set("Content-Type", "application/json");
    }

    let upstreamResponse;
    try {
      upstreamResponse = await fetch(upstream, {
        method: request.method,
        headers,
        body,
        redirect: "manual",
        signal: AbortSignal.timeout(30000)
      });
    } catch {
      return json({ error: "comfyui_unreachable" }, 502, origin);
    }

    const responseHeaders = new Headers({
      "Cache-Control": "no-store",
      "X-Content-Type-Options": "nosniff",
      ...(origin ? corsHeaders(origin) : {})
    });
    const contentType = upstreamResponse.headers.get("Content-Type");
    if (contentType) responseHeaders.set("Content-Type", contentType);
    return new Response(upstreamResponse.body, {
      status: upstreamResponse.status,
      headers: responseHeaders
    });
  }
};
