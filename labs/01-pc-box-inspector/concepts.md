# Lab 1 Concepts: Talking to the Computer

Read each section when the README tells you to. Each one says which milestone uses it.
Everything the quiz asks is here, or in something you build or run in this lab.

Every snippet is meant to be typed, not just read. Unless a snippet says otherwise, run it
from the lab's data folder:

| bash (WSL) | PowerShell |
|---|---|
| `cd labs/01-pc-box-inspector/data` | `Set-Location labs/01-pc-box-inspector/data` |

**The thread through this whole repo:** bash pipes **text**. Each command reads lines and
writes lines, and it's your job to pick the pieces out. PowerShell pipes **objects**. Each
command receives things with properties (`Name`, `Length`, `LastWriteTime`) and you ask for
the property you want. Watch for **Text vs objects:** notes: they mark where that difference changes how
you'd write the tool.

---

## §1 Where am I?  *(before you start; one-liners)*

Every command runs **somewhere**: the current directory. Relative paths start there.

| | bash | PowerShell |
|---|---|---|
| where am I | `pwd` | `Get-Location` (or `$PWD`) |
| go somewhere | `cd box/box1` | `Set-Location box/box1` (`cd` works too) |
| go back to where I was | `cd -` | `Set-Location -` |
| home | `cd ~` (or plain `cd`) | `Set-Location ~` |

- **Absolute** paths start at the root: `/mnt/c/Users/ajgeb` in Linux, `C:\Users\ajgeb` in
  Windows. They mean the same thing from anywhere.
- **Relative** paths start at the current directory: `box/box1/notes.txt`, `../data`.
- `.` is "here", `..` is "one folder up", `~` is your home folder. `echo ~` shows yours.

**Windows vs Linux paths.**
- Windows uses `\` and drive letters; Linux uses `/` and one tree starting at `/`.
  PowerShell on Windows accepts `/` too, so `box/box1` works in both shells.
- Linux names are **case-sensitive**: `potion.TXT` and `potion.txt` could sit side by side.
  Windows (NTFS, by default) treats them as the same name. That's one reason the extension
  rule says "lowercased".
- WSL shows your Windows drives under `/mnt`: `C:\Users\ajgeb` is `/mnt/c/Users/ajgeb`.
  Going the other way, Windows sees the Linux files at `\\wsl.localhost\Ubuntu\`.
- `wslpath` converts between them (inside WSL). Single-quote the Windows path, because `\`
  is special to bash:
  ```bash
  wslpath -u 'C:\Users\ajgeb\Desktop'    # /mnt/c/Users/ajgeb/Desktop
  wslpath -w .                           # the current folder as a Windows path
  ```
- Paths with spaces need quotes in both shells: `cd "/mnt/c/Users/ajgeb/Desktop/Tech and Coding"`.
  Tab completion adds the quoting for you. Press Tab a lot.

**PowerShell's location is not the process's folder.** `Set-Location` moves PowerShell, but
.NET methods called directly (`[IO.File]::ReadAllText('box/box3/README')`) resolve a relative
path against the process's own folder, which didn't move. Cmdlets (`Get-Content`, `Get-Item`)
always use your PowerShell location. Use cmdlets, or turn the path into a full one first
with `Convert-Path` or `(Get-Item -LiteralPath x).FullName`.

**Try it:** from `data`, `cd "box/box2/Route 1"`, `pwd`, `cd ../..`, `pwd`, `cd -`. In WSL,
`wslpath -w "$(pwd)"` and paste the result into Explorer's address bar.

---

## §2 Asking the computer  *(every milestone)*

You don't need to remember every flag. You need to remember **how to ask**.

**bash**

| Ask | Command | Notes |
|---|---|---|
| the full manual | `man sort` | `/word` searches, `n` next match, `q` quits |
| the quick version | `sort --help` | most GNU tools have it |
| about a builtin | `help cd`, `help read` | builtins live inside bash, so `man cd` won't help |
| what *is* this name? | `type ls`, `type -a echo` | alias, builtin, function or file on disk |
| where is the file? | `which find` | only knows files on `PATH`, not aliases or builtins |

`type` beats `which`: in an interactive Ubuntu shell, `type ls` says `ls is aliased to
'ls --color=auto'`, and `type -a echo` shows that `echo` is a builtin *and* one or more
files on disk (the builtin wins).

**PowerShell**

| Ask | Command | Notes |
|---|---|---|
| help for a command | `Get-Help Get-ChildItem -Examples` | also `-Parameter LiteralPath`, `-Full`, `-Online` |
| help on a topic | `Get-Help about_Wildcards` | also `about_Quoting_Rules`, `about_Pipelines` |
| find a command | `Get-Command *-ChildItem`, `Get-Command -Verb Measure` | names are Verb-Noun, so guess and search |
| what *is* this name? | `Get-Command sort` | here: `Alias sort -> Sort-Object` |
| what's on this object? | `Get-Item box/box3/README \| Get-Member` | every property and method the object has |
| what does this alias mean? | `Get-Alias ls`, `Get-Alias -Definition Get-ChildItem` | `ls`, `dir`, `gci` are all `Get-ChildItem` |

Help ships thin: until you run `Update-Help -Scope CurrentUser` once (it downloads the full
text), `Get-Help` shows only a summary and most `about_` topics are missing.

**Text vs objects:** `Get-Member` is the PowerShell version of "read the columns". In bash
you look at the text to see what's there. In PowerShell you ask the object.

**Same name, different command.** In PowerShell on Windows, `ls` is `Get-ChildItem`, `sort`
is `Sort-Object` and `cat` is `Get-Content`: aliases, with completely different flags.
`ls -l` doesn't give a long listing. PowerShell reads `-l` as the start of `-LiteralPath`,
finds no path after it, and errors: `Missing an argument for parameter 'LiteralPath'`. `find` isn't GNU find at all: `Get-Command find` shows
`C:\windows\system32\find.exe`, an old Windows text-search tool. When something behaves
strangely, ask what it is first.

**Try it:** `type cd`, `type find`, `help read | head` in bash; `Get-Command ls, sort, find`,
`Get-Help Sort-Object -Parameter Property` in PowerShell.

---

## §3 Text pipelines  *(Milestones 1.1, 1.2)*

`a | b` connects `a`'s output (stdout) to `b`'s input (stdin). In bash every stage sees
**lines of text**. Small tools, each doing one job:

| Tool | What it does | Gotcha |
|---|---|---|
| `sort` | sorts lines | text order by default: `10` sorts before `9`. `-n` numeric, `-r` reverse |
| `uniq -c` | merges **adjacent** identical lines, prefixing a count | only adjacent: sort first |
| `wc -l` | counts lines | `wc -l file` prints the name too; `wc -l < file` or `… \| wc -l` doesn't |
| `head -n 3` / `tail -n 3` | first / last 3 lines | `tail -n +2` means "from line 2 on" |
| `cut -f2` | picks field 2 | fields are **tab**-separated by default; `-d' '` for spaces, `-f2-` for "2 to the end" |
| `tr 'A-Z' 'a-z'` | translates characters | works per character, not per word |
| `awk '{ s += $1 } END { print s }'` | sums a column: adds up field 1 of every line, prints the total | `awk` is a whole language; here it's just a pipeline tool. `s` starts at 0, fields split on blanks |

```bash
printf '%s\n' 9 10 100 | sort         # 10 100 9   (text order)
printf '%s\n' 9 10 100 | sort -n      # 9 10 100   (numbers)
printf '%s\n' fire fire grass | uniq -c
#       2 fire
#       1 grass
echo 'POTION.Txt' | tr '[:upper:]' '[:lower:]'    # potion.txt
printf '%s\n' '5 Pidgey' '12 Rattata' '30 Onix' | awk '{ s += $1 } END { print s }'    # 47
```
`uniq -c` pads its counts with spaces. That's why the `ext` contract allows leading spaces.

**Sorting on more than one key.** `-k` picks which field to sort on; `-k2,2` means "field 2
only" (just `-k2` means "field 2 to the end of the line"). Flags written on a key apply to
that key only:
```bash
printf '%s\n' 'onix rock 30' 'pidgey flying 12' 'geodude rock 18' 'caterpie bug 12' |
  sort -k2,2 -k3,3nr
# caterpie bug 12
# pidgey flying 12
# onix rock 30       ← type A→Z first; within rock, level highest first
# geodude rock 18      (n = numeric, r = reverse, on key 3 only)
```
Fields are split on blanks unless you say otherwise. If a field can contain spaces (a name
like `Mr. Mime` can), pick a separator that can't appear in it with `-t`:
```bash
printf '%s\n' 'Mr. Mime,psychic,40' 'Old Rod Joe,water,15' | sort -t, -k3,3n
# Old Rod Joe,water,15
# Mr. Mime,psychic,40
```
`cut -d, -f1` would pick the names out of the same lines. For a tab separator, write `$'\t'`
(bash for "a tab character"); `cut` already splits on tabs by default.

**`LC_ALL=C`: make the order not depend on the machine.** Sort order comes from the
**locale**. On a machine set to `en_US.UTF-8`, `sort` ignores punctuation and mixes upper and
lower case together; in the `C` locale it compares raw bytes: `(` and `[` and capitals come
before lowercase. Your WSL happens to default to `C.UTF-8` (byte order), but a script
shouldn't rely on that. Putting `VAR=value` in front of a command sets it for that one
command:
```bash
printf '%s\n' b B '[x' a '(none)' | LC_ALL=C sort | tr '\n' ' '    # (none) B [x a b
```

**Try it:** `ls box/box3 | wc -l`. Then `ls -a box/box3 | wc -l`. Why do they differ?

---

## §4 Object pipelines  *(Milestones 1.1, 1.2)*

In PowerShell the pipeline carries **objects**. `Get-ChildItem` doesn't print lines of text;
it emits one `FileInfo` object per file, and the table you see is just how PowerShell
displays objects that reach the end of the pipeline.

```powershell
Get-ChildItem box/box1 -File               # a table
Get-ChildItem box/box1 -File | Get-Member  # what's really there: Name, Length, LastWriteTime, …
```
`Get-ChildItem` flags you'll want: `-Recurse` (every level), `-File` (files only, no
folders), `-Force` (include hidden items), and `-LiteralPath` (§6).

The examples below use a made-up party, so you can see each cmdlet on its own:
```powershell
$party = @(
    [pscustomobject]@{ Name = 'onix';     Type = 'rock';   Level = 30 }
    [pscustomobject]@{ Name = 'pidgey';   Type = 'Flying'; Level = 12 }
    [pscustomobject]@{ Name = 'caterpie'; Type = 'bug';    Level = 12 }
    [pscustomobject]@{ Name = 'geodude';  Type = 'Rock';   Level = 18 }
)
```
`[pscustomobject]@{ … }` is also how a script makes its **own** objects to return: list the
properties, and each one becomes a column.

| Cmdlet | Example | What comes out |
|---|---|---|
| `Where-Object` | `$party \| Where-Object Level -gt 15` | onix, geodude |
| `Sort-Object` | `$party \| Sort-Object Level` | the same objects, reordered |
| `Group-Object` | `$party \| Group-Object Type` | one object per group: `Count`, `Name`, `Group` |
| `Measure-Object` | `$party \| Measure-Object Level -Sum` | an object with `Count` and `Sum` |
| `Select-Object` | `$party \| Select-Object -First 2` | the first 2 objects |
| `ForEach-Object` | `$party \| ForEach-Object { $_.Name.ToUpper() }` | 4 strings |

Inside `{ }`, `$_` is "the current object".

**Sorting on more than one key.** `Sort-Object Type, Name` sorts by `Type`, then by `Name`
for ties. `-Descending` applies to *every* key, so to mix directions give a key its own
hashtable:
```powershell
$party | Sort-Object Type, @{ Expression = 'Level'; Descending = $true }
# caterpie (bug), pidgey (Flying), onix (rock 30), geodude (Rock 18)
```
`rock` and `Rock` tie on `Type` (string comparison ignores case), so `Level` decides,
highest first.
`Expression` can also be a script block, `@{ Expression = { $_.Name.Length } }`, when the key
isn't a property you already have.

**Grouping.** `Group-Object` is **case-insensitive** by default: `rock` and `Rock` land in the
same group, and the group's `Name` is whichever spelling it saw first. Add `-CaseSensitive`
to keep them apart. It can also group by something computed:
`$party | Group-Object { $_.Level -ge 15 }` makes a `True` group and a `False` group.

**Values vs objects.** `Select-Object` has two modes, and the difference matters every time you
want a plain value:
```powershell
$party | Select-Object -Property Name        # objects that each have one property, Name
$party | Select-Object -ExpandProperty Name  # just the strings: onix, pidgey, …
$party | ForEach-Object Name                 # same strings, shorter
($party | Measure-Object Level -Sum).Sum     # the number 72
```
A **calculated property** adds a column that doesn't exist yet:
`$party | Select-Object Name, @{ Name = 'Shout'; Expression = { $_.Name.ToUpper() } }`.

**Text vs objects:** there's no `uniq -c` step and no `cut`. You don't sort-then-count
text; you group objects and read `.Count`. You don't cut field 2; you ask for `.Name`.

**Text vs objects:** PowerShell sorts strings **case-insensitively, in culture order**
(`Sort-Object -CaseSensitive` if you need otherwise). It won't always match bash's
`LC_ALL=C` order for names that differ only in case or punctuation. The tests only depend on
orders where the two agree.

**Try it:** `Get-ChildItem box -Recurse -File | Group-Object Extension`. Where did
`potion.TXT` go? Then `Get-ChildItem box -Recurse -File | Measure-Object Length -Sum`.

---

## §5 Text vs objects  *(Milestones 1.2, 1.3)*

### Why you never parse `ls -l`
`ls -l` is formatted for **people**:
```
total 12
-rwxr-xr-x 1 root root  800 Jan 15  2025 eevee.png
-rwxr-xr-x 1 root root   50 Nov 29 18:35 notes.txt
```
- The first line isn't a file at all.
- The date changes shape: files from the last six months show a time (`18:35`), older ones
  show a year (`2025`). Same column, different content.
- A name with spaces (`Old Rod.txt`) becomes two "columns" when you split on spaces.
- The columns shift with long owner names, and the date text changes with the locale.

Whatever you parse out of `ls -l` works on your test folder and breaks on someone else's.

### Ask for exactly the fields you want: `find -printf`
GNU `find` prints whatever you tell it to, one file per line, so you never have to un-format:
```bash
find box/box1 -type f -printf '%f\t%s\n'
# eevee.png    800
# notes.txt    50        (the gaps are tabs; your order may differ)
# pikachu.png  1200
```

| Directive | Means |
|---|---|
| `%s` | size in bytes |
| `%p` | path as found (starts with what you gave `find`, like `box/…`) |
| `%P` | path **relative to the starting folder** (no leading `box/`) |
| `%f` | just the file name |
| `%T@` | modification time as seconds since 1970 (easy to sort as a number) |
| `%Tk` | one piece of the modification time, for `k` in `Y m d H M` and more (`man find`, search `-printf`) |
| `\t` `\n` | tab, newline |

Two things to notice: `find` prints in whatever order the folder happens to store files
(not sorted, so always sort), and a tab between fields means a space in a name can't
break your columns (§3).

For one file at a time there's `stat -c '%s %n' box/box3/a.log` (`70 box/box3/a.log`). To
experiment with `newest`, set a time yourself in a scratch copy:
`touch -d "@$(date -d '2026-03-01 09:13' +%s)" box/box3/a.log`. The `date` part turns your
(local) time into seconds since 1970, and `@` hands `touch` exactly that moment. The plain
`touch -d '2026-03-01 09:13'` would land on the wrong hour here: this WSL's `touch` (uutils, not GNU)
reads a `-d` time as UTC.

**Modification time (mtime)** is when the file's *contents* last changed. Reading a file
doesn't change it; writing does.

### PowerShell: the fields are already there
**Text vs objects:** nothing to print and re-parse. Each `FileInfo` already has typed
properties:

| Property | Type | Example |
|---|---|---|
| `Name` | string | `archive.tar.gz` |
| `Length` | `[long]` | `900` |
| `LastWriteTime` | `[datetime]` | a real date, not text |
| `FullName` | string | the absolute path |
| `Extension` | string | `.gz` |

- Sort a `[datetime]` and you sort by time. Only turn it into text when a *person* reads it:
  `$f.LastWriteTime.ToString('yyyy-MM-dd HH:mm')`. A tool that returns objects shouldn't
  format at all; whoever receives the objects decides.
- `Length` is a number, so `Sort-Object Length` sorts numerically. No `-n` needed.
- `.Extension` is not the lab's extension rule. It keeps the dot and the case, and it has
  opinions about names like `README` and `.hidden`. Check:
  `Get-ChildItem box/box3 -Force | Select-Object Name, Extension`.
- A relative path is something you compute from two full paths. .NET has a method for it:
  `[IO.Path]::GetRelativePath('C:\Users\ajgeb', 'C:\Users\ajgeb\Desktop\notes.txt')` gives
  `Desktop\notes.txt`. Both arguments should be **full** paths; `Convert-Path -LiteralPath x`
  turns a relative one into a full one. `Resolve-Path -Relative` also exists, but it works
  from your current location and adds a leading `.\`.
- `-Force` matters for hidden files. On Windows "hidden" is a file **attribute**; on Linux it's
  a name starting with `.`. Our `.hidden` is hidden on Linux and not on Windows, so a tool
  that should count every file uses `-Force` and stays correct on both.

**Try it:** `(Get-Item box/box2/save.dat).Length.GetType().Name` and
`(Get-Item box/box2/save.dat).LastWriteTime | Get-Member -MemberType Property`.

---

## §6 Quoting, splitting and wildcards  *(Milestone 1.4)*

### bash: three things happen to an unquoted `$var`
When bash meets an **unquoted** `$var`, it
1. replaces it with its value,
2. **splits** the value into separate words on spaces, tabs and newlines,
3. treats each word as a **glob** pattern (`*`, `?`, `[…]`) and expands it into matching
   file names, if any match.

Double quotes stop steps 2 and 3. Run this from `box/box2`:
```bash
f='Route 1'
ls $f       # ls: cannot access 'Route' … ls: cannot access '1' …   (two arguments)
ls "$f"     # Old Rod.txt                                          (one argument)
```
`[shiny]` is a glob too: it means "one character that is s, h, i, n or y". So
```bash
ls [shiny]*              # save.dat   (starts with s, h, i, n or y)
ls '[shiny] charm.txt'   # [shiny] charm.txt
```
Quoting rules:
- `"double"`: `$var` and `$(cmd)` still expand, but no splitting and no globbing. Use it
  around **every** variable: `"$1"`, `"$dir"`, `"$@"`.
- `'single'`: nothing expands. Everything is literal.
- Patterns you pass *to a command* need quotes too: `find box -name '*.txt'`. Unquoted, bash
  would expand `*.txt` against the current folder before `find` ever saw it.

### Loops over file names
The classic bug, and why it's a bug:
```bash
for x in $(find box/box2 -type f); do echo "[$x]"; done
# [box/box2/[shiny]] [charm.txt] [box/box2/Route] [1/Old] [Rod.txt] …
```
`$(…)` is unquoted, so its output is split on every space. Read the output line by line
instead:
```bash
find box/box2 -type f | while IFS= read -r x; do echo "[$x]"; done
# [box/box2/save.dat] [box/box2/[shiny] charm.txt] [box/box2/Route 1/Old Rod.txt] …
```
`IFS=` keeps leading and trailing spaces; `-r` keeps backslashes. Lab 2 adds `-print0` for
names that contain newlines. One catch: the loop after a `|` runs in a subshell, so variables
you set inside it are gone after `done`. Often you don't need a loop at all: let `find -printf`
produce the lines and let `sort`/`uniq` do the rest.

### PowerShell: no splitting, but cmdlets match wildcards
**Text vs objects:** PowerShell never splits a variable. `$f = 'Route 1'` passed as
`-Path $f` is one argument, always, no quotes needed around `$f`.

But many cmdlets treat **`-Path` itself as a wildcard pattern**: `*`, `?` and `[abc]` mean
the same as in bash, and the matching is done by the cmdlet, not the shell. A positional
argument (`Get-ChildItem something`) binds to `-Path`. So a real file name containing `[`
is read as a pattern that probably matches some other name, or nothing, and no error tells
you so.

`-LiteralPath` turns pattern matching off: the string is the name, character for character.
`Get-ChildItem`, `Get-Item`, `Test-Path`, `Get-Content` and `Copy-Item` all have it.
**Rule of thumb: when the path comes from a variable or a user, use `-LiteralPath`.**
(Objects piped from `Get-ChildItem` into another cmdlet already bind to `-LiteralPath`,
which is one more reason to pass objects rather than strings.)

PowerShell quoting: `'single'` is literal, `"double"` expands `$var` and `$( … )`, and the
escape character is the backtick `` ` ``, not `\`.

**Try it:** in bash, `touch '* star'` in a scratch folder, then `ls *` and `ls '* star'`. In
PowerShell, `Test-Path -Path 'box/box2/[shiny] charm.txt'` and the same with `-LiteralPath`.

---

## §7 Script inputs  *(Milestones 1.1, 1.4)*

### bash
| | Means |
|---|---|
| `$1`, `$2`, `$3` | the first, second, third argument |
| `$#` | how many arguments there are |
| `"$@"` | all of them, each still one word (always quote it) |
| `$0` | the script's own name |
| `${3:-5}` | `$3`, or `5` if it's empty or missing |

```bash
set -- biggest data        # pretend the script got these two arguments
echo "$# [$1] [$2] [${3:-5}]"     # 2 [biggest] [data] [5]
```
Tests and decisions:
```bash
if [ "$#" -lt 2 ]; then …; fi            # fewer than 2 arguments
if [ -d "$dir" ]; then …; fi             # is it a folder?  (-f file, -e exists)
if [ "$mode" = ext ]; then …; elif [ "$mode" = biggest ]; then …; else …; fi
```
`[` is a command, so the spaces inside the brackets and around `=` are required.

**stdout vs stderr.** Normal output goes to stdout (1), messages *about* the run go to
stderr (2). `echo "something went wrong" >&2` writes to stderr, so it doesn't pollute output
someone is piping. `exit 1` stops the script and reports failure; `echo $?` right afterwards shows the
code of the last command. `0` means success, anything else is failure.

**Functions** keep the script readable:
```bash
die() {
  echo "$1" >&2
  exit 1
}
die "no such Pokémon"
```

**Cutting up a string** (parameter expansion), no extra tools needed:
```bash
f='archive.tar.gz'
echo "${f##*.}"   # gz           remove the longest match of *. from the front
echo "${f#*.}"    # tar.gz       remove the shortest match from the front
echo "${f%.*}"    # archive.tar  remove the shortest match of .* from the end
echo "${f,,}"     # lowercase    (${f^^} for uppercase)
```
Now try `f='README'` and `f='.hidden'` with `${f##*.}`. The results aren't what the extension
rule wants; decide how to tell those cases apart.

**printf over echo** for anything with a format: `printf '%s\t%s\n' "$a" "$b"` prints two
values with a tab between them, the same every time.

### PowerShell
```powershell
param([string]$Mode, [string]$Path, [int]$Top = 5)
```
- Callers name them (`-Mode ext -Path data`) or give them in order (`ext data`).
- The types are enforced before your code runs: `-Top lots` is an error PowerShell writes
  for you. `[int]$Top = 5` gives a default.
- `[switch]$Shiny` would add an on/off flag: `-Shiny` makes `$Shiny` true.

Tests and decisions:
```powershell
if ($Mode -notin 'ext', 'biggest', 'newest') { … }
if (-not (Test-Path -LiteralPath $Path -PathType Container)) { … }
if ($Mode -eq 'ext') { … } elseif ($Mode -eq 'biggest') { … }
```
`-eq`, `-in` and friends are **case-insensitive** for strings (`'EXT' -eq 'ext'` is `$true`);
`-ceq` is the case-sensitive one.

**Errors and exit codes.** `Write-Error 'message'` writes to the error stream, but it does
**not** stop the script, so follow it with `exit 1`. After a script runs, `$LASTEXITCODE` holds
its exit code.

**Text vs objects: output is whatever you don't capture.** Any value a script produces
and doesn't assign goes down the pipeline as output. You don't "print" a result object, you just let it fall
out, and the caller gets the object. `Write-Host` bypasses the pipeline, which is exactly why
a tool that returns objects shouldn't use it.

**Functions** work the same way:
```powershell
function Get-Shout([string]$Text) { $Text.ToUpper() }
Get-Shout 'pika'     # PIKA
```

Lab 7 adds the full kit (`getopts`, `case`, `[CmdletBinding()]`, validation, `--help`). For
now, `$1`/`param()` and `if` are all you need.

**Try it:** write a three-line script that prints `$#` and `"$1"`, and run it with `a 'b c'`
and with no arguments.

---

## §8 Running scripts  *(before Milestone 1.1)*

### bash
- **The shebang**, `#!/usr/bin/env bash`, must be line 1. It tells the system which program
  runs the file when you execute it directly. `env` finds `bash` on your `PATH`, which is why
  it's preferred over a hard-coded `#!/bin/bash`.
- `bash box-inspector.sh ext data` runs the file with bash. The shebang and the
  execute permission don't matter. This is how the tests run your script.
- `./box-inspector.sh ext data` executes the file itself: it needs execute permission
  (`chmod +x box-inspector.sh`) and uses the shebang. Files under `/mnt/c` usually show as
  executable already; on Linux's own disk they don't.
- Why `./`? Bash only looks for commands on your `PATH` (`echo "$PATH"`), and the current
  folder isn't on it, on purpose, so a file named `ls` in some folder can't hijack you.
- **Line endings.** Bash needs LF line endings. A file saved with Windows CRLF fails with
  errors like `$'\r': command not found`. `file box-inspector.sh` tells you
  (`with CRLF line terminators`), and in VS Code the status bar shows `CRLF`/`LF`: click it to
  switch. The repo checks out `.sh` files as LF, and the test runner warns you if your editor
  saved CRLF anyway.

### PowerShell
- `./Inspect-Box.ps1 -Mode ext -Path data` runs a script from inside PowerShell. PowerShell
  also refuses to run a script in the current folder without `./`, for the same reason bash does.
- `pwsh -File ./Inspect-Box.ps1 -Mode ext -Path data` runs it in a **new** PowerShell
  process, from cmd, a scheduler, or anywhere else. `-NoProfile` skips your profile
  for a clean, faster start.
- **Execution policy** decides which scripts PowerShell will run. `Get-ExecutionPolicy -List`
  shows yours; `RemoteSigned` (the default on Windows) runs your own scripts and blocks
  downloaded ones until you `Unblock-File` them. It's a safety catch, not a security
  boundary. If a script won't run, look here first, and don't loosen it without knowing why.
- The test runner calls your script with `&` (`& ./Inspect-Box.ps1 -Mode ext -Path …`),
  which runs it in the current session and collects the objects it returns.

**Try it:** in WSL, `file labs/01-pc-box-inspector/bash/box-inspector.sh` and
`head -1 labs/01-pc-box-inspector/bash/box-inspector.sh`.

---

## §9 Translate it  *(after the milestones, before the quiz)*

### Your sysfetch script, and why Git Bash can't run it
Your `Tech and Coding/Bash_Scripts/sysfetch_system_info_dashboard.sh` runs in WSL. In Git
Bash it falls apart, and the reason is the whole bash-vs-Windows story in miniature.

Your script asks **Linux** for its answers:
- `/etc/os-release` is a file every modern Linux distribution ships.
- `/proc` isn't a folder on disk; it's the Linux **kernel** describing itself as files
  (`/proc/cpuinfo`, `/proc/meminfo`). `free` and `uptime` read it for you.
- `hostname -I` and `lspci` are Linux programs that ask the kernel about network
  addresses and hardware.

WSL runs a real Linux kernel, so all of that exists (except `lspci`, which your Ubuntu
doesn't have installed: `type lspci`). **Git Bash is bash compiled for Windows**
(MSYS2), with a handful of GNU tools. It fakes a little of Linux (there *is* a `/proc/cpuinfo`
in Git Bash), but there's no `/etc/os-release`, no `free`, `uptime` or `lspci`, and its
`hostname` is a different program that rejects `-I`. Same bash language, different computer
underneath. Scripts are only as portable as the things they ask.

Your PowerShell twin gets the same facts the **Windows** way: `Get-CimInstance
Win32_OperatingSystem` returns an *object* and you read `.Caption`. Compare the two OS
lines: bash `grep`s a line out of a text file and `cut`s the quotes off; PowerShell asks for a
property. That's §5 in your own code.

While you're in there: run `echo 'a:b:c' | cut 0d ':' -f3`, the `cut` from your GPU line,
and read what it says about `0d`. Then fix the line.

### Where each Lab 1 skill shows up day to day
| You want to… | bash | PowerShell |
|---|---|---|
| know where you are, get home | `pwd`, `cd ~` | `Get-Location`, `cd ~` |
| see everything, hidden too | `ls -la` | `Get-ChildItem -Force` |
| know what a command is | `type x` | `Get-Command x` |
| learn a command | `x --help`, `man x`, `help x` | `Get-Help x -Examples` |
| see what you can ask an object | (read the text) | `… \| Get-Member` |
| count lines of anything | `… \| wc -l` | `(…).Count` |
| tally things | `… \| sort \| uniq -c \| sort -nr` | `… \| Group-Object … \| Sort-Object Count -Descending` |
| total some sizes | `find … -printf '%s\n'` then add | `… \| Measure-Object Length -Sum` |
| open a Windows path in WSL | `cd "$(wslpath -u 'C:\…')"` | |
| use a path with spaces or `[` | `"$path"` | `-LiteralPath $path` |

And the tool you just built is one of them. Point it at real folders:
```bash
bash labs/01-pc-box-inspector/bash/box-inspector.sh ext /mnt/c/Users/ajgeb/Downloads
```
```powershell
./labs/01-pc-box-inspector/pwsh/Inspect-Box.ps1 -Mode biggest -Path ~/Downloads -Top 10
```
Next time you're about to ask "how many…", "which is the biggest…" or "what changed…",
type it instead. Searching by name, size and age is Lab 2, searching contents is Lab 3,
creating folders and documents is Lab 5, and symlinks are Lab 6.
