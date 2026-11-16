#!/bin/bash
# Sourced by the E4S Electron launchers. This probe is conservative: a failure does not prove that
# Chromium's setuid sandbox could not work, but unshare -U alone misses restricted uid mappings.
# Warnings go to stderr (visible in shell launches); desktop launches do not display a dialog.
e4s_electron_sandbox() {
  local app=$1 arg
  shift
  sandbox_opts=()
  sandbox_warning=
  for arg in "$@"; do
    case "$arg" in
      --no-sandbox) return 0 ;;
      --) break ;;
    esac
  done
  if [ "$(id -u)" -eq 0 ]; then
    sandbox_opts+=(--no-sandbox)
    sandbox_warning="running as root; Chromium's sandbox is disabled (--no-sandbox)."
  elif ! unshare --user --map-root-user --pid --fork --net true >/dev/null 2>&1; then
    sandbox_opts+=(--no-sandbox)
    sandbox_warning="the user-namespace probe failed; Chromium's sandbox is disabled (--no-sandbox)."
  fi
  [ -z "$sandbox_warning" ] || echo "$app: WARNING: $sandbox_warning" >&2
}
