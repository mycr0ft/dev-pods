# node pod

Node 22 LTS dev container for JS/TS projects.

- App port 3000 forwarded to loopback only, wired to `openBrowser` in
  `devcontainer.json`.
- npm cache in a named volume; workspace bind-mounted.
- Non-root user `dev` (uid 1000) with `keep-id`.

Smoke test used by `scripts/verify.sh`: `node --version` and `npm --version`.
