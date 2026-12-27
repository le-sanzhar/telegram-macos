# live.py <folder of the program> <seed> <folder for pictures>: the whole Telegram with a made-up account and the real mouse of this server. The small window of a film is opened, carried, made smaller, paused, given back to the viewer and closed.
# LIVE_FILM=0: the helper that reads films is not beside the program, so whether the film moves is only told, not checked.
import ctypes, os, struct, subprocess, sys, time, zlib
from ctypes import wintypes as w
from pathlib import Path
u, g = ctypes.WinDLL("user32", use_last_error=True), ctypes.WinDLL("gdi32", use_last_error=True); u.SetProcessDpiAwarenessContext(ctypes.c_void_p(-4))
H, I, P = w.HWND, ctypes.c_int, ctypes.c_void_p
for library, name, result, arguments in (
    (u, "GetWindowRect", w.BOOL, [H, P]), (u, "GetWindowThreadProcessId", w.DWORD, [H, P]), (u, "IsWindowVisible", w.BOOL, [H]), (u, "GetWindowTextW", I, [H, w.LPWSTR, I]), (u, "SetForegroundWindow", w.BOOL, [H]), (u, "GetForegroundWindow", H, []),
    (u, "GetDC", w.HDC, [H]), (u, "ReleaseDC", I, [H, w.HDC]), (u, "GetWindowLongPtrW", ctypes.c_ssize_t, [H, I]), (u, "mouse_event", None, [w.DWORD, w.DWORD, w.DWORD, w.DWORD, ctypes.c_size_t]),
    (g, "CreateCompatibleDC", w.HDC, [w.HDC]), (g, "CreateCompatibleBitmap", w.HBITMAP, [w.HDC, I, I]), (g, "SelectObject", w.HGDIOBJ, [w.HDC, w.HGDIOBJ]), (g, "DeleteObject", w.BOOL, [w.HGDIOBJ]), (g, "DeleteDC", w.BOOL, [w.HDC]),
    (g, "BitBlt", w.BOOL, [w.HDC, I, I, I, I, w.HDC, I, I, w.DWORD]), (g, "GetDIBits", I, [w.HDC, w.HBITMAP, w.UINT, w.UINT, P, P, w.UINT])):
    function = getattr(library, name); function.restype, function.argtypes = result, arguments
EACH = ctypes.WINFUNCTYPE(w.BOOL, H, w.LPARAM)
W, HH, FILM = u.GetSystemMetrics(0), u.GetSystemMetrics(1), os.environ.get("LIVE_FILM", "1") == "1"
folder, seed, out = (Path(one).resolve() for one in sys.argv[1:4]); out.mkdir(parents=True, exist_ok=True); bad, app = [], None


class Header(ctypes.Structure): _fields_ = [("size", w.DWORD), ("w", w.LONG), ("h", w.LONG), ("planes", w.WORD), ("bits", w.WORD), ("rest", w.DWORD * 6)]


def say(line):
    print("SUM", line, flush=True)
    with open(os.environ.get("GITHUB_STEP_SUMMARY", os.devnull), "a", encoding="utf-8") as file: print("-", line, file=file)


def check(good, line):
    say(f"{'ok' if good else '**NOT**'}: {line}")
    if not good: bad.append(line)
    return good


def moves(good, line):
    return check(good, line) if FILM else say(f"not checked without the helper: {line}")


def windows():
    found = []
    def each(window, _):
        pid = w.DWORD(); u.GetWindowThreadProcessId(window, ctypes.byref(pid))
        if pid.value == app.pid and u.IsWindowVisible(window): found.append(window)
        return True
    u.EnumWindows(EACH(each), 0); return found


def title(window): text = ctypes.create_unicode_buffer(200); u.GetWindowTextW(window, text, 200); return text.value


def named(word):
    for window in windows():
        name = title(window)
        if ("viewer" if name == "Media Viewer" else "film" if not name else "main") == word: return window
    return None


def rect(window): r = w.RECT(); u.GetWindowRect(window, ctypes.byref(r)); return r.left, r.top, r.right - r.left, r.bottom - r.top
def above(window): return bool(u.GetWindowLongPtrW(window, -20) & 8)


def grab(x, y, width, height):
    screen = u.GetDC(None); memory = g.CreateCompatibleDC(screen); picture = g.CreateCompatibleBitmap(screen, width, height); old = g.SelectObject(memory, picture)
    g.BitBlt(memory, 0, 0, width, height, screen, x, y, 0x40CC0020); g.SelectObject(memory, old); data = ctypes.create_string_buffer(width * height * 4); header = Header(40, width, -height, 1, 32)
    g.GetDIBits(memory, picture, 0, height, data, ctypes.byref(header), 0); g.DeleteObject(picture); g.DeleteDC(memory); u.ReleaseDC(None, screen); return data.raw


def shot(name):
    data, rows = grab(0, 0, W, HH), []
    for y in range(HH):
        row, line = data[y * W * 4:(y + 1) * W * 4], bytearray(W * 3); line[0::3], line[1::3], line[2::3] = row[2::4], row[1::4], row[0::4]; rows.append(b"\0" + bytes(line))
    part = lambda kind, body: struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))
    (out / f"{name}.png").write_bytes(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", W, HH, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(b"".join(rows), 6)) + part(b"IEND", b""))


def plays(window, pause=.8):
    x, y, width, height = rect(window); inside = max(0, x) + 30, max(0, y) + 30, max(20, width // 2 - 30), max(20, height // 2 - 30)
    one = grab(*inside); time.sleep(pause); return grab(*inside) != one


def move(x, y): u.mouse_event(0x8001, round(x * 65535 / (W - 1)), round(y * 65535 / (HH - 1)), 0, 0)
def click(x, y): move(x, y); time.sleep(.5); u.mouse_event(2, 0, 0, 0, 0); time.sleep(.06); u.mouse_event(4, 0, 0, 0, 0); time.sleep(.3)


def drag(x0, y0, x1, y1, half=None):
    move(x0, y0); time.sleep(.5); u.mouse_event(2, 0, 0, 0, 0); time.sleep(.2); seen = None
    for i in range(1, 41):
        move(x0 + (x1 - x0) * i / 40, y0 + (y1 - y0) * i / 40); time.sleep(.02)
        if i == 20 and half: time.sleep(.4); seen = half()
    time.sleep(.5); u.mouse_event(4, 0, 0, 0, 0); time.sleep(1.2); return seen


def look():
    front = u.GetForegroundWindow()
    return "; ".join(f"'{title(one)}' {rect(one)}{', over others' if above(one) else ''}{', in front' if one == front else ''}" for one in windows()) or "no windows"


def until(word, seconds=8):
    for _ in range(seconds * 4):
        if named(word): return named(word)
        time.sleep(.25)
    return None


def button():
    """The panel over the film is found in the picture, because its height depends on the size of the film: the button stands 145 to the right of the middle and 30 under the edge of the panel."""
    x, y, width, height = rect(named("viewer")); middle = x + width // 2
    for _ in range(3):
        move(middle, y + height // 2 - 20); time.sleep(.4); move(middle + 20, y + height // 2 + 20); time.sleep(.9); data = grab(0, 0, W, HH)
        def dark(px, py): at = (py * W + px) * 4; return all(abs(data[at + i] - 0x1E) < 12 for i in range(3))
        rows = [py for py in range(y + height // 4, min(HH, y + height) - 40) if all(dark(px, py) for px in range(middle - 200, middle + 200, 4))]
        if rows: say(f"the panel begins at {rows[0]}, the middle of the viewer is {middle}"); return middle + 145, rows[0] + 30
    say("no panel is seen, its usual place is taken"); return middle + 145, y + height // 2 + 45


def small(name):
    if not named("viewer"): return None
    at = button(); shot(name); click(*at); return until("film")


def steps():
    main = until("main", 90)
    if not check(bool(main), f"the program shows its window: {look()}; exit {app.poll()}"): return
    time.sleep(12); u.SetForegroundWindow(main); time.sleep(1); shot("01-start"); x, y, width, height = rect(main); say(look())
    click(x + 160, y + 360); time.sleep(5); shot("02-chat"); click(x + 675, y + 420); viewer = until("viewer"); time.sleep(4)
    if not check(bool(viewer), f"a click on the film in the chat opens the viewer: {look()}"): shot("03-no-viewer"); return
    film = small("03-viewer"); time.sleep(2); shot("04-opened")
    if not check(bool(film), f"the button gives the film to the small window: {look()}"): return
    x, y, width, height = start = rect(film); check(x >= 0 and y >= 0 and x + width <= W and y + height <= HH, f"it opens whole on the screen: {start}")
    check(not named("viewer"), "the viewer is closed then"); check(above(film), "it stands over other windows"); moves(plays(film), "the film plays in it")
    def half(): shot("05-half-way"); return rect(film), plays(film, .4)
    seen = drag(x + 60, y + 60, x - 140, y - 60, half); end = rect(film); shot("06-dragged"); say(f"opened at {start}, half way {seen[0]}, let go at {end}")
    check(abs(end[0] - x + 200) <= 2 and abs(end[1] - y + 120) <= 2, "the mouse carried it 200 left and 120 up"); check(end[2:] == start[2:], "its size is the same after that")
    check(seen[0][:2] not in (start[:2], end[:2]), "it followed the mouse on the way"); moves(seen[1], "the film plays while it is carried"); moves(plays(film), "the film plays after that")
    x, y, width, height = rect(film); drag(x + width - 3, y + height - 3, x + width - 83, y + height - 48); smaller = rect(film); shot("07-smaller")
    check(smaller[:2] == (x, y) and smaller[2] < width - 40, f"its corner makes it smaller: {(x, y, width, height)} -> {smaller}")
    left, top, *_ = rect(main); click(left + 200, top + 15); time.sleep(1); shot("08-main-clicked")
    check(u.GetForegroundWindow() == main and bool(named("film")) and above(film), f"a click on the main window leaves it on top: {look()}"); moves(plays(film), "the film plays behind the main window's focus")
    x, y, width, height = rect(film); move(x + 20, y + height // 2 + 30); time.sleep(.8); click(x + width // 2, y + height // 2); time.sleep(1.5); shot("09-paused"); moves(not plays(film), "a click in its middle stops the film")
    click(x + width // 2, y + height // 2); time.sleep(1.5); moves(plays(film), "one more click plays it again")
    move(x + 60, y + 60); time.sleep(.8); click(x + 46, y + 17); viewer = until("viewer"); time.sleep(3); shot("10-back")
    check(bool(viewer) and not named("film"), f"its button gives the film back to the viewer: {look()}")
    film = small("11-viewer-again"); time.sleep(2)
    if not check(bool(film), f"it opens once more: {look()}"): return
    moves(plays(film), "the film plays there again"); x, y, *_ = rect(film); move(x + 60, y + 60); time.sleep(.8); shot("12-before-cross"); click(x + 17, y + 17); time.sleep(2.5); shot("13-closed")
    check(not named("film") and not named("viewer") and bool(named("main")) and app.poll() is None, f"the cross closes it, the main window stays: {look()}, exit {app.poll()}")


say(f"screen {W}x{HH}, the helper that reads films is {'here' if FILM else 'NOT here'}"); root = out.parent / "live-root"; root.mkdir(parents=True, exist_ok=True)
with open(out / "program.txt", "wb") as log:
    app = subprocess.Popen([str(folder / "Telegram.exe"), "--root", str(root / "data"), "--sample", str(seed), "--open", "chat.screen", "--peer", "7770002", "--day", "--size", "900x640"], cwd=folder, stdin=subprocess.DEVNULL, stdout=log, stderr=log)
try: steps()
finally:
    ended = app.poll(); say(f"at the end: {look() if ended is None else f'the program ended with {ended}'}")
    if ended is None: app.kill()
    time.sleep(2); print((out / "program.txt").read_text("utf-8", "replace")[-4000:]); say(f"**{len(bad)} not as expected**")
sys.exit(bool(bad))
