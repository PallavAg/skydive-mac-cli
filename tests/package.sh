#!/bin/sh
# Test the distributable with no registry, no lifecycle hooks and an empty project.
set -eu
root=$PWD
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
  export HOME="$tmp/home"
  mkdir -p "$HOME"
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

# Exercise successful installs without ever calling setup, requesting permissions
# or touching a real project. Use the original Git blobs when available. A shallow
# CI checkout uses a synthetic old release with its own known content hashes.
export HOME="$tmp/home"
skill=skydive-mac-cli
release=c78d8a5b8d79e17d35c36eb09aa22a8b1c14f6fc
bundle="$tmp/package/skills/$skill"
old="$tmp/old"
harness="$tmp/package/bin/install-test"
mkdir -p "$HOME/.claude" "$HOME/.cursor" "$old/agents" "$old/scripts"
unset SYNTHETIC_RELEASE
if git -C "$root" cat-file -e "$release^{commit}" 2>/dev/null; then
  for file in SKILL.md agents/openai.yaml scripts/run; do
    git -C "$root" show "$release:skills/$skill/$file" >"$old/$file"
  done
else
  for file in SKILL.md agents/openai.yaml scripts/run; do echo "old $file" >"$old/$file"; done
  export SYNTHETIC_RELEASE="$old"
fi
cat >"$tmp/main.swift" <<'SWIFT'
import Foundation
let version = "fixture"
struct Failure: Error {
  let status: Int32
  let kind: String
  init(_ message: String, _ code: Int32, _ type: String) { status = code; kind = type }
}
var previous = Installer.v1
if let dir = ProcessInfo.processInfo.environment["SYNTHETIC_RELEASE"] {
  for file in Installer.files {
    previous[file] = Installer.digest(try Data(contentsOf: URL(fileURLWithPath: dir + "/" + file)))
  }
}
do {
  try Installer.install(project: CommandLine.arguments.contains("--project"), previous: previous)
} catch let error as Failure {
  print(error.kind)
  exit(error.status)
}
SWIFT
xcrun swiftc -swift-version 5 -warnings-as-errors "$root/Sources/Installer.swift" "$tmp/main.swift" -o "$harness"
expect_conflict() {
  result=0
  "$harness" "$@" >"$tmp/conflict" || result=$?
  test "$result" = 75
  grep -qx skill_conflict "$tmp/conflict"
}
# Check every destination before updating the first, including linked files.
main="$HOME/.agents/skills/$skill"
other="$HOME/.claude/skills/$skill"
alias_path="$HOME/.cursor/skills/$skill"
mkdir -p "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.cursor/skills"
cp -R "$old" "$main"
cp -R "$old" "$other"
ln -s "../../.agents/skills/$skill" "$alias_path"
echo 'user notes' >"$other/agents/openai.yaml"
expect_conflict
diff -r "$old" "$main"
test "$(cat "$other/agents/openai.yaml")" = "user notes"
rm "$other/agents/openai.yaml"
ln -s "$old/agents/openai.yaml" "$other/agents/openai.yaml"
expect_conflict
test -L "$other/agents/openai.yaml"
diff -r "$old" "$main"
rm "$other/agents/openai.yaml"
cp "$old/agents/openai.yaml" "$other/agents/openai.yaml"
echo 'preserve me' >"$other/scripts/local"
ln -s "scripts/local" "$other/notes"
"$harness"
"$harness"
diff -r "$bundle" "$main"
for file in SKILL.md agents/openai.yaml scripts/run; do cmp "$bundle/$file" "$other/$file"; done
test -x "$main/scripts/run"
test -L "$alias_path"
test -L "$other/notes"
test "$(cat "$other/notes")" = 'preserve me'
# An unmodified project skill can upgrade in place. Other agent folders are fresh.
mkdir "$tmp/project" && cd "$tmp/project"
mkdir -p .agents/skills
cp -R "$old" ".agents/skills/$skill"
"$harness" --project
for folder in .agents .cursor .claude; do diff -r "$bundle" "$folder/skills/$skill"; done
echo 'Verified safe skill upgrades, fresh project installs, links and customizations.'
