#!/usr/bin/env bash
# install/deps/neovim.sh

dep_name()         { echo "neovim"; }
dep_requires() {
  if [[ "${PLATFORM:-}" == linux ]]; then echo curl; fi
}

dep_nvim_is_compatible() {
  local output version
  output=$("$1" --version) || return 1
  version=${output%%$'\n'*}; version=${version#NVIM v}
  version_at_least "$version" 0.11.2 && [[ "$output" == *LuaJIT* ]]
}

dep_is_installed() {
  local candidate
  # Match the configured Linux PATH order while keeping macOS detection exactly
  # as before: Linux's ~/.local/bin takes precedence over distro packages.
  if [[ "${PLATFORM:-}" == linux && -x "$HOME/.local/bin/nvim" ]]; then
    candidate="$HOME/.local/bin/nvim"
  else
    is_installed nvim || return 1
    candidate=$(command -v nvim) || return 1
  fi
  dep_nvim_is_compatible "$candidate"
}

install_linux_neovim() (
  set -euo pipefail
  local version=${NVIM_VERSION:-0.12.6} expected=${NVIM_SHA256:-}
  local asset_arch archive url actual work staged install_dir link existing

  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
    log_fail 'NVIM_VERSION must be a stable x.y.z version'
    exit 1
  }
  case "$ARCH" in
    amd64)
      asset_arch=x86_64
      [[ -n "$expected" ]] || {
        [[ "$version" != 0.12.6 ]] || expected=474430d53e6264f6d6dd18db42d6dc9df3a1b56ca9e88a325bbf860e1a811d87
      }
      ;;
    arm64)
      asset_arch=arm64
      [[ -n "$expected" ]] || {
        [[ "$version" != 0.12.6 ]] || expected=8f1f64a0bdb97247034038c3823c6cbad5bdf9ecd5751b85494b71c3ee04c815
      }
      ;;
    *) log_fail "Unsupported Neovim architecture: $ARCH"; exit 1 ;;
  esac
  [[ "$expected" =~ ^[a-f0-9]{64}$ ]] || {
    log_fail 'Set NVIM_SHA256 to the official archive checksum when overriding NVIM_VERSION'
    exit 1
  }
  command -v sha256sum >/dev/null || { log_fail 'sha256sum is required'; exit 1; }
  command -v tar >/dev/null || { log_fail 'tar is required'; exit 1; }

  archive="nvim-linux-${asset_arch}.tar.gz"
  url="https://github.com/neovim/neovim/releases/download/v${version}/${archive}"
  work=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-neovim.XXXXXXXX")
  trap 'rm -rf -- "$work"' EXIT
  curl -fsSL "$url" -o "$work/$archive"
  actual=$(sha256sum "$work/$archive"); actual=${actual%% *}
  [[ "$actual" == "$expected" ]] || {
    log_fail 'Neovim archive checksum mismatch'
    exit 1
  }
  tar -xzf "$work/$archive" -C "$work"
  staged="$work/nvim-linux-${asset_arch}/bin/nvim"
  [[ -x "$staged" ]] || { log_fail 'Neovim archive is missing bin/nvim'; exit 1; }
  dep_nvim_is_compatible "$staged" || {
    log_fail 'Downloaded Neovim must be >= 0.11.2 with LuaJIT'
    exit 1
  }

  link="$HOME/.local/bin/nvim"
  if [[ -L "$link" ]]; then
    existing=$(readlink "$link") || { log_fail "Cannot inspect existing link: $link"; exit 1; }
    case "$existing" in
      "$HOME"/.local/opt/nvim-*/bin/nvim) ;;
      *) log_fail "Refusing to replace an unmanaged Neovim link: $link -> $existing"; exit 1 ;;
    esac
  elif [[ -e "$link" ]]; then
    log_fail "Refusing to replace an existing Neovim file: $link"
    exit 1
  fi

  mkdir -p "$HOME/.local/opt" "$HOME/.local/bin"
  install_dir="$HOME/.local/opt/nvim-$version"
  if [[ -e "$install_dir" || -L "$install_dir" ]]; then
    [[ -x "$install_dir/bin/nvim" ]] && dep_nvim_is_compatible "$install_dir/bin/nvim" || {
      log_fail "Refusing to overwrite an existing Neovim path: $install_dir"
      exit 1
    }
  else
    mv "$work/nvim-linux-${asset_arch}" "$install_dir"
  fi
  ln -sfn "$install_dir/bin/nvim" "$link"
  dep_nvim_is_compatible "$link" || { log_fail 'Installed Neovim failed its version check'; exit 1; }
  log_info "Neovim $version installed to $install_dir; ~/.local/bin must be on PATH."
)

dep_install() {
  case "$PLATFORM" in
    macos) brew_install neovim ;;
    linux) install_linux_neovim ;;
  esac
  if ! dep_is_installed; then
    log_fail 'Neovim >= 0.11.2 with LuaJIT is required by this LazyVim config. The executable on PATH is incompatible; install a suitable release or correct PATH, then retry.'
    return 1
  fi
}
