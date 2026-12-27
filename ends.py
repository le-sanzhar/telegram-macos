# ends.py <program> <arguments>: how Windows ends a program; no window with an error is shown
import ctypes, subprocess, sys
if sys.platform == "win32": ctypes.windll.kernel32.SetErrorMode(0x8003)
try: print(f"0x{subprocess.run(sys.argv[1:], timeout=120, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode & 0xffffffff:08X}")
except (OSError, subprocess.TimeoutExpired) as error: print(type(error).__name__, error)
