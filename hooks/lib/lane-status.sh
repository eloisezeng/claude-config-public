#!/usr/bin/env bash
# lane-status.sh — the ONE place that knows when an operational lane is CLOSED,
# and the ONE reader of a lanes/*.md front matter. Sourced, never executed.
#
# WHY THIS EXISTS. "Which statuses mean closed?" is a value that has to agree
# across files: `hooks/handoff.sh` asks it at close time to find open work
# nobody is on, and `inject-ops-lanes.sh` asks it to decide what a session is
# shown at startup. Written down twice it drifts, and the drift is invisible in
# exactly the direction that matters — a status one file calls closed and the
# other calls open makes a lane either reported twice or silently dropped, and
# no diff can answer which. (Measured 2026-10-04 over the 95 lane files on this
# machine: 23 `open`, and 19 closed in SIX different spellings — `completed`,
# `superseded`, `closed — completed <date>` and four `completed — <prose>`
# tails. The reader that knew only `closed-*` counted all 19 as open work.)
#
# THE RULE: the status's FIRST WHITESPACE-DELIMITED TOKEN decides. Lane files
# are hand-written and their status lines routinely carry a prose tail naming
# the pull request, the deploy and the date — that tail is a human's note, not
# part of the state, so matching the whole value would make the state unreadable
# the moment somebody annotated it. `closed-*` is kept because the ledger's own
# read rule used it and files on disk still spell it that way.
#
# Anything NOT in the set is OPEN, including a status nobody has seen before.
# That direction is deliberate: an unrecognised status surfaces as open work in
# front of a human, while the other direction hides a lane from everyone.
LANE_CLOSED_FIRST_TOKENS=" closed completed cancelled canceled superseded abandoned "

# lane_status_is_closed <status value, prose tail and all> -> 0 when closed
lane_status_is_closed() {
  _lsc="${1%%[[:space:]]*}"
  [ -n "$_lsc" ] || return 1
  case "$_lsc" in
    closed-*) return 0 ;;
  esac
  case "$LANE_CLOSED_FIRST_TOKENS" in
    *" $_lsc "*) return 0 ;;
  esac
  return 1
}

# ---------------------------------------------------------------------------
# THE ONE OPEN STATUS THIS LIBRARY KNOWS BY NAME.
#
# Every other open value is open by the FALL-THROUGH above, which is the right
# answer for a value nobody has seen before and the wrong mechanism for the one
# open value a writer is told to produce. A status the rule merely FAILS TO
# RECOGNISE cannot be grouped, counted, or complained about, so it is
# indistinguishable from a typo: measured 2026-11-30 over 669 lane files on this
# machine, `resolved` appears twice and `blocked` once, and all three read
# exactly like `open` to every reader here, for ever, with nothing saying so.
#
# `decided` means THE OWNER HAS ANSWERED AND THE LANE IS STILL OPEN, because
# somebody still has to build the answer. That is why `completed` cannot be
# reused for it, and why it must never join LANE_CLOSED_FIRST_TOKENS above:
# closing it would drop the one lane that is READY TO BE WORKED ON out of every
# listing at the exact moment it became startable, which is the opposite of
# what recording the answer was for.
#
# The value is half the contract. The other half is its prose tail, which must
# say where the answer is recorded -- see lane_status_decided_has_tail.
LANE_DECIDED_FIRST_TOKEN="decided"

# lane_status_is_decided <status value, prose tail and all> -> 0 when decided.
# First token only, the same rule as lane_status_is_closed, so an annotated
# value answers the same as a bare one.
lane_status_is_decided() {
  [ "${1%%[[:space:]]*}" = "$LANE_DECIDED_FIRST_TOKEN" ]
}

# lane_status_decided_has_tail <status value> -> 0 when this is a `decided`
# value whose prose tail carries at least one alphanumeric character.
#
# WHAT IT CAN AND CANNOT ANSWER, because the name has to be honest about it.
# The rule it serves is "a decided lane names where the answer is recorded", and
# no predicate over a string can check that a tail NAMES anything -- it can only
# check that a human wrote one. That is the whole claim, which is why this is
# not called `..._names_a_decision`: a mention is not a property, and a guard
# whose name overstates it gets trusted for the rule it cannot test.
#
# A tail of nothing but punctuation (`decided --`) is refused as emptiness
# rather than accepted as text, because that is the exact shape an em-dash
# template leaves behind when the writer stopped at the dash.
#
# A value that is not `decided` at all answers 1: the question does not arise,
# and a caller must not read that as a complaint about an ordinary open lane.
lane_status_decided_has_tail() {
  lane_status_is_decided "$1" || return 1
  _lsdt="${1#"${1%%[[:space:]]*}"}"
  case "$_lsdt" in *[0-9A-Za-z]*) return 0 ;; esac
  return 1
}

# lane_file_read <lanes/*.md path> <max bytes to read> — parse the front matter.
# Sets LANE_FM_STATUS, LANE_FM_LANE, LANE_FM_OBJECTIVE, LANE_FM_POINTER and
# LANE_FM_HAS_STATUS; returns 1 when the file could not be read at all, which a
# caller must not read as an empty front matter.
#
# LANE_FM_HAS_STATUS is 1 only when the front matter carries a `status:` line.
# The field has ONE spelling. A file that writes it some other way (`state:` is
# the one hand-writers reach for) has no status this reader can see, and an
# empty status is OPEN by the rule above — so `state: completed` was listed as
# open work forever, with a blank where the status prints and nothing saying
# why. (Measured 2026-10-11 over 102 lane files: 62 `status:`, 31 `state:`, 9
# of those 31 finished.) The second spelling is deliberately NOT accepted:
# accepting it keeps two spellings alive, and the writer below only knows one.
# A caller that prints a row says LANE_NO_STATUS_LABEL in the status's place,
# so the missing line is a complaint somebody reads rather than a blank.
LANE_NO_STATUS_LABEL="NO-STATUS-LINE"
#
# THE READ IS BOUNDED, and the bound is the CALLER's, because the callers pay
# for it differently: a synchronous SessionStart hook must not stall a session
# on a hand-written file with no closing `---`, while a close-time scan can
# afford more. A lane file is prose with a front matter on top, so a bound is
# generous for the fields and strict about the stall.
#
# A BOUND OF 0 MEANS THE WHOLE FILE, and every caller that reads a field as an
# IDENTITY passes it. A bound truncating the front matter returns an EMPTY
# field, which is indistinguishable from a field that is present and empty, so
# two bounded reads of two DIFFERENT files compare equal and a caller choosing
# which file to write by that comparison writes the wrong one. (Measured
# 2026-11-17 by review: a lane file whose `lane:` line began after byte 65,536
# read as the empty lane at dispatch and again at close, and the close would
# have written a replacement file carrying a different late `lane:` value.) The
# listing keeps its bound, because it prints a row and never decides a write.
lane_file_read() {
  LANE_FM_STATUS=""; LANE_FM_LANE=""; LANE_FM_OBJECTIVE=""; LANE_FM_POINTER=""
  LANE_FM_HAS_STATUS=0
  [ -f "$1" ] && [ -r "$1" ] || return 1
  # TAB-separated, because every field here is free-form text: `status` carries
  # a prose tail with em dashes and parentheses, `objective` is a sentence and
  # `pointer` is a path. `|` is the one delimiter an operator has actually typed
  # into these files, which is how a hand-written `lane: junk X junk` once hid
  # an unrelated lane from the startup listing.
  _lfr="$( { if [ "$2" = 0 ]; then cat "$1"; else head -c "$2" "$1"; fi; } 2>/dev/null | awk '
    function val(s) { sub(/^[^:]*:[[:blank:]]*/, "", s); return s }
    /^---$/ { fm++; next }
    fm >= 2 { exit }
    /^lane:/      { lane = val($0) }
    /^status:/    { status = val($0); has = 1 }
    /^pointer:/   { ptr = val($0) }
    /^objective:/ { obj = val($0) }
    END { printf "%d\t%s\t%s\t%s\t%s", has, status, lane, ptr, obj }
  ')" || return 1
  LANE_FM_HAS_STATUS="${_lfr%%$'\t'*}"; _lfr="${_lfr#*$'\t'}"
  LANE_FM_STATUS="${_lfr%%$'\t'*}";  _lfr="${_lfr#*$'\t'}"
  LANE_FM_LANE="${_lfr%%$'\t'*}";    _lfr="${_lfr#*$'\t'}"
  LANE_FM_POINTER="${_lfr%%$'\t'*}"; _lfr="${_lfr#*$'\t'}"
  LANE_FM_OBJECTIVE="$_lfr"
  return 0
}

# lane_status_shown — the word a listing prints for the lane just read: the
# status's first token, or LANE_NO_STATUS_LABEL when the file has no `status:`
# line at all. One function, so the two listings cannot print the gap two ways.
lane_status_shown() {
  if [ "$LANE_FM_HAS_STATUS" = 1 ]; then printf '%s' "${LANE_FM_STATUS%%[[:space:]]*}"
  else printf '%s' "$LANE_NO_STATUS_LABEL"; fi
}

# _LANE_FM_AWK — the ONE front-matter program, run by BOTH functions below: the
# writer runs it for real, and the predicate runs the SAME TEXT as a dry run
# that prints nothing and exits the moment the verdict is fixed. The verdict is
# computed in ONE place, the END block, so no ordering of fields, no bound and
# no later edit can make the two answer differently.
#
# WHY ONE PROGRAM. They were two awk programs applying "the same rule", and the
# rule drifted in BOTH directions within a day of being written (measured
# 2026-11-17 on three shapes, each exact):
#   `---\nstatus: open\nlane: x\n---`  predicate 0, writer 1 — the writer's old
#       short-circuit stopped interpreting fields at the first `status:` line,
#       so it never saw the `lane:` line below it. A lane dispatched from such a
#       file was then refused by its own close FOREVER: the close records the
#       disposition first and dies on the write, every time it is re-run.
#   a file whose closing `---` begins after byte 65,536  predicate 1, writer 0 —
#       the predicate read a private 64 KiB window, the writer the whole file.
#       The close skipped the file in silence and removed its dispatch link,
#       which is the misreport this library exists to prevent.
#   `---\nlane: x\nstatus: open` with NO closing `---`  predicate 1, writer 0.
#       Here the WRITER was right and the predicate wrong: `lane_file_read`, the
#       listing's reader, reads that file's fields and lists it as open work, so
#       refusing to write it would leave it open in front of every session for
#       as long as anybody looks. The unified program accepts it.
# THE BOUND is now the whole file for both, because they are one program. The
# dry run still reads only as far as the closing delimiter, which is where its
# verdict is already fixed. `lane_file_read` keeps its CALLER's bound, because
# that one serves a synchronous SessionStart listing and must not stall on a
# hand-written file; these two run at close time and can afford the file.
#
# A SECOND `status:` LINE IN ONE FRONT MATTER IS DROPPED, not kept. The reader
# below takes the LAST `status:` line of the front matter and the writer
# replaces the FIRST, so a file carrying two was written correctly and read as
# the other value -- a close that reported success and left the lane reading
# open, which is this library's whole subject (measured 2026-11-17: after a
# write of `completed` the listing's own reader gave back `second`). Two status
# lines are a contradiction in the file and only one of them can be the state,
# so the rewrite leaves exactly one. A `status:` line in the BODY, below the
# front matter, is never touched.
#
# A FRONT MATTER WITH NO `---` FENCE IS ACCEPTED, and the write puts the fence
# in. A file whose FIRST line is a `key:` line has its leading run of `key:`
# lines read as the front matter: the writer emits `---` above the run and `---`
# below it, so the next read of the file finds an ordinary fenced front matter.
# The run ends at the first line that is not a `key:` line; when that line is
# itself `---` it is taken as the closing fence rather than written twice. The
# run must still carry a `lane:` line, so a note that merely opens with a
# `Note:` line is refused exactly as before. WHY: `lane_file_read` reads such a
# file's fields happily and the listing shows it as open work, while the writer
# used to refuse it, so its close recorded the disposition and left the file
# saying open for ever (measured 2026-11-19 over 226 lane files: 10 unfenced, 6
# of them open, one of them a lane whose close had just been refused).
#
# LANE_FM_DRY is set explicitly by both callers, never inherited: an exported
# LANE_FM_DRY=1 from somewhere else would otherwise turn a real write into a
# silent no-op that still returns 0.
_LANE_FM_AWK='
  function emit(s) { if (!dry) print s }
  function iskey(s) { return s ~ /^[A-Za-z_][A-Za-z0-9_-]*:/ }
  BEGIN { v = ENVIRON["LANE_SET_STATUS"]; dry = (ENVIRON["LANE_FM_DRY"] == "1") }
  NR == 1 && iskey($0) { fm = 1; bare = 1; emit("---") }
  fm == 1 && bare && !iskey($0) {
    # the end of an unfenced front matter: close it here, as a fenced one closes
    if (lane && !done) { emit("status: " v); done = 1 }
    emit("---"); fm = 2
    if (dry) exit
    if ($0 != "---") emit($0)
    next
  }
  fm >= 2 { emit($0); next }
  /^---$/ {
    fm++
    if (fm == 2) {
      # a front matter that closes with a lane but no status gets one here
      if (lane && !done) { emit("status: " v); done = 1 }
      emit($0)
      if (dry) exit   # the verdict cannot move after this line; END decides it
      next
    }
    emit($0); next
  }
  fm == 1 && /^lane:/   { lane = 1; emit($0); next }
  fm == 1 && /^status:/ { if (!done) { emit("status: " v); done = 1 } next }
  { emit($0) }
  END {
    # a file that is nothing but its unfenced front matter closes at the end
    if (bare && fm == 1) { if (lane && !done) { emit("status: " v); done = 1 } emit("---") }
    exit((done && lane) ? 0 : 1)
  }
'

# lane_file_is_lane_file <path> — 0 when lane_file_set_status WOULD write this
# file: a front matter carrying a `lane:` line, and a `status:` line in it or a
# closing `---` to put one under. It is literally that writer, run dry, so the
# two cannot disagree. lane_file_read answers for ANY readable file, so a caller
# that chooses a file to write by some other identity asks this first, or a bare
# handoff with no front matter reaches the writer, is refused, and the refusal
# reads as a broken lane file.
lane_file_is_lane_file() {
  [ -f "$1" ] && [ -r "$1" ] || return 1
  LANE_FM_DRY=1 LANE_SET_STATUS="" awk "$_LANE_FM_AWK" "$1" >/dev/null
}

# lane_file_set_status <lanes/*.md path> <status value> — the ONE writer of a
# lane file's status. Replaces the first `status:` line of the front matter, or
# adds one directly above the closing `---` when the file has none. Returns 1,
# leaving the file untouched, when the file has no front matter carrying a
# `lane:` line (it is then not a lane file, and this must not turn it into one)
# or when the rewrite could not be written.
#
# WHY THIS EXISTS. A dispatched lane's state lives in two places: its dispatch
# record, which `handoff.sh --close` writes, and the front matter of its own
# file, which the listings read. Closing wrote only the first, so a lane closed
# correctly went on being listed as open work by its own file. Two effects that
# have to happen together are one call; this is the second one.
#
# The whole file is rewritten through a temporary beside it and renamed, so a
# reader never sees half a file. The value is one line by construction: a value
# spanning lines could forge another field.
lane_file_set_status() {
  [ -f "$1" ] && [ -w "$1" ] || return 1
  case "$2" in *'
'*) return 1 ;; esac
  _lss_tmp="$1.status.$$"
  LANE_FM_DRY=0 LANE_SET_STATUS="$2" awk "$_LANE_FM_AWK" "$1" > "$_lss_tmp" 2>/dev/null || { rm -f "$_lss_tmp"; return 1; }
  mv -f "$_lss_tmp" "$1" 2>/dev/null || { rm -f "$_lss_tmp"; return 1; }
  return 0
}
