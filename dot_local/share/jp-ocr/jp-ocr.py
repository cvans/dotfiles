import io
import re
import sys
from math import cos, sin
from pathlib import Path

from loguru import logger
from PIL import Image

if not (Path.home() / ".config/screen_ai/resources").is_dir():
    sys.exit("Screen AI model missing: run `mise install`")

from owocr.ocr import ChromeScreenAI

logger.remove()
KANA = re.compile(r"[\u3040-\u30ff\s]+")


class Line:
    def __init__(self, line, w, h):
        box = line.bounding_box
        self.text = line.text
        self.vertical = line.writing_direction == "TOP_TO_BOTTOM"
        self.x, self.y = box.center_x * w, box.center_y * h
        a = box.rotation_z or 0
        bw, bh = box.width * w, box.height * h
        aw = abs(bw * cos(a)) + abs(bh * sin(a))
        ah = abs(bw * sin(a)) + abs(bh * cos(a))
        self.thickness = aw if self.vertical else ah


def drop_furigana(lines):
    body = [l.thickness for l in lines if not KANA.fullmatch(l.text)]
    if not body:
        return lines
    limit = 0.65 * sorted(body)[len(body) // 2]
    return [l for l in lines if not (KANA.fullmatch(l.text) and l.thickness < limit)]


def order_columns(lines):
    """Right to left, then top to bottom within a column."""
    columns = []
    for l in sorted(lines, key=lambda l: -l.x):
        if columns and columns[-1][0].x - l.x < 0.5 * columns[-1][0].thickness:
            columns[-1].append(l)
        else:
            columns.append([l])
    return ["".join(l.text for l in sorted(c, key=lambda l: l.y)) for c in columns]


image = Image.open(io.BytesIO(sys.stdin.buffer.read())).convert("RGB")
if max(image.size) < 2000:
    image = image.resize((image.width * 2, image.height * 2), Image.Resampling.LANCZOS)

ok, result = ChromeScreenAI()(image)
if not ok:
    sys.exit(str(result))

lines = [Line(l, *image.size) for p in result.paragraphs for l in p.lines]
lines = drop_furigana(lines)
if sum(l.vertical for l in lines) * 2 > len(lines):
    print("\n".join(order_columns(lines)))
else:
    print("\n".join(l.text for l in lines))
