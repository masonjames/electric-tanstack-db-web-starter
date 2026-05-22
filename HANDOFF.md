# Handoff: Electric TanStack DB Web Starter image

## Standalone repo

`/Users/masonjames/Projects/electric-tanstack-db-web-starter`

Seeded from `/Users/masonjames/Projects/electric/examples/tanstack-db-web-starter` excluding dependency/build/cache artifacts.

## App image

Target image repository:

```text
ghcr.io/masonjames/electric-tanstack-db-web-starter
```

Pending publish command after pushing this repo to GitHub:

```sh
git tag v0.1.0
git push origin main v0.1.0
# or manually run the "Build and publish Docker image" workflow
```

Pin the Dokploy blueprint to the resulting `sha-<git-sha>` tag or resolved GHCR digest, e.g.:

```sh
docker buildx imagetools inspect ghcr.io/masonjames/electric-tanstack-db-web-starter:sha-<shortsha>
```

## Verified listen port

Internal app port: `3000`.

Evidence: production build output `.output/server/index.mjs` sets `const port = Number.parseInt(process.env.NITRO_PORT || process.env.PORT || "") || 3e3;`. It reads host from `NITRO_HOST`/`HOST`; the Dockerfile sets `PORT=3000`, `HOST=0.0.0.0`, and exposes `3000`.

## Local verification completed

- `pnpm install` generated `pnpm-lock.yaml` and `pnpm-workspace.yaml` build-script approvals.
- `env -u CI pnpm build` succeeded with Nitro `node-server` output.
- `docker build -t electric-tanstack-db-web-starter:local .` succeeded.
- Short container smoke test with required envs logged `Listening on: http://localhost:3000/ (all interfaces)` and returned HTTP 200 for `/login` through a host port mapping.

## Required env vars

```env
DATABASE_URL=postgresql://postgres:${POSTGRES_PASSWORD}@postgres:5432/electric?sslmode=disable
BETTER_AUTH_SECRET=<generated strong secret>
ELECTRIC_URL=http://electric:3000
ELECTRIC_SECRET=<generated sync secret, if enforced by Electric>
PORT=3000
```

Optional Electric Cloud/source auth uses `ELECTRIC_SOURCE_ID` and `ELECTRIC_SECRET`.

## Template-facing service notes

- Public service name: `web`
- Public internal port: `3000`
- Platform Caddy terminates HTTPS/HTTP/2; app image does not run Caddy in production.
- Postgres: `postgres:17-alpine`, logical replication enabled with `wal_level=logical`, no host ports.
- Electric: no host ports, internal URL `http://electric:3000`.
- Pinned Electric image candidate:
  `docker.io/electricsql/electric:1.6.7@sha256:d57edb63a02dd78262a677b3e159d576021b790695b29d1b45aeef0d21c0d8b3`.

## Remaining blockers before catalog blueprint creation

1. Push this standalone repo to `github.com/masonjames/electric-tanstack-db-web-starter` and publish GHCR image.
2. Resolve and record the app image digest from GHCR.
3. Decide whether the Dokploy blueprint should run `pnpm migrate` as a one-off/entrypoint step or require an operator migration step before first app start.
4. Catalog blueprint work remains out of scope for this deliverable.
