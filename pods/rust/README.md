# rust pod

Rust stable (official rust:1-slim image) dev container.

- Whole `/home/dev/.cargo` (toolchain metadata) plus registry and target cache
  live in one named volume, so builds survive container removal.
- Workspace bind-mounted; change `source:` in `compose.yaml`.
- Non-root user `dev` (uid 1000) with `keep-id`.

Smoke test used by `scripts/verify.sh`: `rustc --version` and `cargo --version`.
