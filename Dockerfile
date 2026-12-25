# DeepSeek Harness (dsh) runtime image.
# Node 26 satisfies @deepseek-ai/dsh's engines requirement (>=26.13.1).
FROM node:26-slim
RUN sed -i 's/deb.debian.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list.d/debian.sources \
    && sed -i 's/security.debian.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list.d/debian.sources
# git, ripgrep, and xdg-user-dir (from xdg-user-dirs) are used at runtime:
# the first two by dsh's workspace/agent tools, the latter for user directories.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ripgrep xdg-user-dirs \
    && rm -rf /var/lib/apt/lists/*

# Install the dsh CLI globally. pnpm is installed as well because
# `dsh plugin` delegates package management to pnpm.
RUN npm install --registry=https://registry.npmmirror.com -g @deepseek-ai/dsh pnpm \
    && npm cache clean --force

# Run as the unprivileged user so dsh writes its home data under /home/node.
# Keep a writable default workspace for the agent to operate on.
USER node
WORKDIR /home/node

# set up dirs that dsh will used (default workspace)
RUN xdg-user-dirs-update

# Default command starts `dsh`; pass a profile, e.g. `docker run <image> web`.
ENTRYPOINT ["dsh"]
