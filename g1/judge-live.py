"""Reads the logs of live.sh and prints one PASS or FAIL line per part of checks 10 and 12. Exit 0 only if all pass."""
import os, re, struct, sys
from pathlib import Path

out = Path(sys.argv[1]); good = True

def say(ok, what):
    global good
    good &= bool(ok); print("PASS" if ok else "FAIL", what)

def events(name):
    for line in (out / name).read_text().splitlines():
        fields = dict(part.split("=", 1) for part in line.split() if "=" in part)
        if "event" in fields: yield fields

def shown(name): return [e for e in events(name) if e["event"] == "frame_shown"]

first, second = shown("window-1.log"), shown("window-2.log")
numbers = [int(e["frame"]) for e in first]
say(len(first) == 600 and all(b == a + 1 for a, b in zip(numbers, numbers[1:])), f"G1.10 {len(first)} of 600 live cube frames shown, in order")
say(all(e["hash_ok"] == "1" for e in first), "G1.10 every payload hash matches")
say(first and all(e["readback"] in ("ok", "1") for e in first), "G1.10 every drawn window read back pixel by pixel: none torn")

# The picture itself: the window's frame 37 against the separate reference's tick 37.
raw = (out / "reference-37.ppm").read_bytes(); pixels = raw[len(b"P6\n640 360\n255\n"):]
bmp = (out / "frame-37.bmp").read_bytes()
start, = struct.unpack_from("<I", bmp, 10); width, height, _, bits = struct.unpack_from("<iiHH", bmp, 18)
step = bits // 8; row = (width * step + 3) // 4 * 4; rows = abs(height)
scale = min(width // 640, rows // 360); left, top = (width - 640 * scale) // 2, (rows - 360 * scale) // 2
wrong = 0
for y in range(360):
    for x in range(640):
        line = top + y * scale + scale // 2
        at = start + (line if height < 0 else rows - 1 - line) * row + (left + x * scale + scale // 2) * step
        b, g, r = bmp[at:at + 3]; i = (y * 640 + x) * 3
        wrong += (r, g, b) != tuple(pixels[i:i + 3])
say(wrong == 0, f"G1.10 the window's frame 37 against the separate reference: {wrong} of 230,400 pixels differ")

sent = [e for e in events("window-1.log") if e["event"] == "input_sent" and e["kind"] in ("1", "key")]
game = (out / "game.log").read_text().splitlines()
keys = [line for line in game if re.search(r"window: key code=", line)]
say(len(sent) == 2 and [int(e["frame"]) for e in sent][0] == 200, f"G1.12 the window sent key press and release: {[(e['frame'], e['value']) for e in sent]}")
def field(line, name):
    found = re.search(rf"\b{name}=(-?\d+)", line); return int(found[1]) if found else None
got = [(field(line, "frame"), field(line, "value"), field(line, "sequence")) for line in keys]
say(got == [(int(e["frame"]), int(e["value"]), int(e["seq"])) for e in sent] and len(got) == 2, f"G1.12 the game got each once, with its frame number: {got}")
say(len(second) == 60 and numbers and int(second[0]["frame"]) > numbers[-1], f"G1.12 a new window goes on at frame {second[0]['frame'] if second else None}, after {numbers[-1] if numbers else None}")
say(os.environ["ALIVE"] == "1", "G1.12 the same game process ran all the time")
sys.exit(0 if good else 1)
