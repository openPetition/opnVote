# This Dockerfile builds one image for all backend services
# Config is mounted at /config on start


# ---- Install packages and compile TypeScript ----
FROM node:22-bookworm-slim AS build
WORKDIR /app

COPY . .
RUN npm ci --no-audit --no-fund

# votingsystem needs to be built first, since its used for other services
RUN npm run build --workspace=votingSystem
RUN npm run build \
    --workspace=backend/ap \
    --workspace=backend/register \
    --workspace=backend/graph-gateway \
    --workspace=backend/ipfs \
    --workspace=backend/rpc-gateway

# Remove packages that are only needed for building and testing.
RUN npm prune --omit=dev --no-audit --no-fund

# Each service reads the config from /config/.env
RUN ln -s /config/.env backend/ap/.env \
    && ln -s /config/.env backend/register/.env \
    && ln -s /config/.env backend/graph-gateway/.env \
    && ln -s /config/.env backend/ipfs/.env \
    && ln -s /config/.env backend/rpc-gateway/.env


FROM node:22-bookworm-slim
WORKDIR /app

COPY --from=build /app /app

USER node
ENTRYPOINT ["/app/backend/docker-entrypoint.sh"]
