# dinokeeper as an OCI image (README.md). /system_files is the agent: the system extension's content,
# or a layer an image copies in. /bootstrap is what an image ships to install the extension.

# bluefin-mcp, the agent's MCP server (opencode/opencode.json), at a pinned commit.
FROM docker.io/library/golang:1.27@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS bluefin-mcp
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
