# saving.sh: sourced by package.sh for GalleryUI. One class of tests many times on both commits, on a quiet machine and on a busy one, then with the ban of the chat put before or after the answer of the database on purpose. No program code is changed.
FILE=$T/packages/GalleryUI/Tests/GalleryUITests/GallerySavingTests.swift CLASS=GallerySavingTests N=${N:-20}
busy() { local i; for i in $(seq $((2 * $(nproc)))); do yes > /dev/null & BUSY="$BUSY $!"; done; }; quiet() { [ -z "$BUSY" ] || kill $BUSY 2> /dev/null || true; BUSY=; }; trap quiet EXIT
times() { local i; for i in $(seq $2); do run $1-$i $CLASS > $L/$1-$i.sum 2>&1 || true; done; }
order() { $PY -B "$NCI/saving.py" order "$1" "$FILE"; build $2 || exit 1; }
side() { times $1-quiet $N; busy; times $1-busy $N; quiet; }
build after || exit 1; side after
older "the commit before" || exit 1; side before
order late before-late; times before-late 3
order first before-first; times before-first-quiet $N; busy; times before-first-busy $N; quiet
order firstslow before-firstslow; times before-firstslow 3
$PY -B "$NCI/saving.py" count "${NROOT}logs"
