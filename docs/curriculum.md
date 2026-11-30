# Curriculum

Eleven labs and three capstones, from the design spec. Every lab builds one tool in both
shells and ends with a graded quiz. Regex is taught where it's used, with BRE, ERE, PCRE and
.NET differences made explicit; text-vs-objects runs through every lab.

Status: `ready` = built, not attempted · `in progress` · `done` · `planned` = not built yet

| Lab | Project | Topics | Status |
|---|---|---|---|
| 01 PC Box Inspector | report on a folder: counts by extension, biggest, newest | paths and navigation, `ls`/`Get-ChildItem`, help (`man`, `type`, `Get-Help`, `Get-Command`, `Get-Member`), pipes, `sort`/`uniq -c`/`wc`/`head` vs `Sort-Object`/`Group-Object`/`Measure-Object`/`Select-Object`, text vs objects, quoting and word splitting | ready |
| 02 Pokédex Search | a `seek` script finding files by name, type, size, age | `find` (`-name -type -size -mtime -exec -print0`), `xargs -0`, `Get-ChildItem -Recurse -Filter/-Include`, `Where-Object`, globbing vs regex, spaces in names | planned |
| 03 Pokémon Center Logs | a log scanner: counts, filters, top errors | Regex I: literals, classes, anchors, quantifiers, groups, alternation; `grep -E/-P/-o/-c/-n/-r/-i/-v/-w/-l`, `Select-String`, `-match`/`$Matches`, case-sensitivity defaults | planned |
| 04 Day Care Renamer | batch rename and reformat with dry-run | Regex II: captures, backreferences, named groups, greedy vs lazy, lookarounds, `sed -E 's///'`, `-replace`, `[regex]::Matches`, safe `mv`/`Rename-Item` | planned |
| 05 Professor's Lab Notes | scaffold a folder of docs from templates | `mkdir -p`/`New-Item -Force`, redirection and `tee`, `printf`, heredocs and here-strings (quoted vs unquoted), `Set-Content`/`Add-Content`/`Out-File`, encodings, BOM, CRLF vs LF | planned |
| 06 Link Cable | a dotfiles linker: link into a fake home, back up, idempotent | symlinks vs hardlinks vs junctions, absolute vs relative, dangling links, `ln -s`/`readlink -f`/`test -L`, `New-Item -ItemType SymbolicLink/Junction/HardLink`, `.LinkType`/`.Target`, Developer Mode | planned |
| 07 Poké Mart CLI | earlier tools turned into a real CLI | `$1`/`$@`/`shift`/`getopts`/`case`, `param()`, `[CmdletBinding()]`, validation, exit codes, stdout vs stderr, `set -euo pipefail`, `try`/`catch`, `trap`, modules, regex input validation, writing your own bats and Pester tests | planned |
| 08 Berry Farm Automation | a scheduled job that tidies and reports on a folder | idempotency, dry-run, timestamped logging, lock files, `cron` (WSL), `Register-ScheduledTask`, scheduler environment (PATH, working directory) | planned |
| 09 Safari Text | a turn-based text game slice: rooms, inventory, save/load | `read`/`Read-Host`, `select`, `case`/`switch -Regex`, arrays and associative arrays vs hashtables and `[pscustomobject]`, key=value vs JSON save files, regex command parsing | planned |
| 10 Sprite Studio | render sprite files as terminal pixels | ANSI escapes, 256-color and truecolor, half-block `▀`, cursor positioning, `tput`, `[Console]`, `$PSStyle`, regex sprite parsing, palettes | planned |
| 11 Route Runner | walk a sprite around a room with the arrow keys | non-blocking input (`read -t -n1 -s`, `KeyAvailable`/`ReadKey`), arrow escape sequences, frame loop, flicker-free redraw, cursor hide/restore, `stty`, `trap EXIT INT`, pure game-logic functions | planned |
| C1 Trainer Toolkit | your CLI: `search`, `scaffold`, `link` | real flags, `--help`, exit codes, errors to stderr; reuses your code from Labs 2, 5 and 6; installed on your PATH | planned |
| C2 Automation | a scheduled job built on the Toolkit | logging, dry-run, lock file; you pick the job | planned |
| C3 Game | your own text adventure with pixel screens and one real-time scene | one shell of your choice, the other optional; mostly turn-based | planned |

## Who writes capstone tests
- **C1:** Claude writes the tests for the three core commands; AJ writes tests for anything he adds.
- **C2:** Claude tests the job's core behavior (dry-run, idempotency, lock file); AJ tests his additions.
- **C3:** AJ writes all of its tests, using the pure-function pattern from Lab 11 and the testing taught in Lab 7.

Sprites and game content are original, not copied Pokémon art or designs.
