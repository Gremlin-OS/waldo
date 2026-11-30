# Waldo: dead ends

Things that were tried and dropped, and what the trial showed, so that
nobody tries them again without a new reason. `TODO.md` has what is still
open.

## Help that steers agents away from `--until-match`

**The worry.** Agents end most sends with `--until-match`, and now and then
give a pattern that their own input satisfies: the echo of the command, or
text they pasted into an editor. The wait is then answered before the
program has acted on the rest of the input. One agent read a vim screen
that still said `-- INSERT --` and reported that its Escape had been lost.
It had not.

**What was tried.** A rewrite of help, on the theory that its examples
taught the habit:

- the marker after a shell command (`; echo "rc=$?"`, then
  `--until-match '^rc=[0-9]+$'`) left only in the `shell` section, and
  taken out of the guide, `wait` and `sharing`;
- the first example of the guide made a plain `send` with the default wait;
- tip 2 reworded to say what a pattern wait is for (output you are waiting
  on: a line in a log, a prompt, a marker), and that the pattern must not
  match what you type.

**What it showed.** Four agents on Haiku with each help, 14 tasks each (vim
edits, a Python block, slow shell commands, less, a password prompt, a
script printing a log), scored from the files and the wrapper logs:

| | help as it was | rewrite |
|---|---|---|
| sends at a shell prompt that waited for a pattern | 84 of 105 | 86 of 102 |
| sends typed into vim that waited for a pattern | 0 of 52 | 1 of 59 |
| agents whose pattern matched their own echo | 2 of 4 | 2 of 4 |
| files correct, of 7 | 7, 7, 7, 7 | 7, 7, 7, 7 |
| sends used | 45, 53, 42, 44 | 41, 49, 50, 49 |

Nothing moved. The rewrite was not merged.

**Why, as far as we can tell.** Agents do not learn the marker from waldo.
They arrive with it: a shell prompt returns nothing, so they add an `echo`
to have a sign that the command ended. Help that stops showing the habit
does not remove it. The misuse in vim that started this was one agent in
four in one run, and did not recur with either help.

**If it comes up again.** Wording is not the lever. See the next entry for
what the host can say about it.

## A hint when a pattern matched the request's own command

**What was tried.** The host added a hint to a pattern wait that ended on
the line the cursor was on when the request began to type, when that line
held the typed text: "the pattern matched the line this request typed on:
'$ vim --clean a.txt'. The wait ended on your own input, before the
program answered it."

A first version asked only that the matched line hold the typed text. It
misreported a program that prints its input back: a password prompt
followed by `got=hunter2`. Requiring the line typed on fixed that, and
left out text pasted into an editor, for which no rule was found that
never misreports.

**What it showed.** Four agents on Haiku, six tasks. The hint fired twice,
both times rightly, on `--until-match 'a\.txt'` when starting vim, and
both agents then looked before typing. Without the hint, three of four
agents who made the same mistake noticed it from the screen, and the
fourth typed on and got away with it. Results, sends and tokens were the
same with and without. It was not merged.

**If it comes up again.** It was never wrong in the trial, only unproven:
the tasks let an agent recover from typing too early. A trial that could
show a difference needs a task where that breaks something, such as a
slow program that is typed into as soon as it is started.

## Naming `waldo-term wait` in the error for an empty `send`

**What was tried.** `waldo-term send` with a wait and nothing to type is
refused. The error was given a last sentence: "To wait without typing,
use: waldo-term wait".

**What it showed.** Agents who hit the error used `wait` on their next
call with the sentence and without it. The call that is lost is the one
that got the error. It was not merged.

## Keeping a pattern wait from answering in the middle of a draw

**The worry.** `--until-match` answers the moment a line matches. A
program that prints a header and then goes on drawing is answered between
the two, and the screen and cursor in the response are those of that
moment. Agents read them as where the program came to rest. In two runs of
the hunt brief (`soak/README.md`) 5 of 20 agents started a hunt with a
pattern on its first line and were given a cursor on row 3 while the hunt
went on to put it elsewhere. All five saw that it was implausible, looked
again, and lost one call.

**What was tried.** Three builds against the one without:

- a grace: once the pattern has matched, the host answers when the screen
  has been still for 30 ms, or after 250 ms;
- a word in the status line, `settled=no`, on any response whose wait ended
  while the screen was still changing, explained in help;
- an option, `--then-settle`: after the match, wait for the screen to
  settle as well. It was listed in help with the waits.

**What it showed.** By script, twenty launches each of a hunt that draws
at once and one that pauses 120 ms before placing the cursor, waited for
with `--until-match '^Treasure'`:

| | at once: cursor right | pausing: cursor right | median wait |
|---|---|---|---|
| as it is | 1 of 20 | 0 of 20 | 64 ms |
| grace | 20 of 20 | 0 of 20 | 97 ms |
| `settled=no` | 1 of 20 | 0 of 20 | 65 ms |
| `--then-settle` given | 20 of 20 | 20 of 20 | 266 and 392 ms |

Then six agents on Haiku with each build, four hunts each and three other
scripts, scored from the files and the wrapper logs. Every hunt was hit
with every build. Only 1 agent of 24 started a hunt with a pattern wait;
the rest used the default wait or `--until-elapsed`, which read the cursor
rightly. None of the six agents given `--then-settle` used it, in 46
pattern waits. `settled=no` was printed on 52 responses, since the text a
pattern matches has nearly always just arrived; the next call looked again
once and typed on 45 times. The grace added about 34 ms to each pattern
wait. None of the three was merged.

**Why, as far as we can tell.** An agent that has decided to wait for a
pattern does not add an option to it, and a word that is on almost every
pattern wait says nothing. The grace needs nothing from the agent, but it
only covers a pause shorter than itself, and the pause in the second hunt
was invented for the trial: how long real programs pause in the middle of
drawing was not measured.

**If it comes up again.** The grace is the one to try, and it is untested
by agents because so few of them met the problem. It needs a real program
that is answered mid-draw, and the length of its pause, before a number is
chosen. The option and the word are not worth a second trial.
