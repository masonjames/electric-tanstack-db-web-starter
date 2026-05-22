# Dokploy / Caddy deployment notes

This repository is intended to be used as the `web` image for the Dokploy Electric TanStack DB template.

## Services for the template

| Service | Public | Notes |
| --- | --- | --- |
| `web` | Yes, via Dokploy/Caddy | TanStack/Nitro production server. Route to internal port `3000`. |
| `postgres` | No | PostgreSQL 17 with logical replication enabled (`wal_level=logical`). No host ports. |
| `electric` | No | Electric sync service on internal port `3000`. No host ports. |

Dokploy/platform Caddy terminates public HTTPS and HTTP/2. This app image does **not** run Caddy in production; the local Vite Caddy plugin is only enabled for `pnpm dev`.

## Required app environment

```env
DATABASE_URL=postgresql://postgres:${POSTGRES_PASSWORD}@postgres:5432/electric?sslmode=disable
BETTER_AUTH_SECRET=<generated strong secret>
ELECTRIC_URL=http://electric:3000
# Set on both web and electric when the Electric service enforces a sync secret.
ELECTRIC_SECRET=<generated sync secret>
PORT=3000
```

Use `ELECTRIC_SECRET` for Electric Cloud/source authentication; the code and `.env.example` expect that exact name.

## Image names and pinning

App image target:

```text
ghcr.io/masonjames/electric-tanstack-db-web-starter
```

The workflow publishes stable pin-friendly tags:

- `sha-<git-sha>` for immutable source revisions
- `vX.Y.Z` when a release tag is pushed
- `main` / `latest` for moving branch/default-branch references

For the catalog blueprint, use the pinned release image:

```text
ghcr.io/masonjames/electric-tanstack-db-web-starter:v0.1.0@sha256:8902a42134cd4bee3a9d45a42803302334c867bdfdedb26f00953333cad8b04a
```

The pushed source revision is also available as:

```text
ghcr.io/masonjames/electric-tanstack-db-web-starter:sha-a5ca946@sha256:2896c25bafae0664a67a44e13932b382a71cb0becf29079679f2c078890cdc0f
```

Electric sync image pin verified from the upstream Electric repo release metadata and Docker manifest:

```text
docker.io/electricsql/electric:1.6.7@sha256:d57edb63a02dd78262a677b3e159d576021b790695b29d1b45aeef0d21c0d8b3
```

Verification command:

```sh
docker buildx imagetools inspect electricsql/electric:1.6.7
```

## Database migrations

The image includes `drizzle.config.ts` and `src/db/out` so operators can run a one-off migration command against the production image before first start:

```sh
pnpm migrate
```

The image `CMD` itself starts the production server with `pnpm start`; it does not clone source or build during deployment.
