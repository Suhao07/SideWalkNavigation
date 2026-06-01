#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

MS_SWIFT_REPO="${MS_SWIFT_REPO:-${ROOT_DIR}/repos/ms-swift}"
INTERNNAV_REPO="${INTERNNAV_REPO:-${ROOT_DIR}/repos/InternNav}"
MODE="${1:-status}"

repo_dirty() {
  local repo="$1"
  [[ -n "$(git -C "${repo}" status --porcelain)" ]]
}

print_status() {
  bash "$(dirname "$0")/dual_repo_status.sh"
}

fetch_repo() {
  local name="$1"
  local repo="$2"
  echo "== fetch ${name} =="
  git -C "${repo}" fetch --all --prune
}

pull_ff_repo() {
  local name="$1"
  local repo="$2"
  echo "== pull --ff-only ${name} =="
  if repo_dirty "${repo}"; then
    echo "error: ${name} has a dirty worktree; commit or stash before pull-ff" >&2
    return 1
  fi
  git -C "${repo}" pull --ff-only
}

write_matrix_snapshot() {
  local out="${2:-docs/release_matrix_snapshot.md}"
  local ms_commit intern_commit ms_branch intern_branch
  ms_commit="$(git -C "${MS_SWIFT_REPO}" rev-parse HEAD)"
  intern_commit="$(git -C "${INTERNNAV_REPO}" rev-parse HEAD)"
  ms_branch="$(git -C "${MS_SWIFT_REPO}" branch --show-current)"
  intern_branch="$(git -C "${INTERNNAV_REPO}" branch --show-current)"

  cat > "${out}" <<EOF
# SideWalk Release Matrix Snapshot

| Component | Path | Branch | Commit | Dirty |
| --- | --- | --- | --- | --- |
| ms-swift | \`${MS_SWIFT_REPO}\` | \`${ms_branch}\` | \`${ms_commit}\` | \`$(repo_dirty "${MS_SWIFT_REPO}" && echo yes || echo no)\` |
| InternNav | \`${INTERNNAV_REPO}\` | \`${intern_branch}\` | \`${intern_commit}\` | \`$(repo_dirty "${INTERNNAV_REPO}" && echo yes || echo no)\` |

EOF
  echo "wrote ${out}"
}

case "${MODE}" in
  status)
    print_status
    ;;
  fetch)
    fetch_repo "ms-swift" "${MS_SWIFT_REPO}"
    fetch_repo "InternNav" "${INTERNNAV_REPO}"
    print_status
    ;;
  pull-ff)
    pull_ff_repo "ms-swift" "${MS_SWIFT_REPO}"
    pull_ff_repo "InternNav" "${INTERNNAV_REPO}"
    print_status
    ;;
  matrix)
    write_matrix_snapshot "$@"
    ;;
  *)
    echo "usage: $0 {status|fetch|pull-ff|matrix [output.md]}" >&2
    exit 2
    ;;
esac
