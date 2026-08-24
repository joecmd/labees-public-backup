import { readFile, readdir, stat } from "node:fs/promises";
import path from "node:path";

const root = path.resolve("storefront");
const criticalFiles = [
  "index.html",
  "middleware.js",
  "vercel.json",
  "assets/labees-api.js",
  "assets/boutique-exact.js",
  "assets/boutique-exact.css",
  "assets/boutique/shop-look-poster.jpg",
  "assets/branding/favicon.png",
  "assets/branding/labees-icon-navy.png",
  "assets/branding/labees-wordmark-navy.png",
  "RECOVERY-MANIFEST.json",
];
// These recovered files are now intentionally maintained by Labees. Every
// other recovered artifact must remain byte-for-byte identical to the recovery
// manifest so accidental truncation/corruption is still detected.
const managedOverrides = new Set([
  "index.html",
  "assets/labees-api.js",
  "assets/boutique-exact.js",
  "assets/boutique-exact.css",
]);

const failures = [];
for (const relative of criticalFiles) {
  try {
    const item = await stat(path.join(root, relative));
    if (!item.isFile() || item.size === 0) failures.push(`${relative} is empty`);
  } catch {
    failures.push(`${relative} is missing`);
  }
}

const manifest = JSON.parse(
  await readFile(path.join(root, "RECOVERY-MANIFEST.json"), "utf8"),
);
if (manifest.project !== "labees-preview") {
  failures.push("recovery manifest has the wrong Vercel project");
}
if (manifest.deploymentId !== "dpl_D49ojKeGbH4Uu1Rz5PGd8RQ4XfWT") {
  failures.push("recovery manifest has the wrong production deployment");
}
if (manifest.fileCount !== 245 || manifest.files?.length !== 245) {
  failures.push("recovery manifest does not contain all 245 deployed files");
}
for (const entry of manifest.files ?? []) {
  try {
    const item = await stat(path.join(root, entry.path));
    if (
      !item.isFile() ||
      (!managedOverrides.has(entry.path) && item.size !== entry.bytes)
    ) {
      failures.push(`${entry.path} does not match its recovered size`);
    }
  } catch {
    failures.push(`${entry.path} from the recovery manifest is missing`);
  }
}

async function findPartialFiles(directory) {
  const found = [];
  for (const item of await readdir(directory, { withFileTypes: true })) {
    const fullPath = path.join(directory, item.name);
    if (item.isDirectory()) found.push(...(await findPartialFiles(fullPath)));
    else if (item.name.endsWith(".recovery-partial")) found.push(fullPath);
  }
  return found;
}

const partialFiles = await findPartialFiles(root);
if (partialFiles.length) failures.push("partial recovery files are present");

const index = await readFile(path.join(root, "index.html"), "utf8");
const references = [
  ...index.matchAll(/(?:src|href)=["']([^"']+)["']/g),
].map((match) => match[1]);
for (const reference of references) {
  if (
    reference.startsWith("#") ||
    reference.startsWith("http:") ||
    reference.startsWith("https:") ||
    reference.startsWith("mailto:") ||
    reference.startsWith("tel:") ||
    reference.startsWith("data:") ||
    reference.includes("{{")
  ) {
    continue;
  }
  const withoutQuery = reference.split(/[?#]/, 1)[0];
  if (!withoutQuery || withoutQuery === "/") continue;
  const localPath = path.join(root, withoutQuery.replace(/^\//, ""));
  try {
    await stat(localPath);
  } catch {
    failures.push(`index.html references missing file ${reference}`);
  }
}

if (failures.length) {
  console.error("Storefront validation failed:");
  for (const failure of [...new Set(failures)]) console.error(`- ${failure}`);
  process.exit(1);
}

console.log(
  `Storefront validation passed: ${manifest.fileCount - managedOverrides.size} unchanged recovered files, ${managedOverrides.size} managed overrides, and ${references.length} HTML references checked.`,
);
