# Usage

[![Docker Hub version](https://img.shields.io/docker/v/isayme/dsh?sort=semver&label=version)](https://hub.docker.com/r/isayme/dsh/tags)
[![Docker image size](https://img.shields.io/docker/image-size/isayme/dsh?label=size)](https://hub.docker.com/r/isayme/dsh/tags)
[![Docker Hub downloads](https://img.shields.io/docker/pulls/isayme/dsh?label=downloads)](https://hub.docker.com/r/isayme/dsh)

## docker compose
```
services:
    deepseek-harness:
        container_name: deepseek-harness
        image: isayme/dsh
        restart: unless-stopped
        volumes:
            # DSH_HOME
            - ./data:/home/node/.dsh
            # default dsh workspace location
            - ./workspace:/home/node/Documents
        # Share the HTTP container's network namespace so Caddy can reach dsh
        # on 127.0.0.1:3080. Port publishing belongs to the namespace owner.
        network_mode: service:deepseek-harness-http
        depends_on:
            - deepseek-harness-http
        command:
            - web
            - --no-open
            # Optional: set these when serving through a public domain.
            - --public-url
            - https://dsh.pve-debian.isayme.top
            - --trusted-host
            - dsh.pve-debian.isayme.top

    # Caddy owns the shared network namespace, publishes the host port, and
    # proxies to dsh listening on 127.0.0.1:3080.
    deepseek-harness-http:
        image: caddy
        container_name: deepseek-harness-http
        ports:
            - "3080:80"
        restart: unless-stopped
        command:
            - caddy
            - reverse-proxy
            - --from
            - :80
            - --to
            - 127.0.0.1:3080
```

## docker run

Run these commands from the repository root. The bind mount paths use `$PWD`
because `docker run -v` expects absolute host paths.

```sh
# Caddy owns the shared network namespace and publishes port 3080.
# Inside that namespace Caddy proxies to dsh on 127.0.0.1:3080.
docker run -d \
    --name deepseek-harness-http \
    --restart unless-stopped \
    -p 3080:80 \
    caddy caddy reverse-proxy --from :80 --to 127.0.0.1:3080

# Join the HTTP container's network namespace so Caddy can reach dsh on
# 127.0.0.1:3080. Do not publish ports here: port mappings belong to the
# container that owns the shared network namespace (deepseek-harness-http).
docker run -d \
    --name deepseek-harness \
    --restart unless-stopped \
    --net container:deepseek-harness-http \
    -v "$PWD/data:/home/node/.dsh" \
    -v "$PWD/workspace:/home/node/Documents" \
    isayme/dsh web --no-open
```
