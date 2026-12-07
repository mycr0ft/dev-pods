#!/usr/bin/env bash
# Build every (or one) pod image and run its smoke command inside the image.
# Usage: scripts/verify.sh [pod-name ...]
set -u

root=$(cd -- "$(dirname -- "$0")/.." && pwd)

declare -A smoke=(
    [python-uv]="uv --version && python --version"
    [node]="node --version && npm --version"
    [rust]="rustc --version && cargo --version"
    [browser]="--version"
)
# Optional container entrypoint override; unset means the default bash -lc.
declare -A entrypoint=(
    [browser]=ttyd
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
    if (cd "$pod" && podman build --tag "dev-pods-${pod}:verify" .); then
        printf '== %s: smoke ==\n' "$pod"
        if [[ -n ${entrypoint[$pod]:-} ]]; then
            if out=$(podman run --rm --entrypoint "${entrypoint[$pod]}" "localhost/dev-pods-${pod}:verify" "${smoke[$pod]}"); then
                printf '%s\n' "$out"
            else
                printf '%s: smoke FAILED\n' "$pod" >&2
                failed=1
            fi
        else
            if out=$(podman run --rm "localhost/dev-pods-${pod}:verify" bash -lc "${smoke[$pod]}"); then
                printf '%s\n' "$out"
            else
                printf '%s: smoke FAILED\n' "$pod" >&2
                failed=1
            fi
        fi
    else
        printf '%s: build FAILED\n' "$pod" >&2
        failed=1
    fi
done

if [[ $failed -ne 0 ]]; then
    printf 'FAILURES detected\n' >&2
    exit 1
fi
printf 'All selected pods verified.\n'
