# =============================================================================
# 4k-image-api Docker Image
# Nitro v3 + Sharp Lanczos3 — 4K proxy layer in front of Sub2API
# =============================================================================

# ---- Build Stage ----
FROM node:22-slim AS build

WORKDIR /app

# Enable pnpm via corepack
RUN corepack enable && corepack prepare pnpm@latest --activate

# Install deps (cache layer)
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

# Copy source and build
COPY . .
RUN pnpm build

# ---- Runtime Stage ----
FROM node:22-slim AS runtime

WORKDIR /app

# Copy built output and production node_modules (Sharp native binaries)
COPY --from=build /app/.output ./.output
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/package.json ./package.json

# Docker-specific config (baseURL points to sub2api container)
COPY image-providers.config.docker.json ./

ENV NITRO_IMAGE_CONFIG_FILE=/app/image-providers.config.docker.json
ENV TZ=Asia/Shanghai

EXPOSE 3000

CMD ["node", ".output/server/index.mjs"]
