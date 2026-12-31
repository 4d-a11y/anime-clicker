# Cloudflare ↔ local ComfyUI gateway

This gateway is the server-side bridge between anime-clicker and a ComfyUI instance running on the owner's Windows PC.

## Security design

- ComfyUI must bind to `127.0.0.1:8188`; never expose port 8188 directly.
- Cloudflare Tunnel creates an outbound-only connection from the PC to Cloudflare.
- Put the Tunnel hostname behind a Cloudflare Access self-hosted application.
- Create an Access Service Token for the Worker-to-Tunnel request.
- Store the Access Client ID and Secret as Worker secrets, never in GitHub or browser JavaScript.
- The Worker allows only the anime-clicker Pages origin (plus local development), restricts API paths and methods, limits prompt JSON bodies to 1 MiB, and disables caching.
- Cloudflare Access should also protect the Worker hostname with an identity policy for the owner's account. The game user must sign in through Access before calling this private gateway.
- Add a Cloudflare rate-limiting rule to the Worker hostname before enabling generation.

CORS is not authentication. Keep Cloudflare Access enabled on the Worker hostname and the ComfyUI Tunnel hostname.

## Install on Windows

1. Install ComfyUI Desktop from https://www.comfy.org/download.
2. Start it and confirm the local UI works at http://127.0.0.1:8188.
3. Install cloudflared from https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/.
4. Create a named Tunnel in the Cloudflare dashboard and map a hostname such as `comfyui.your-domain.example` to `http://127.0.0.1:8188`.
5. Create a Cloudflare Access self-hosted application for that hostname. Allow only the owner's identity. Create an Access Service Token for the Worker origin requests.
6. Deploy this Worker using Wrangler. Copy this folder to a local working directory, rename `wrangler.toml.example` to `wrangler.toml`, and set `COMFYUI_ORIGIN` to the Tunnel hostname.
7. Set secrets locally:
   ```powershell
   npx wrangler secret put CF_ACCESS_CLIENT_ID
   npx wrangler secret put CF_ACCESS_CLIENT_SECRET
   npx wrangler deploy
   ```
8. Create a second Access application for the Worker hostname and require the owner's login. Do not make the Worker hostname public.
9. Add a rate limit for the Worker hostname and test `/api/comfyui/system_stats` while signed in.

## API paths

- `GET /api/comfyui/system_stats`
- `GET /api/comfyui/queue`
- `POST /api/comfyui/prompt`
- `GET /api/comfyui/history/{prompt_id}`
- `GET /api/comfyui/view?filename=...&type=output&subfolder=...`

The browser must call the Worker hostname, not the Tunnel hostname. The browser must never send Access service-token headers.

## Not yet enabled in the game

This is a secured gateway scaffold only. The game UI is not yet wired to submit workflows, poll jobs, or display generated results. Those changes should be made after the Cloudflare hostname, Access policy, and local ComfyUI installation are verified. The gateway intentionally does not expose arbitrary ComfyUI routes, file upload, model management, or custom-node installation.
