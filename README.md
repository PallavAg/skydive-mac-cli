# skydive-mac-cli

Give [ChatGPT Skydive](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) a task from any shell-capable agent on your Mac. Get the result back as text, lines or structured JSON.

```sh
npx -y https://github.com/PallavAg/skydive-mac-cli/releases/download/v1.1.0/skydive-mac-cli-1.1.0.tgz setup
```

Installs or updates the agent skill, checks permissions and opens Skydive if needed. Start a new agent session to pick it up. Use `setup --project` for just the current project. No PATH changes.

## Try it

```sh
npx -y https://github.com/PallavAg/skydive-mac-cli/releases/download/v1.1.0/skydive-mac-cli-1.1.0.tgz --demo
```

On this [sample board](https://github.com/PallavAg/skydive-mac-cli/blob/main/Examples/Departures.swift) an agent can ask for the first express after 09:00 with `--format json`. The demo above uses a fresh on-screen calculation.

<img width="540" src="https://raw.githubusercontent.com/PallavAg/skydive-mac-cli/main/docs/images/departures.png" alt="Departures board showing the 09:16 express to Harbor Point on platform 07">

```json
{"destination":"Harbor Point","time":"09:16","platform":"07"}
```

| Need | Use |
| --- | --- |
| Human-readable answer | A quoted task or `-` for stdin |
| One item per line | `--format lines` |
| Agent status and parsed data | `--json --format json` |
| Readiness without launching apps | `--check --json` |
| No CLI focus switch on a warm session | `--no-activate` |

## Set up an agent

Paste this into your agent on the Mac.

> Set up https://github.com/PallavAg/skydive-mac-cli on this Mac. Follow AGENTS.md and verify readiness.

[Agent skill](https://skills.sh/pallavag/skydive-mac-cli/skydive-mac-cli) · [Portable instructions](https://github.com/PallavAg/skydive-mac-cli/blob/main/skills/skydive-mac-cli/SKILL.md) · [Native downloads](https://github.com/PallavAg/skydive-mac-cli/releases/latest)

## Before running

Use an unlocked **macOS 26+** desktop with ChatGPT and Skydive access. Only you can grant macOS permissions. Skydive sees and controls your real desktop. Give it one trusted task at a time.

Replies normally come from the completed [task title](https://github.com/PallavAg/skydive-mac-cli/blob/main/docs/title-replies.md), which Skydive can retain. Avoid secrets. Use `--panel` or `--shortcut` to skip the local task database. If titles are unavailable, the CLI selects a window before sending. It never automatically repeats a submitted task.

[Usage and recovery](https://github.com/PallavAg/skydive-mac-cli/blob/main/docs/usage.md) · [Benchmarks](https://github.com/PallavAg/skydive-mac-cli/blob/main/docs/benchmarks.md) · [Build](https://github.com/PallavAg/skydive-mac-cli/blob/main/CONTRIBUTING.md) · [MIT](https://github.com/PallavAg/skydive-mac-cli/blob/main/LICENSE)

Independent project. Uses macOS Accessibility and English UI labels. No OpenAI affiliation.
