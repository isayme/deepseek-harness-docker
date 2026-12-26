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
        ports:
            - "3080:80"
        restart: unless-stopped
        volumes:
            # DSH_HOME
            - ./data:/home/node/.dsh
            # default dsh workspace location
            - ./workspace:/home/node/Documents
        command:
            - web
            - --no-open

    # deepseek-harness listen at 127.0.0.1, use a container connect to it as reverse proxy
    deepseek-harness-http:
        image: caddy
        container_name: deepseek-harness-http
        restart: unless-stopped
        command:
            - caddy
            - reverse-proxy
            - --from
            - :80
            - --to
            - 127.0.0.1:3080
        # so that this container can connect deepseek-harness service with 127.0.0.1
        network_mode: service:deepseek-harness
        depends_on:
            - deepseek-harness
```

## docker run

Run these commands from the repository root. The bind mount paths use `$PWD`
because `docker run -v` expects absolute host paths.

```sh
# The dsh container owns the network namespace and publishes port 80.
# Inside that namespace dsh listens on 127.0.0.1:3080.
docker run -d \
    --name deepseek-harness \
    --restart unless-stopped \
    -p 3080:80 \
    -v "$PWD/data:/home/node/.dsh" \
    -v "$PWD/workspace:/home/node/Documents" \
    isayme/dsh web --no-open

# Join the dsh container's network namespace so Caddy can reach
# 127.0.0.1:3080. Do not publish ports here: port mappings belong to the
# container that owns the shared network namespace (deepseek-harness).
docker run -d \
    --name deepseek-harness-http \
    --restart unless-stopped \
    --net container:deepseek-harness \
    caddy caddy reverse-proxy --from :80 --to 127.0.0.1:3080
```

