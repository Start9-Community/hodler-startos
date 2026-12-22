ARG HODLER_IMAGE=ghcr.io/upliftedrockband/hodler:1.2.0@sha256:e01424c46fa5d6b5fd9db8222aa48e350140041833bed28de0afaf87c99300d6

# Upstream's web client loads its renderer from www.gstatic.com; serve the copy the image already holds.
FROM --platform=$BUILDPLATFORM ${HODLER_IMAGE} AS web
RUN sed -i 's/_flutter.buildConfig = {/&"useLocalCanvasKit":true,/' wwwroot/flutter_bootstrap.js \
 && grep -q '_flutter.buildConfig = {"useLocalCanvasKit":true,' wwwroot/flutter_bootstrap.js \
 && test -f wwwroot/canvaskit/canvaskit.wasm

FROM ${HODLER_IMAGE}
COPY --from=web --chown=appuser:appuser /app/wwwroot/flutter_bootstrap.js ./wwwroot/
