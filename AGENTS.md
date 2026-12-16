# Setting up Skydive for an agent

For a setup request, run on the user's Mac, in the shell the agent will use. Check `uname -s`, `sw_vers -productVersion` and `command -v npx`. This requires macOS 26 or newer and a local unlocked desktop. Keep user prompts and credentials out of logs.

1. Review [the portable skill](skills/skydive-mac-cli/SKILL.md). With a compatible agent, install for the current project from the intended project directory. The skills CLI detects agents. Add `-a codex` or `-a claude-code` to target one. Use `-g` only if asked for a user-wide installation.

   ```sh
   npx -y skills@1.11.0 add PallavAg/skydive-mac-cli --skill skydive-mac-cli -y
   ```

   This version of the skills installer requires Node 22.20 or newer. If the agent cannot load skills, read the Markdown as operating instructions. To install manually copy the entire skill folder to the agent's documented skill directory, preserving any existing work. A restart or new session may be needed for discovery.
2. Run `npx -y skydive-mac-cli@1.0.0 --setup --json`. With a trusted checkout and no npm, use `make` then `./build/skydive-mac-cli --setup --json`. No global CLI install is required. Run `--check --json` for a passive check. Accept only `ok:true` and `ready:true` as a successful readiness check.
3. If setup needs a user decision, surface the exact next step from [the recovery guide](docs/usage.md). Never grant privacy permissions, read tokens or change app security settings for the user. Run `--demo` only when a live test is wanted.

For desktop tasks, follow the skill. A successful setup checks app and host readiness. Only a task tests the live service. If a task times out, do not assume nothing happened.

For code changes, see [CONTRIBUTING.md](CONTRIBUTING.md). Keep the CLI, npm package and skill named `skydive-mac-cli`. Leave app bundles and account data untouched.
