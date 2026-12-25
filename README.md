# Usage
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
            # dsh data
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
