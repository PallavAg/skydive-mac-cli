# skydive-mac-cli

Give [ChatGPT Skydive](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) a task on your Mac. Get the answer back as text or JSON in any shell-capable agent.

```sh
npx -y skydive-mac-cli setup
npx -y skydive-mac-cli --json "Read the Departures window. Which express leaves next after 09:00?"
```

<p><img width="53%" src="https://raw.githubusercontent.com/PallavAg/skydive-mac-cli/main/docs/images/departures.png" alt="A demo departures board with a local train at 09:03 and an express at 09:16"> &nbsp; <img width="42%" src="https://raw.githubusercontent.com/PallavAg/skydive-mac-cli/main/docs/images/reply.png" alt="Skydive returning Harbor Point, 09:16, platform 07"></p>

Actual [sample board](https://github.com/PallavAg/skydive-mac-cli/blob/main/Examples/Departures.swift) and reply. The result field appears only when Skydive calls for it.

```json
{"answer":"Harbor Point, 09:16, platform 07","elapsed_ms":3608,"mode":"shortcut","ok":true,"submitted":true,"version":"1.0.0"}
```

## Set up an agent

`setup` installs the skill in `~/.agents/skills` and detected Claude Code and Cursor directories, caches the CLI and checks Skydive. Use `setup --project` for the current project only. No PATH changes. Start a new agent session to pick up the skill.

> Set up https://github.com/PallavAg/skydive-mac-cli on this Mac. Follow AGENTS.md and verify readiness.

Alternatively, install just the [skill](https://skills.sh/pallavag/skydive-mac-cli/skydive-mac-cli) for other compatible agents.

```sh
npx -y skills add PallavAg/skydive-mac-cli --skill skydive-mac-cli -y
```

No skill loader? Read [SKILL.md](https://github.com/PallavAg/skydive-mac-cli/blob/main/skills/skydive-mac-cli/SKILL.md) and use the CLI directly. [Native downloads](https://github.com/PallavAg/skydive-mac-cli/releases/latest) work without Node.

## Before running

Use an unlocked **macOS 26+** desktop with ChatGPT and Skydive access. The CLI opens Skydive through ChatGPT when needed. Approve the macOS permission prompts yourself. Skydive sees and operates your real desktop. Give it one trusted task at a time.

- `--check --json` inspects readiness without launching anything.
- `--demo` tests a real round trip with a fresh on-screen problem.
- `--panel` avoids the temporary ⌃⌥⌘J shortcut. Use `--help` for more.

[Agent setup](https://github.com/PallavAg/skydive-mac-cli/blob/main/AGENTS.md) · [Permissions, JSON and recovery](https://github.com/PallavAg/skydive-mac-cli/blob/main/docs/usage.md) · [Build and test](https://github.com/PallavAg/skydive-mac-cli/blob/main/CONTRIBUTING.md) · [MIT](https://github.com/PallavAg/skydive-mac-cli/blob/main/LICENSE)

Independent project. Uses macOS Accessibility and English UI labels. No OpenAI affiliation.
