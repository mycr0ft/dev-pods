# node pod

Node 22 LTS dev container for JS/TS projects.

- App port 3000 forwarded to loopback only, wired to `openBrowser` in
  `devcontainer.json`.
- Reuses the built-in `node` user (official node images already own uid/gid
  1000; creating another uid-1000 user collides). `remoteUser: node`.
- npm cache in a named volume; workspace bind-mounted.

Smoke test used by `scripts/verify.sh`: `node --version` and `npm --version`.
