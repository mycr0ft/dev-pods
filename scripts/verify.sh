#!/usr/bin/env bash
# Build every (or one) pod image and run its smoke command inside the image.
# Usage: scripts/verify.sh [pod-name ...]
set -euo pipefail

root=$(cd -- "$(dirname -- "${0##*/}")/.." && pwd)
root=${0%/*}; root=$(cd -- "$root/.." && pwd)

declare -A smoke=(
    [python-uv]="uv --version && python --version"
    [node]="node --version && npm --version"
    [rust]="rustc --version && cargo --version"
    [browser]="ttyd --version"
)

cd "$root/pods"

if [[ $# -gt 0 ]]; then
    selected=("$@")
else
    selected=($(printf '%s\n' "${!smoke[@]}" | sort))
fi

failed=0
for pod in "${selected[@]}"; do
    [[ -n ${smoke[$pod]:-} ]] || { printf 'Unknown pod: %s\n' "$pod" >&2; exit 2; }
    printf '== %s: build ==\n' "$pod"
    (cd "$pod" && podman build --tag "dev-pods-${pod}:verify" .)
    printf '== %s: smoke ==\n' "$pod"
    out=$(podman run --rm "localhost/dev-pods-${pod}:verify" bash -lc "${smoke[$pod]}") \
        || failed=1
    printf '%s\n' "$out"
done

if [[ $failed -ne 0 ]]; then
    printf 'FAILURES detected\n' >&2
    exit 1
fi
printf 'All selected pods verified.\n'
