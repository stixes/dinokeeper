# A Universal Blue image with dinokeeper, built the way an including image does; the target of
# tests/selftest.sh and tests/eval.sh. BASE=ghcr.io/ublue-os/bazzite:stable tests Bazzite.
ARG BASE=ghcr.io/ublue-os/bluefin:stable
ARG LAYER=localhost/dinokeeper:latest
FROM ${LAYER} AS dinokeeper

FROM ${BASE}
# The merged view of a host with the bootstrap and the installed extension.
COPY --from=dinokeeper /bootstrap /
COPY --from=dinokeeper /system_files /
RUN echo 'import "/usr/share/dinokeeper/sysext.just"' >> /usr/share/ublue-os/just/60-custom.just
