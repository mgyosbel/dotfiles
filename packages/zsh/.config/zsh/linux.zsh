() {
  local directory java_bin java_home sdk
  for directory in /usr/local/go/bin /opt/nvim-linux-x86_64/bin /opt/nvim-linux-arm64/bin; do
    [[ -d "$directory" ]] && path+=("$directory")
  done

  # Respect explicit SDK settings; otherwise use the conventional per-user SDK
  # only when it exists. Add only installed Android tool directories.
  sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
  if [[ -d "$sdk" ]]; then
    export ANDROID_HOME="${ANDROID_HOME:-$sdk}"
    export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
    [[ -d "$ANDROID_HOME/platform-tools" ]] && path=("$ANDROID_HOME/platform-tools" $path)
    [[ -d "$ANDROID_HOME/cmdline-tools/latest/bin" ]] && path=("$ANDROID_HOME/cmdline-tools/latest/bin" $path)
  fi

  # Infer JAVA_HOME from the selected java executable without pinning a distro,
  # JDK release, architecture suffix, or a particular machine's directory.
  if [[ -z "${JAVA_HOME:-}" && -n "${commands[java]:-}" ]]; then
    java_bin="${commands[java]:A}"
    java_home="${java_bin:h:h}"
    [[ -x "$java_home/bin/java" ]] && export JAVA_HOME="$java_home"
  fi
}
if (( ! $+commands[bat] && $+commands[batcat] )); then
  alias bat=batcat
fi
return 0
