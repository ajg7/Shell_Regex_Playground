# Experiment 1: Splitting and objects

Nine small results that test whether `concepts.md` §3–§6 stuck: what bash does to an
unquoted variable, what `ls -l` and `uniq -c` really print, and how PowerShell's objects and
wildcards behave instead.

| Script | Results | What it does |
|---|---|---|
| `run.sh` | 1–5 | bash, inside WSL: quoting a variable, `ls -l`, `uniq -c` |
| `Run.ps1` | 6–9 | PowerShell: the same variable, `Get-Member`, `-Path` vs `-LiteralPath` |

Both scripts work in a fresh temp folder they create and delete themselves, so they never
touch `data/`. The bash temp folder holds `a.txt` and `b.txt`; the PowerShell one holds
`a.txt`, `b.txt` and `[shiny] charm.txt`. That matters for some of the results.

## Order
1. Read both scripts top to bottom. Don't run them, and don't try the commands at a prompt.
2. In `attempts/predictions.md`, write a **Prediction** for each of the 9 questions: the
   exact lines you expect, or "nothing", or "an error saying …". Guess if you must, then
   say why you guessed it.
3. Run the experiment from the repo root:
   ```powershell
   ./test.ps1 -Lab 01 -Experiment
   ```
   Each result prints under a `== N: … ==` header with the same number as the question.
   `-Shell bash` or `-Shell pwsh` runs one half.
4. Fill in **Actual** for each question. Where you were wrong, reread the § that covers it
   and write what surprised you at the bottom of `predictions.md`.

Some exact values (sizes, the temp folder's name, times) depend on the machine and the
moment. Predict their shape, not the digits.
