#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export CLAUDE_CONFIG_DIR="$tmp/profile"
export HOUSE_RULES_BASE_URL="file://$repo"

install_rules() {
  sh "$repo/install.sh"
}

mkdir "$CLAUDE_CONFIG_DIR"
printf '%s' 'Existing last line' > "$CLAUDE_CONFIG_DIR/CLAUDE.md"
install_rules
printf '%s\n' 'Old house rules' > "$CLAUDE_CONFIG_DIR/HOUSE-RULES.md"
printf '%s\n' 'Old process rules' > "$CLAUDE_CONFIG_DIR/AI-NATIVE-SDLC.md"
install_rules
for rule in HOUSE-RULES.md AI-NATIVE-SDLC.md; do
  cmp "$repo/$rule" "$CLAUDE_CONFIG_DIR/$rule"
  [ "$(grep -Fxc "@$rule" "$CLAUDE_CONFIG_DIR/CLAUDE.md")" -eq 1 ]
done
grep -Fxq 'Existing last line' "$CLAUDE_CONFIG_DIR/CLAUDE.md"
echo 'ok - installs and replaces both rules, preserves the last line and deduplicates imports'

rm "$CLAUDE_CONFIG_DIR/AI-NATIVE-SDLC.md"
mkdir "$CLAUDE_CONFIG_DIR/AI-NATIVE-SDLC.md"
printf '%s\n' 'Keep both destinations intact' > "$CLAUDE_CONFIG_DIR/HOUSE-RULES.md"
cp -R "$CLAUDE_CONFIG_DIR" "$tmp/before"
if install_rules > "$tmp/output" 2>&1; then
  echo 'Expected the destination directory to be rejected' >&2
  exit 1
fi
grep -Fq 'AI-NATIVE-SDLC.md is a directory' "$tmp/output"
diff -r "$tmp/before" "$CLAUDE_CONFIG_DIR"
rmdir "$CLAUDE_CONFIG_DIR/AI-NATIVE-SDLC.md"
echo 'ok - a destination directory leaves the profile unchanged'

mkdir "$tmp/downloads"
cp "$repo/HOUSE-RULES.md" "$tmp/downloads/"
printf '%s\n' 'Invalid process rule' > "$tmp/downloads/AI-NATIVE-SDLC.md"
rmdir "$tmp/before/AI-NATIVE-SDLC.md"
if HOUSE_RULES_BASE_URL="file://$tmp/downloads" install_rules > "$tmp/output" 2>&1; then
  echo 'Expected the invalid process rule download to be rejected' >&2
  exit 1
fi
grep -Fq 'unexpected download' "$tmp/output"
diff -r "$tmp/before" "$CLAUDE_CONFIG_DIR"
echo 'ok - an invalid second download leaves the profile unchanged'

for rule in HOUSE-RULES.md AI-NATIVE-SDLC.md; do
  printf '%s\n' "Local $rule" > "$tmp/$rule"
done
rm "$CLAUDE_CONFIG_DIR/HOUSE-RULES.md"
ln -s "$tmp/HOUSE-RULES.md" "$CLAUDE_CONFIG_DIR/HOUSE-RULES.md"
ln -s "$tmp/AI-NATIVE-SDLC.md" "$CLAUDE_CONFIG_DIR/AI-NATIVE-SDLC.md"
printf '%s\n' '@~/.claude/HOUSE-RULES.md' '@/shared/AI-NATIVE-SDLC.md' > "$tmp/imports"
cp "$tmp/imports" "$CLAUDE_CONFIG_DIR/CLAUDE.md"
install_rules
for rule in HOUSE-RULES.md AI-NATIVE-SDLC.md; do
  [ "$(readlink "$CLAUDE_CONFIG_DIR/$rule")" = "$tmp/$rule" ]
  grep -Fxq "Local $rule" "$tmp/$rule"
done
cmp "$tmp/imports" "$CLAUDE_CONFIG_DIR/CLAUDE.md"
echo 'ok - preserves both symlinks and existing path imports'
