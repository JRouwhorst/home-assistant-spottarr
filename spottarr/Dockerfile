# The version here decides which Spottarr runs. Raise "version" in config.yaml too.
FROM ghcr.io/jqlang/jq:1.8.2 AS jq

FROM ghcr.io/spottarr/spottarr:1.22.0

COPY --from=jq /jq /usr/local/bin/jq
COPY start.sh /ha/start.sh

# Supervisor makes /data/options.json readable for root only. start.sh reads it
# and then continues as the unprivileged user that Spottarr normally runs as.
USER root

ENTRYPOINT ["/bin/sh", "/ha/start.sh"]

LABEL \
    org.opencontainers.image.title="Home Assistant App: Spottarr" \
    org.opencontainers.image.description="Runs Spottarr as a Home Assistant app" \
    org.opencontainers.image.source="https://github.com/JRouwhorst/home-assistant-spottarr"
