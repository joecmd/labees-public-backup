# Labees hosting and deployment runbook

## Current production topology

| Audience | Address | Platform | Source |
| --- | --- | --- | --- |
| Customers | `labees.qa`, `www.labees.qa` | Firebase Hosting -> Cloud Run `labees-storefront` | `storefront/` |
| Vendors and admins | `portal.labees.qa` | Firebase Hosting target `portal` | `dashboard/` |
| Portal direct URL | `labees-43eaa.web.app` | Firebase Hosting | `dashboard/` |
| Storefront direct URL | `labees-storefront-43eaa.web.app` | Firebase Hosting -> Cloud Run | `storefront/` |
| API | Cloud Run service `labees-api`, `me-central1` | Google Cloud | `backend/` |

The vendor and admin experiences are one Flutter Web application. The backend
role controls which routes and data the signed-in user can access.

## Safety status

The Vercel storefront source was recovered on 2026-07-30 and is present in
`storefront/`. `server.mjs` provides the private launch lock on Cloud Run using
the Secret Manager value `labees-storefront-password`. Firebase Hosting pins
its rewrite to a reviewed Cloud Run revision.

The Google Cloud DNS zone is `labees-qa`. Until Q HOST TECHNOLOGIES changes the
registrar nameservers, Vercel remains only the temporary authoritative DNS
provider; its web deployments are no longer the intended request targets.

## Firebase Hosting targets

`.firebaserc` maps logical names to physical sites:

- `portal` -> `labees-43eaa`
- `storefront` -> `labees-storefront-43eaa`

Always include a target in deploy commands. Running an unscoped Hosting deploy
can publish both sites.

```powershell
firebase deploy --only hosting:portal --project labees-43eaa
firebase deploy --only hosting:storefront --project labees-43eaa
```

## Local validation

```powershell
node scripts/validate-storefront.mjs
node --check storefront/assets/labees-api.js
Get-Content storefront/middleware.js -Raw |
  node --input-type=module --check
node --check storefront/server.mjs

Set-Location dashboard
& 'C:\Users\ysoli\dev-tools\flutter\bin\flutter.bat' analyze `
  --no-fatal-warnings --no-fatal-infos
& 'C:\Users\ysoli\dev-tools\flutter\bin\flutter.bat' build web `
  --release `
  --dart-define=API_HOST=https://labees-api-ckrrjnwmfq-ww.a.run.app
Set-Location ..

firebase emulators:exec --only hosting "node scripts/smoke-hosting.mjs"
```

Verify storefront home, login, signup, product, bag, checkout, address picker,
support and all local images. Verify portal login, vendor application, admin
dashboard, vendor dashboard, products, orders, uploads and browser refresh.

Firebase publishes no storefront static files. It forwards all storefront
requests to Cloud Run, where `server.mjs` checks the private access cookie and
serves the recovered assets. This prevents the password gate from being
bypassed with a direct asset URL.

## GitHub deployment setup

The root workflows validate both frontends and expose a manual deployment
workflow. Production does not deploy automatically.

Create GitHub environments named `preview` and `production`. Protect the
production environment with required reviewer approval. Keyless Google
Workload Identity Federation is already restricted to repository
`joecmd/labees-main` and uses service account
`github-hosting-deployer@labees-43eaa.iam.gserviceaccount.com`.

Add the public Firebase Cloud Messaging Web Push certificate as the repository
secret `FIREBASE_WEB_VAPID_KEY`. The deployment workflow refuses to publish the
portal when this value is missing. The other Firebase Web App identifiers have
verified defaults in `dashboard_push_service.dart`.

Do not create a long-lived Firebase token or commit a service-account JSON key.

## Final removal of Vercel DNS

The registrar is Q HOST TECHNOLOGIES. Replace the current Vercel nameservers
with all four Google Cloud DNS nameservers shown by:

```powershell
gcloud dns managed-zones describe labees-qa `
  --project labees-43eaa `
  --format="value(nameServers)"
```

Do this only after Firebase reports active certificates for `labees.qa`, `www`
and `portal`. The zone file is versioned at `infra/dns/labees-qa.yaml` and
preserves Zoho MX and verification records.

## Rollback

If the storefront fails, first use the permanent Firebase URL and inspect Cloud
Run service `labees-storefront`. Roll back Cloud Run traffic to a previous
revision or roll back the Firebase Hosting release. The original Vercel
deployment ID `dpl_D49ojKeGbH4Uu1Rz5PGd8RQ4XfWT` is retained only as a temporary
emergency reference until the Google cutover is accepted.

If the portal fails, use `https://labees-43eaa.web.app` while repairing
`portal.labees.qa`. Roll back Firebase Hosting with its release history rather
than rebuilding an unknown commit.

## Staging isolation

Firebase preview channels are useful for frontend review, but they are not a
true staging environment. A proper staging environment requires a separate
Google Cloud/Firebase project, Cloud Run service, MongoDB database, storage
bucket, Secret Manager entries and test-only integrations. Do not point a
staging frontend at production data and call it isolated staging.
