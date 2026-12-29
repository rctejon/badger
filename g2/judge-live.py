"""Reads the logs of live.sh and prints one PASS or FAIL line per part of check 11. Exit 0 only if all pass."""
import struct, sys
from pathlib import Path

out = Path(sys.argv[1]); good = True

def say(ok, what):
    global good
    good &= bool(ok); print("PASS" if ok else "FAIL", what)

shown = []
for line in (out / "window.log").read_text().splitlines():
    fields = dict(part.split("=", 1) for part in line.split() if "=" in part)
    if fields.get("event") == "frame_shown": shown.append(fields)
numbers = [int(e["frame"]) for e in shown]
say(len(shown) == 600 and all(b == a + 1 for a, b in zip(numbers, numbers[1:])), f"G2.11 {len(shown)} of 600 swarm frames shown, in order")
say(shown and all(e["hash_ok"] == "1" for e in shown), "G2.11 every payload hash matches")
say(shown and all(e["readback"] in ("ok", "1") for e in shown), "G2.11 every drawn window read back pixel by pixel: none torn")

# The picture itself: the window's frame 300 against the separate reference's tick 300.
raw = (out / "reference-300.ppm").read_bytes(); head = b"P6\n640 360\n255\n"; pixels = raw[len(head):]
say(raw.startswith(head) and len(pixels) == 640 * 360 * 3, "G2.11 the reference's picture is there")
bmp = (out / "frame-300.bmp").read_bytes()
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
say(wrong == 0, f"G2.11 the window's frame 300 against the separate reference: {wrong} of 230,400 pixels differ")
sys.exit(0 if good else 1)
