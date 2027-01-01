# node:lts-alpine as of 2026/11/17
FROM node:26-alpine3.24@sha256:dd6f241b9c59c6b93629e3b597f4581a834bce342b9834a68cd6cb264abe113f

# Note: The docker container is run without network access
ENV NO_UPDATE_NOTIFIER=true
# Run the abaplint commands from the test runner's own node_modules/.bin, so the
# versions pinned in package-lock.json are used and never a mismatched global install
ENV PATH=/opt/test-runner/node_modules/.bin:$PATH

WORKDIR /opt/test-runner
COPY . .
RUN apk add --no-cache --virtual .build-deps git \
 && npm ci \
 && npm run build \
 && apk del .build-deps \
 # Remove build time depencies
 && npm prune --omit dev \
 # Prepare the dependencies with the abaplint pinned in package-lock.json (see src/prepare_deps.ts)
 && node dist/src/prepare_deps.js \
 # Clean npm generated files
 && npm cache clean --force \
 && rm -rf /tmp/* /root/.npm

ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
