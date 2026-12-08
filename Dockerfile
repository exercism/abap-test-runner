FROM node:lts-alpine@sha256:c6ad9e9c1d80f6eb607c26b4b0a132ff7a2344fad1c78ea3baa2a7d4c8de6d94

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