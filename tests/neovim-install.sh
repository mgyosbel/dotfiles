#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-neovim-test.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

case "$(uname -m)" in
  x86_64|amd64) asset_arch=x86_64; test_arch=amd64 ;;
  aarch64|arm64) asset_arch=arm64; test_arch=arm64 ;;
  *) printf 'Unsupported test architecture: %s\n' "$(uname -m)" >&2; exit 1 ;;
esac

mkdir -p "$work/fixture/nvim-linux-$asset_arch/bin" "$work/bin" "$work/home"
cat > "$work/fixture/nvim-linux-$asset_arch/bin/nvim" <<'EOF'
#!/bin/sh
printf 'NVIM v0.12.6\nBuild type: Release\nLuaJIT 2.1\n'
EOF
chmod +x "$work/fixture/nvim-linux-$asset_arch/bin/nvim"
tar -czf "$work/nvim-linux-$asset_arch.tar.gz" -C "$work/fixture" "nvim-linux-$asset_arch"
cat > "$work/bin/nvim" <<'EOF'
#!/bin/sh
if [ "${PLATFORM:-}" = macos ]; then
  printf 'NVIM v0.12.6\nBuild type: Release\nLuaJIT 2.1\n'
else
  printf 'NVIM v0.10.4\nBuild type: Release\nLuaJIT 2.1\n'
fi
EOF
chmod +x "$work/bin/nvim"

cat > "$work/bin/curl" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
destination=
while [[ $# -gt 0 ]]; do
  case "$1" in
    -o) destination=$2; shift 2 ;;
    *) shift ;;
  esac
done
[[ -n "$destination" ]]
cp "$NVIM_TEST_ARCHIVE" "$destination"
EOF
chmod +x "$work/bin/curl"

export HOME="$work/home"
export PATH="$work/bin:$PATH"
export PLATFORM=linux ARCH="$test_arch" DRY_RUN=0
export NVIM_VERSION=0.12.6
export NVIM_TEST_ARCHIVE="$work/nvim-linux-$asset_arch.tar.gz"
NVIM_SHA256=$(sha256sum "$NVIM_TEST_ARCHIVE")
export NVIM_SHA256=${NVIM_SHA256%% *}

# Exercise dependency resolution, old-system-version detection, download, and
# post-install verification through the public installer entry point.
"$DOTFILES_DIR/install.sh" neovim

# shellcheck source=../install/lib/common.sh
source "$DOTFILES_DIR/install/lib/common.sh"
# shellcheck source=../install/deps/neovim.sh
source "$DOTFILES_DIR/install/deps/neovim.sh"

requirements=$(dep_requires)
[[ "$requirements" == curl ]]
[[ -L "$HOME/.local/bin/nvim" ]]
[[ "$(readlink "$HOME/.local/bin/nvim")" == "$HOME/.local/opt/nvim-0.12.6/bin/nvim" ]]
dep_is_installed

# Checksum failures must stop before creating the user-local install/link.
mkdir -p "$work/bad-home"
if HOME="$work/bad-home" NVIM_SHA256=0000000000000000000000000000000000000000000000000000000000000000 \
  install_linux_neovim >"$work/bad-checksum.out" 2>&1; then
  printf 'Expected checksum rejection\n' >&2
  exit 1
fi
grep -q 'Neovim archive checksum mismatch' "$work/bad-checksum.out"
[[ ! -e "$work/bad-home/.local/bin/nvim" ]]

# macOS keeps its existing Homebrew installation route.
brew_calls=
brew_install() { brew_calls="$*"; }
PLATFORM=macos
dep_install
[[ "$brew_calls" == neovim ]]
[[ -z "$(dep_requires)" ]]

printf 'Neovim installer Linux and macOS routing tests passed.\n'
