# Hermes ARM64 Docker image

This directory is the Hermes-side analogue of the separate OpenClaw ARM64 package line.

## Goal

Build an **official-first, minimal-diff ARM64 package** on top of the official multi-arch Hermes image:

```bash
nousresearch/hermes-agent:latest
```

The rule for this package line is:
- start from the official upstream Hermes image
- keep only the minimum changes needed for target-host persistence/layout
- do **not** fork Hermes runtime logic unless ARM64 evidence forces it
- keep this line separate from any host-specific deployment glue

## Important reality check

Unlike the OpenClaw package line, **Hermes already publishes a native linux/arm64 image**.

For your target low-end ARM64 box, this wrapper defaults its own build helper to `linux/arm64/v8` explicitly, so the packaging line stays aligned with the host class you called out.

That means this wrapper is intentionally thin. It mainly exists so you can:
- publish a dedicated package name for your low-end ARM64 box
- standardize on `/data` as the persistent volume root
- keep a separate docs/runbook line for that machine

If you do not need a separate package name, you can run the official image directly.

## Current image shape

Current package design is intentionally minimal:

- base image: `nousresearch/hermes-agent:latest`
- platform target: `linux/arm64/v8`
- retained override:
  - `HERMES_HOME=/data`
- no custom entrypoint
- no custom bootstrap script
- no ARM64-specific mutation layer

Why keep `HERMES_HOME=/data`:
- it aligns the Hermes persistent root with the target-host volume layout
- it keeps `.env`, `config.yaml`, sessions, memories, skills, and logs under one mounted directory
- it matches the same operational style as the OpenClaw ARM64 package line

## Files

Primary files are:

- `Dockerfile` — minimal official-first ARM64 wrapper
- `build.sh` — `docker buildx` helper for ARM64 builds
- `run.sh` — example launcher for the target-host pattern (Hermes in Docker, terminal backend over SSH back to host)
- `README.md` — notes for this package line

## Recommended image naming

Suggested naming for this line:

```bash
ghcr.io/wan7up/hermes-arm64:<tag>
```

Examples:

```bash
ghcr.io/wan7up/hermes-arm64:latest-official-min
ghcr.io/wan7up/hermes-arm64:0.10.0-official-min
```

## Quick build

Build and load a local ARM64 image:

```bash
cd deploy/hermes-arm64
./build.sh
```

Default behavior:
- image name: `hermes-arm64`
- tag: `local`
- dockerfile: `Dockerfile`
- platform: `linux/arm64/v8`
- output mode: `--load`

Equivalent resulting image ref:

```bash
hermes-arm64:local
```

## Common build examples

### 1) Local ARM64 build

```bash
cd deploy/hermes-arm64
IMAGE_NAME=hermes-arm64 IMAGE_TAG=test ./build.sh
```

### 2) Build for GHCR naming

```bash
cd deploy/hermes-arm64
IMAGE_NAME=ghcr.io/wan7up/hermes-arm64 IMAGE_TAG=latest-official-min ./build.sh
```

### 3) Push instead of load

```bash
cd deploy/hermes-arm64
IMAGE_NAME=ghcr.io/wan7up/hermes-arm64 IMAGE_TAG=latest-official-min PUSH=1 LOAD=0 ./build.sh
```

## Minimal target-host run

The intended pattern for your "broken machine" is:
- Hermes runs in Docker
- Hermes terminal backend is `ssh`
- Hermes SSHes back to the host machine itself

Example:

```bash
cd deploy/hermes-arm64
IMAGE_NAME=ghcr.io/wan7up/hermes-arm64 IMAGE_TAG=latest-official-min ./run.sh
```

Default behavior of `run.sh`:
- container name: `hermes-arm64`
- host data dir: `/storage/hermes`
- mounted ssh dir: `/storage/hermes/ssh -> /data/ssh:ro`
- adds `host.docker.internal:host-gateway`
- sets:
  - `TERMINAL_SSH_HOST=host.docker.internal`
  - `TERMINAL_SSH_USER=root`
  - `TERMINAL_SSH_PORT=22`
  - `TERMINAL_SSH_KEY=/data/ssh/id_ed25519`

Before first run, prepare:

```bash
mkdir -p /storage/hermes/ssh
# place your private key at:
# /storage/hermes/ssh/id_ed25519
```

You still need a valid Hermes `.env` and model/provider config under `/storage/hermes`.

## Validation focus

This package line should be judged against a simple acceptance bar:

1. container starts on real ARM64 hardware
2. Hermes state persists correctly under `/data`
3. the official Hermes setup / gateway flow still works
4. SSH-back-to-host terminal execution works from inside the container
5. no extra custom runtime logic is introduced unless real evidence forces it

## Notes

Because the upstream `nousresearch/hermes-agent:latest` image is already multi-arch, this wrapper is mostly about **operational packaging**, not ARM64 compatibility patching.
