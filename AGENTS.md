# Give this agent Skydive access

For an explicit setup request on an unlocked Mac with macOS 26+, run this in the agent's local shell and wait for exit.

```sh
npx -y https://github.com/PallavAg/skydive-mac-cli/releases/download/v1.1.0/skydive-mac-cli-1.1.0.tgz setup --json
```

This installs or updates the bundled skill for the user, prepares the release binary in a private cache and opens Skydive if needed. Use `setup --project --json` from the intended project for a project-only skill. Use `--setup --json` for app setup without installing the skill and `--check --json` for a passive readiness check.

Read `skill_paths` even on failure. If the user needs to approve Accessibility, finish onboarding or sign in, surface that specific step. Leave permissions and credentials to them. Accept only `ok:true` and `ready:true` as a successful readiness check. Do not run a live task just to check installation.

Read [SKILL.md](skills/skydive-mac-cli/SKILL.md) now if a restart is needed to discover skills. A Markdown-only agent can use the same instructions and CLI. For agents with other skill locations use the official skills installer in the README. Without npm use the trusted source checkout with `make` and `./build/skydive-mac-cli --setup --json`.

For desktop work use the bundled launcher from the installed skill. Add `--json` for machine status. Use `--format json` for objects and arrays or `--format lines` for lists. Validate `data` against the requested fields. By default replies may be stored in Skydive task titles. Use `--panel` or `--shortcut` to skip the task database. Never send sensitive data.

For desktop requests keep to the named app and user-approved actions. An absent reply does not establish whether work completed. Check the actual state before retrying.

For development see [CONTRIBUTING.md](CONTRIBUTING.md). Keep the executable, npm package and skill named `skydive-mac-cli`. Never modify installed apps, access tokens or user projects during tests.
