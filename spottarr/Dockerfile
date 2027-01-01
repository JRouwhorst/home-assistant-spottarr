# The version here decides which Spottarr runs. Raise "version" in config.yaml too.
FROM ghcr.io/jqlang/jq:1.8.2 AS jq

# Spottarr 1.22.0 stops importing at a batch without a single category. This
# rebuilds the one library with the fix from empty-batch.patch. Drop this stage
# when a Spottarr release includes a fix.
FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:11.0-alpine AS patch
# The commit of the v1.22.0 tag.
ADD https://github.com/Spottarr/Spottarr.git#165eb9f7f3dc59ef2a511b4b4c85f7d7456b7632 /src
COPY empty-batch.patch /empty-batch.patch
WORKDIR /src
RUN git apply /empty-batch.patch \
    && dotnet publish src/Spottarr.Services/Spottarr.Services.csproj \
        -c Release -p:Version=1.22.0 -o /out

FROM ghcr.io/spottarr/spottarr:1.22.0

COPY --from=jq /jq /usr/local/bin/jq
COPY start.sh /ha/start.sh
COPY --from=patch /out/Spottarr.Services.dll /app/Spottarr.Services.dll

# Supervisor makes /data/options.json readable for root only. start.sh reads it
# and then continues as the unprivileged user that Spottarr normally runs as.
USER root

ENTRYPOINT ["/bin/sh", "/ha/start.sh"]

LABEL \
    org.opencontainers.image.title="Home Assistant App: Spottarr" \
    org.opencontainers.image.description="Runs Spottarr as a Home Assistant app" \
    org.opencontainers.image.source="https://github.com/JRouwhorst/home-assistant-spottarr"
