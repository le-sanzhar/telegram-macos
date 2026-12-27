# linux.sh: what the README asks for on Ubuntu, on top of the Swift image
. "$(dirname "$0")/lib.sh"; export DEBIAN_FRONTEND=noninteractive
again apt-get update -qq
again apt-get install -y -qq --no-install-recommends ca-certificates curl git python3 iproute2 zstd rustup clang-18 lld-18 llvm-18 cmake ninja-build meson nasm gperf make perl pkg-config gcc g++ libasound2-dev libpulse-dev libpipewire-0.3-dev libglib2.0-dev libgbm-dev libdrm-dev libegl-dev libgl-dev zlib1g-dev libx11-dev libx11-xcb-dev libxcomposite-dev libxdamage-dev libxext-dev libxfixes-dev libxrandr-dev libxtst-dev libfontconfig-dev libfreetype-dev libwayland-dev libxkbcommon-dev libxkbcommon-x11-dev libxcb1-dev libxcb-randr0-dev libxcb-xfixes0-dev libwebkit2gtk-4.1-dev fonts-dejavu-core > /dev/null
[ "${1:-}" != rust ] || again rustup default stable > /dev/null 2>&1; swift --version; df -h / | tail -1
