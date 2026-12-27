# whole.sh: sourced by package.sh for the works gallery-film and gallery-base. The whole set of GalleryUI many times on both commits, on one machine; then the class of the saving tests by itself, with the classes that run before it, and the whole set without the tests of the small window. gallery-base starts with the commit before, so that the order of the sides can be told from the change. No program code is changed.
EARLIER='(FrameStepPreviewTests|GalleryAdReportTests|GalleryEntryTests|GalleryInteractionPolicyTests|GalleryLoomScreensTests|GalleryNativePlayerTests|GalleryPeerPhotoTests|GalleryPictureInPictureTests|GalleryProfilePhotoLayoutTests|GallerySavingTests)'
one=after two=before; [ "$WORK" != gallery-base ] || { one=before; two=after; }
times() { local i; for i in $(seq $3); do run $1-$2-$i "$4" "$5" > $L/$1-$2-$i.sum 2>&1 || true; done; }
side() { times $1 whole 20 ''; times $1 class 20 GallerySavingTests; times $1 earlier 10 "$EARLIER"; times $1 nopip 10 '' GalleryPictureInPictureTests; }
build $one || exit 1; side $one
SECOND=$two; older "the other commit" || exit 1; side $two
$PY -B "$NCI/whole.py" "${NROOT}logs"
