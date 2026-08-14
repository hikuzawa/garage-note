import json, base64, re, sys

path, out = sys.argv[1], sys.argv[2]
with open(path, encoding="utf-8") as f:
    data = json.load(f)
text = data[0]["text"]
try:
    text = json.loads(text)
except Exception:
    pass
m = re.search(r'base64,(.*)', text)
b64 = m.group(1) if m else text
png_bytes = base64.b64decode(b64)
with open(out, "wb") as f:
    f.write(png_bytes)
print("wrote", len(png_bytes), "bytes to", out)
