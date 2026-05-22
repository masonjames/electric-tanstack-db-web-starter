# syntax=docker/dockerfile:1.7

FROM node:22-bookworm-slim AS base
ENV PNPM_HOME=/pnpm     PATH=/pnpm:$PATH
WORKDIR /app
RUN corepack enable && corepack prepare pnpm@11.1.3 --activate

FROM base AS deps
COPY package.json pnpm-lock.yaml* pnpm-workspace.yaml* ./
RUN if [ -f pnpm-lock.yaml ]; then pnpm install --frozen-lockfile; else pnpm install; fi

FROM deps AS build
COPY . .
# GitHub Actions sets CI=true. The app's Docker production build must remain a
# Nitro Node server build, not an SST/aws-lambda build.
RUN env -u CI pnpm build

FROM base AS runtime
ENV NODE_ENV=production     HOST=0.0.0.0     PORT=3000

COPY package.json pnpm-lock.yaml* pnpm-workspace.yaml* ./
RUN if [ -f pnpm-lock.yaml ]; then pnpm install --prod --frozen-lockfile; else pnpm install --prod; fi && pnpm store prune

COPY --from=build /app/.output ./.output
# Keep migrations/config available for operators that run `pnpm migrate` as a
# one-off command against the production image before first start.
COPY drizzle.config.ts ./drizzle.config.ts
COPY src/db ./src/db

EXPOSE 3000
CMD ["pnpm", "start"]
