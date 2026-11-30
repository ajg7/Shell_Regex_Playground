# Lab 1 Rubric: Talking to the Computer

> AJ: don't read this before attempting the quiz. It's for the grader.

Each question is worth the points shown. Full points = interview-ready: correct, concrete,
and names *what* breaks and *why*. Give partial points per the grader notes; a right answer
with no mechanism gets at most half. Total **/14**. The lab passes at **10+**, with Q1 and Q5
(the two quoting questions) each scoring at least 1.

**Coverage rule:** every Source is a `concepts.md` §, a milestone, or the experiment. Don't
mark down for anything outside the Source.

| # | Points | Full-credit answer | Source |
|---|---|---|---|
| 1 | 2 | Unquoted `$dir` is split on the space, so `find` receives **two** arguments, `data/box/box2/Route` and `1`; neither exists, so it prints a "No such file or directory" error for each and no sizes. Fix: quote the expansion, `find "$dir" …` (quote every variable, `"$1"` included). A `*` in the name: after splitting, each word is also a **glob**, so it can silently expand into other file names in the current folder and `find` runs on the wrong things, with no error. | §6 Quoting, splitting and wildcards; Experiment 1 (#1–2); Milestone 1.4 |
| 2 | 2 | `uniq -c` only merges **adjacent** identical lines, and `find` prints in folder order, not sorted, so the same extension shows up as several lines with split counts (on `data/box`: `txt` and `png` each appear more than once, and the totals are wrong). It looks right whenever equal extensions happen to come out next to each other, e.g. a folder whose files all share one extension or happen to be stored grouped. Fix: `sort` before `uniq -c`. | §3 Text pipelines; Experiment 1 (#4–5); Milestone 1.1 |
| 3 | 2 | Any three of: the first line is `total N`, not a file; a name with spaces (`Old Rod.txt`, `[shiny] charm.txt`) splits into several "columns", so the name is cut short; the date column changes shape (time for recent files, year for old ones); columns shift with long owner names and the locale changes the date text. Instead: bash `find … -type f -printf '%s\t%P\n'` (ask for exactly the fields, tab-separated); PowerShell `Get-ChildItem -Recurse -File` and read `.Length` (e.g. `Sort-Object Length -Descending`). | §5 Text vs objects; Experiment 1 (#3); Milestone 1.2 |
| 4 | 3 | (a) `Get-ChildItem box -Recurse -File \| Sort-Object Length -Descending \| Select-Object -First 1 -ExpandProperty Length` (or `Sort-Object Length` then the last one, or `Measure-Object Length -Maximum`). The `-printf` step is gone because `Length` is already a property, and `-n` is gone because `Length` is a `[long]`, so it sorts as a number. (b) `cut -d' ' -f2 party.txt \| tr 'A-Z' 'a-z' \| sort \| uniq -c \| sort -nr`. The trap: `Group-Object` is **case-insensitive**, so `rock` and `Rock` are one group of 2; bash compares bytes, so without the `tr` you get `1 rock` and `1 Rock`. Also needs `sort` before `uniq -c`. | §3 Text pipelines; §4 Object pipelines; §5 Text vs objects; §9 Translate it |
| 5 | 3 | (a) `-Path` is a **wildcard pattern**: `[box 4]` means "one character from b, o, x, space, 4", so it matches some other name or nothing. Bill gets nothing (or the wrong folder's files) and **no error** tells him; it looks like an empty box. (b) `Get-ChildItem -LiteralPath $Path -Recurse -File`; rule: a path from a variable or a user goes to `-LiteralPath`. (c) The `ForEach-Object` version: `$_.FullName` is a string, positional, so it binds to `-Path` and `[shiny] charm.txt` is read as a pattern and silently skipped. The piped version is right because objects from `Get-ChildItem` bind to `-LiteralPath`. | §6 Quoting, splitting and wildcards; Experiment 1 (#8–9); Milestone 1.4 |
| 6 | 2 | (a) `ls` is an alias for `Get-ChildItem`, not GNU `ls`; `-l` is read as the start of `-LiteralPath`, which then has no value, so it errors (`Missing an argument for parameter 'LiteralPath'`). Ask first: bash `type ls` (not `which`, which doesn't know aliases or builtins), PowerShell `Get-Command ls` (`Alias ls -> Get-ChildItem`). (b) Ask the object: `Get-ChildItem … \| Get-Member` (`-MemberType Property` for just the properties), as in Experiment #7. `biggest`: `Length`, `[long]`. `newest`: `LastWriteTime`, `[datetime]`. | §2 Asking the computer; §5 Text vs objects; Experiment 1 (#7) |

## Grader notes
- **Q1:** 1 point for "it splits on the space" without naming the two arguments or the fix;
  the glob part is needed for 2.
- **Q2:** "uniq needs sorted input" with no *adjacent* mechanism is 1 point.
- **Q3:** 1 point for two failure modes, or three with no replacement. A replacement that
  still splits `ls` output doesn't count.
- **Q4:** (a) 1, (b) 2: 1 for a working pipeline, 1 for naming the case trap. A bash answer
  without `tr` (or another lowercasing) loses the trap point even if the counts are right by
  luck. A line-by-line PowerShell answer that recreates `-printf` with strings loses (a).
- **Q5:** 1 point each for (a), (b), (c). (a) needs "no error" or "silently"; "it errors" is
  wrong. (c) needs *why* (string → `-Path`, object → `-LiteralPath`).
- **Q6:** 1 for (a) with the mechanism and one way to ask; 1 for (b) with both properties
  and types. "`ls -l` works the same" is 0.
- **Killer question** if the total is 10+ (answerable from §3 and §6): *"Bill fixes his loop
  to `last=''; find box -type f | while IFS= read -r x; do last=$x; done; echo "[$last]"`.
  Every weird name is handled now, but it prints `[]`. Why? And how do you get the last file
  with no loop at all?"* (The loop after `|` runs in a subshell, so `last` is set there and
  gone after `done`. No loop: `find box -type f | tail -n 1`. Bonus: `IFS=` keeps leading
  and trailing spaces and `-r` keeps backslashes, which is why the names survived.)
