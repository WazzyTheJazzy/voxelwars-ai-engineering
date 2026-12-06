"""Contact sheet of all fish previews (system python3 + PIL)."""
import os, json, sys
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
FISH = os.path.dirname(HERE)
PREV = os.path.join(FISH, 'preview')
man = json.load(open(os.path.join(FISH, 'manifest.json')))
names = [e['name'] for e in man if os.path.exists(os.path.join(PREV, e['name'] + '.png'))]
tiers = {e['name']: e.get('tier', '') for e in man}
tris = {e['name']: e.get('tris', 0) for e in man}
cols = 5
cell = 300
lab = 36
rows = (len(names) + cols - 1) // cols
sheet = Image.new('RGB', (cols * cell, rows * (cell + lab)), (40, 42, 48))
d = ImageDraw.Draw(sheet)
try:
    font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
    small = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 12)
except Exception:
    font = small = ImageFont.load_default()
for i, n in enumerate(names):
    im = Image.open(os.path.join(PREV, n + '.png')).convert('RGB').resize((cell, cell), Image.LANCZOS)
    x, y = (i % cols) * cell, (i // cols) * (cell + lab)
    sheet.paste(im, (x, y))
    d.text((x + 6, y + cell + 2), n.replace('Fish_', ''), fill=(255, 255, 255), font=font)
    d.text((x + 6, y + cell + 19), '%s  %d tris' % (tiers[n], tris[n]), fill=(190, 190, 200), font=small)
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(PREV, '_sheet.png')
sheet.save(out)
print('sheet', out, len(names))
