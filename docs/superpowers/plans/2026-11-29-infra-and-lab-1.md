# Shell & Regex Playground: Infrastructure + Lab 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Stand up the Shell & Regex Playground repo (setup check, test runner, shared bats/Pester helpers, one-liner checking, grading skill) and ship Lab 1 "PC Box Inspector" complete, with its solution on `solutions`.

**Architecture:** One PowerShell 7 entry point, `test.ps1`, runs bats inside WSL Ubuntu (via `wsl --cd <repo> --`) and Pester 5 on Windows, filtered by lab, milestone tag and shell. Each lab has a bash half and a PowerShell half that tests run **as commands** against a throwaway copy of the lab's `data/`. One-liners are numbered slots in `attempts/oneliners.{sh,ps1}`, extracted and run by shared helpers.

**Tech Stack:** PowerShell 7.7 (Windows), Pester ≥ 5.6, WSL Ubuntu with bash 5.x, bats-core v1.11.0 + bats-support v0.3.0 + bats-assert v2.1.0 + bats-file v0.4.0 (vendored by clone), shellcheck (apt), git.

**Spec:** `docs/superpowers/specs/2026-11-29-shell-playground-design.md`

## Global Constraints
- Repo root: `Coding_Project/Shell_Regex_Playground/`, its own git repo, branches `main` and `solutions`. Flow `main` → `solutions` only.
- `main` never contains solution code. AJ's files start with a `THIS IS YOUR FILE` header line.
- Bash target: WSL Ubuntu, bash 5.x. PowerShell target: PowerShell 7, not 5.1.
- Tests check outcomes (stdout, exit code, files left behind, object properties), never which command produced them.
- Tests never touch real user files: bats uses `$BATS_TEST_TMPDIR` (WSL native `/tmp`, never `/mnt/c`), Pester uses `$TestDrive`.
- No wall-clock sleeps in tests.
- `.sh`, `.bats`, `.bash` are LF. `labs/*/data/**` is `-text` (byte sizes must not change on checkout).
- Code comments only when absolutely necessary, max 2 lines (AJ's global rule). The `THIS IS YOUR FILE` header is required.
- Sprites and game content are original; lab names and data are Pokémon-themed.
- Claude never registers cron jobs or Scheduled Tasks, never changes Windows settings (Developer Mode), and never runs `wsl --shutdown` (it stops Docker Desktop's distro). Ask AJ.

## Review Focus
1. AJ's editor saves `box-inspector.sh` with CRLF → the bats helper fails with "has Windows line endings (CRLF), save it as LF" instead of `$'\r': command not found`. Test in Task 3.
2. WSL unreachable, bats not vendored, or only Pester 3.4 available → `test.ps1` prints the exact fix and exits 1 without hanging; `-Shell pwsh` still runs when only WSL is broken. Tests in Task 2.
3. Lab given as `1`, `01`, `labs/01` or `01-pc-box-inspector` → all resolve; unknown lab → error listing available labs, exit 1. Test in Task 2.
4. Box path that doesn't exist → message on stderr, exit 1, both halves; an empty folder → no output, exit 0. Tests in Task 5.
5. A one-liner slot that's empty or missing → a failing test that names the task number and points at `oneliners.md`, not a parse error. Test in Task 3.

---

### Task 1: Repo scaffold and setup check

**Files:**
- Create: `.gitattributes`, `.gitignore`, `.editorconfig`, `tools/Check-Setup.ps1`, `tools/Install-Deps.ps1`

**Interfaces:**
- Produces: `tools/Check-Setup.ps1` → exits 0 when ready, else prints one line per missing piece with its fix command and exits 1. `tools/Install-Deps.ps1` → clones the four bats repos at the pinned tags into `tools/vendor/` (via `wsl --cd`), idempotent (skips existing clones).
- Produces vendored paths used by Task 2/3: `tools/vendor/bats-core/bin/bats`, `tools/vendor/bats-support/load.bash`, `tools/vendor/bats-assert/load.bash`, `tools/vendor/bats-file/load.bash`.

- [ ] **Step 0: Check WSL works.** Run `wsl -d Ubuntu -e bash -lc 'bash --version | head -1'`. If it errors (on 2026-11-29 it returned `Wsl/Service/E_UNEXPECTED`), stop and ask AJ to restart WSL himself (a reboot or `wsl --shutdown`, which also stops Docker). Do not continue until it prints bash 5.x.
- [ ] **Step 1:** `git init -b main` in `Shell_Regex_Playground/` (the spec already lives in `docs/`).
- [ ] **Step 2:** Write `.gitattributes`: `* text=auto`, `*.sh text eol=lf`, `*.bats text eol=lf`, `*.bash text eol=lf`, `labs/*/data/** -text`. `.editorconfig`: `[*.{sh,bats,bash}] end_of_line = lf`. `.gitignore`: `tools/vendor/`, `**/.sandbox/`.
- [ ] **Step 3:** Write `tools/Check-Setup.ps1`. Checks, in order: `$PSVersionTable.PSVersion.Major -ge 7`; `Get-Module -ListAvailable Pester | Where-Object Version -ge 5.6` (fix: `Install-Module Pester -MinimumVersion 5.6 -Scope CurrentUser -Force -SkipPublisherCheck`); `wsl -d Ubuntu -e true` succeeds within 30 s (fix: "restart WSL"); `tools/vendor/bats-core/bin/bats` exists (fix: `./tools/Install-Deps.ps1`); `wsl -d Ubuntu -e which shellcheck` (fix: `wsl sudo apt install -y shellcheck`). Prints `OK <thing>` or `MISSING <thing> → <fix>`.
- [ ] **Step 4:** Write `tools/Install-Deps.ps1` (`git clone --depth 1 --branch <tag> https://github.com/bats-core/<repo>.git tools/vendor/<repo>` for each of the four).
- [ ] **Step 5:** With AJ's OK, run the Pester install, `./tools/Install-Deps.ps1` and the shellcheck install. Then `./tools/Check-Setup.ps1`. Expected: all `OK`, exit 0.
- [ ] **Step 6:** Commit `chore: scaffold repo and setup check`.

### Task 2: Test runner and lab resolver

**Files:**
- Create: `test.ps1`, `tools/LabPath.ps1`, `tools/tests/LabPath.Tests.ps1`, `tools/tests/Runner.Tests.ps1`, `tools/tests/fixtures/labs/01-demo/` (a fake lab with one passing bats test tagged `m1.1`, one failing tagged `m1.2`, and the same pair in Pester)

**Interfaces:**
- Produces `tools/LabPath.ps1`: `Resolve-Lab -Name <string> [-Root <string>] → [pscustomobject]@{ Dir; Slug; Number }`. Accepts `1`, `01`, `labs/01`, `labs/01-x`, `01-x`. Throws with message `No lab '<name>'. Available: <slug>, <slug>` on no match.
- Produces `test.ps1` params: `-Lab <string>` (required unless `-Tooling`), `-Milestone <string>` (e.g. `1.2` → tag `m1.2`), `-Shell bash|pwsh|both` (default `both`), `-OneLiners`, `-Experiment`, `-Lint`, `-Tooling`, `-Root <string>` (default repo root; used by the tooling tests to point at fixtures). Exit code 0 only if every selected suite passed.
- bats is invoked as `wsl -d Ubuntu --cd <repo root> -- tools/vendor/bats-core/bin/bats [--filter-tags <tag>] <relative test path>` so the spaced Windows path is never passed as an argument. Pester via `Invoke-Pester -Configuration` with `Filter.Tag`, `Run.Path`, `Output.Verbosity Detailed`, after `Import-Module Pester -MinimumVersion 5.6`.
- `-OneLiners` selects tag `oneliners` only. Milestone runs exclude `oneliners`. `-Experiment` runs `experiment/run.sh` in WSL and `experiment/Run.ps1`, printing their output (never fails on content). `-Lint` runs `shellcheck` on `bash/*.sh` and `PSScriptAnalyzer` on `pwsh/*.ps1` if that module exists, else prints that it's skipped.

- [ ] **Step 1: Write the failing tests** in `LabPath.Tests.ps1`: `It 'resolves <input>'` for each accepted form against `tools/tests/fixtures` → `Slug -eq '01-demo'`; `It 'lists available labs on no match'` → throws matching `Available: 01-demo`.
- [ ] **Step 2:** In `Runner.Tests.ps1`: `-Root fixtures -Lab 01 -Milestone 1.1` → exit 0; `-Milestone 1.2` → exit 1; `-Shell pwsh -Milestone 1.1` runs no bats (output has no `bats` banner); `-Lab 99` → exit 1 and output contains `Available:`. **Review Focus 2:** with env var `PLAYGROUND_WSL_DISTRO=NoSuchDistro`, `-Shell both -Milestone 1.1` → exit 1, output contains `WSL` and the fix line, and the Pester half still ran (its pass line is present); with `PLAYGROUND_BATS=missing/bats` → message contains `./tools/Install-Deps.ps1`.
- [ ] **Step 3:** Run `Invoke-Pester tools/tests` (Pester 5). Expected: FAIL (no `test.ps1`/`Resolve-Lab`).
- [ ] **Step 4:** Implement `Resolve-Lab` and `test.ps1`. Distro name from `$env:PLAYGROUND_WSL_DISTRO` (default `Ubuntu`), bats path from `$env:PLAYGROUND_BATS` (default vendored). Check WSL reachability with a 30 s timeout before running bats. `-Tooling` runs `Invoke-Pester tools/tests` plus `bats tools/tests/*.bats`.
- [ ] **Step 5:** Run `./test.ps1 -Tooling`. Expected: all pass.
- [ ] **Step 6:** Commit `feat: test runner and lab resolver`.

### Task 3: Shared helpers and one-liner slots

**Files:**
- Create: `tools/bats/common.bash`, `tools/pester/Common.psm1`, `tools/tests/helpers.bats`, `tools/tests/Helpers.Tests.ps1`, fixtures under `tools/tests/fixtures/labs/01-demo/` (`data/`, `bash/demo.sh`, `attempts/oneliners.sh`, `attempts/oneliners.ps1`, a CRLF copy `bash/crlf.sh` committed with `-text`)

**Interfaces:**
- Produces `tools/bats/common.bash` (loaded by every lab `.bats` with `load '../../../tools/bats/common'`):
  - Loads bats-support, bats-assert, bats-file. Sets `LAB_DIR` (the lab folder, from `$BATS_TEST_FILENAME`).
  - `lab_sandbox` → copies `$LAB_DIR/data/.` into `$BATS_TEST_TMPDIR/box-sandbox`, exports and echoes `SANDBOX`.
  - `require_lf <file>` → fails with `<file> has Windows line endings (CRLF), save it as LF` if it contains `\r`.
  - `run_tool <relative script> [args…]` → `require_lf`, then `run bash "$LAB_DIR/<script>" args…`.
  - `run_oneliner <n>` → extracts slot `n` from `$LAB_DIR/attempts/oneliners.sh`, `require_lf`s it, then `run bash -c "<slot>"` with `cd "$SANDBOX"`. Empty or missing slot → fails with `One-liner <n> is empty. Do task <n> in oneliners.md at the prompt, then paste your command under '# <n>'.`
- Slot format (both shells): a line `# <n>` starts slot `n`; following non-blank lines up to the next `# <m>` line are the command. Other `#` lines are not slot markers unless they're exactly `# <digits>`.
- Produces `tools/pester/Common.psm1`: `New-LabSandbox -LabDir <string> → <string>` (copies `data/` into `$TestDrive/box-sandbox`, returns the path); `Get-OneLiner -LabDir <string> -Number <int> → [scriptblock]` (same slot rules and same empty-slot message); `Invoke-OneLiner -LabDir -Number -Sandbox → object[]` (Push-Location sandbox, invoke, Pop-Location in `finally`).

- [ ] **Step 1: Write the failing tests** in `helpers.bats`: `lab_sandbox copies data` (a known fixture file exists under `$SANDBOX`); `require_lf rejects CRLF` (**Review Focus 1**: `run require_lf bash/crlf.sh` → failure, output contains `save it as LF`); `run_oneliner runs slot 2 in the sandbox` (fixture slot 2 is `ls` → output contains the fixture filename); `empty slot names the task` (**Review Focus 5**: slot 3 is empty, slot 9 doesn't exist → both fail with `One-liner 3 is empty` / `One-liner 9 is empty`); `markers must be exact` (a `# 2 notes` line doesn't start a slot).
- [ ] **Step 2:** Mirror them in `Helpers.Tests.ps1` for `New-LabSandbox`, `Get-OneLiner`, `Invoke-OneLiner`.
- [ ] **Step 3:** Run `./test.ps1 -Tooling`. Expected: the new tests FAIL.
- [ ] **Step 4:** Implement both helper files.
- [ ] **Step 5:** Run `./test.ps1 -Tooling`. Expected: all pass.
- [ ] **Step 6:** Commit `feat: shared bats/Pester helpers and one-liner slots`.

### Task 4: Lab 1 data, starters and teaching content

**Files:**
- Create in `labs/01-pc-box-inspector/`: `data/box/**`, `bash/box-inspector.sh` (starter), `pwsh/Inspect-Box.ps1` (starter), `README.md`, `concepts.md`, `oneliners.md`, `attempts/oneliners.sh`, `attempts/oneliners.ps1`, `attempts/predictions.md`

**Interfaces:**
- Produces the fixture contract the tests rely on. `data/box/` (exact byte sizes, filler content of repeated letters, no trailing newline issues because `-text`):

  | Path | Bytes |
  |---|---|
  | `box1/pikachu.png` | 1200 |
  | `box1/eevee.png` | 800 |
  | `box1/notes.txt` | 50 |
  | `box2/Route 1/Old Rod.txt` | 300 |
  | `box2/[shiny] charm.txt` | 120 |
  | `box2/potion.TXT` | 60 |
  | `box2/save.dat` | 2048 |
  | `box3/README` | 10 |
  | `box3/LICENSE` | 15 |
  | `box3/.hidden` | 5 |
  | `box3/archive.tar.gz` | 900 |
  | `box3/a.log` | 70 |
  | `box3/b.log` | 70 |

  Extension rule: text after the last `.` of the file name, lowercased. No dot, or the only dot is the first character → `(none)`. Expected `ext` result: `4 txt`, `3 (none)`, `2 log`, `2 png`, `1 dat`, `1 gz`.
- Produces the tool contract:
  - bash: `box-inspector.sh <mode> <dir> [n]`, mode `ext` | `biggest` | `newest`, `n` default 5. `ext` → lines `<count> <ext>` (leading whitespace allowed), count desc then ext asc (C locale). `biggest` → lines `<bytes>\t<path>` (path relative to `<dir>`, `/`-separated), bytes desc then path asc, first `n`. `newest` → `<YYYY-MM-DD HH:MM>\t<path>`, mtime desc, first `n`. Bad mode or missing args → usage on stderr, exit 1. `<dir>` not a directory → `box-inspector: no such folder: <dir>` on stderr, exit 1.
  - PowerShell: `Inspect-Box.ps1 -Mode <string> -Path <string> [-Top <int> = 5]` returns objects: `ext` → `Extension`, `Count`; `biggest` → `Path` (relative), `Bytes` [long]; `newest` → `Path`, `LastWriteTime` [datetime]. Same ordering. Bad mode → `Write-Error` + `exit 1`. Missing folder → `Write-Error "Inspect-Box: no such folder: <path>"` + `exit 1`. Must work on `[shiny] charm.txt` (needs `-LiteralPath`).
- Each starter is exactly its header line plus the empty parameter skeleton: `# THIS IS YOUR FILE — Lab 1: PC Box Inspector. See README.md.` then for bash nothing else; for PowerShell the header plus `param([string]$Mode, [string]$Path, [int]$Top = 5)`.

- [ ] **Step 1:** Generate `data/box/**` with exact sizes (e.g. `head -c <n> /dev/zero | tr '\0' 'a'` in WSL), verify with `find data/box -type f -printf '%s %P\n'`.
- [ ] **Step 2:** Write the starters and `attempts/` templates. `oneliners.sh` and `.ps1` contain `# 1` … `# 8` with blank lines under each. `predictions.md` has one heading per experiment question.
- [ ] **Step 3:** Write `oneliners.md`: 8 tasks, each run from the sandbox root (a copy of `data/`), each with a single exact expected output and a "PowerShell: output strings" note where objects would print differently. Tasks:
  1. Print how many files are under `box/` (recursively), just the number.
  2. Print the names (no folder) of files directly in `box/box1`, sorted, one per line.
  3. Print the relative path of the single biggest file under `box/`.
  4. Print the total bytes of every file under `box/box3`, just the number.
  5. Print the relative paths of files under `box/` whose names contain a space (any order; the test compares as a set, since `[` sorts differently in bash's C locale and PowerShell's culture sort).
  6. Print the names of the hidden files under `box/`.
  7. Print the full contents of `box/box3/README`.
  8. Print how many distinct lowercase extensions appear under `box/` (not counting `(none)`), just the number.
- [ ] **Step 4:** Write `README.md` in the C# lab format (concept, "Shows up in", the situation: Bill's PC storage boxes are a mess and you're writing the inspector, a small diagram of `mode → find/Get-ChildItem → sort/count → report`, "the only files you edit"). Milestones with their commands:
  - **1.1 Count by extension** (§3–§4, §7) `./test.ps1 -Lab 01 -Milestone 1.1`
  - **1.2 Biggest files** (§3–§5)
  - **1.3 Newest files** (§5)
  - **1.4 Weird names and bad input** (§6–§7): spaces, `[brackets]`, the missing folder, the empty folder.
  - One-liners (`./test.ps1 -Lab 01 -OneLiners`), Experiment 1 (`-Experiment`), Quiz.
- [ ] **Step 5:** Write `concepts.md` §1–§9: §1 where am I (absolute vs relative, `~ . ..`, Windows vs Linux paths, `/mnt/c`, `wslpath`); §2 asking the computer (`man`, `--help`, `help`, `type`, `which`; `Get-Help`, `Get-Command`, `Get-Member`, `Get-Alias`, `ls` as an alias); §3 text pipelines (`sort`, `uniq -c` needs sorted input, `wc -l`, `head`/`tail`, `cut`, `tr`, `LC_ALL=C`); §4 object pipelines (`Get-ChildItem`, `Sort-Object` with multiple keys, `Group-Object`, `Measure-Object`, `Select-Object -First/-ExpandProperty`, `Where-Object`); §5 text vs objects (why parsing `ls -l` breaks, `find -printf`, `stat`, `.Length`/`.LastWriteTime`); §6 quoting, word splitting and globbing in bash vs argument binding in PowerShell, `-Path` wildcards vs `-LiteralPath`; §7 script inputs (`$1 $2 $#`, `${3:-5}`, `param()` with types and defaults, `>&2`, `exit 1`, `Write-Error`); §8 running scripts (shebang, `chmod +x`, `./`, `pwsh -File`, execution policy); §9 Translate it (why `sysfetch_system_info_dashboard.sh` reads `/proc` and fails in Git Bash, and where each lab-1 skill shows up day to day).
- [ ] **Step 6:** Commit `feat(lab1): data, starters and teaching content`.

### Task 5: Lab 1 milestone and one-liner tests

**Files:**
- Create: `labs/01-pc-box-inspector/tests/box-inspector.bats`, `tests/Inspect-Box.Tests.ps1`, `tests/oneliners.bats`, `tests/OneLiners.Tests.ps1`

**Interfaces:**
- Consumes: `lab_sandbox`, `run_tool`, `run_oneliner` (Task 3); `New-LabSandbox`, `Invoke-OneLiner` (Task 3); fixture and tool contracts (Task 4).
- `setup()` / `BeforeEach` set every fixture file's mtime: `box3/b.log` newest at `2026-03-01 09:13`, then each file one hour earlier in this order: `box1/notes.txt`, `box2/Route 1/Old Rod.txt`, `box2/save.dat`, `box1/pikachu.png`, `box3/a.log`, then the rest at `2026-01-01 00:00`.

- [ ] **Step 1: Write the failing tests** (bats tagged with `# bats test_tags=m1.N`, Pester `It … -Tag 'm1.N'`), each in both shells:
  - `m1.1 counts by extension` → exactly the six lines/objects from Task 4, in order.
  - `m1.1 uppercase extensions are lowercased` → `potion.TXT` counted in `txt` (via a sandbox containing only that file: `1 txt`).
  - `m1.2 biggest defaults to 5` → `2048 box/box2/save.dat`, `1200 box/box1/pikachu.png`, `900 box/box3/archive.tar.gz`, `800 box/box1/eevee.png`, `300 box/box2/Route 1/Old Rod.txt` (paths relative to the sandbox root passed as `<dir>`; PowerShell paths compared after `\` → `/`).
  - `m1.2 ties break by path` → `biggest <sandbox>/box/box3 2` gives `900 archive.tar.gz`, `70 a.log`.
  - `m1.3 newest 3` → `2026-03-01 09:13 box/box3/b.log`, `2026-03-01 08:13 box/box1/notes.txt`, `2026-03-01 07:13 box/box2/Route 1/Old Rod.txt`; PowerShell compares `LastWriteTime` to those `[datetime]`s.
  - `m1.4 folder with spaces` → `ext "<sandbox>/box/box2/Route 1"` → `1 txt`.
  - `m1.4 brackets in names` (PowerShell) → `biggest` on `box/box2` includes `[shiny] charm.txt` with `120`.
  - `m1.4 missing folder` (**Review Focus 4**) → status 1, stderr/error contains `no such folder`, stdout empty.
  - `m1.4 empty folder` (**Review Focus 4**) → status 0, no output.
  - `m1.4 bad mode` → status 1, usage/error mentions `ext`, `biggest`, `newest`.
  - One-liners (tag `oneliners`): `oneliner <n>` for 1–8 → expected outputs `13`; `eevee.png`/`notes.txt`/`pikachu.png`; `box/box2/save.dat`; `1070`; `box/box2/Route 1/Old Rod.txt` and `box/box2/[shiny] charm.txt`; `.hidden`; the README's contents; `5`.
- [ ] **Step 2:** Run `./test.ps1 -Lab 01`. Expected: every milestone test FAILS with readable messages (starters do nothing), none error out. `./test.ps1 -Lab 01 -OneLiners` → 16 failures, each naming its empty slot.
- [ ] **Step 3:** Commit `test(lab1): milestone and one-liner tests`.

### Task 6: Lab 1 experiment, quiz and rubric

**Files:**
- Create: `labs/01-pc-box-inspector/experiment/run.sh`, `experiment/Run.ps1`, `experiment/README.md`, `quiz.md`, `rubric.md`

- [ ] **Step 1:** Experiment 1 "Splitting and objects". `run.sh` prints numbered results for: `name="Old Rod *.txt"`, then `printf '[%s]\n' $name` vs `"$name"` (run inside a temp folder containing `a.txt`, `b.txt`, so the glob expands); `ls -l | head -1` (the `total` line); `uniq -c` on unsorted vs sorted input. `Run.ps1` prints: the same `$name` passed to a function (one argument, no globbing); `Get-ChildItem | Get-Member -MemberType Property | Select-Object -First 5`; `Get-ChildItem -Path '[shiny] charm.txt'` vs `-LiteralPath`. Each printed result is preceded by its question number, matching `attempts/predictions.md`.
- [ ] **Step 2:** `quiz.md`: 6 questions, at least 2 "what breaks if" and 1 "translate between shells". `rubric.md`: table `# | Points | Full-credit answer | Source` where every Source is a `concepts.md` §, a milestone, or the experiment.
- [ ] **Step 3:** Run `./test.ps1 -Lab 01 -Experiment`. Expected: both halves print all numbered results, exit 0.
- [ ] **Step 4:** Commit `feat(lab1): experiment, quiz and rubric`.

### Task 7: Lab 1 solutions

- [ ] **Step 1:** `git switch -c solutions`. Implement `bash/box-inspector.sh` (`find -printf` + `sort`/`uniq`, quoting everywhere) and `pwsh/Inspect-Box.ps1` (`Get-ChildItem -LiteralPath -Recurse -File -Force`, `Group-Object`, `Sort-Object` with multiple keys, returning objects). Fill both `attempts/oneliners.*` with reference answers.
- [ ] **Step 2:** Run `./test.ps1 -Lab 01` and `./test.ps1 -Lab 01 -OneLiners`. Expected: all pass. Run `./test.ps1 -Lab 01 -Lint`. Expected: no shellcheck findings.
- [ ] **Step 3:** Commit `solution(lab1): reference implementation`. `git switch main`.

### Task 8: Repo docs and grading skill

**Files:**
- Create: `CLAUDE.md`, `README.md`, `docs/curriculum.md`, `.claude/skills/grade/SKILL.md`

- [ ] **Step 1:** `CLAUDE.md`: mirror `CSS_Advanced_Playground/CLAUDE.md` (tutor and grader, never solutions on `main`, one-way branch flow, escalating hints, confidence first, assess only what's covered, record results), adapted to two halves per lab, one-liners, outcome tests, WSL/PowerShell targets, and the "Claude never" items from Global Constraints.
- [ ] **Step 2:** `README.md`: requirements and setup (`./tools/Check-Setup.ps1`, the three installs), the lab table (11 labs + 3 capstones from the spec, Lab 1 `open`, rest `soon`), layout, and "working a lab" (milestones, one-liners, experiment, quiz and `/grade`).
- [ ] **Step 3:** `docs/curriculum.md`: every lab and capstone from the spec with its topics and status (Lab 1 `ready`, others `planned`), plus who writes capstone tests.
- [ ] **Step 4:** `.claude/skills/grade/SKILL.md`: adapted from the CSS version. Shell interviewer persona; check milestones with `./test.ps1 -Lab NN`; always probe "what breaks if" (spaces, empty input, missing file, CRLF), quoting and expansion order, text vs objects, exit codes and stderr, safety of destructive commands, and how the other shell does it. Same logging format and `PROGRESS.md` update.
- [ ] **Step 5:** Commit `docs: CLAUDE.md, README, curriculum and /grade skill`. `git switch solutions && git merge main && git switch main`.

### Task 9: Verify end to end

- [ ] **Step 1:** On `main`: `./tools/Check-Setup.ps1` all OK; `./test.ps1 -Tooling` all pass; `./test.ps1 -Lab 01` all fail readably; `./test.ps1 -Lab 1 -Shell pwsh -Milestone 1.1` runs only Pester; `-Experiment` prints both halves.
- [ ] **Step 2:** On `solutions`: `./test.ps1 -Lab 01` and `-OneLiners` all pass. Back to `main`.
- [ ] **Step 3:** Save a copy of `bash/box-inspector.sh` with CRLF on `solutions` (scratch, not committed) and confirm the CRLF message appears; restore.
