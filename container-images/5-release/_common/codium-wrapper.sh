#!/bin/bash
# The desktop entry uses the GUI directly; shell invocations retain the packaged CLI behavior.
# Profile and extensions default to <state>/profile and <state>/extensions for both entry points.
# State is CODIUM_CONTAINER_HOME, E4S_PERSIST_DIR/codium, or
# $HOME/.e4s/${E4S_IID}-${E4S_VERSION}/codium, in that order. Explicit --user-data-dir and
# --extensions-dir options are respected. Inherited VSCODE_APPDATA and VSCODE_PORTABLE are ignored
# to avoid writing to a host profile; use those options to select another profile or extension dir.
# Existing Codium profiles and extensions are not migrated automatically. Codium can still use
# shared global files under HOME, such as ~/.vscode-oss/argv.json.
set -eu
# shellcheck source=electron-sandbox.sh
. /usr/local/lib/e4s/electron-sandbox.sh
e4s_electron_sandbox codium "$@"
case "${0##*/}" in
  e4s-codium-desktop) target=/usr/local/lib/e4s/codium-gui; desktop=1 ;;
  *) target=/usr/local/lib/e4s/codium-cli; desktop= ;;
esac

needs_profile=1 needs_extensions=1 native_cli=
for arg in "$@"; do
  case "$arg" in
    --) break ;;
    --user-data-dir|--user-data-dir=*) needs_profile=0 ;;
    --extensions-dir|--extensions-dir=*) needs_extensions=0 ;;
    --file-write|tunnel|serve-web) [ -n "$desktop" ] || native_cli=1 ;;
  esac
done

if [ -z "$native_cli" ]; then
  unset VSCODE_APPDATA VSCODE_PORTABLE
  if [ "$needs_profile" -eq 1 ] || [ "$needs_extensions" -eq 1 ]; then
    if [ -n "${CODIUM_CONTAINER_HOME:-}" ]; then
      state=$CODIUM_CONTAINER_HOME
    elif [ -n "${E4S_PERSIST_DIR:-}" ]; then
      state=$E4S_PERSIST_DIR/codium
    else
      : "${HOME:?codium: HOME is not set}"
      : "${E4S_IID:?codium: E4S_IID is not set}"
      : "${E4S_VERSION:?codium: E4S_VERSION is not set}"
      state=$HOME/.e4s/${E4S_IID}-${E4S_VERSION}/codium
    fi
    dirs=()
    [ "$needs_profile" -eq 0 ] || dirs+=("$state/profile")
    [ "$needs_extensions" -eq 0 ] || dirs+=("$state/extensions")
    for dir in "${dirs[@]}"; do
      if ! { ( umask 077; mkdir -p "$dir" ) && [ -w "$dir" ]; }; then
        echo "codium: ERROR: cannot create or write persistent state directory $dir" >&2
        echo "codium: Set CODIUM_CONTAINER_HOME or E4S_PERSIST_DIR to a writable directory." >&2
        exit 1
      fi
    done
    if [ "$needs_extensions" -eq 1 ]; then
      set -- "--extensions-dir=$state/extensions" "$@"
    fi
    if [ "$needs_profile" -eq 1 ]; then
      if [ -z "$desktop" ] && [ "$(id -u)" -eq 0 ]; then
        echo "codium: using root user data directory: $state/profile" >&2
      fi
      set -- "--user-data-dir=$state/profile" "$@"
    fi
  fi
fi
exec "$target" "${sandbox_opts[@]}" "$@"
