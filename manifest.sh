# manifest.sh: sourced by package.sh on Windows where the window library is linked: one small program that needs loom_gpui.dll, without the manifest and with it, and how Windows ends each
probe() { (cd $H; echo 'extern void loom_host_drag_window(void); int main(void) { void (*volatile one)(void) = loom_host_drag_window; return one == 0; }' > probe.c; MSYS2_ARG_CONV_EXCL='*' clang probe.c -o probe-$1.exe loom_gpui.lib "${@:2}") || { say "the probe, $1, did not build"; return 0; }
  say "a program with loom_gpui.dll, $1: ends with $(ends $H/probe-$1.exe)"; }
probe no-manifest
probe manifest -Wl,/MANIFEST:EMBED -Wl,/MANIFESTINPUT:$M
