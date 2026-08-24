# syntax=docker/dockerfile:1.7

ARG NODE_VERSION=20.17.0-alpine3.20
ARG PNPM_VERSION=10.11.0

# ---- base (shared) ----
FROM node:${NODE_VERSION} AS base

# Install runtime dependencies and pnpm
RUN apk add --no-cache tini curl && \
    npm install -g pnpm@${PNPM_VERSION}

WORKDIR /app
# Non-root will be used in later stages too
RUN addgroup -g 1001 -S labeesgrp && \
    adduser -u 1001 -S labeesuser -G labeesgrp -h /home/labeesuser -s /sbin/nologin && \
    chown -R labeesuser:labeesgrp /app

ENV NODE_ENV=production \
    NPM_CONFIG_UPDATE_NOTIFIER=false \
    NPM_CONFIG_FUND=false \
    TZ=UTC

# ---- deps (prod) ----
FROM base AS deps
USER labeesuser
COPY --chown=labeesuser:labeesgrp package.json pnpm-lock.yaml ./
# Keep this compatible with Cloud Build's default Docker builder.
RUN pnpm config set store-dir /home/labeesuser/.pnpm-store && \
    pnpm install --prod --frozen-lockfile --prefer-offline --ignore-scripts

# ---- build (dev deps) ----
FROM base AS build
ENV NODE_ENV=development
USER labeesuser
COPY --chown=labeesuser:labeesgrp package.json pnpm-lock.yaml tsconfig.json ./
RUN pnpm config set store-dir /home/labeesuser/.pnpm-store && \
    pnpm install --frozen-lockfile --prefer-offline --ignore-scripts
COPY --chown=labeesuser:labeesgrp src ./src
# If locales must exist at runtime inside dist, ensure build step copies them
# e.g., your build script should copy src/locales -> dist/locales
RUN pnpm run build

# ---- runtime ----
FROM base AS runtime
ENV NODE_ENV=production
WORKDIR /app

# Make write dirs explicit; keep image read-only friendly
RUN mkdir -p /app/uploads /app/logs /tmp/app && \
    chown -R labeesuser:labeesgrp /app /tmp/app && \
    chmod 755 /app && chmod 777 /tmp/app

# Only what we need at runtime
COPY --from=deps --chown=labeesuser:labeesgrp /app/node_modules ./node_modules
COPY --from=build --chown=labeesuser:labeesgrp /app/dist ./dist
COPY --chown=labeesuser:labeesgrp package.json ./

USER labeesuser

# Optional: allow overriding V8 heap via env
ENV NODE_MAX_OLD_SPACE=1024
ENV NODE_OPTIONS="--max-old-space-size=${NODE_MAX_OLD_SPACE}"

LABEL org.opencontainers.image.source="https://github.com/devbenho/LabeesAPI" \
      org.opencontainers.image.vendor="Labees" \
      org.opencontainers.image.title="Labees API" \
      org.opencontainers.image.version="1.0.0" \
      maintainer="Labees Team"

# Cloud Run injects PORT=8080. The application already reads PORT at runtime.
EXPOSE 8080

ENTRYPOINT ["tini","--"]
CMD ["node","dist/index.js"]
