# Changelog

All notable changes to waldo are recorded in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.6.1] - 2026-12-15

### Fixed

- `waldo-term output --tail N` now prints only the last N lines after the
  session ends. Previously it printed all the output saved in the will.
  With `--json`, only `output.text` is shortened. The line counts and
  the saved will are unchanged.

## [0.6.0] - 2026-11-30

The status line uses the API's own names. 0.4.0 labelled its words, with
labels of its own; they are now the names of the fields they come from,
so the text and the JSON say the same thing in the same words. The text
of the status line is not compatible with 0.5.0. The API is unchanged.

### Changed

- The words of the status line are named after the fields of the API's
  response, so that the text reads as a flat view of the JSON: `reason=`
  for `wait=`, `cols=120 rows=30` for `size=120x30`, `foreground=` for
  `fg=`, `alt_screen=true` for `screen=alt`, and `exit_code=` for `code=`.
  What is true or false says `true` or `false`: `changed=false`,
  `interleaved=true`, `core_dumped=true`, `killed_by_waldo=true`.
  `cursor_row=` and `cursor_col=` are as they were. `ran=` is the one
  word that is not a field: it is `duration_ms` in seconds. A full line is
  now `[session=demo reason=settle cols=120 rows=30 cursor_row=3
  cursor_col=3 state=running foreground=bash]`. Anything that reads the
  text of the status line must change again; the JSON is as it was. Six
  agents on Haiku with the new line hit 12 hunts of 12.

## [0.5.0] - 2026-11-30

The client and the API agree again about what can be waited for. 0.4.0
removed one wait from `waldo-term` and left it in the API; it is now
gone from both. That is not compatible with 0.4.0 for a caller that
gives `until_change`.

### Removed

- The wait for any change at all: `until_change` in the API and the
  `change` reason. 0.4.0 took the option out of `waldo-term` and left the
  parameter, so the client could not reach something the host did.
  Nothing used it: with input it was answered by the echo of that input,
  and without it a change between the caller's last look and the request
  was missed. A request that gives it is refused with `bad_until` and a
  message that names `until_match_new` and `until_settle`. `gen` is still
  in every response, so two looks can be compared.

### Changed

- `waldo-term resize --timeout MS` with no wait of its own sends only the
  deadline, and the host waits for the redraw as it does for any resize.
  0.4.0 had the client add `until_settle` itself. What it does is the
  same.

## [0.4.0] - 2026-11-30

The status line says what each of its words is. Agents on a small model
misread the cursor in the unlabelled line and acted on what they
misread; with every word labelled they did not. One wait that was
answered by its own input is removed from the command line. The text of
the status line and the removal are not compatible with 0.3.0; the API
and its JSON are unchanged but for one `reason` on a resize.

### Changed

- Every word of the status line is labelled, so that the line can be read
  without help: `[session=demo wait=settle size=120x30 cursor_row=3
  cursor_col=3 state=running fg=bash]`, where it was `[demo settle gen=7
  120x30 cursor=3,3 running fg=bash]`. The words that appear only when
  they apply are `screen=alt`, `changed=no` and `interleaved=yes`. A
  session that has ended prints `[session=demo state=exited code=0
  ran=54.6s]`, with `killed_by_waldo=yes` and `core_dumped=yes` when those
  apply; `status` and `broadcast` label their lines the same way. `gen` is
  no longer in the text; it is still in the JSON. Anything that reads the
  text of the status line must change; the JSON is as it was. On a task
  where only the cursor said where the agent was, 4 of 18 agents on Haiku
  misread `cursor=17,12` and missed, and none of 18 did with the new
  line.
- Help says that rows and columns count from 1, in the status line and in
  `--json`.
- A `resize` that waited its full second for the program to redraw now
  answers `elapsed`. It answered `none`, which means that nothing was
  waited for.

### Fixed

- `waldo-term resize` refused `--timeout`, and help did not say which
  options it takes. It takes the `--until-...` options and `--timeout MS`;
  a `--timeout` alone waits that long for the program to redraw, and
  running out is a timeout like any other.

### Removed

- `waldo-term --until-change`. In the logs of the soak runs it was given
  on 2 sends of 585, and both were answered in 48 ms by the echo of what
  the send had typed. The option is now refused with a message that names
  `--until-match-new` and `--until-settle`. The API still takes
  `until_change`, for a harness that holds a `gen` and wants to know when
  the screen has moved on from it.

## [0.3.0] - 2026-11-27

Waldo says less that is not so, and there is less of it. Several things a
response or a hint said were wrong or misleading and are corrected, help
is one page, and four ways of doing something that had a better one are
removed. The removals are not compatible with 0.2.0, in the command line
or in the API.

### Fixed

- An option written after the size on `waldo-term resize`, as in `resize
  100x30 --until-elapsed 0`, was dropped without a word, and the resize
  waited its full second for a redraw. Options are now taken after a bare
  word as well as before it, except on `broadcast`, where what follows
  the first word is the rest of what is said. A second bare word on
  `resize`, `signal`, `kill`, `match add` or `match rm` is refused; it
  used to be dropped too.
- A key sent right after `<Esc>` in one request could be lost when the
  program was busy as the two arrived: it read them together and took them
  for an Alt chord. htop did this at each of its refreshes. What follows an
  Escape now waits until the program has read the Escape.
- The status line had no `fg=` while a pipeline ran whose first program
  had exited, such as `seq 1 100 | less`, and the hint called it 'a
  command'. Such a job is now named after the one program left in it. When
  several are left it has no name, and the hint says so.

### Changed

- `waldo-term help` prints all of help on one page: the guide, then tips,
  keys, wait, shell, commands, sharing, messages and exit-status. It used to
  print the guide and name the topics, and agents seldom read a second
  page. `waldo-term help TOPIC` still prints one section alone.
- The hint for a program that left the foreground during a request now
  says that what was typed after the keys that ended it may have been
  lost, and a wait for a pattern that runs out in that state gives it too.
- The line for a session that has ended labels its time: `[ID exit code=0
  ran=54.6s exited]`. After `waldo-term kill` the bare `54.6s` read as how
  long the kill had taken.
- The hint for a settle while a command still has the terminal is
  reworded: "'make' is running in the foreground. If you do not expect to
  interact with it, wait for it to end: waldo-term wait --until-exit". It
  used to give advice that was wrong for a pager or an editor, and pointed
  at a help topic where it now names the command.
- The one final newline of a `--text-file`, a `--keys-file` or of stdin
  (`--text -`) is no longer sent. It used to run the last line of a text
  file at a shell prompt, and leave an empty last line in an editor. Send
  the Enter with `--keys '<Enter>'` when it is wanted.
- `waldo-term` reads `--text-file` and `--keys-file` itself, so a relative
  path no longer has to be one the host can reach, and a file that cannot
  be read is a usage error.
- `waldo-term help tips` no longer advises a pause after Escape. Items 7
  and 8 say what does lose keys: a prompt that discards keys that are not
  its answers, and a program that is exiting.

### Removed

- `--until-none`, and `until_none` in the API. To not wait, give
  `--until-elapsed 0`. It differs in one way: the answer comes when the
  last of the request's input has been written, where `--until-none`
  answered before any of it was. Like a request that did not wait, it
  carries no `changed`. `screen` still does not wait unless told to, and
  its reason is still `none`. `waldo-term` and the host say what to use if
  given the old one.
- `waldo-term signal --stop`. `signal` sends a signal and nothing else.
  `waldo-term kill` ends a session and waits until it has ended, which
  `--stop` did not: a `gc`, or a new session of the same name, right after
  it could find the old one still running. `--stop` was also one dash away
  from `signal STOP`, which suspends the program. `waldo-term` says to use
  `kill` if given `--stop`, and `waldo-wrap` names `kill` when a session
  name is taken. The API's stop request is unchanged.
- `waldo-term send --paste-file`. A paste depends on the program it goes
  to; typing does not, so a file is typed. `--paste S` is unchanged, and
  `--paste - < FILE` still pastes a file.
- The `text_file`, `keys_file` and `paste_file` input items, and the
  `file_unreadable` error. The host no longer reads files: a client reads
  the file and sends its content. Behind a bridge, file items let anyone
  who could reach the port read any file the host could.

## [0.2.0] - 2026-11-22

Several clients on one session can now talk to each other, and a wait can
be for more than one thing. The way wait conditions are written has
changed, in the command line and in the API, with no compatibility for the
old form.

### Added

- **Broadcasts.** A client can say a line to the other clients of a
  session without typing it into the program. See `waldo-term help
  sharing` and PROTOCOL.md section 4.10.
  - `waldo-term broadcast TEXT` (or `say`) sends one.
  - A client that names itself with `--as NAME` or `WALDO_AS` is given
    what the others said, above the status line of its next response. A
    name is given each broadcast once, never its own, and the last five
    the first time the host hears from it.
  - `--until-broadcast` waits to be spoken to, and
    `--until-broadcast-from NAME` for one sender.
  - Each broadcast goes to the session's destination and records how it
    arrived (`via`: `attach` or `api`). `GET /v1/broadcasts` lists the
    last 32.
  - `waldo-wrap --no-broadcast` starts a session without any of this.
- **A conversation panel in `waldo-term attach`.** While viewing, `s` opens
  a panel with the recent broadcasts and a line to write on. Names are
  coloured, long lines wrap, and the arrow and page keys scroll back. The
  newest unread broadcast stays in the status bar until the panel is
  opened, and a viewer who arrives late is given the conversation so far.
- **Several wait conditions at once.** A wait returns on whichever is met
  first, and the status line says which. `--until-match '^rc='
  --until-broadcast` waits for a marker while still hearing other clients.
- `--until-match` may be given several times, for any of several texts.
- `--until-match-new RE`: a pattern for which text already on screen never
  counts, even on a request that types nothing.
- `--until-elapsed MS`: a length of time as a wait condition. The reason is
  `elapsed` and the exit status 0, where running into `--timeout` is a
  failure.
- `waldo-term status`: what the session is, from the host's status
  endpoint. The 0.1.0 notes listed this command, but it did not exist.

### Changed

- **Wait conditions are spelled differently, in the command line and in
  the API.** Each is an option of its own that takes its own argument:
  `--until-match RE`, `--until-settle`, `--until-change`, `--until-exit`,
  `--until-broadcast`, `--until-elapsed MS`, `--until-none`. In the API
  they are the wait parameters `until_match` and so on. `--until NAME`,
  `--pattern`, and the parameters `until`, `pattern` and `since_gen` are
  gone. `waldo-term` says what to use if given `--until` or `--pattern`,
  and the host refuses the old `until` parameter with `bad_until`.
- The error `unknown_until` is now `bad_until`. `missing_pattern` is only
  for triggers; a wait with an empty pattern gets `bad_pattern`.
- **`waldo-term attach` has two modes and keeps one key for itself.**
  Ctrl-] switches between viewing and typing, and Ctrl-C leaves the viewer
  while viewing. Before, Ctrl-] left from either mode and Ctrl-\ switched
  typing on and off; Ctrl-\ now goes to the program like any other key,
  and `q` no longer leaves. The message on leaving is "left 'ID'; it is
  still running".

### Fixed

- A request that typed input could be answered before all of it was typed,
  when its pattern matched the echo of its own text. The rest, usually the
  Enter, was then typed during the next request.

## [0.1.0] - 2026-11-21

The first release.

### Added

- `waldo-wrap`: runs a program in a pty with a terminal emulator
  (libghostty-vt 1.0.1, linked statically) and serves a control API, HTTP
  over a unix socket, until the program exits. Options for detaching,
  naming the session, the terminal size, lingering after exit, and
  recording the output as an asciicast.
- `waldo-term`: the command-line client. `send`, `screen`, `output`,
  `wait`, `list`, `resize`, `signal`, `kill`, `gc`, `match`, `attach` and
  `help`. (The notes published with this release also listed `status`.
  There was no such command until the next release.)
- Input as text, named keys, bracketed pastes and file contents, in any
  order in one request. A request is typed whole, even when several
  clients type into one session. Signals and resizes queue behind input.
- Caller-controlled timing: `--pause MS` between items and `--key-delay MS`
  between keys.
- Waits: `settle` (the screen going still), `match` (a pattern appears),
  `change`, `exit` (the program being typed into exits) and `none`.
- Responses that say what happened: the reason the wait ended, the
  foreground program, hints on timeouts, `unchanged` when typing changed
  nothing on screen, and `interleaved` when another client typed during
  the request.
- Screens as plain text or with ANSI styling, and output that has scrolled
  off.
- Messages to a destination (a file, a unix socket or an HTTP endpoint):
  pattern matches, settles, stream lines, heartbeats, and a final message
  with how the program ended and its output.
- `attach`: a live view of a session in a terminal, optionally driving it.
- `PROTOCOL.md`: a reference sufficient to write another client or a
  harness integration. Its error table and endpoints are checked by tests.
- Help written for agents: `waldo-term help`, and the topics `tips`,
  `keys`, `wait`, `shell`, `messages`, `exit-status` and `commands`.
- Builds with Nix (`nix build`) or without (`scripts/build-vt.sh`, then
  `cargo build`). Release tarballs for x86_64 and aarch64 Linux.
- Licensed under MIT or Apache 2.0, at your option.

[Unreleased]: https://github.com/Gremlin-OS/waldo/compare/v0.6.1...HEAD
[0.6.1]: https://github.com/Gremlin-OS/waldo/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/Gremlin-OS/waldo/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/Gremlin-OS/waldo/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/Gremlin-OS/waldo/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/Gremlin-OS/waldo/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/Gremlin-OS/waldo/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/Gremlin-OS/waldo/releases/tag/v0.1.0
