# syntax=docker/dockerfile:1

FROM node:24-alpine AS builder
WORKDIR /app
COPY package.json package-lock.json .npmrc ./
# The token is only needed for private @oliverlorenz packages and never ends up in a layer.
RUN --mount=type=secret,id=npmtoken \
    NPM_CONFIG_USERCONFIG=/tmp/npmrc sh -c '\
      echo "//npm.pkg.github.com/:_authToken=$(cat /run/secrets/npmtoken 2>/dev/null)" > /tmp/npmrc && \
      npm ci --ignore-scripts && rm /tmp/npmrc'
COPY tsconfig.json ./
COPY src/ ./src/
RUN npm run build && npm prune --omit=dev --ignore-scripts

FROM node:24-alpine
ARG APP_VERSION=dev
ENV NODE_ENV=production APP_VERSION=$APP_VERSION
WORKDIR /app
RUN addgroup -S app && adduser -S app -G app
COPY package.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
USER app
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:${PORT:-3000}/health || exit 1
CMD ["node", "dist/index.js"]
