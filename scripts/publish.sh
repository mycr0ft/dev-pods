#!/usr/bin/env bash
# Build every (or one) pod image and push it to ghcr.io as
# ghcr.io/<owner>/dev-pods-<pod>, tagged latest + <commit-sha>.
#
# Auth: uses GITHUB_TOKEN env var if set, else `gh auth token`.
# GitHub's `gh` CLI OAuth token may lack write:packages; the CI workflow in
# .github/workflows/publish.yml is the reliable path.
#
# Usage: scripts/publish.sh [pod-name ...]
# Owner comes from GITHUB_REPO_OWNER if set, else `gh api user`.
set -u

GHCR=ghcr.io
root=$(cd -- "$(dirname -- "$0")/.." && pwd)

pods=$(ls "$root/pods")
owner=${GITHUB_REPO_OWNER:-}
token=${GITHUB_TOKEN:-$(gh auth token 2>/dev/null || true)}

[[ -n $token ]] || { printf 'No token: set GITHUB_TOKEN or run gh auth\n' >&2; exit 2; }
[[ -n $owner ]] || owner=$(gh api user --jq .login 2>/dev/null) || {
    printf 'Could not determine owner; export GITHUB_REPO_OWNER=<ghcr-owner>\n' >&2
    exit 2
}

cd "$root/pods"

if [[ $# -gt 0 ]]; then
    selected=("$@")
else
    selected=($(printf '%s\n' "$pods" | sort))
fi

sha=$(git -C "$root" rev-parse --short=12 HEAD)

failed=0
for pod in "${selected[@]}"; do
    [[ -d $pod ]] || { printf 'Unknown pod: %s\n' "$pod" >&2; exit 2; }
    image="${GHCR,,}/${owner,,}/dev-pods-${pod}"
    printf '== %s -> %s ==\n' "$pod" "$image"
    (cd "$pod" && podman build \
        --tag "${image}:latest" \
        --tag "${image}:${sha}" .) || { failed=1; continue; }
    printf '%s\n' "$token" | podman login "${GHCR,,}" -u "$owner" --password-stdin \
        || { failed=1; continue; }
    podman push "${image}:latest" \
        && podman push "${image}:${sha}" \
        && skopeo inspect --format '{{.Digest}}' "docker://${image}:latest" \
        || failed=1
    podman logout "${GHCR,,}" >/dev/null 2>&1
done

if [[ $failed -ne 0 ]]; then
    printf 'FAILURES detected\n' >&2
    exit 1
fi
printf 'All selected pods published.\n'
