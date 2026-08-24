import { createHash, timingSafeEqual } from "node:crypto";
import { createReadStream } from "node:fs";
import { stat } from "node:fs/promises";
import { createServer } from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.PORT || 8080);
const password = String(process.env.LABEES_STOREFRONT_PASSWORD || "").trimEnd();
// Firebase Hosting forwards only its reserved __session cookie to dynamic
// rewrites. It remains HttpOnly, Secure and SameSite=Lax.
const accessCookie = "__session";
const unlockPath = "/__labees_unlock";
const tokenInput = "labees-storefront-access:v1:";
const publicAssets = new Set([
  "/assets/branding/favicon.png",
  "/assets/branding/labees-wordmark-navy.png",
  "/assets/boutique/jost-regular.ttf",
  "/assets/boutique/jost-semibold.ttf",
]);

const contentTypes = new Map([
  [".css", "text/css; charset=utf-8"],
  [".gif", "image/gif"],
  [".html", "text/html; charset=utf-8"],
  [".ico", "image/x-icon"],
  [".jpeg", "image/jpeg"],
  [".jpg", "image/jpeg"],
  [".js", "text/javascript; charset=utf-8"],
  [".json", "application/json; charset=utf-8"],
  [".mp4", "video/mp4"],
  [".otf", "font/otf"],
  [".png", "image/png"],
  [".svg", "image/svg+xml"],
  [".ttf", "font/ttf"],
  [".webp", "image/webp"],
  [".woff", "font/woff"],
  [".woff2", "font/woff2"],
]);

function digest(value) {
  return createHash("sha256").update(value).digest("hex");
}

const expectedToken = password ? digest(`${tokenInput}${password}`) : "";

function encodeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

function readCookie(request, name) {
  for (const part of String(request.headers.cookie || "").split(";")) {
    const separator = part.indexOf("=");
    if (separator !== -1 && part.slice(0, separator).trim() === name) {
      return decodeURIComponent(part.slice(separator + 1).trim());
    }
  }
  return "";
}

function tokensMatch(left, right) {
  const leftBytes = Buffer.from(left);
  const rightBytes = Buffer.from(right);
  return leftBytes.length === rightBytes.length && timingSafeEqual(leftBytes, rightBytes);
}

function safeDestination(value) {
  if (!value || !value.startsWith("/") || value.startsWith("//")) return "/";
  return value;
}

function lockPage(next, hasError = false, misconfigured = false) {
  const message = misconfigured
    ? "Storefront access is temporarily unavailable."
    : hasError
      ? "That password is not correct."
      : "";
  return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex,nofollow,noarchive"><title>Private access — Labees</title><style>@font-face{font-family:Jost;src:url('/assets/boutique/jost-regular.ttf')}@font-face{font-family:Jost;src:url('/assets/boutique/jost-semibold.ttf');font-weight:600}*{box-sizing:border-box}html,body{min-height:100%;margin:0}body{display:grid;place-items:center;padding:24px;background:#f5f7fa;color:#263141;font-family:Jost,Arial,sans-serif}.card{width:min(480px,100%);padding:clamp(34px,6vw,62px);background:#fff;border:1px solid #2631411f;box-shadow:0 28px 80px #26314124}.mark{display:block;width:min(220px,70%);height:auto;margin:0 0 30px}.kicker{margin:0;color:#263141;font-size:12px;font-weight:600;letter-spacing:.16em}.card h1{margin:9px 0 12px;color:#263141;font-size:clamp(32px,7vw,48px);font-weight:400;line-height:1.05}.intro{margin:0 0 28px;color:#5f6875;line-height:1.6}label{display:grid;gap:8px;font-size:13px;font-weight:600}input{width:100%;height:50px;padding:0 14px;border:1px solid #8d96a2;border-radius:0;font:16px Jost,Arial,sans-serif}button{width:100%;height:50px;margin-top:14px;border:0;background:#263141;color:#fff;font:14px Jost,Arial,sans-serif;font-weight:600;letter-spacing:.06em;cursor:pointer}.error{min-height:20px;margin:11px 0 0;color:#a12620;font-size:13px}</style></head><body><main class="card"><img class="mark" src="/assets/branding/labees-wordmark-navy.png" alt="Labees"><p class="kicker">PRIVATE LAUNCH ACCESS</p><h1>Labees is getting ready.</h1><p class="intro">Enter the private launch password to continue.</p>${misconfigured ? `<p class="error" role="alert">${message}</p>` : `<form method="post" action="${unlockPath}"><input type="hidden" name="next" value="${encodeHtml(next)}"><label>Launch password<input type="password" name="password" required autocomplete="current-password" autofocus></label><button type="submit">Enter Labees</button><p class="error" role="alert">${message}</p></form>`}</main></body></html>`;
}

function secureHeaders(response, contentType = "text/html; charset=utf-8") {
  response.setHeader("Content-Type", contentType);
  response.setHeader("Cache-Control", "private, no-store, max-age=0");
  response.setHeader("X-Content-Type-Options", "nosniff");
  response.setHeader("X-Frame-Options", "DENY");
  response.setHeader("Referrer-Policy", "no-referrer");
}

function sendHtml(response, status, body) {
  secureHeaders(response);
  response.statusCode = status;
  response.end(body);
}

async function readRequestBody(request) {
  const chunks = [];
  let size = 0;
  for await (const chunk of request) {
    size += chunk.length;
    if (size > 16 * 1024) throw new Error("Request body too large");
    chunks.push(chunk);
  }
  return Buffer.concat(chunks).toString("utf8");
}

async function serveFile(request, response, filePath) {
  const info = await stat(filePath);
  if (!info.isFile()) throw new Error("Not a file");
  const contentType = contentTypes.get(path.extname(filePath).toLowerCase()) || "application/octet-stream";
  secureHeaders(response, contentType);
  response.setHeader("Accept-Ranges", "bytes");
  const range = request.headers.range;
  if (range) {
    const match = /^bytes=(\d*)-(\d*)$/.exec(range);
    if (!match) {
      response.statusCode = 416;
      return response.end();
    }
    const start = match[1] ? Number(match[1]) : 0;
    const end = match[2] ? Math.min(Number(match[2]), info.size - 1) : info.size - 1;
    if (start > end || start >= info.size) {
      response.statusCode = 416;
      response.setHeader("Content-Range", `bytes */${info.size}`);
      return response.end();
    }
    response.statusCode = 206;
    response.setHeader("Content-Range", `bytes ${start}-${end}/${info.size}`);
    response.setHeader("Content-Length", end - start + 1);
    if (request.method === "HEAD") return response.end();
    return createReadStream(filePath, { start, end }).pipe(response);
  }
  response.statusCode = 200;
  response.setHeader("Content-Length", info.size);
  if (request.method === "HEAD") return response.end();
  createReadStream(filePath).pipe(response);
}

const server = createServer(async (request, response) => {
  try {
    const url = new URL(request.url || "/", "https://labees.qa");
    if (url.pathname === "/health") {
      response.writeHead(200, { "Content-Type": "application/json", "Cache-Control": "no-store" });
      return response.end(JSON.stringify({ status: "ok" }));
    }

    if ((request.method === "GET" || request.method === "HEAD") && publicAssets.has(url.pathname)) {
      return serveFile(request, response, path.join(root, url.pathname));
    }

    if (!password) return sendHtml(response, 503, lockPage("/", false, true));

    if (url.pathname === unlockPath && request.method === "POST") {
      const form = new URLSearchParams(await readRequestBody(request));
      const submittedToken = digest(`${tokenInput}${String(form.get("password") || "")}`);
      const next = safeDestination(String(form.get("next") || "/"));
      if (!tokensMatch(submittedToken, expectedToken)) {
        return sendHtml(response, 401, lockPage(next, true));
      }
      response.statusCode = 303;
      secureHeaders(response);
      response.setHeader("Location", next);
      response.setHeader("Set-Cookie", `${accessCookie}=${expectedToken}; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=43200`);
      return response.end();
    }

    if (!tokensMatch(readCookie(request, accessCookie), expectedToken)) {
      if (request.method !== "GET" && request.method !== "HEAD") {
        response.statusCode = 401;
        return response.end("Unauthorized");
      }
      return sendHtml(response, 401, lockPage(`${url.pathname}${url.search}`));
    }

    if (request.method !== "GET" && request.method !== "HEAD") {
      response.statusCode = 405;
      return response.end("Method Not Allowed");
    }

    let filePath = path.join(root, "index.html");
    if (url.pathname.startsWith("/assets/")) {
      const relative = path.posix.normalize(url.pathname).replace(/^\/+/, "");
      filePath = path.resolve(root, relative);
      const assetsRoot = path.resolve(root, "assets") + path.sep;
      if (!filePath.startsWith(assetsRoot)) {
        response.statusCode = 400;
        return response.end("Bad Request");
      }
    }
    return serveFile(request, response, filePath);
  } catch (error) {
    console.error("Storefront request failed", error);
    if (!response.headersSent) secureHeaders(response, "text/plain; charset=utf-8");
    response.statusCode = 500;
    response.end("Internal Server Error");
  }
});

server.listen(port, "0.0.0.0", () => {
  console.log(`Labees storefront listening on port ${port}`);
});
