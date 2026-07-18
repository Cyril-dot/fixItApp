/**
 * FixIt SMS Proxy — Cloudflare Worker (free plan is fine)
 *
 * Why: browsers block direct calls to sms.arkesel.com (CORS). This worker
 * forwards the request server-side (no CORS there) and returns the response
 * WITH CORS headers. It also keeps your Arkesel API key OUT of the app.
 *
 * Deploy (≈3 minutes):
 * 1. Go to dash.cloudflare.com → sign up free → Workers & Pages → Create → Worker
 * 2. Name it e.g. fixit-sms → Deploy → Edit code → replace everything with this file → Deploy
 * 3. Settings → Variables and Secrets → add TWO secrets:
 *      ARKESEL_KEY   = your Arkesel API key
 *      SENDER_ID     = TRANSACT
 * 4. Copy your worker URL (looks like https://fixit-sms.YOURNAME.workers.dev)
 *    and paste it into lib/config.dart as kSmsProxyUrl.
 *
 * The app calls:  GET {workerUrl}?to=233XXXXXXXXX&sms=Your+message
 */

export default {
  async fetch(request, env) {
    const cors = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
    };

    // Preflight
    if (request.method === "OPTIONS") {
      return new Response(null, { headers: cors });
    }

    const url = new URL(request.url);
    const to = url.searchParams.get("to");
    const sms = url.searchParams.get("sms");

    if (!to || !sms) {
      return new Response(JSON.stringify({ code: "error", message: "Missing 'to' or 'sms' parameter" }), {
        status: 400,
        headers: { "Content-Type": "application/json", ...cors },
      });
    }

    // Basic abuse guard: only allow Ghana numbers and short messages
    if (!/^233\d{9}$/.test(to) || sms.length > 320) {
      return new Response(JSON.stringify({ code: "error", message: "Invalid recipient or message" }), {
        status: 400,
        headers: { "Content-Type": "application/json", ...cors },
      });
    }

    const target = new URL("https://sms.arkesel.com/sms/api");
    target.searchParams.set("action", "send-sms");
    target.searchParams.set("api_key", env.ARKESEL_KEY);
    target.searchParams.set("to", to);
    target.searchParams.set("from", env.SENDER_ID || "TRANSACT");
    target.searchParams.set("sms", sms);

    try {
      const upstream = await fetch(target.toString());
      const body = await upstream.text();
      return new Response(body, {
        status: upstream.status,
        headers: { "Content-Type": "application/json", ...cors },
      });
    } catch (e) {
      return new Response(JSON.stringify({ code: "error", message: "Upstream failed: " + e.message }), {
        status: 502,
        headers: { "Content-Type": "application/json", ...cors },
      });
    }
  },
};
