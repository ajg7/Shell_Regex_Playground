# Lab 1: PC Box Inspector

**Concept:** talking to the computer through pipelines. Paths and getting help, text
pipelines in bash (`sort`, `uniq -c`, `wc`, `head`) vs object pipelines in PowerShell
(`Sort-Object`, `Group-Object`, `Measure-Object`, `Select-Object`), and quoting.
**Shows up in:** every "what's in this folder?", "what's eating my disk?" and "what did I
change today?" you'll ever type, and every script that loops over files whose names you
didn't choose.

## The situation
Bill runs the PC storage system: trainers deposit Pokémon, and they land as files in
storage boxes. After years of deposits the boxes are a mess: capital-letter extensions,
a hidden file, a folder with a space in its name, a file whose name starts with `[`.
Bill wants an inspector he can point at any box: *what kinds of files are in here, which
are the biggest, which changed last?*

You build it twice: once in bash, where everything in the pipeline is **text**, and once in
PowerShell, where everything is an **object**. Same report, two different ways of thinking.
Don't translate one into the other line by line; write each the way its shell wants.

```
 mode ──▶ find / Get-ChildItem ──▶ sort / count ──────▶ report
 ext      every file under <dir>   group by extension     4 txt          { Extension; Count }
 biggest  ... with its size        biggest first, top n   2048  box/…    { Path; Bytes }
 newest   ... with its mtime       newest first, top n    2026-…  box/…  { Path; LastWriteTime }
```

The only files you edit:
- `bash/box-inspector.sh` (bash half) and `pwsh/Inspect-Box.ps1` (PowerShell half)
- `attempts/oneliners.sh`, `attempts/oneliners.ps1`, `attempts/predictions.md`, and
  `attempts/quiz-1.md` when you get to the quiz

Leave `data/` and `tests/` alone. The tests copy `data/` into a temp folder and run your tool
there, so nothing you run can damage the real boxes, but a changed `data/` changes what the
tests see. (`git restore labs/01-pc-box-inspector/data` undoes accidents.)

## The boxes
`data/box/` holds 13 files. Every file is filler (`aaaa…`), so only names, sizes and times
matter.

| Path under `data/box/` | Bytes | Why it's here |
|---|---|---|
| `box1/pikachu.png` | 1200 | |
| `box1/eevee.png` | 800 | |
| `box1/notes.txt` | 50 | |
| `box2/Route 1/Old Rod.txt` | 300 | a space in the folder *and* the name |
| `box2/[shiny] charm.txt` | 120 | `[` `]` are wildcard characters (§6) |
| `box2/potion.TXT` | 60 | uppercase extension |
| `box2/save.dat` | 2048 | |
| `box3/README` | 10 | no extension |
| `box3/LICENSE` | 15 | no extension |
| `box3/.hidden` | 5 | hidden on Linux, *not* hidden on Windows |
| `box3/archive.tar.gz` | 900 | two dots |
| `box3/a.log` | 70 | same size as `b.log`: ties |
| `box3/b.log` | 70 | |

**The extension rule:** the text after the **last** `.` of the file name, lowercased. No dot
at all, or a name whose only dot is the first character, has the extension `(none)`.
So `archive.tar.gz` → `gz`, `potion.TXT` → `txt`, `README` → `(none)`, `.hidden` → `(none)`.

## Before you start
1. First time in this repo: `./tools/Check-Setup.ps1`. Fix anything it marks MISSING.
2. Read `concepts.md` §1 (paths), §2 (getting help) and §8 (running scripts).
3. Know how to run your tool by hand. To get a bash prompt in the repo, run
   `wsl -d Ubuntu --cd "$PWD"` from PowerShell at the repo root. Then, from the repo root:
   ```bash
   # bash, inside WSL
   bash labs/01-pc-box-inspector/bash/box-inspector.sh ext labs/01-pc-box-inspector/data
   ```
   ```powershell
   # PowerShell 7, on Windows
   ./labs/01-pc-box-inspector/pwsh/Inspect-Box.ps1 -Mode ext -Path labs/01-pc-box-inspector/data
   ```
   By hand, `newest` shows the times git checked the files out. The tests set every file's
   time to known values first, so your manual `newest` output won't match the test's.

## The contract
The tests run your tool **as a command**, exactly like the lines above, and check what it
prints (bash) or returns (PowerShell) and its exit code. Build against this.

### bash: `box-inspector.sh <mode> <dir> [n]`
| Mode | Each output line | Order | How many |
|---|---|---|---|
| `ext` | `<count> <ext>` (leading spaces allowed, so `uniq -c` style is fine) | count, biggest first; ties by ext, A→Z in byte order (`LC_ALL=C`) | all |
| `biggest` | `<bytes>` *tab* `<path>` | bytes, biggest first; ties by path, A→Z | first `n` |
| `newest` | `<YYYY-MM-DD HH:MM>` *tab* `<path>` | modification time, newest first | first `n` |

- `n` defaults to `5`. It only matters for `biggest` and `newest`.
- `<path>` is relative to `<dir>`, `/`-separated, no leading `./`. Given `data`, the biggest
  file is `box/box2/save.dat`.
- Every file counts, at every depth, hidden ones included. Folders are not files.
- A bad mode, or fewer than two arguments: print a usage line to **stderr** that names the
  three modes (`ext`, `biggest`, `newest`), and exit `1`.
- `<dir>` isn't a folder: print `box-inspector: no such folder: <dir>` to **stderr** (with
  `<dir>` exactly as given), exit `1`, print nothing on stdout.
- An empty folder: print nothing, exit `0`.

Expected `ext` on `data` (or on `data/box`):
```
      4 txt
      3 (none)
      2 log
      2 png
      1 dat
      1 gz
```

### PowerShell: `Inspect-Box.ps1 -Mode <string> -Path <string> [-Top <int>]`
The `param()` line is already in your starter. `-Top` defaults to `5`. The script **returns
objects**, one per row, in the same order as bash:

| Mode | Properties on each object |
|---|---|
| `ext` | `Extension` (string, lowercase, no dot: `txt`, or `(none)`), `Count` (`[int]`) |
| `biggest` | `Path` (relative to `-Path`), `Bytes` (`[long]`) |
| `newest` | `Path` (relative to `-Path`), `LastWriteTime` (`[datetime]`) |

- Return the objects; don't format them. No `Format-Table`, no `Write-Host`, no building
  strings. PowerShell prints them nicely on its own, and the tests read the properties.
- `Path` may use `\` (the tests treat `\` and `/` alike).
- A bad mode: `Write-Error` with a message naming `ext`, `biggest` and `newest`, then `exit 1`.
- `-Path` isn't a folder: `Write-Error "Inspect-Box: no such folder: <path>"`, then `exit 1`.
- No `-Path` at all: `Write-Error` (any message), then `exit 1`.
- An empty folder: return nothing.
- It must work on `[shiny] charm.txt` (§6 explains why that's not free).

---

## Milestone 1.1: Count by extension
**Read:** `concepts.md` §3–§4, §7

Implement `ext` in both halves: read the mode and folder from the arguments, find every file,
work out each one's extension with the rule above, count, sort.
```powershell
./test.ps1 -Lab 01 -Milestone 1.1
```
Add `-Shell bash` or `-Shell pwsh` to run one half. The tests check the six lines/objects
above, in order, and that `potion.TXT` is counted as `txt`.

## Milestone 1.2: Biggest files
**Read:** `concepts.md` §3–§5

Implement `biggest`. Sizes come from the file system, not from parsing `ls -l` (§5 says why).
```powershell
./test.ps1 -Lab 01 -Milestone 1.2
```
The tests check the default top 5 on the whole box, and a tie: in `box3`, `a.log` and `b.log`
are both 70 bytes, so `biggest .../box3 2` must give `archive.tar.gz` then `a.log`.

## Milestone 1.3: Newest files
**Read:** `concepts.md` §5

Implement `newest`. In bash the time is text you ask `find` to print in the format you want;
in PowerShell it's a `[datetime]` you sort on and leave alone.
```powershell
./test.ps1 -Lab 01 -Milestone 1.3
```
The tests set known times on every file, then ask for the newest 3.

## Milestone 1.4: Weird names and bad input
**Read:** `concepts.md` §6–§7

Your tool has to survive the boxes Bill actually has:
- a folder with a space: `ext ".../box/box2/Route 1"` → `1 txt`
- `[brackets]` in a name: PowerShell `biggest` on `box2` must include `[shiny] charm.txt` (120)
- a folder that doesn't exist: the error from the contract, exit 1, nothing on stdout
- an empty folder: no output, exit 0
- a mode that doesn't exist, or (bash) fewer than two arguments: usage/error naming the three modes on stderr, exit 1, nothing on stdout
- PowerShell with no `-Path`: an error, exit 1
```powershell
./test.ps1 -Lab 01 -Milestone 1.4
```
The empty-folder test may already pass on your starter (a script that does nothing prints
nothing). Keep it green.

When every milestone is green: `./test.ps1 -Lab 01` runs the whole lab, and
`./test.ps1 -Lab 01 -Lint` runs shellcheck and PSScriptAnalyzer over your two files.
Lint findings aren't graded, but read each one; most are a §6 bug waiting to happen.

---

## One-liners
`oneliners.md` has 8 tasks to do **at the prompt**, against the same boxes, in both shells.
Type them until they work, then paste each final command into its slot in
`attempts/oneliners.sh` and `attempts/oneliners.ps1`.
```powershell
./test.ps1 -Lab 01 -OneLiners
```

## Experiment 1: Splitting and objects
**Read:** nothing new. It checks whether §3–§6 stuck. Predict first, then reread §5–§6
against what actually happened.

Read `experiment/README.md` and the two scripts it points to, but don't run them. Write what
you expect each numbered result to be in `attempts/predictions.md`. Then:
```powershell
./test.ps1 -Lab 01 -Experiment
```
Fill in **Actual** next to each prediction, and note what surprised you.

## Done?
Read `concepts.md` §9, which ties the lab back to your own scripts and everyday tasks.
Then answer `quiz.md` in `attempts/quiz-1.md` and run `/grade lab 1`.
