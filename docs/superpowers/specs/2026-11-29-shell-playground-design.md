# Shell & Regex Playground: Design

Date: 2026-11-29. Status: approved by AJ.

## Intent
A project-based learning repo for **bash, PowerShell, and grep/regex**, built like the C#,
CSS, DSA and System Design playgrounds: numbered, Pokémon-themed labs, Claude as tutor and
grader, AJ writing all lab code.

The why, in AJ's words: be able to make **automations, CLIs and games**, understand and read
bash and PowerShell, and **communicate with the computer** through both shells. The concrete
everyday tasks he wants to do **without relying on Claude or any LLM**:
- search files (by name, type, size, date, and by contents)
- create folders and documents with their contents
- create symlinks

So the repo trains two things, and AJ wants **both**:
1. **Prompt fluency:** typing the right command from memory at the terminal.
2. **Script writing:** opening an editor and writing a script you keep and re-run.

AJ already writes simple scripts in both shells (`Bash_Scripts/sysfetch_system_info_dashboard.sh`
and its PowerShell twin `Powershell_Scripts/SystemHealthReportScript.ps1`). The labs skip
"what is a variable" and start at pipelines and searching.

## Goals
- Eleven project labs plus three capstones (list below). Every lab builds one small, real
  project, in **both shells**: a bash version and a PowerShell version of the same tool.
- Each lab is assessed four ways:
  1. **Script milestones:** failing tests you make green (bats for bash, Pester 5 for PowerShell).
  2. **One-liners:** tasks done at the prompt against the lab's data, recorded in a file, checked by tests (see *One-liners* below).
  3. **Experiment:** given code you predict the output of before running it.
  4. **Graded quiz** via `/grade`, against `rubric.md`.
- Regex is taught across the labs where it's used (searching, parsing logs, renaming,
  validating arguments, parsing game commands and sprite files), with the differences
  between flavors made explicit: POSIX BRE (`grep`), ERE (`grep -E`, `sed -E`), PCRE
  (`grep -P`) and .NET (`-match`, `-replace`, `Select-String`, `[regex]`).
- The text-vs-objects difference (bash pipes text, PowerShell pipes objects) is a running
  thread, called out in every lab where it changes how the two versions are written.

## Non-goals
- No reading/annotation drills (AJ explicitly rejected them).
- No drill runner, spaced-repetition app, web app or in-browser terminal (approaches B and C,
  rejected; see *Approaches*).
- Not zsh, fish, cmd.exe, Windows PowerShell 5.1, awk-as-a-language, or Perl. `awk` and `sed`
  appear only as tools inside pipelines.
- Not system administration (users, services, networking, package management) beyond what a
  lab project needs.
- No graphics libraries. "Pixels" means colored terminal characters.

## Anti-goals (failure even if it "works")
- Labs where the bash and PowerShell halves are the same program transliterated line by line.
  Each half should be written the way that shell wants to be written (text streams vs objects).
- Tests that force one exact command when several are correct. Tests check **outcomes**:
  the output, the files that exist afterward, where a link points, the exit code.
- Tests that touch real user files. Every test runs in a throwaway temp folder.
- Flaky tests, especially for the real-time game lab. No wall-clock sleeps in assertions.
- A capstone AJ throws away. The CLI capstone is meant to be a tool he keeps using.

## Approaches considered
| | Approach | Trade-off |
|---|---|---|
| **A** | **Files and tests only, like the C# playground. Run everything from the terminal.** | **Chosen by AJ ("it should be PBL").** Fewest moving parts. Prompt practice is folded into each project as one-liners rather than a separate drill system. |
| B | A, plus a terminal drill runner with spaced repetition | Better for raw recall, but it's a second app, and drills drift away from projects |
| C | Web app with an in-browser terminal, like the DSA playground | Polished, but you'd practice in a fake terminal, which works against the goal |

Claude recommended B. AJ chose A because the repo should be project-based learning.

## Decided with AJ
- Both prompt fluency and script writing.
- No reading drills.
- Games: text-based, plus some basic pixels.
- Approach A, project-based.
- AJ learns to write his own bats and Pester tests (taught in Lab 7, used in the capstones).
- Real-time (moving a sprite with the arrow keys): AJ left it to Claude. **Claude's call:**
  include one small real-time lab, because non-blocking input, frame loops and `trap`-based
  terminal cleanup are what make it feel like a game, and the cleanup half transfers to
  everyday scripts. The game capstone stays mostly turn-based with one real-time scene.

## Claude's calls (AJ can override)
- **Repo:** `Coding_Project/Shell_Regex_Playground/`, its own git repo with `main` and
  `solutions` branches, same rules as the siblings.
- **Bash target is WSL Ubuntu**, bash 5.x. Git Bash is covered only as a side note (what
  differs and why AJ's `sysfetch` script wouldn't run in it).
- **PowerShell target is PowerShell 7 on Windows** (7.7 installed). Not 5.1.
- **Theme:** lab names and data are Pokémon-themed like the siblings. Sprites and game
  content are **original** (no copied Pokémon art, maps or game designs). The game
  capstone is AJ's own design.
- **Order:** talking to the computer → search → regex → creating files → links → real CLIs →
  automation → games. Each lab only uses what earlier labs taught.
- **How tools take input before Lab 7:** Lab 1 teaches the bare minimum: positional args
  (`$1`, `$@`, `$#`) and a plain `param()` block with typed parameters and `[switch]`, plus
  plain functions. Labs 2–6 use only that. Lab 7 adds `getopts`/`case`/`shift` loops, long
  flags, validation attributes, `[CmdletBinding()]`, `--help` and exit-code conventions.
- **Test contract:** tests run each tool **as a command** (bash: `run bash "$LAB/bash/seek.sh" …`;
  PowerShell: `& "$LAB/pwsh/Seek.ps1" …`) and check stdout, exit code and the files left
  behind. PowerShell halves return **objects**, so Pester asserts on properties, not text.
  No sourcing of AJ's files.
- **Labs are self-contained.** Lab 7 ships its own given, working versions of the earlier
  tools to wrap, so its tests don't depend on AJ's earlier halves. **C1 is where AJ reuses
  his own code** from Labs 2, 5 and 6.

## Curriculum
Each lab: one project, bash half + PowerShell half. "Regex" marks where regex is taught.

| # | Lab (project) | Covers |
|---|---|---|
| 1 | **PC Box Inspector**: report on a folder (counts by extension, biggest, newest) | paths and navigation, `ls`/`Get-ChildItem`, getting help (`man`, `--help`, `type`, `Get-Help`, `Get-Command`, `Get-Member`), pipes, `sort`/`uniq -c`/`wc`/`head` vs `Sort-Object`/`Group-Object`/`Measure-Object`/`Select-Object`, text vs objects, quoting and word splitting |
| 2 | **Pokédex Search**: a `seek` script finding files by name, type, size, age | `find` (`-name`, `-type`, `-size`, `-mtime`, `-exec`, `-print0`) and `xargs -0`, `Get-ChildItem -Recurse -Filter/-Include`, `Where-Object`, globbing vs regex, files with spaces in names |
| 3 | **Pokémon Center Logs**: a log scanner (counts, filters, top errors) | **Regex I:** literals, classes, anchors, quantifiers, groups, alternation, BRE vs ERE vs PCRE vs .NET; `grep -E/-P/-o/-c/-n/-r/-i/-v/-w/-l`, `Select-String`, `-match` and `$Matches`, case sensitivity defaults (bash case-sensitive, PowerShell not) |
| 4 | **Day Care Renamer**: batch rename and reformat files with dry-run | **Regex II:** capture groups, backreferences, named groups, greedy vs lazy, lookarounds (PCRE/.NET only), `sed -E 's///'`, `-replace` with `$1`/`${name}`, `[regex]::Matches`, `Rename-Item`, `mv` safely |
| 5 | **Professor's Lab Notes**: scaffold a folder of docs from templates | `mkdir -p`/`New-Item -Force`, `>`/`>>`/`2>&1`/`tee`, `printf`, heredocs (quoted vs unquoted), here-strings (`@'…'@` vs `@"…"@`), `Set-Content`/`Add-Content`/`Out-File`, encodings and line endings (UTF-8 BOM, CRLF vs LF), filling templates with variables |
| 6 | **Link Cable**: a dotfiles linker (link configs into a fake home, back up what's there, idempotent) | symlinks vs hardlinks vs junctions, absolute vs relative targets, dangling links, `ln -s`/`ln -sfn`/`readlink -f`/`test -L`, `New-Item -ItemType SymbolicLink/Junction/HardLink`, `.LinkType`/`.Target`, Windows Developer Mode and admin requirements |
| 7 | **Poké Mart CLI**: turn earlier tools into a real CLI with flags and `--help` | args (`$1`, `$@`, `shift`, `getopts`, `case`), `param()`, `[CmdletBinding()]`, validation attributes, switches, exit codes, stdout vs stderr, `set -euo pipefail`, `$ErrorActionPreference`/`try`/`catch`, `trap`, functions, `source` and modules (`.psm1`), regex for validating input, **writing your own tests**: bats (`@test`, `run`, `assert_output`, `setup`/`teardown`, temp dirs) and Pester 5 (`Describe`/`It`/`Should`, `BeforeAll`, `$TestDrive`, `-Tag`) |
| 8 | **Berry Farm Automation**: a scheduled job that tidies and reports on a folder | idempotency, dry-run, logging with timestamps, lock files, `cron` (WSL), `Register-ScheduledTask`, environment differences when a scheduler runs your script (PATH, working directory) |
| 9 | **Safari Text**: a turn-based text game slice (rooms, inventory, save/load) | `read`/`Read-Host`, `select` menus, `case`/`switch -Regex`, arrays and associative arrays vs hashtables and `[pscustomobject]`, game state, save/load (key=value in bash, JSON with `ConvertTo-Json`/`ConvertFrom-Json` in PowerShell), regex command parsing |
| 10 | **Sprite Studio**: render sprite files as terminal pixels | ANSI escape codes, 256-color and truecolor, the half-block `▀` (2 pixels per cell), cursor positioning, `tput`, `[Console]`, `$PSStyle`, parsing sprite text files with regex, palettes |
| 11 | **Route Runner**: walk a sprite around a room with the arrow keys | non-blocking input (`read -t -n1 -s`, `[Console]::KeyAvailable`/`ReadKey`), arrow-key escape sequences, frame loop, redrawing without flicker (buffer a frame, write once), hiding/restoring the cursor, `stty` and `trap EXIT INT` cleanup |

### Capstones
- **C1: Trainer Toolkit (CLI).** AJ's own toolbox, both shells: `search` (name/type/size/age/
  contents), `scaffold` (folders + docs from templates), `link` (create, list, check, repair
  symlinks). Real flags, `--help`, exit codes, errors to stderr. Meant to be installed on his
  PATH and kept. **Claude writes the tests for the three core commands; AJ writes tests for
  anything he adds.**
- **C2: Automation.** A scheduled job built on the Toolkit (e.g. a weekly folder report or
  cleanup), with logging, dry-run and a lock file. AJ picks the job when he gets there.
- **C3: Game.** AJ's own design: a text adventure with pixel screens (title, map, characters)
  and one real-time scene. Built in one shell of his choice, with the other shell optional.
  **AJ writes all of its tests**, using the pure-function pattern from Lab 11.
- C2 follows C1: Claude tests the job's core behavior (dry-run, idempotency, lock file), AJ
  tests his additions.

## One-liners (how prompt fluency is practiced under approach A)
Each lab has a `oneliners.md` of 6–10 tasks to do **at the prompt** against the lab's data
(e.g. "list the 5 biggest `.log` files under `data/`", "link `box/` into `pc/`"). AJ types
each command at the terminal, then records the final command in `attempts/oneliners.sh` and
`attempts/oneliners.ps1`, one per numbered slot. Tests run each slot in a fresh copy of
the data and check the outcome (output or resulting files), not the command text. Later
labs' one-liners deliberately reuse earlier skills so they don't fade.

## Repo layout
```
Shell_Regex_Playground/
  CLAUDE.md  README.md  PROGRESS.md (created on first grade)
  .gitattributes        *.sh, *.bats, data files → LF; *.ps1 → CRLF allowed
  test.ps1              one entry point: runs bats (through wsl) and/or Pester
  tools/                setup checks, shared test helpers (bats helpers, Pester helpers)
  docs/curriculum.md    lab map and status
  labs/NN-<topic>/
    README.md           the situation, milestones, commands
    concepts.md         §-sections the milestones, experiment and rubric reference
    data/               fixture files the project and one-liners work on
    bash/<tool>.sh      THIS IS YOUR FILE (bash half)
    pwsh/<Tool>.ps1     THIS IS YOUR FILE (PowerShell half)
    tests/*.bats        tagged per milestone (# bats test_tags=m3_2; underscores, bats rejects dots)
    tests/*.Tests.ps1   tagged per milestone (-Tag 'm3.2')
    oneliners.md
    experiment/         given scripts + how to run them
    quiz.md  rubric.md
    attempts/           predictions.md, oneliners.sh, oneliners.ps1, quiz-N.md
  capstones/C1-trainer-toolkit/ C2-automation/ C3-game/
```

## Working a lab (as it will read in the README)
1. Read the lab README and `concepts.md`.
2. Make a milestone green: `./test.ps1 -Lab 03 -Milestone 3.2` (both shells), or add
   `-Shell bash` / `-Shell pwsh`.
3. Do the one-liners at the prompt, record them, run `./test.ps1 -Lab 03 -OneLiners`.
4. Predict the experiment in `attempts/predictions.md`, then run it.
5. Answer `quiz.md` in `attempts/quiz-N.md`, then run `/grade lab N`.

## Constraints
- **Tests run in temp folders.** bats tests use `mktemp -d` on WSL's native filesystem
  (not `/mnt/c`), because symlink and permission behavior on `/mnt/c` differs from real
  Linux. Pester tests use `$TestDrive`.
- **Symlinks on Windows:** Developer Mode is currently **off** on AJ's PC, so PowerShell can
  only create symlinks when elevated. Lab 6 teaches this, and its README asks AJ to turn on
  Developer Mode himself (Claude doesn't change system settings). PowerShell symlink tests
  skip with a clear message if neither Developer Mode nor elevation is available.
- **Scheduling (lab 8, C2):** tests check the script and the generated schedule definition,
  never register a real cron job or Scheduled Task. AJ registers one himself as a final step.
- **Real-time lab testability:** game logic (state update from a key, frame rendering to a
  string) is kept in pure functions that the tests call directly, with no terminal and no
  timing. Only the thin loop is untested.
- **Line endings:** `.sh` and `.bats` must be LF or bash breaks. `.gitattributes` enforces it,
  and lab 5 teaches why.
- **Tooling to install (setup step, with AJ's OK):** in WSL, `bats-core` (plus `bats-support`,
  `bats-assert`, `bats-file`), `shellcheck`, `ripgrep` (mentioned as a modern alternative in lab 3);
  in PowerShell, Pester 5 (`Install-Module Pester -Scope CurrentUser`; the installed 3.4 is too
  old). `PSScriptAnalyzer` optional.
- **Sibling-repo rules apply:** Claude never writes solutions on `main`, branch flow is
  `main` → `solutions` only, hints escalate (nudge → concept → pointer), confidence 1–5 before
  feedback, every quiz/rubric item traces to `concepts.md` or something AJ built or ran.

## Left to the builder
- Exact milestone breakdown and test cases per lab.
- Fixture data contents (logs, folders, sprite files, templates), as long as each fixture is
  needed for that lab's concepts.
- Experiment topics per lab (candidates: unquoted variable word splitting, quoted vs unquoted
  heredoc, `$?` after a pipeline vs `pipefail`, greedy vs lazy, `-match` on an array,
  PowerShell's pipeline unrolling of arrays, `find -exec {} \;` vs `+`, relative symlink
  targets resolving from the link's folder).
- The internals of `test.ps1` and the helpers.
- Build order: infra + Lab 1 first, then one lab at a time, as in the CSS playground.
