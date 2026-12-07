# browser pod

Browser terminal dev container: the Tau podman-compose pattern, generalized.
ttyd serves a writable bash terminal on 127.0.0.1:7681 with `--check-origin`,
single client, and a healthcheck; editors forward the port and open the URL.

- ttyd 1.7.7, downloaded and sha256-verified at build time.
- Workspace bind-mounted at `/workspaces/browser`; change `source:`.
- Non-root user `dev` (uid 1000) via `keep-id`.

Smoke test used by `scripts/verify.sh`: `ttyd --version` inside the built
image.
