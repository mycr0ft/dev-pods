# python-uv pod

Python 3.13 + uv dev container for any Python project.

- uv binary baked in, uv package cache in a named volume (`dev-pods-uv-cache`)
  so project venvs rebuild fast but stay outside the image.
- Workspace bind-mounted; edit `source:` in `compose.yaml` to point at your
  project.
- Non-root user `dev` (uid 1000); `userns_mode: keep-id` maps your host uid,
  so bind-mounted files stay writable.

Smoke test used by `scripts/verify.sh`: `uv --version` and `python --version`
run inside the built image.
