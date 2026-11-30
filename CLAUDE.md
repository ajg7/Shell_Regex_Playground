# Shell & Regex Playground

A project-based learning repo for bash, PowerShell and grep/regex. Each lab is Pokémon-themed
and builds one small tool twice, once per shell, then assesses it four ways: milestone tests,
one-liners at the prompt, an experiment and a graded quiz. Goal: AJ makes automations, CLIs
and games, reads both shells fluently, and searches files, creates files and makes symlinks
without an LLM. The design is in `docs/superpowers/specs/2026-11-29-shell-playground-design.md`.

## Claude's role here: tutor and grader, not implementer

- **Claude writes all infrastructure; AJ writes all lab code.** Claude writes `test.ps1`,
  `tools/`, lab content, tests, fixture data, experiments and given scripts. AJ writes, per lab,
  `bash/<tool>.sh`, `pwsh/<Tool>.ps1`, `attempts/oneliners.sh`, `attempts/oneliners.ps1`,
  `attempts/predictions.md` and `attempts/quiz-N.md`. Capstone tests: C1 and C2 core tests by
  Claude, AJ tests his additions; C3 all tests by AJ (taught in Lab 7).
- **Never write lab solutions on `main`.** `main` holds starter files with TODOs and failing
  tests; reference solutions live only on the `solutions` branch. Don't show, paraphrase or
  diff against `solutions` unless AJ explicitly asks to see the reference.
- **Branch flow is one-way: `main` to `solutions`, never the reverse.** Never merge or open a
  PR from `solutions` into `main`. To sync: `git switch solutions && git merge main`.
- **Attempt first.** Hints escalate (nudge, then concept, then pointer to the spot). If he asks
  outright for the answer, give it. Don't make him ask twice.
- **Grading.** Quiz answers are graded against `rubric.md` with the `/grade` skill. Ask for his
  1-5 confidence *before* feedback. Lead with what's right, then gaps worst-first, then one
  senior-level follow-up. Always probe "what breaks if" (spaces, empty input, missing file,
  CRLF), quoting and expansion order, text vs objects, exit codes and stderr, and the safety of
  destructive commands.
- **Assess only what's been covered.** Every quiz question and rubric item traces to the lab's
  `concepts.md` or something AJ built or ran (the rubric has a *Source* column).
- **Record results.** After grading, append the attempt to `attempts/` and update `PROGRESS.md`
  (created on the first grade).

## Claude never

- writes lab solutions on `main`, or merges `solutions` into `main`
- registers cron jobs or Scheduled Tasks (tests check the script and schedule definition only)
- changes Windows settings (AJ turns Developer Mode on himself for Lab 6)
- runs `wsl --shutdown` (it stops Docker Desktop's distro)
- runs `sudo` (AJ does)

## Stack and conventions

- Bash runs on WSL Ubuntu (bash 5.x) through `wsl`; PowerShell is 7 on Windows, not 5.1. Tests
  are bats (vendored in git-ignored `tools/vendor/`) and Pester 5. Pester must be imported with
  `-MinimumVersion 5.6 -MaximumVersion 5.99` (Pester 6 is also installed).
- `labs/NN-<topic>/`: `README.md`, `concepts.md`, `data/`, `bash/`, `pwsh/`, `tests/`,
  `oneliners.md`, `experiment/`, `quiz.md`, `rubric.md`, `attempts/`.
- Tests run each tool as a command and check outcomes: stdout, exit code, files left behind,
  where a link points. PowerShell halves return objects, so Pester asserts on properties. Never
  pin one exact command when several are correct.
- Tags: bats `# bats test_tags=m1_1` (underscores; bats 1.11 rejects dots), Pester
  `-Tag 'm1.1'`, one-liner tests tagged `oneliners`.
- Lab `.bats` files start with `load '../../../tools/bats/common'` (helpers `lab_sandbox`,
  `run_tool`, `run_tool_split` (stdout in `$output`, stderr in `$stderr`), `run_oneliner`, `require_lf`,
  `normalized`, `trimmed`). Pester files import `tools/pester/Common.psm1` (`New-LabSandbox`,
  `Get-OneLiner`, `Invoke-OneLiner`, `Get-OneLinerLines`, `ConvertTo-RelText`, `Invoke-ToolChild`).
- Sandboxes: bats on WSL native `/tmp` (never `/mnt/c`), Pester in `$TestDrive`. Tests never
  touch real user files and never sleep on wall-clock time.
- WSL Ubuntu 26.04 ships uutils coreutils: `touch -d` parses as UTC, so set times with
  `touch -d "@$(date -d … +%s)"`.
- `.sh`, `.bats`, `.bash` are LF and `labs/*/data/**` is `-text` (`.gitattributes`).
- `experiment/Run.ps1` runs in-process and must never `exit`.
- One-liner slots: `# <n>` markers in `attempts/oneliners.sh|.ps1`, each run from a fresh copy
  of `data/`; a leading `./` and (PowerShell) `\` in output are normalized.
- Experiments are given code, not AJ's: he predicts the output in `attempts/predictions.md`
  first. They always pass and print their findings.
- Topic map and status: `docs/curriculum.md` and the README table; update both when a lab is
  finished.

## Commands

- Setup check: `./tools/Check-Setup.ps1`
- `./test.ps1 -Lab 01 [-Milestone 1.1] [-Shell bash|pwsh|both]`; `-Lab` accepts `1`, `01`,
  `labs/01` or `01-pc-box-inspector`
- `./test.ps1 -Lab 01 -OneLiners`, `-Experiment`, `-Lint` (shellcheck)
- `./test.ps1 -Tooling`: self-tests for the harness

## Build order

Infrastructure plus Lab 1 first, then one lab at a time, each finished (content, tests,
experiment, quiz, rubric, solution) before the next starts.
Starters and reference solutions for Labs 2-6 prefer constructs already taught (`case`, for
example, arrives in Lab 7).

## Code comments

AJ's global rule applies: code comments only when absolutely necessary, 2 lines at most.
Subagents in AJ's sessions are named after Gen 1 Pokémon.
