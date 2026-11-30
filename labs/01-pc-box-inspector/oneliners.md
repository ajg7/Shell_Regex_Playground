# Lab 1 One-liners

Prompt fluency: do each task **at the prompt**, by hand, in both shells. No editor, no script.
When a command works, paste the final version into its numbered slot.

## How the slots work
- bash answers go in `attempts/oneliners.sh`, PowerShell answers in `attempts/oneliners.ps1`.
- A line that is exactly `#`, a space and a number (`# 3`) starts slot 3. Everything after it,
  up to the next such line, is your command. Blank lines are ignored, and a command may span
  several lines.
- Because `# <number>` lines are slot markers, **don't write any other comment in that shape**
  (`# 2 tries` is fine, `# 2` alone is not).
- Each slot runs on its own, with the current directory set to **a fresh copy of the lab's
  `data/` folder**. So every path in these tasks starts with `box/`, exactly as below.
- Check them: `./test.ps1 -Lab 01 -OneLiners` (both shells), or add `-Shell bash` / `-Shell pwsh`.
  An empty slot fails with a message naming its number.

To practise the same way the tests run, start each shell inside the data folder:
```bash
cd labs/01-pc-box-inspector/data      # bash (in WSL, from the repo root)
```
```powershell
Set-Location labs/01-pc-box-inspector/data    # PowerShell
```
Look, don't touch: if a command changes or deletes files in `data/`, the milestone tests copy
the damaged folder. `git restore labs/01-pc-box-inspector/data` puts it back.

**PowerShell: output strings.** The test collects whatever your PowerShell command outputs
and compares each item as text. A `FileInfo` object doesn't turn into the short name you see
in a table, and a formatted table isn't a value at all, so end each PowerShell answer by
producing the plain value: a name, a path, a number. `ForEach-Object Name`, `Select-Object -ExpandProperty`, `.Count` and
`.Sum` are your friends (`concepts.md` §4).

Paths: in both shells a leading `./` is fine (`find .` prints `./box/…`, `find box` prints
`box/…`; both count). PowerShell on Windows writes `box\box2\save.dat`, and `\` counts as `/`
there, with a leading `.\` fine too.

---

## 1. How many files?
Print how many files are under `box/` (recursively, every folder level), just the number.
```
13
```
PowerShell: a number, not a `Count` table. (`concepts.md` §3–§4)

## 2. What's in box 1?
Print the names (no folder part) of the files directly in `box/box1`, sorted, one per line.
```
eevee.png
notes.txt
pikachu.png
```
PowerShell: three strings, not a directory listing. (§3–§4)

## 3. The heaviest Pokémon
Print the relative path of the single biggest file under `box/`.
```
box/box2/save.dat
```
PowerShell: one string. `FullName` is the absolute path; you need it relative to where you
are. (§5)

## 4. How heavy is box 3?
Print the total size in bytes of every file under `box/box3`, just the number.
```
1070
```
That total includes `.hidden`. (§3–§5)

## 5. Names with spaces
Print the relative paths of the files under `box/` whose **names** contain a space, one per line.
Any order (the test compares them as a set).
```
box/box2/Route 1/Old Rod.txt
box/box2/[shiny] charm.txt
```
`Route 1` is a folder, not a file, so it isn't in the answer by itself. PowerShell: strings,
relative, as in task 3. (§5–§6)

## 6. Hidden Pokémon
Print the names of the hidden files under `box/`.
```
.hidden
```
"Hidden" here means the Linux meaning: the name starts with a dot. On Windows, hidden is a
file *attribute*, and `.hidden` doesn't have it, so `Get-ChildItem -Hidden` finds nothing.
Match on the name. (§5–§6)

## 7. Read the label
Print the full contents of `box/box3/README`.
```
aaaaaaaaaa
```
PowerShell: use a cmdlet. .NET methods such as `[IO.File]::ReadAllText('box/box3/README')`
resolve a relative path against the *process's* folder, not your PowerShell location, so
they look in the wrong place. (§1)

## 8. How many kinds?
Print how many distinct extensions appear under `box/`, lowercased, not counting files with
no extension, just the number. The extension rule is the one from the README:
text after the last `.`, lowercased; no dot, or a name whose only dot is the first character,
has none.
```
5
```
Check what your shell thinks the extension of `README`, `.hidden` and `potion.TXT` is before
you trust the count. (§3–§5, §7)
