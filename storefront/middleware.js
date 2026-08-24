const ACCESS_COOKIE = "labees_storefront_access";
const UNLOCK_PATH = "/__labees_unlock";
const TOKEN_INPUT = "labees-storefront-access:v1:";
const PUBLIC_BRANDING_ASSETS = new Set([
  "/assets/branding/favicon.png",
  "/assets/branding/labees-wordmark-navy.png",
  "/assets/boutique/jost-regular.ttf",
  "/assets/boutique/jost-semibold.ttf",
]);

export const config = {
  matcher: "/(.*)",
};

function encodeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

function readCookie(request, name) {
  const cookies = request.headers.get("cookie") || "";
  for (const part of cookies.split(";")) {
    const separator = part.indexOf("=");
    if (separator === -1) continue;
    if (part.slice(0, separator).trim() === name) {
      return decodeURIComponent(part.slice(separator + 1).trim());
    }
  }
  return "";
}

async function digest(value) {
  const bytes = new TextEncoder().encode(value);
  const hash = await crypto.subtle.digest("SHA-256", bytes);
  return Array.from(new Uint8Array(hash), (byte) =>
    byte.toString(16).padStart(2, "0"),
  ).join("");
}

function safeDestination(value) {
  if (!value || !value.startsWith("/") || value.startsWith("//")) return "/";
  return value;
}

function lockPage(next, hasError = false, misconfigured = false) {
  const statusMessage = misconfigured
    ? "Storefront access is temporarily unavailable."
    : hasError
      ? "That password is not correct."
      : "";
  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta name="robots" content="noindex,nofollow,noarchive">
    <title>Private access — Labees</title>
    <style>
      @font-face{font-family:Jost;src:url('/assets/boutique/jost-regular.ttf')}@font-face{font-family:Jost;src:url('/assets/boutique/jost-semibold.ttf');font-weight:600}*{box-sizing:border-box}html,body{min-height:100%;margin:0}body{display:grid;place-items:center;padding:24px;background:#f5f7fa;color:#263141;font-family:Jost,Arial,sans-serif}.card{width:min(480px,100%);padding:clamp(34px,6vw,62px);background:#fff;border:1px solid #2631411f;box-shadow:0 28px 80px #26314124}.mark{display:block;width:min(220px,70%);height:auto;margin:0 0 30px}.kicker{margin:0;color:#263141;font-size:12px;font-weight:600;letter-spacing:.16em}.card h1{margin:9px 0 12px;color:#263141;font-size:clamp(32px,7vw,48px);font-weight:400;line-height:1.05}.intro{margin:0 0 28px;color:#5f6875;line-height:1.6}label{display:grid;gap:8px;font-size:13px;font-weight:600}input{width:100%;height:50px;padding:0 14px;border:1px solid #8d96a2;border-radius:0;font:16px Jost,Arial,sans-serif}button{width:100%;height:50px;margin-top:14px;border:0;background:#263141;color:#fff;font:14px Jost,Arial,sans-serif;font-weight:600;letter-spacing:.06em;cursor:pointer}button:disabled{cursor:wait;opacity:.72}.error{min-height:20px;margin:11px 0 0;color:#a12620;font-size:13px}
    </style>
  </head>
  <body>
    <main class="card">
      <img class="mark" src="/assets/branding/labees-wordmark-navy.png" alt="Labees">
      <p class="kicker">PRIVATE LAUNCH ACCESS</p>
      <h1>Labees is getting ready.</h1>
      <p class="intro">Enter the private launch password to continue.</p>
      ${
        misconfigured
          ? `<p class="error" role="alert">${statusMessage}</p>`
          : `<form method="post" action="${UNLOCK_PATH}">
        <input type="hidden" name="next" value="${encodeHtml(next)}">
        <label>Launch password<input type="password" name="password" required autocomplete="current-password" autofocus></label>
        <button type="submit">Enter Labees</button>
        <p class="error" role="alert">${statusMessage}</p>
      </form>`
      }
    </main>
    <script>
      const next=document.querySelector('[name="next"]');
      if(next&&location.pathname!=='${UNLOCK_PATH}')next.value=location.pathname+location.search+location.hash;
    </script>
  </body>
</html>`;
}

function privateResponse(body, status = 401) {
  return new Response(body, {
    status,
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Cache-Control": "private, no-store, max-age=0",
      "Content-Security-Policy":
        "default-src 'none'; style-src 'self' 'unsafe-inline'; font-src 'self'; img-src 'self'; connect-src 'self'; script-src 'unsafe-inline'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
      "X-Content-Type-Options": "nosniff",
      "X-Frame-Options": "DENY",
      "Referrer-Policy": "no-referrer",
    },
  });
}

function unlockedResponse(next, token) {
  const encodedDestination = encodeURIComponent(next);
  const response = privateResponse(`<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta name="robots" content="noindex,nofollow,noarchive">
    <title>Opening Labees…</title>
  </head>
  <body>
    <p>Opening Labees…</p>
    <p><a href="${encodeHtml(next)}">Continue to the storefront</a></p>
    <script>location.replace(decodeURIComponent("${encodedDestination}"))<\/script>
  </body>
</html>`, 200);
  response.headers.append(
    "Set-Cookie",
    `${ACCESS_COOKIE}=${token}; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=43200`,
  );
  return response;
}

export default async function middleware(request) {
  const password = process.env.LABEES_STOREFRONT_PASSWORD;
  const url = new URL(request.url);

  if (
    (request.method === "GET" || request.method === "HEAD") &&
    PUBLIC_BRANDING_ASSETS.has(url.pathname)
  ) {
    return;
  }

  if (!password) {
    return privateResponse(lockPage("/", false, true), 503);
  }

  const expectedToken = await digest(`${TOKEN_INPUT}${password}`);

  if (url.pathname === UNLOCK_PATH && request.method === "POST") {
    const form = await request.formData();
    const submittedPassword = String(form.get("password") || "");
    const submittedToken = await digest(`${TOKEN_INPUT}${submittedPassword}`);
    const next = safeDestination(String(form.get("next") || "/"));

    if (submittedToken !== expectedToken) {
      return privateResponse(lockPage(next, true), 401);
    }

    return unlockedResponse(next, expectedToken);
  }

  if (readCookie(request, ACCESS_COOKIE) !== expectedToken) {
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Unauthorized", {
        status: 401,
        headers: { "Cache-Control": "private, no-store, max-age=0" },
      });
    }
    return privateResponse(lockPage(`${url.pathname}${url.search}`), 401);
  }

  // Returning no response continues to the requested static page or asset.
}
