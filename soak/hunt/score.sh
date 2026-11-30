#!/usr/bin/env bash
# Score a hunt run: soak/hunt/score.sh ARENA...
#
# One line per agent, from the files it left and the wrapper's log, never
# from its report: whether a.txt and the answers are right, its calls and
# typing calls, timeouts, usage errors, calls with --json, and what each
# hunt recorded. Give one arena per build to compare them.
set -eu
[ $# -gt 0 ] || { echo "usage: soak/hunt/score.sh ARENA..." >&2; exit 2; }
printf '%-22s %-5s %-4s %5s %5s %4s %5s %4s  %s\n' agent a.txt ask calls sends t/o usage json hunts
for arena in "$@"; do
  for log in "$arena"/*/log; do
    [ -f "$log" ] || continue
    d=$(dirname "$log"); w=$d/work
    a=no; [ "$(cat "$w/a.txt" 2>/dev/null)" = "$(printf 'alpha\nbeta gamma\ndelta')" ] && a=ok
    k=no; [ "$(cat "$w/answers.txt" 2>/dev/null)" = "teal:hunter2" ] && k=ok
    h1=$(cat "$w/hunt1.txt" 2>/dev/null || echo -); h2=$(cat "$w/hunt2.txt" 2>/dev/null || echo -)
    calls=$(grep -c '^=== ' "$log" || true); sends=$(cat "$d/count" 2>/dev/null || echo 0)
    to=$(grep -c '^=== .* exit=124 ' "$log" || true)
    us=$(grep -c '^=== .* exit=2 ' "$log" || true)
    js=$(grep -c '^=== .*--json' "$log" || true)
    printf '%-22s %-5s %-4s %5s %5s %4s %5s %4s  %s | %s\n' \
      "$(basename "$arena" | sed 's/^waldo-soak\.//')/$(basename "$d")" $a $k $calls $sends $to $us $js "$h1" "$h2"
  done
done
