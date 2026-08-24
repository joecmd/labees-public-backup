const checks = [
  {
    name: "portal root",
    url: "http://127.0.0.1:5000/",
    contains: "flutter_bootstrap.js",
  },
  {
    name: "portal route fallback",
    url: "http://127.0.0.1:5000/admin/dashboard",
    contains: "flutter_bootstrap.js",
  },
  {
    name: "storefront root",
    url: "http://127.0.0.1:5005/",
    contains: "PRIVATE LAUNCH ACCESS",
    expectedStatus: 401,
  },
  {
    name: "storefront branding",
    url: "http://127.0.0.1:5005/assets/branding/labees-wordmark-navy.png",
    binary: true,
  },
];

const failures = [];
for (const check of checks) {
  try {
    const response = await fetch(check.url, { redirect: "manual" });
    const expectedStatus = check.expectedStatus ?? 200;
    if (response.status !== expectedStatus) {
      failures.push(`${check.name} returned HTTP ${response.status}`);
      continue;
    }
    if (check.binary) {
      const bytes = new Uint8Array(await response.arrayBuffer());
      if (bytes.length < 100) failures.push(`${check.name} returned an empty asset`);
    } else {
      const body = await response.text();
      if (!body.includes(check.contains)) {
        failures.push(`${check.name} did not return the expected application`);
      }
    }
  } catch (error) {
    failures.push(`${check.name} failed: ${error.message}`);
  }
}

for (const forbidden of [
  "middleware.js",
  "vercel.json",
  "RECOVERY-MANIFEST.json",
]) {
  const response = await fetch(`http://127.0.0.1:5005/${forbidden}`);
  const body = await response.text();
  if (body.includes("LABEES_STOREFRONT_PASSWORD") || body.includes("deploymentId")) {
    failures.push(`${forbidden} is exposed by Firebase Hosting`);
  }
}

if (failures.length) {
  console.error("Firebase Hosting smoke test failed:");
  for (const failure of failures) console.error(`- ${failure}`);
  process.exit(1);
}

console.log("Firebase Hosting smoke test passed for portal and storefront targets.");
