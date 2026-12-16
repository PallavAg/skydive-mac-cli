# Build and test

Use Xcode or the Apple command line tools with a recent Swift compiler. From a trusted checkout run `make`, then `./build/skydive-mac-cli --help`. The CLI has no third-party Swift dependencies. Binaries target macOS 14 to report an actionable version error on older Macs. Live control requires macOS 26+.

| Command | What it checks |
| --- | --- |
| `make test` | Local build, arguments, input limits, JSON and exit codes |
| `make test-package` | Universal build, npm allowlist, signature, version and offline npx invocation in a temporary directory |
| `make check` | Readiness on this desktop without opening the composer |
| `make live` | Real setup and three live math requests with automatic selection, shortcut and panel |
| `make desktop-title` | One real sample-board request requiring [task titles](docs/title-replies.md) |
| `make desktop` | A sample departure board and one real request with assertions against the visible data |
| `make install` | Install the local build to `~/.local/bin`. Override with `PREFIX` or `DESTDIR` |

Tests in CI use no Skydive account, desktop interaction or publication credentials. Live tests need a real session, control the visible Mac and consume normal usage. Run them one at a time. The bundled train times are fictional.

## Source map

- `Sources/Installer.swift` installs the packaged agent instructions without touching PATH.
- `Sources/Setup.swift` checks permissions, verifies app identities and starts Skydive via ChatGPT.
- `Sources/Session.swift` checks the composer, sends one verified draft and cleans up on exit.
- `Sources/TitleTask.swift` and `Sources/TitleReply.swift` match and read completed task titles.
- `Sources/Answer.swift` validates text, lines and structured JSON.
- `Sources/DemoCard.swift` displays a fresh calculation for a live title demo.
- `Sources/Reply.swift` owns the native panel and temporary Carbon shortcut.
- `Sources/Command.swift` parses inputs, guards concurrency and formats machine output.
- `Sources/main.swift` coordinates the run and the reply deadline.

For a release, keep the version in the executable, package metadata and portable skill in sync. Use a clean checkout and run the tests above. Build with `make universal`. Set the expected SHA-256 in `skills/skydive-mac-cli/scripts/run` to the digest of that exact release binary. Preserve it through publication. CI rebuilds may have different signatures. Then inspect `npm pack --dry-run`. npm ships the executable and skill with no install scripts. Exclude local logs, configuration and all personal data. Release archives use an ad hoc signature and checksums. Report any OS, keyboard or Skydive version differences with a minimal example that contains no secrets or personal screenshots.
