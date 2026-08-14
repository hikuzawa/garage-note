from pathlib import Path
from PIL import Image

TARGET = (1320, 2868)

src_dir = Path(r"C:\dev\garage-note\store_assets\raw")
out_dir = Path(r"C:\dev\garage-note\store_assets\6.9-inch")
out_dir.mkdir(parents=True, exist_ok=True)

for f in sorted(src_dir.glob("*.png")):
    img = Image.open(f).convert("RGB")
    resized = img.resize(TARGET, Image.LANCZOS)
    out = out_dir / f.name
    resized.save(out, "PNG")
    print(f.name, img.size, "->", resized.size)
