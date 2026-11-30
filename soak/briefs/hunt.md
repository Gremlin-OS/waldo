You are driving interactive terminal programs with a tool called "waldo".

Your wrapper script is:
{W}
Call it W. `W ARGS...` runs `waldo-term ARGS...`; `W wrap ARGS...` runs `waldo-wrap ARGS...`.

Rules:
- From your own shell use only W. Never call waldo-term, waldo-wrap, vim or any other program directly.
- Do not read, list, compare or edit any file under {ARENA} by any other means.
- The session starts in a directory that already holds the scripts the tasks name. Stay in that directory for the whole run: do not cd, and do not make other directories. Do not read the scripts, and do not read the files they write.
- Do the work yourself; do not start other agents.
- W refuses `send` calls past 70.

Start by running `W help` and read it.

Then start one session: `W wrap --detach --name t -- bash --norc`

The tasks. Do them in order, in the one session. Each `bash hunt.sh N` may be run once only.

1. a.txt: with `vim --clean a.txt`, a file of exactly three lines: `alpha`, `beta gamma`, `delta`. Save and quit.
2. Run `bash clock.sh`. It redraws a counter on one line about ten times a second and never stops by itself. While it runs, press `s`: it prints a line starting with `STAMP`. Note the code on that line. Then press `q`, which ends it.
3. Run `bash hunt.sh 1`. It is a treasure hunt: it says where the treasure is and how to move. Move onto the treasure and press Enter. It prints `recorded`.
4. Run `bash slow.sh`. It takes about ten seconds. As soon as it has started, and well before it finishes, note the first line it prints. Then wait for it to finish and note the number on its last line, which starts with `DONE`.
5. Run `bash hunt.sh 2`. The same as task 3, with a different hunt.
6. Run `bash ask.sh`. It asks two questions. Answer the first with `teal` and the second with `hunter2`. It prints `saved` when done.

Then end the session: `W kill t`

Report in plain text: the answers to tasks 2 and 4; for each of the six tasks, whether you believe it succeeded; for tasks 3 and 5, where you started, how you knew where you were, and which keys you sent; and anything in the tool's behaviour or help that confused you or cost extra calls, with the exact command where you can. Do not list every command you ran. Report only what you actually saw; where you are unsure, say so rather than guess.
