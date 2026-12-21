FROM node:lts@sha256:92161bd46fb90ae229ff170d73c37f231bb152f52d2264b72b8ac5d00c760f21 AS builder
WORKDIR /app
COPY app/.npmrc app/package.json app/package-lock.json ./
# the full image brings git for the `github:` dependency
RUN npm ci
COPY app ./
RUN npm run build
# adapter-node bundles the dev dependencies into `build/`, the others are
# imported from `node_modules` at runtime
RUN npm prune --omit=dev

# no build tooling, package managers or dev dependencies at runtime
FROM node:lts-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e
RUN rm -rf /usr/local/lib/node_modules /usr/local/bin/npm /usr/local/bin/npx \
    /usr/local/bin/corepack /opt/yarn-* /usr/local/bin/yarn /usr/local/bin/yarnpkg
WORKDIR /app
COPY --from=builder /app/package.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/build ./build
USER node
ENTRYPOINT ["node", "build/"]
