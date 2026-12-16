# Reply benchmarks

**Task titles were faster on all 12 paired screen-reading tasks.** Compact JSON worked well for tables. The reply window preserved literal line breaks.

These 69 live trials used **prerelease builds** on one Mac running macOS 27.2.1 and Skydive 26.1214.1002552 on December 16, 2026. Current release performance may differ.

## Reading the screen

Each method ran three filtered lookups and nine transcription tasks on the same synthetic inventory boards. Each transcription covered one, four or ten rows of six values. We rotated the order of methods and started all 36 calls with the composer ready.

| Reply method | Exact replies | Correct values | Median CLI time |
| --- | ---: | ---: | ---: |
| Title requesting “one short line” | 12/12 | 273/273 | 2.79 s |
| Title requesting every field on one line | 11/12 | 272/273 | 2.61 s |
| Reply window opened by shortcut | 12/12 | 273/273 | 4.47 s |

Exact matches included capitalization, order and separators. No method omitted a field. One title returned `VP-7278` for `VP-3278`. A single error in one shared session is too little evidence to rank the prompts for accuracy.

Timing excluded setup and readiness checks. Twice during the study, Skydive stayed busy after a successful window reply. We verified completion and reopened the empty composer before continuing. Neither task was repeated.

## Longer answers

- **Prose.** All nine shift handoffs got all 13 requested facts right, including a calculated total.
- **JSON.** The short title prompt returned all 180 values across three new ten-row boards. In a fourth test, joining a JSON array of strings reproduced three lines exactly.
- **Line breaks.** The window preserved all three lines in one trial. Two title variants reported a block and one joined the lines with spaces.
- **Size.** In 16 tests copying text from the prompt, the original title parser accepted 1,012 answer bytes and rejected 1,013. A larger prototype returned 4,084 bytes. Skydive stored all 6,144 bytes of the largest sample, which exceeded that prototype’s limit. Skydive’s maximum remains unknown.

## Try one live check

Run this from a source checkout on an unlocked Mac with Skydive access. It uses one real request and may prompt for permissions.

```sh
make desktop-title
```

This checks the current build against a fictional departure board, verifying the destination, time and platform of the first express after 09:00.
