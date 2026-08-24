import { cp, mkdir, rm, stat } from "node:fs/promises";
import path from "node:path";

const sourceRoot = path.resolve("storefront");
const outputRoot = path.resolve(sourceRoot, "build");
if (path.dirname(outputRoot) !== sourceRoot || path.basename(outputRoot) !== "build") {
  throw new Error("Refusing to build outside storefront/build");
}

await rm(outputRoot, { recursive: true, force: true });
await mkdir(outputRoot, { recursive: true });
await cp(path.join(sourceRoot, "index.html"), path.join(outputRoot, "index.html"));
await cp(path.join(sourceRoot, "assets"), path.join(outputRoot, "assets"), {
  recursive: true,
});

const index = await stat(path.join(outputRoot, "index.html"));
const assets = await stat(path.join(outputRoot, "assets"));
if (!index.isFile() || !index.size || !assets.isDirectory()) {
  throw new Error("Storefront build artifact is incomplete");
}

console.log("Storefront Firebase artifact created at storefront/build.");
