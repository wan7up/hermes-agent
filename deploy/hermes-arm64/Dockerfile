ARG BASE_IMAGE=nousresearch/hermes-agent:latest
FROM ${BASE_IMAGE}

# Thin ARM64/package-line wrapper around the official multi-arch Hermes image.
# Keep persistent state under /data to match the target-host layout used by the
# existing OpenClaw ARM64 package line.
ENV HERMES_HOME=/data

VOLUME ["/data"]
