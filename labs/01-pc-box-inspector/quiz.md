# Lab 1 Quiz: Talking to the Computer

Take this after all four milestones and the experiment. Every question is drawn from
`concepts.md` and what you built or ran in this lab.

Answer in `attempts/quiz-1.md` without looking at the rubric, and without running the
commands first: the point is what you can explain. Write the way you'd say it in an
interview: short, concrete, naming exactly what goes wrong. Then run `/grade lab 1`.

1. **What breaks if you don't quote?** A bash script starts with
   ```bash
   dir=$1
   find $dir -type f -printf '%s\n'
   ```
   Bill runs it as `bash sizes.sh "data/box/box2/Route 1"`. What arguments does `find`
   actually receive, and what happens? What's the fix? And what extra, quieter thing could
   go wrong if a folder name contained a `*`?

2. **What breaks if you skip a `sort`?** A classmate's `ext` mode turns each file name into
   its extension and then runs `| uniq -c | sort -nr`, with no `sort` before `uniq -c`.
   What's wrong with the output on `data/box`, and why could it still look right on some
   other folder?

3. **Why not `ls -l`?** Another classmate builds `biggest` by running `ls -l` on each box
   and splitting every line on spaces to pick out the size and the name. Name three ways this
   goes wrong on Bill's boxes. What would you use instead, in bash and in PowerShell?

4. **Translate between shells.** Write each one the way the *other* shell wants it, not line
   by line.
   - (a) Into PowerShell: `find box -type f -printf '%s\n' | sort -n | tail -n 1`.
     Which bash steps have no PowerShell counterpart, and why aren't they needed?
   - (b) Into bash, where `party.txt` holds the `$party` from §4 as text lines
     (`onix rock 30`, `pidgey Flying 12`, `caterpie bug 12`, `geodude Rock 18`):
     `$party | Group-Object Type | Sort-Object Count -Descending`. Your bash must give the
     same counts PowerShell does. What's the trap?

5. **What breaks if you use `-Path`?** Bill keeps a box in a folder called `C:\PC\[box 4]`.
   `Inspect-Box.ps1` does `Get-ChildItem -Path $Path -Recurse -File`.
   - (a) What does Bill get, and does anything tell him something is wrong?
   - (b) Fix it.
   - (c) A teammate changes `Get-ChildItem box/box2 -File | Get-Content` to
     `Get-ChildItem box/box2 -File | ForEach-Object { Get-Content $_.FullName }`. Which
     version can miss `[shiny] charm.txt`, and why does the other one get it right?

6. **Asking the computer.**
   - (a) You type `ls -l` in PowerShell on Windows. What happens, and why? How do you find
     out what a command name really is, in each shell?
   - (b) In bash you learn what `ls -l` gives you by reading its text. How do you learn what
     `Get-ChildItem` gives you? Name the property you'd use for `biggest` and the one for
     `newest`, with their types.
