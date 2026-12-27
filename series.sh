# series.sh: sourced by package.sh; the same tests, order and surroundings on both commits
told() { local f=$T/packages/AppWiring/Sources/AppWiring/LoomPluginsWiring.swift; $PY -B "$NCI/told.py" "$f"; }
one() { find /tmp -mindepth 1 -delete 2> /dev/null || true; run "$1" "$2"; echo "::group::the whole log of $1"; cut -c1-1500 $L/$1-test.log; echo '::endgroup::'; }
told; build after || exit 1; one after1 "$FILTER"; one after2 "$FILTER"; one after-alone "$ALONE"
tree "$BEFORE"; repair; modules packages/Loom; [ "$(rust)" = "$RUST" ] || { say "$PACKAGE: the Rust of the two commits differs"; exit 1; }
told; build before || exit 1; one before1 "$FILTER"; one before2 "$FILTER"; one before-alone "$ALONE"
$PY -B "$NCI/series.py" "${NROOT}logs"
