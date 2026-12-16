#!/bin/sh
# Verify first use from a local tarball without any network or desktop permissions.
set -eu
base=$(mktemp -d)
trap 'rm -rf "$base"' EXIT
export HOME="$base/home"
mkdir -p "$HOME" "$base/testbin"
export release="$(node -p 'require("./package.json").version')"
export fixture="$base/fixture.tgz"
cat >"$base/testbin/npm" <<'EOF'
#!/bin/sh
cp "$fixture" "skydive-mac-cli-$release.tgz"
EOF
chmod +x "$base/testbin/npm"
export PATH="$base/testbin:$PATH"
launcher=skills/skydive-mac-cli/scripts/run
if [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 26 ]; then
  "$launcher" --json --version | grep -q macos_version
  exit 0
fi
"$launcher" --check --json | grep -q cli_missing
mkdir -p "$base/package/bin"
echo 'exit 55' > "$base/package/bin/skydive-mac-cli"
tar -czf "$fixture" -C "$base" package
"$launcher" --json --version | grep -q integrity
cp bin/skydive-mac-cli "$base/package/bin/"
tar -czf "$fixture" -C "$base" package
sed "s/^expected=.*/expected=$(shasum -a 256 bin/skydive-mac-cli | cut -d' ' -f1)/" "$launcher" > "$base/run"
sh "$base/run" --version | grep -q '^skydive-mac-cli '
rm "$fixture"
sh "$base/run" --json --version | grep -q '"ok":true'
echo 'Launcher refused incorrect content, verified the fixture and reused its cache.'
