#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

MS_SWIFT_REPO="${MS_SWIFT_REPO:-${ROOT_DIR}/repos/ms-swift}"
INTERNNAV_REPO="${INTERNNAV_REPO:-${ROOT_DIR}/repos/InternNav}"

print_repo_status() {
  local name="$1"
  local repo="$2"

  echo "== ${name} =="
  echo "path: ${repo}"
  if ! git -C "${repo}" rev-parse --git-dir >/dev/null 2>&1; then
    echo "error: not a git repository"
    echo
    return 1
  fi

  git -C "${repo}" status --short --branch
  echo "commit: $(git -C "${repo}" rev-parse HEAD)"
  echo "branch: $(git -C "${repo}" branch --show-current)"
  echo "remotes:"
  git -C "${repo}" remote -v | sed 's/^/  /'
  echo
}

print_repo_status "ms-swift" "${MS_SWIFT_REPO}"
print_repo_status "InternNav" "${INTERNNAV_REPO}"
