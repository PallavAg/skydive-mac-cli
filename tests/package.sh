#!/bin/sh
# Test the distributable with no registry, no lifecycle hooks and an empty project.
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export npm_config_cache="$tmp/cache" npm_config_offline=true npm_config_ignore_scripts=true npm_config_audit=false
name=$(npm pack --silent --pack-destination "$tmp")
expected=$(node -p "require('./package.json').version")
tar -tzf "$tmp/$name" | LC_ALL=C sort >"$tmp/list"
cat >"$tmp/expected" <<'FILES'
package/LICENSE
package/README.md
package/bin/skydive-mac-cli
package/docs/usage.md
package/package.json
package/skills/skydive-mac-cli/SKILL.md
package/skills/skydive-mac-cli/agents/openai.yaml
package/skills/skydive-mac-cli/scripts/run
FILES
diff "$tmp/expected" "$tmp/list"
tar -xzf "$tmp/$name" -C "$tmp"
cmp bin/skydive-mac-cli "$tmp/package/bin/skydive-mac-cli"
codesign --verify --strict --all-architectures "$tmp/package/bin/skydive-mac-cli"
mkdir "$tmp/consumer"
cd "$tmp/consumer"
npx -y "file:$tmp/$name" --json --version >"$tmp/version"
test "$(plutil -extract version raw "$tmp/version")" = "$expected"
echo "Verified package contents, signature, and npx version $expected"
# Exercise the packaged installer with a pre-existing, user-owned skill.
# It must decline replacement before making desktop requests.
if [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 26 ]; then
  path="$tmp/consumer/.agents/skills/skydive-mac-cli"
  mkdir -p "$path"
  echo 'local instructions' >"$path/SKILL.md"
  rc=0
  "$tmp/package/bin/skydive-mac-cli" setup --project --json >"$tmp/conflict" || rc=$?
  test "$rc" -eq 75
  test "$(plutil -extract kind raw "$tmp/conflict")" = skill_conflict
  test "$(cat "$path/SKILL.md")" = 'local instructions'
  echo "Preserved conflicting instructions."
fi
