FROM nginxinc/nginx-unprivileged:1.27-alpine

LABEL org.opencontainers.image.source="https://github.com/olayinka789/argo-rollout"

ARG APP_VERSION=v1
ARG APP_COLOR=blue

ENV APP_VERSION=${APP_VERSION} \
    APP_COLOR=${APP_COLOR}

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --chown=101:101 app/${APP_COLOR}.html /usr/share/nginx/html/index.html

USER root
RUN printf '{"version":"%s","color":"%s"}\n' "${APP_VERSION}" "${APP_COLOR}" > /usr/share/nginx/html/version.json \
    && chmod 644 /usr/share/nginx/html/index.html /usr/share/nginx/html/version.json \
    && chown 101:101 /usr/share/nginx/html/index.html /usr/share/nginx/html/version.json
USER 101

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
