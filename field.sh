# field.sh: sourced by package.sh for InputTextView on Windows. The whole set twice and the three names by themselves, on both commits, on one machine. The work film-base starts with the commit before, so that the order of the sides can be told from the change.
FIELD='(testARightClickCorrectsIgnoresAndLearnsAWrongWord|testARightClickOffersWhatTheFieldCanDo|testDraggingAfterATripleClickKeepsWholeParagraphs)'
one=after two=before; [ "$WORK" != film-base ] || { one=before; two=after; }
clip() { say "$1: the clipboard of the machine holds $(powershell.exe -NoProfile -Command '$t = Get-Clipboard -Raw; if ($t) { "a text of $($t.Length) characters" } else { "no text" }' 2> /dev/null | tr -d '\r' || echo 'nothing that can be read')"; }
side() { local r; clip "$1, before the runs"; for r in 1 2; do run $1$r ''; clip "$1$r"; done; run $1-alone "$FIELD"; clip "$1-alone"; }
build $one || exit 1; side $one
SECOND=$two; older "the other commit"; side $two
$PY -B "$NCI/field.py" "${NROOT}logs"
