"""Full frames at event boundaries, plus all 512 phases and blanking tests."""
import sys
from pathlib import Path
root = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(root / "test"))
from arcade_model import pixel

(root / "build").mkdir(exist_ok=True)
count = 0
with (root / "build/scene_vectors.hex").open("w") as out:
    def emit(x,y,f,active=True):
        global count
        # The top-level VGA timing generator supplies this visibility signal.
        active = active and x < 640 and y < 480
        expected = pixel(x,y,f,active)
        vector = (int(active)<<35) | (x<<25) | (y<<15) | (f<<6) | expected
        out.write(f"{vector:09x}\n")
        count += 1
    for f in (0, 16, 28, 29, 44, 63, 128, 256, 511):
        for y in range(480):
            for x in range(640):
                emit(x,y,f)
    for f in range(512):
        for y in range(0,525,17):
            for x in range(0,800,19):
                emit(x,y,f)
        for x,y in ((0,0),(639,479),(640,0),(0,480),(799,524)):
            emit(x,y,f,False)
print(f"Generated {count:,} independent reference samples")
