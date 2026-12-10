# dinokeeper as an OCI image (README.md). /system_files is the agent: the system extension's content,
# or a layer an image copies in. /bootstrap is what an image ships to install the extension.

# bluefin-mcp, the agent's MCP server (opencode/opencode.json), at a pinned commit.
FROM docker.io/library/golang:1.27@sha256:a9a48511c94092783cd3f8021dc1588e1a8c38c7a1a1365dc14014785c9da7bc AS bluefin-mcp
RUN CGO_ENABLED=0 GOBIN=/out go install -trimpath \
    github.com/projectbluefin/bluefin-mcp/cmd/bluefin-mcp@f1ab52c8082552479a711dd25ca5b9f18294e522

FROM scratch
COPY system_files /system_files
COPY bootstrap /bootstrap
COPY --from=bluefin-mcp /out/bluefin-mcp /system_files/usr/bin/bluefin-mcp
LABEL org.opencontainers.image.title="dinokeeper" \
      org.opencontainers.image.description="Sysadmin agent layer for Universal Blue images: opencode config, skills, launcher, bluefin-mcp" \
      org.opencontainers.image.url="https://github.com/stixes/dinokeeper" \
      org.opencontainers.image.vendor="stixes" \
      org.opencontainers.image.licenses="Apache-2.0"
