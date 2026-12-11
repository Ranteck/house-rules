#!/bin/sh
# Installs or updates house-rules for Claude Code. Safe to rerun.

# Everything runs inside main so a download cut short by the network
# executes nothing instead of half the script.
main() {
  set -eu
  dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  # A file:// base lets the installer be tested offline.
  base_url="${HOUSE_RULES_BASE_URL:-https://raw.githubusercontent.com/Ranteck/house-rules/main}"

  mkdir -p "$dir"
  staging=$(mktemp -d "$dir/.house-rules.XXXXXX")
  trap 'rm -rf "$staging"' EXIT
  trap 'exit 1' HUP INT TERM

  # Validate both downloads before replacing either installed rule.
  for rule in HOUSE-RULES.md AI-NATIVE-SDLC.md; do
    if [ -L "$dir/$rule" ]; then
      if [ -f "$dir/$rule" ] && [ -r "$dir/$rule" ]; then
        printf 'house-rules: %s symlink left as is; update its target instead.\n' "$rule" >&2
        continue
      fi
      printf 'house-rules: %s symlink must resolve to a readable regular file.\n' "$rule" >&2
      exit 1
    fi
    if [ -d "$dir/$rule" ]; then
      printf 'house-rules: %s is a directory; nothing changed.\n' "$rule" >&2
      exit 1
    fi

    case "$rule" in
      HOUSE-RULES.md) heading='# House Rules' ;;
      AI-NATIVE-SDLC.md) heading='# Proceso AI-Native SDLC (por defecto en todo proyecto)' ;;
    esac
    curl -fsSL "${base_url%/}/$rule" -o "$staging/$rule.tmp"
    if [ "$(head -n 1 "$staging/$rule.tmp")" != "$heading" ]; then
      printf 'house-rules: unexpected download for %s; nothing changed.\n' "$rule" >&2
      exit 1
    fi
  done

  for rule in HOUSE-RULES.md AI-NATIVE-SDLC.md; do
    if [ -f "$staging/$rule.tmp" ]; then
      mv "$staging/$rule.tmp" "$dir/$rule"
    fi
  done

  # A leading newline keeps the import off a last line that lacks one.
  # Any path form counts, including absolute imports in a shared CLAUDE.md.
  for rule in HOUSE-RULES.md AI-NATIVE-SDLC.md; do
    if [ -e "$dir/CLAUDE.md" ]; then
      if grep -qxE "@(.*/)?${rule%.md}\\.md" "$dir/CLAUDE.md"; then
        continue
      else
        grep_status=$?
        [ "$grep_status" -eq 1 ] || exit "$grep_status"
      fi
    fi
    printf '\n@%s\n' "$rule" >> "$dir/CLAUDE.md"
  done

  echo "house-rules installed in $dir. Start a new Claude Code session."
}

main "$@"
