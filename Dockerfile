# DeepSeek Harness (dsh) runtime image.
# Node 26 satisfies @deepseek-ai/dsh's engines requirement (>=26.13.1).
FROM node:26-slim

# Override this build argument in CI to install an exact npm release.
ARG DSH_VERSION=latest
LABEL org.opencontainers.image.version="${DSH_VERSION}"

# git, ripgrep, and xdg-user-dir (from xdg-user-dirs) are used at runtime:
# the first two by dsh's workspace/agent tools, the latter for user directories.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ripgrep xdg-user-dirs \
    && rm -rf /var/lib/apt/lists/*

# Install the dsh CLI globally.
# pnpm is installed as well because `dsh plugin` delegates package management to pnpm.
# bun is installed as well because some plugin use bun
RUN npm install -g "@deepseek-ai/dsh@${DSH_VERSION}" pnpm bun \
    && npm cache clean --force

# Run as the unprivileged user so dsh writes its home data under /home/node.
# Keep a writable default workspace for the agent to operate on.
USER node
WORKDIR /home/node

# set up dirs that dsh will used (default workspace)
RUN xdg-user-dirs-update

# Default command starts `dsh`; pass a profile, e.g. `docker run <image> web`.
ENTRYPOINT ["dsh"]
