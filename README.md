# dev-pods

Example rootless Podman dev containers ("pods"), ready to open in VS Code,
Cursor, or any editor that speaks the dev container spec. Language stacks and
patterns proven in real repos, including the Tau browser-terminal podman
compose setup.

## Layout

Each directory under `pods/` is a self-contained example pod:

| Pod         | What it shows                                                     |
|-------------|-------------------------------------------------------------------|
| `python-uv` | Python 3.13 + uv, uv cache volume, non-root user                  |
| `node`      | Node 22 LTS, loopback port forwarding, npm cache volume           |
| `rust`      | Rust stable, cargo home in a named volume                         |
| `browser`   | ttyd browser terminal on 127.0.0.1:7681 (the Tau pattern)         |

Common properties across all pods:

- Rootless Podman (`userns_mode: keep-id`, `in_pod: false`).
- Workspace bind-mounted at `/workspaces/<name>`, never baked into the image.
- Non-root `remoteUser` matching uid 1000.
- Dropped capabilities and `no-new-privileges` where the container allows it.
- `devcontainer.json` references `compose.yaml`, so dev-containers and plain
  `podman-compose` both work.

## Verify

Builds every (or one) pod image and runs a smoke command inside each:

```sh
./scripts/verify.sh            # all pods
./scripts/verify.sh python-uv  # one pod
```

## Usage

Open a pod directory in your editor's "Reopen in Container" flow, or run it
directly and adjust the bind-mount `source:` to your project root:

```sh
cd pods/python-uv
podman-compose -f compose.yaml up -d --build
podman-compose -f compose.yaml exec dev bash
podman-compose -f compose.yaml down
```

## Images

On every push to `main` the `.github/workflows/publish.yml` workflow builds
all pods and publishes them to ghcr.io as:

```
ghcr.io/mycr0ft/dev-pods-python-uv
ghcr.io/mycr0ft/dev-pods-node
ghcr.io/mycr0ft/dev-pods-rust
ghcr.io/mycr0ft/dev-pods-browser
```

each tagged `latest` plus the 12-char commit sha. To pull one, e.g.:

```sh
podman pull ghcr.io/mycr0ft/dev-pods-browser:latest
```

For local pushes, `scripts/publish.sh` uses `gh auth token`, which GitHub
OAuth-scopes without `write:packages` (blobs upload is denied). Local pushes
need a PAT with `write:packages` passed as `GITHUB_TOKEN`.

## License

MPL-2.0.
