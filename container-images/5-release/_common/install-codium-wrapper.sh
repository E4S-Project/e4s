#!/bin/bash
# Wrap the installed CLI and override the package's desktop entries without editing vendor files.
# Desktop IDs resolve to the first XDG_DATA_DIRS match (normally /usr/local/share before /usr/share).
# Preserve all Exec arguments, including desktop actions and URL handlers, and refresh the MIME cache.
# A user's XDG_DATA_HOME or a nonstandard XDG_DATA_DIRS can still override this image's entries.
set -euo pipefail
src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
lib=/usr/local/lib/e4s
dest=/usr/local/share/applications

die() { echo "[codium] ERROR: $*" >&2; exit 1; }

if [ -x /usr/bin/codium ]; then
  cli=$(readlink -f /usr/bin/codium)
elif [ -x /usr/local/codium/bin/codium ]; then
  cli=$(readlink -f /usr/local/codium/bin/codium)
else
  echo "[codium] not installed, skipping wrapper"
  exit 0
fi

install -D -m 0644 "$src/electron-sandbox.sh" "$lib/electron-sandbox.sh"
install -D -m 0755 "$src/codium-wrapper.sh" "$lib/codium-wrapper"
ln -sfn "$cli" "$lib/codium-cli"
ln -sfn "$lib/codium-wrapper" /usr/local/bin/codium

files=
if command -v dpkg-query >/dev/null && [ "$(dpkg-query -W -f='${db:Status-Status}' codium 2>/dev/null || true)" = installed ]; then
  files=$(dpkg-query -L codium)
elif command -v rpm >/dev/null && rpm -q codium >/dev/null 2>&1; then
  files=$(rpm -ql codium)
fi

if [ -n "$files" ]; then
  mapfile -t entries < <(printf '%s\n' "$files" | grep -E '^/usr/share/applications/.*\.desktop$' || true)
  [ "${#entries[@]}" -gt 0 ] || die "packaged Codium desktop entries not found"
  gui=$(sed -n 's/^Exec=\([^[:space:]]*\).*/\1/p' "${entries[0]}" | head -n 1)
  case "$gui" in /*) ;; *) die "unsupported desktop Exec in ${entries[0]}" ;; esac
  [ -x "$gui" ] || die "desktop executable $gui not found"
  ln -sfn "$(readlink -f "$gui")" "$lib/codium-gui"
  ln -sfn "$lib/codium-wrapper" /usr/local/bin/e4s-codium-desktop
  mkdir -p "$dest"
  for entry in "${entries[@]}"; do
    if grep -q '^DBusActivatable=true' "$entry"; then
      die "$entry uses D-Bus activation instead of Exec"
    fi
    grep -q '^Exec=' "$entry" || die "no Exec in $entry"
    while IFS= read -r executable; do
      [ "$executable" = "$gui" ] || die "unexpected desktop executable $executable in $entry"
    done < <(sed -n 's/^Exec=\([^[:space:]]*\).*/\1/p' "$entry")
    target=$dest/${entry#/usr/share/applications/}
    mkdir -p "$(dirname "$target")"
    awk -v gui="$gui" '
      /^Exec=/ {
        value = substr($0, 6)
        if (value == gui || index(value, gui " ") == 1 || index(value, gui "\t") == 1)
          $0 = "Exec=/usr/local/bin/e4s-codium-desktop" substr(value, length(gui) + 1)
      }
      { print }
    ' "$entry" > "$target"
    echo "[codium] overriding $entry in $dest"
  done
  if command -v update-desktop-database >/dev/null; then
    update-desktop-database "$dest"
  else
    echo "[codium] WARNING: update-desktop-database not found; MIME associations may not be cached" >&2
  fi
fi
