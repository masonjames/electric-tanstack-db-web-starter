# Handoff: Electric TanStack DB Web Starter image

## Standalone repo

`/Users/masonjames/Projects/electric-tanstack-db-web-starter`

Seeded from `/Users/masonjames/Projects/electric/examples/tanstack-db-web-starter` excluding dependency/build/cache artifacts.

## App image

Target image repository:

```text
ghcr.io/masonjames/electric-tanstack-db-web-starter
```

Published image references:

```text
ghcr.io/masonjames/electric-tanstack-db-web-starter:v0.1.0@sha256:8902a42134cd4bee3a9d45a42803302334c867bdfdedb26f00953333cad8b04a
ghcr.io/masonjames/electric-tanstack-db-web-starter:sha-a5ca946@sha256:2896c25bafae0664a67a44e13932b382a71cb0becf29079679f2c078890cdc0f
```

For the Dokploy catalog blueprint, prefer the immutable release digest:

```text
ghcr.io/masonjames/electric-tanstack-db-web-starter:v0.1.0@sha256:8902a42134cd4bee3a9d45a42803302334c867bdfdedb26f00953333cad8b04a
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

1. Decide whether the Dokploy blueprint should run `pnpm migrate` as a one-off/entrypoint step or require an operator migration step before first app start.
2. Catalog blueprint work remains out of scope for this deliverable.
