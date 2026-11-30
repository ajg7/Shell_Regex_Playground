# Shell & Regex Playground

Learn bash, PowerShell and grep/regex by building small, Pokémon-themed tools, each one twice:
a bash version where the pipeline carries text, and a PowerShell version where it carries
objects. Each lab is assessed four ways: milestone tests you make green, one-liners you type
at the prompt, an experiment you predict before running, and a graded quiz.

## Requirements
Windows 11, PowerShell 7, WSL Ubuntu. Check everything with:
```powershell
./tools/Check-Setup.ps1
```
Then install what it reports missing:
```powershell
Install-Module Pester -RequiredVersion 5.7.1 -Scope CurrentUser -Force -SkipPublisherCheck
./tools/Install-Deps.ps1          # clones bats-core and helpers into tools/vendor/ (git-ignored)
wsl sudo apt install -y shellcheck
```
Lab 6 (symlinks) also needs Windows Developer Mode on; its README says how.

## Labs
| # | Lab | Covers | Status |
|---|---|---|---|
| 1 | PC Box Inspector | paths, getting help, pipes, text vs objects, quoting and word splitting | open |
| 2 | Pokédex Search | `find`/`xargs -0`, `Get-ChildItem`, globbing vs regex, names with spaces | soon |
| 3 | Pokémon Center Logs | Regex I: `grep -E/-P`, `Select-String`, `-match`, BRE vs ERE vs PCRE vs .NET | soon |
| 4 | Day Care Renamer | Regex II: captures, lazy, lookarounds, `sed -E`, `-replace`, safe renames | soon |
| 5 | Professor's Lab Notes | redirection, heredocs, here-strings, encodings, line endings, templates | soon |
| 6 | Link Cable | symlinks, hardlinks, junctions, dangling links, Developer Mode | soon |
| 7 | Poké Mart CLI | flags, `--help`, exit codes, `trap`, modules, writing your own bats and Pester tests | soon |
| 8 | Berry Farm Automation | idempotency, logging, lock files, `cron`, `Register-ScheduledTask` | soon |
| 9 | Safari Text | text game: input, menus, state, save/load, regex command parsing | soon |
| 10 | Sprite Studio | ANSI colors, half-block pixels, cursor control, sprite parsing | soon |
| 11 | Route Runner | non-blocking input, frame loop, flicker-free redraw, `trap` cleanup | soon |
| C1 | Trainer Toolkit | your own `search`, `scaffold` and `link` CLI in both shells | soon |
| C2 | Automation | a scheduled job built on the Toolkit | soon |
| C3 | Game | your own text adventure with pixel screens and one real-time scene | soon |

## Layout
```
labs/NN-<topic>/     README, concepts.md, data/, bash/, pwsh/, tests/, oneliners.md,
                     experiment/, quiz.md, rubric.md, attempts/
capstones/           C1-trainer-toolkit, C2-automation, C3-game
tools/               setup scripts, bats and Pester helpers, vendored bats (git-ignored)
test.ps1             one entry point for all tests
docs/curriculum.md   lab map and status
PROGRESS.md          scores and calibration, created and updated by /grade
```

## Working a lab
1. Read the lab README and `concepts.md`. You edit `bash/<tool>.sh` and `pwsh/<Tool>.ps1`.
2. Make a milestone green, then the whole lab:
   ```powershell
   ./test.ps1 -Lab 01 -Milestone 1.1
   ./test.ps1 -Lab 01 -Shell bash      # or pwsh; default is both
   ./test.ps1 -Lab 01
   ```
3. Do the `oneliners.md` tasks at the prompt, record each final command in
   `attempts/oneliners.sh` and `attempts/oneliners.ps1`, then `./test.ps1 -Lab 01 -OneLiners`.
4. Predict the experiment in `attempts/predictions.md`, then run `./test.ps1 -Lab 01 -Experiment`.
5. Answer `quiz.md` in `attempts/quiz-1.md`, then run `/grade lab 1` in Claude Code.

Check the harness itself with `./test.ps1 -Tooling`. Lint your scripts with `-Lint`.

Reference solutions live on the `solutions` branch. Look only after you're done.
