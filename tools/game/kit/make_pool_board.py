#!/usr/bin/env python3
"""Build the Slice 12 pool-table review page for Aiden (asks 66-71).

Every number comes from the accepted spec (reports/v1/roblox-architect-slice12-loot.md); today's pools come from
the mirrored MetaConfig. Pictures are existing art only:
  - item icons: 64 px cells cropped from art/icons/atlas-v6.png (icons-v6.json);
  - effect cards: frame 0 of the Card emitter's frozen texture (art/kit/fx/soft/), tinted with that emitter's first
    colour, as CosFx.CardImage does; a trail's card is the left square of its texture (world/43f_file_fx.luau);
  - the 8 Mythic and Legendary hosts: one frame of each approved board's loop strip.

Writes reports/v1/wardrobe-art/s12-pool-board/index.html and img/. Check it with tools/kit/check_pool_board.py.
Run from anywhere: python tools/kit/make_pool_board.py
"""
from __future__ import annotations

import html
import json
import re
from fractions import Fraction
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]  # T-Interactive/games/voxelwars
SPEC = ROOT / "reports/v1/roblox-architect-slice12-loot.md"
META = ROOT / "src-mirror/ReplicatedStorage/Shared/MetaConfig.luau"
ATLAS = ROOT / "art/icons/atlas-v6.png"
ICONS = ROOT / "art/icons/icons-v6.json"
FX_SOFT = ROOT / "art/kit/fx/soft"
FX_CHUNK = ROOT / "world/43f_file_fx.luau"
BOARDS = ROOT / "reports/v1/wardrobe-art"
OUT = BOARDS / "s12-pool-board"
IMG = OUT / "img"

RARITIES = ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"]
SLOT_NAMES = {
    "Head": "Head", "NameColor": "Name Color", "Title": "Title", "Frame": "Frame", "KillMessage": "Kill Message",
    "DropTrail": "Drop Trail", "Cape": "Cape", "KillFx": "Kill Effect", "Aura": "Aura", "WinFx": "Win Effect",
}
# The spec's two changes (P table rule 2): these 6 wear rows sit in both chests.
CHANGE_UNCOMMON = ["Head_Nightcap", "Head_BoleteCap", "Cape_PlaidCloak"]
CHANGE_EPIC = ["Head_StargazerHat", "Head_AntlerCrown", "Cape_Frost"]
# Items that carry their own worn effect (art/kit/fx/frozen.json, mythic and legendary tiers) -> board still.
HOSTS = [
    ("Head_FlameHalo", "mythic-board/img/mythic-Mythic_FlameHalo-loop.jpg"),
    ("Head_PrismHalo", "mythic-board/img/mythic-Mythic_PrismHalo-loop.jpg"),
    ("Cape_Starfall", "mythic-board/img/mythic-Mythic_Starfall-loop.jpg"),
    ("Cape_Void", "mythic-board/img/mythic-Mythic_Void-loop.jpg"),
    ("Head_Crown", "legendary-board/img/legendary-Legendary_Crown-loop.jpg"),
    ("Head_EmberLanternCrown", "legendary-board/img/legendary-Legendary_EmberLantern-loop.jpg"),
    ("Cape_Phoenix", "legendary-board/img/legendary-Legendary_Phoenix-loop.jpg"),
    ("Cape_Thunder", "legendary-board/img/legendary-Legendary_Thunder-loop.jpg"),
]
HOST_FRAME = 2  # the loop strip's third still (0.8 s)


def esc(s: str) -> str:
    return html.escape(s, quote=True)


# ─── spec ──────────────────────────────────────────────────────────────────────

def table_rows(lines: list[str]) -> list[list[str]]:
    rows = []
    for ln in lines:
        if not ln.startswith("|"):
            continue
        cells = [c.strip() for c in ln.strip().strip("|").split("|")]
        rows.append(cells)
    return rows


def parse_spec() -> dict:
    text = SPEC.read_text(encoding="utf-8")
    lines = text.split("\n")

    def section(start: str, stop: str) -> list[str]:
        i = next(k for k, l in enumerate(lines) if l.startswith(start))
        j = next(k for k in range(i + 1, len(lines)) if lines[k].startswith(stop))
        return lines[i:j]

    chests = {}
    for chest, start, stop in (("Wood", "**Wood Chest, 43 items", "**Gem Chest"), ("Gem", "**Gem Chest, 53 items", "- **Counts:**")):
        items = []
        for c in table_rows(section(start, stop)):
            if c[0] in ("Id",) or c[0].startswith("---") or c[0].startswith("**"):
                continue
            items.append({"id": c[0], "name": c[1], "slot": c[2], "rarity": c[3], "weight": c[4],
                          "per": c[5], "status": c[6]})
        chests[chest] = items

    summary = {}
    for c in table_rows(section("| Chest | Tier |", "The boards' proposals")):
        if c[0] in ("Chest",) or c[0].startswith("---"):
            continue
        summary[(c[0], c[1])] = {"weight": c[2], "today_n": int(c[3]), "today_each": c[4], "n": int(c[5]), "each": c[6]}

    ws = {}
    for c in table_rows(section("| Currency | Common |", "**Index after Slice 12**")):
        if c[0] == "Currency" or c[0].startswith("---"):
            continue
        cur = "Gold" if c[0].startswith("Gold") else "Gems"
        ws[cur] = {r: (None if v.strip() == "-" else int(re.match(r"[\d,]+", v).group(0).replace(",", "")))
                   for r, v in zip(RARITIES, c[1:7])}

    idx_rows = table_rows(section("| Page | Classes |", "- The new pages pay"))
    pages = idx_rows[0][1:]
    entries = idx_rows[2][1:]
    index = {}
    for p, v in zip(pages, entries):
        index[p] = int(re.match(r"\d+", v).group(0))
    m = re.search(r"IndexEntries: All (\d+), ([\d / ]+) \|", text)
    today_index = {"All": int(m.group(1))}
    for p, v in zip(["Classes", "Head", "Name Color", "Title", "Frame", "Kill Message", "Drop Trail", "Cape"],
                    [int(x) for x in m.group(2).split("/")]):
        today_index[p] = v

    refunds = {}
    m = re.search(r"Wood: C (\d+) / U (\d+) / R (\d+) / E (\d+) Gold", text)
    refunds["Wood"] = dict(zip(["Common", "Uncommon", "Rare", "Epic"], map(int, m.groups())))
    m = re.search(r"Gem: U (\d+) / R (\d+) / E (\d+) / L (\d+) / M (\d+) Gems", text)
    refunds["Gem"] = dict(zip(["Uncommon", "Rare", "Epic", "Legendary", "Mythic"], map(int, m.groups())))

    return {"chests": chests, "summary": summary, "workshop": ws, "index": index, "today_index": today_index,
            "refunds": refunds}


def live_pools() -> dict[str, dict[str, list[str]]]:
    t = META.read_text(encoding="utf-8")
    body = t[t.index("local W, G, WG ="):]
    ids = [(m.start(), m.group(1)) for m in re.finditer(r'\bId = "([A-Za-z_]+)"', body)]
    pools: dict[str, dict[str, list[str]]] = {"Wood": {}, "Gem": {}}
    for k, (pos, id_) in enumerate(ids):
        seg = body[pos:ids[k + 1][0] if k + 1 < len(ids) else len(body)]
        r = re.search(r'Rarity = "(\w+)"', seg)
        c = re.search(r"Crates = (WG|W|G|NONE)\b", seg)
        if r and c and c.group(1) != "NONE":
            for ch in {"W": ["Wood"], "G": ["Gem"], "WG": ["Wood", "Gem"]}[c.group(1)]:
                pools[ch].setdefault(r.group(1), []).append(id_)
    return pools


# ─── pictures ──────────────────────────────────────────────────────────────────

def card_emitters() -> dict[str, dict]:
    """Row id -> the Card emitter (texture, colour, book) or trail texture, read from the template chunk."""
    out: dict[str, dict] = {}
    key = None
    for ln in FX_CHUNK.read_text(encoding="utf-8").split("\n"):
        m = re.search(r'H = "Key=\S+ Slot=(\S+) Source=(\S+)', ln)
        if m:
            slot, src = m.groups()
            if slot not in ("KillFx", "WinFx", "Aura", "DropTrail"):
                key = None  # an item effect (ItemFx): not a chest row
                continue
            prefix ={"KillFx": "KillFx_", "WinFx": "WinFx_", "Aura": "Aura_", "DropTrail": "Trail_"}[slot]
            key = prefix + src.split("_", 1)[1]
            if slot == "DropTrail":
                out[key] = {"kind": "trail", "texture": src}
            continue
        if key and "Card=true" in ln and key not in out:
            tex = re.search(r"T=(\S+)", ln).group(1)
            col = re.search(r"Color=(#[0-9A-Fa-f]{6})", ln)
            book = re.search(r"Book=(\S+)", ln)
            out[key] = {"kind": "book", "texture": tex, "color": col.group(1) if col else "#FFFFFF",
                        "book": book.group(1) if book else "Grid4x4"}
    return out


def tint(im: Image.Image, hexcol: str) -> Image.Image:
    r, g, b = (int(hexcol[i:i + 2], 16) for i in (1, 3, 5))
    ch = im.split()
    return Image.merge("RGBA", (ch[0].point(lambda v: v * r // 255), ch[1].point(lambda v: v * g // 255),
                                ch[2].point(lambda v: v * b // 255), ch[3]))


def make_images(items: list[dict]) -> dict[str, dict]:
    IMG.mkdir(parents=True, exist_ok=True)
    for f in IMG.glob("*"):
        f.unlink()
    atlas = Image.open(ATLAS).convert("RGBA")
    icons = json.loads(ICONS.read_text(encoding="utf-8"))["icons"]
    cards = card_emitters()
    pics: dict[str, dict] = {}
    for it in items:
        iid = it["id"]
        if iid in pics:
            continue
        key = "Cos_" + iid
        if key in icons:
            a = icons[key]["atlas"]
            atlas.crop((a["x"], a["y"], a["x"] + a["w"], a["y"] + a["h"])).save(IMG / f"{iid}.png", optimize=True)
            pics[iid] = {"src": f"img/{iid}.png", "from": "atlas-v6"}
            continue
        c = cards[iid]
        if c["kind"] == "trail":
            tex = Image.open(FX_SOFT / "trails" / f"{c['texture']}.png").convert("RGBA")
            cell = tex.crop((0, 0, tex.height, tex.height))
            how = "trail texture, left square"
        else:
            tex = Image.open(FX_SOFT / "flipbooks" / f"{c['texture']}.png").convert("RGBA")
            grid = {"Grid4x4": 4, "None": 1}[c["book"]]
            cell = tex.crop((0, 0, tex.width // grid, tex.height // grid))
            cell = tint(cell, c["color"])
            how = f"{c['texture']} frame 0, tint {c['color']}"
        cell.resize((96, 96), Image.LANCZOS).save(IMG / f"{iid}.png", optimize=True)
        pics[iid] = {"src": f"img/{iid}.png", "from": how}
    for iid, rel in HOSTS:
        strip = Image.open(BOARDS / rel).convert("RGB")
        w = strip.width // 6
        frame = strip.crop((HOST_FRAME * w, 0, (HOST_FRAME + 1) * w, 300))
        frame.resize((270, 200), Image.LANCZOS).save(IMG / f"host-{iid}.jpg", quality=80, optimize=True)
    return pics


# ─── page ──────────────────────────────────────────────────────────────────────

CSS = r"""
/* Layout: one reading column (max 940 px); decisions first as a 2-up card grid, then each chest as a tier summary
   and an item table that fits 375 px without sideways scroll; wide tables scroll in their own boxes. */
:root{
  --bg:#eceef1; --panel:#ffffff; --ink:#1b1f27; --muted:#5a6370; --line:#d5dae1; --soft:#f4f5f7;
  --plate:#2a2f37; --plate-line:#3a414c;
  --wood:#8a5226; --wood-soft:#f4e8dc; --gem:#136c7a; --gem-soft:#ddeff2;
  --change:#9a5800; --change-soft:#fdf0dc; --new:#136c7a; --bar-today:#b9c0ca;
  --r-common:#767b82; --r-uncommon:#3b8a2c; --r-rare:#2a70c4; --r-epic:#8746cf; --r-legendary:#a96a06; --r-mythic:#cc2f66;
  --f-display:"Luckiest Guy","Fredoka","Trebuchet MS",system-ui,sans-serif;
  --f-head:"Fredoka","Trebuchet MS",system-ui,sans-serif;
  --f-body:"Nunito Sans","Segoe UI",system-ui,-apple-system,sans-serif;
  --f-num:"JetBrains Mono",ui-monospace,"Cascadia Mono",Consolas,monospace;
}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){
  --bg:#121519; --panel:#1b1f25; --ink:#e7eaef; --muted:#9ba4b1; --line:#2e343d; --soft:#161a1f;
  --plate:#0e1114; --plate-line:#2a3038;
  --wood:#dc9f63; --wood-soft:#2a2019; --gem:#5ac8d9; --gem-soft:#13272b;
  --change:#f2a948; --change-soft:#2b2214; --new:#5ac8d9; --bar-today:#3c434d;
  --r-common:#b8b8b8; --r-uncommon:#7fdc6a; --r-rare:#5aa9ff; --r-epic:#c07bff; --r-legendary:#ffb02e; --r-mythic:#ff5a8a;
  color-scheme:dark}}
:root[data-theme="dark"]{
  --bg:#121519; --panel:#1b1f25; --ink:#e7eaef; --muted:#9ba4b1; --line:#2e343d; --soft:#161a1f;
  --plate:#0e1114; --plate-line:#2a3038;
  --wood:#dc9f63; --wood-soft:#2a2019; --gem:#5ac8d9; --gem-soft:#13272b;
  --change:#f2a948; --change-soft:#2b2214; --new:#5ac8d9; --bar-today:#3c434d;
  --r-common:#b8b8b8; --r-uncommon:#7fdc6a; --r-rare:#5aa9ff; --r-epic:#c07bff; --r-legendary:#ffb02e; --r-mythic:#ff5a8a;
  color-scheme:dark}
*{box-sizing:border-box}
body{background:var(--bg);color:var(--ink);font-family:var(--f-body);font-size:15px;line-height:1.55}
.wrap{max-width:940px;margin:0 auto;padding-left:max(16px, env(safe-area-inset-left, 0px));
  padding-right:max(16px, env(safe-area-inset-right, 0px));padding-block:28px 56px;display:grid;gap:40px}
.wrap > *{min-width:0}
h1,h2,h3{text-wrap:balance;margin:0}
h1{font-family:var(--f-display);font-weight:400;font-size:clamp(2.1rem,7vw,3.1rem);line-height:1;letter-spacing:.01em}
h2{font-family:var(--f-head);font-weight:600;font-size:1.45rem;line-height:1.2}
h3{font-family:var(--f-head);font-weight:600;font-size:1.12rem;line-height:1.25}
p{margin:0}
a{color:var(--gem)}
a:focus-visible{outline:2px solid var(--gem);outline-offset:2px;border-radius:4px}
.eyebrow{font-size:.78rem;letter-spacing:.08em;text-transform:uppercase;color:var(--muted);font-weight:700}
.top{display:grid;gap:14px}
.lede{max-width:66ch;font-size:1.02rem}
.facts{display:flex;flex-wrap:wrap;gap:8px}
.fact{display:flex;align-items:baseline;gap:6px;background:var(--panel);border:1px solid var(--line);border-radius:10px;
  padding:7px 11px;font-size:.88rem}
.fact b{font-family:var(--f-num);font-weight:700;font-variant-numeric:tabular-nums}
.fact.wood b{color:var(--wood)} .fact.gem b{color:var(--gem)}
.jump{display:flex;flex-wrap:wrap;gap:8px;font-size:.88rem}
.jump a{padding:6px 12px;border:1px solid var(--line);border-radius:999px;text-decoration:none;color:var(--ink);
  background:var(--panel)}
.jump a:hover{border-color:var(--gem)}
section{display:grid;gap:16px}
.sec-head{display:grid;gap:6px}
.sec-head p{color:var(--muted);max-width:66ch}
.asks{display:grid;gap:14px;grid-template-columns:1fr}
@media (min-width:760px){.asks{grid-template-columns:1fr 1fr}}
.ask{background:var(--panel);border:1px solid var(--line);border-radius:14px;padding:16px;display:grid;gap:12px;
  align-content:start}
.ask header{display:flex;gap:12px;align-items:baseline}
.ask .no{font-family:var(--f-num);font-weight:700;font-size:.8rem;color:var(--muted);white-space:nowrap}
.ask dl{margin:0;display:grid;gap:10px}
.ask dl > div{display:grid;gap:2px}
.ask dt{font-size:.74rem;letter-spacing:.08em;text-transform:uppercase;font-weight:700;color:var(--muted)}
.ask dt.pro{color:var(--gem)}
.ask dd{margin:0}
.ask .see{font-size:.86rem}
.chest-head{display:flex;flex-wrap:wrap;align-items:center;gap:10px 16px}
.chest-head h2{font-family:var(--f-display);font-weight:400;font-size:2rem;letter-spacing:.01em}
#wood .chest-head h2{color:var(--wood)} #gem .chest-head h2{color:var(--gem)}
.chips{display:flex;flex-wrap:wrap;gap:6px}
.chip{font-size:.8rem;padding:3px 9px;border-radius:999px;background:var(--panel);border:1px solid var(--line);
  white-space:nowrap}
.note{font-size:.88rem;color:var(--muted);max-width:70ch}
.scroll{overflow-x:auto;-webkit-overflow-scrolling:touch;border:1px solid var(--line);border-radius:12px;
  background:var(--panel)}
table{border-collapse:collapse;width:100%}
th,td{padding:8px 10px;text-align:left;vertical-align:middle}
thead th{font-size:.74rem;letter-spacing:.07em;text-transform:uppercase;color:var(--muted);font-weight:700;
  border-bottom:1px solid var(--line);white-space:nowrap}
.num,.pct{font-family:var(--f-num);font-variant-numeric:tabular-nums;font-size:.8rem;text-align:right;white-space:nowrap}
thead th.num{font-family:var(--f-body);font-size:.74rem}
thead th small{font-size:.7rem}
.sum thead th,.ws thead th,.idx thead th{white-space:normal}
.sum td:first-child > span{display:block}
.sub{font-size:.76rem;color:var(--muted)}
.sub .w,.sub .rf{font-family:var(--f-num);font-variant-numeric:tabular-nums;color:var(--ink)}
.k-t,.k-n{text-transform:none;letter-spacing:0;font-weight:700;padding:0 5px;border-radius:4px}
.k-t{background:var(--bar-today);color:var(--ink)} .k-n{background:var(--cc);color:var(--panel)}
.sum td,.sum th{border-bottom:1px solid var(--line)}
.sum tr:last-child td{border-bottom:0}
.rname{font-weight:700;white-space:nowrap}
.rname::before{content:"";display:inline-block;width:10px;height:10px;border-radius:3px;margin-right:7px;
  background:var(--rc);vertical-align:0}
.bars{display:grid;gap:4px;min-width:118px}
.bar{display:grid;grid-template-columns:1fr 4.9rem;align-items:center;gap:8px;font-family:var(--f-num);
  font-variant-numeric:tabular-nums;font-size:.8rem}
.bar i{display:block;height:8px;border-radius:4px;background:linear-gradient(90deg,var(--bc) var(--w),transparent var(--w));
  background-color:var(--soft)}
.bar.t{--bc:var(--bar-today);color:var(--muted)} .bar.n{--bc:var(--cc);font-weight:700}
.bar span{text-align:right}
#wood{--cc:var(--wood)} #gem{--cc:var(--gem)}
.r-Common{--rc:var(--r-common)} .r-Uncommon{--rc:var(--r-uncommon)} .r-Rare{--rc:var(--r-rare)}
.r-Epic{--rc:var(--r-epic)} .r-Legendary{--rc:var(--r-legendary)} .r-Mythic{--rc:var(--r-mythic)}
.pool{table-layout:fixed}
.pool col.c-t{width:4.9rem} .pool col.c-n{width:5.1rem}
.pool td,.pool th{padding:8px 6px}
.pool td:first-child,.pool th:first-child{padding-left:10px}
.pool td:last-child,.pool th:last-child{padding-right:10px}
.pool td{border-bottom:1px solid var(--line)}
.pool thead th:nth-child(n+2){text-align:right}
.tierhead th,.tierhead td{background:color-mix(in srgb,var(--rc) 13%,var(--panel));border-bottom:1px solid var(--line);
  border-top:2px solid var(--rc)}
.tierhead th{font-family:var(--f-head);font-weight:600;font-size:1rem;text-transform:none;letter-spacing:0;color:var(--ink)}
.tierhead th small{display:block;font-family:var(--f-body);font-size:.8rem;font-weight:600;color:var(--muted)}
.tierhead .pct small{display:block;font-family:var(--f-body);font-size:.68rem;color:var(--muted);font-weight:600}
.it{display:flex;gap:10px;align-items:center;min-width:0}
.thumb{flex:none;width:46px;height:46px;border-radius:9px;background:var(--plate);border:1px solid var(--plate-line);
  border-bottom:3px solid var(--rc);display:grid;place-items:center;overflow:hidden}
.thumb img{width:40px;height:40px;object-fit:contain;display:block}
.it .txt{min-width:0;display:grid;gap:1px}
.it .nm{font-weight:700;line-height:1.25;overflow-wrap:break-word}
.it .meta{font-size:.78rem;color:var(--muted)}
.tags{display:flex;flex-wrap:wrap;gap:4px;margin-top:3px}
.tag{font-style:normal;font-size:.68rem;font-weight:700;letter-spacing:.03em;padding:1px 6px;border-radius:5px;
  border:1px solid var(--line);color:var(--muted);white-space:nowrap}
.tag.new{background:var(--new);border-color:var(--new);color:var(--panel)}
.tag.chg{border-color:var(--change);color:var(--change)}
.tag.glow{border-color:var(--r-legendary);color:var(--r-legendary)}
tr.chg td{background:var(--change-soft)}
.pct.today{color:var(--muted)}
.pct.newp{font-weight:700}
.dash{color:var(--muted)}
.pool tfoot td{font-weight:700;border-bottom:0;background:var(--soft)}
.pool tfoot td.lbl{font-family:var(--f-head);font-weight:600}
.legend{display:flex;flex-wrap:wrap;gap:6px 14px;font-size:.8rem;color:var(--muted);align-items:center}
.legend span{display:inline-flex;gap:6px;align-items:center}
.hosts{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px}
@media (min-width:640px){.hosts{grid-template-columns:repeat(4,minmax(0,1fr))}}
.hosts figure{margin:0;background:var(--panel);border:1px solid var(--line);border-radius:12px;overflow:hidden}
.hosts img{display:block;width:100%;height:auto;aspect-ratio:27/20;object-fit:cover;max-width:100%}
.hosts figcaption{padding:7px 10px;font-size:.82rem;display:grid}
.hosts figcaption b{font-weight:700}
.hosts figcaption span{color:var(--muted);font-size:.76rem}
.ws td,.ws th{border-bottom:1px solid var(--line)}
.ws th:nth-child(n+2){text-align:right}
.ws .cnt{display:block;color:var(--muted);font-size:.74rem}
.ws thead small,.idx thead small{display:block;font-weight:600;letter-spacing:0;text-transform:none}
.ws tfoot td{font-weight:700;border-bottom:0;background:var(--soft)}
.idx td,.idx th,.ws td,.ws th{padding:8px 7px}
.idx td:first-child,.idx th:first-child,.ws td:first-child,.ws th:first-child{padding-left:10px}
.ws tfoot td.num{white-space:normal}
.idx td,.idx th{border-bottom:1px solid var(--line)}
.idx td.num,.idx th.num{text-align:right}
.idx td:first-child .tag{margin-left:6px}
.idx tr.grow td.num b{color:var(--gem)}
.idx tr.alt td{color:var(--muted);font-style:italic;background:var(--soft)}
.idx tfoot td{font-weight:700;border-bottom:0;background:var(--soft)}
.answer{background:var(--panel);border:1px solid var(--line);border-radius:14px;padding:18px;display:grid;gap:8px}
.answer code{font-family:var(--f-num);font-size:.86rem;background:var(--soft);border:1px solid var(--line);
  border-radius:6px;padding:2px 6px;overflow-wrap:anywhere}
footer{font-size:.8rem;color:var(--muted);display:grid;gap:6px}
footer p{max-width:80ch}
@media (prefers-reduced-motion:reduce){*{scroll-behavior:auto}}
html{scroll-behavior:smooth}
"""


def pct4(v: Fraction | str) -> str:
    if isinstance(v, str):
        return v + "%"
    return f"{float(v):.4f}%"


def fmt_int(n: int) -> str:
    return f"{n:,}"


def build() -> None:
    spec = parse_spec()
    live = live_pools()
    chests = spec["chests"]
    allitems = chests["Wood"] + chests["Gem"]
    pics = make_images(allitems)
    in_wood = {i["id"] for i in chests["Wood"]}
    in_gem = {i["id"] for i in chests["Gem"]}
    live_ids = {c: {i for ids in live[c].values() for i in ids} for c in live}
    glow = {iid for iid, _ in HOSTS}
    names = {i["id"]: i["name"] for i in allitems}

    def item_row(chest: str, it: dict) -> str:
        iid = it["id"]
        other = "Gem" if chest == "Wood" else "Wood"
        existing = iid in live_ids[chest]
        weight = Fraction(it["weight"])
        n = len([x for x in chests[chest] if x["rarity"] == it["rarity"]])
        assert pct4(it["per"]) == pct4(weight / n), (iid, it["per"])
        tags = ['<i class="tag old">Existing</i>' if existing else '<i class="tag new">New</i>']
        if "Slice 11 look" in it["status"]:
            tags.append('<i class="tag">New look</i>')
        both = iid in (in_gem if chest == "Wood" else in_wood)
        chg = iid in CHANGE_UNCOMMON + CHANGE_EPIC
        if chg:
            if (chest == "Wood" and iid in CHANGE_EPIC) or (chest == "Gem" and iid in CHANGE_UNCOMMON):
                tags.append(f'<i class="tag chg">Spec change: added to {chest}</i>')
            else:
                tags.append(f'<i class="tag chg">Spec change: also in {other}</i>')
        elif both:
            tags.append(f'<i class="tag">Also in {other}</i>')
        if iid in glow:
            tags.append('<i class="tag glow">Glows when worn</i>')
        if iid == "Trail_Snow":
            tags.append('<i class="tag">Stays in Wood (ask 68)</i>')
        if existing:
            s = spec["summary"][(chest, it["rarity"])]
            today = f'<td class="pct today">{pct4(s["today_each"])}</td>'
        else:
            today = '<td class="pct today"><span class="dash" title="Not in this chest today">&ndash;</span></td>'
        slot = SLOT_NAMES[it["slot"]]
        return (
            f'<tr class="item{" chg" if chg else ""}" data-chest="{chest}" data-id="{esc(iid)}" '
            f'data-rarity="{it["rarity"]}" data-status="{"existing" if existing else "new"}"'
            f'{" data-change=\"1\"" if chg else ""}>'
            f'<td><div class="it r-{it["rarity"]}"><span class="thumb"><img src="{pics[iid]["src"]}" alt="" '
            f'width="40" height="40" loading="lazy"></span><div class="txt"><span class="nm">{esc(it["name"])}</span>'
            f'<span class="meta">{slot} · {it["rarity"]}</span><span class="tags">{"".join(tags)}</span></div></div></td>'
            f'{today}<td class="pct newp">{pct4(it["per"])}</td></tr>'
        )

    def chest_section(chest: str) -> str:
        items = chests[chest]
        tiers = [r for r in RARITIES if any(i["rarity"] == r for i in items)]
        today_total = sum(len(v) for v in live[chest].values())
        price = "250 Gold" if chest == "Wood" else "100 Gems"
        pity = ("Epic or better within 40 opens" if chest == "Wood"
                else "Legendary or better within 50 opens")
        rng = "Common to Epic" if chest == "Wood" else "Uncommon to Mythic"
        refund_unit = "Gold" if chest == "Wood" else "Gems"
        maxv = max(Fraction(spec["summary"][(chest, r)]["today_each"]) for r in tiers)
        # tier summary
        srows = []
        for r in tiers:
            s = spec["summary"][(chest, r)]
            wt = Fraction(s["weight"])
            wt_txt = s["weight"]
            tw = float(Fraction(s["today_each"]) / maxv * 100)
            nw = float(Fraction(s["each"]) / maxv * 100)
            srows.append(
                f'<tr class="r-{r}" data-chest="{chest}" data-rarity="{r}"><td><span class="rname">{r}</span>'
                f'<span class="sub"><span class="w">{wt_txt}%</span> per open</span>'
                f'<span class="sub">Refund <span class="rf">{fmt_int(spec["refunds"][chest][r])} {refund_unit}</span></span></td>'
                f'<td class="num">{s["today_n"]} &rarr; <b>{s["n"]}</b></td>'
                f'<td><div class="bars"><div class="bar t"><i style="--w:{tw:.2f}%"></i><span>{pct4(s["today_each"])}</span></div>'
                f'<div class="bar n"><i style="--w:{nw:.2f}%"></i><span>{pct4(s["each"])}</span></div></div></td></tr>'
            )
            assert wt > 0
        summary = (
            '<div class="scroll"><table class="sum"><thead><tr><th>Tier</th><th class="num">Items</th>'
            '<th>Each item per open: <span class="k-t">today</span> <span class="k-n">new</span></th></tr></thead>'
            f'<tbody>{"".join(srows)}</tbody></table></div>'
        )
        # item table
        bodies = []
        for r in tiers:
            s = spec["summary"][(chest, r)]
            rows = [item_row(chest, i) for i in items if i["rarity"] == r]
            bodies.append(
                f'<tbody class="r-{r}"><tr class="tierhead" data-chest="{chest}" data-rarity="{r}" '
                f'data-weight="{s["weight"]}" data-count="{len(rows)}"><th scope="rowgroup">{r}'
                f'<small>{s["weight"]}% per open, {len(rows)} items ({s["today_n"]} today)</small></th>'
                f'<td class="pct">{pct4(s["today_each"])}<small>each</small></td>'
                f'<td class="pct">{pct4(s["each"])}<small>each</small></td></tr>{"".join(rows)}</tbody>'
            )
        sum_txt = " + ".join(spec["summary"][(chest, r)]["weight"] for r in tiers)
        pool = (
            f'<div class="scroll"><table class="pool" data-chest="{chest}"><colgroup><col><col class="c-t"><col class="c-n">'
            '</colgroup><thead><tr><th>Item</th><th>Today</th><th>Proposed</th></tr></thead>'
            f'{"".join(bodies)}<tfoot><tr class="total" data-chest="{chest}" data-count="{len(items)}"><td class="lbl">'
            f'{chest} Chest total: {len(items)} items, {sum_txt}</td><td class="pct">100%</td><td class="pct">100%</td></tr>'
            '</tfoot></table></div>'
        )
        extra = ""
        if chest == "Gem":
            figs = []
            for iid, _ in HOSTS:
                it = next(i for i in items if i["id"] == iid)
                figs.append(f'<figure><img src="img/host-{iid}.jpg" alt="{esc(it["name"])} worn, with its effect" '
                            f'width="270" height="200" loading="lazy"><figcaption><b>{esc(it["name"])}</b>'
                            f'<span>{it["rarity"]} · {pct4(it["per"])} per open</span></figcaption></figure>')
            extra = (
                '<div class="sec-head"><h3>The eight items that glow when worn</h3><p>These Legendary and Mythic hats '
                'and capes carry their own effect. Stills from the Mythic and Legendary effect boards you approved.</p></div>'
                f'<div class="hosts">{"".join(figs)}</div>'
            )
            extra_note = ('<p class="note">At a pity open the item is Legendary 81.25% or Mythic 18.75%, then any item '
                          'of that tier evenly. The Gem Chest has no Common tier.</p>')
        else:
            extra_note = '<p class="note">The Wood Chest has no Legendary or Mythic tier.</p>'
        return (
            f'<section id="{chest.lower()}" aria-labelledby="{chest.lower()}-h">'
            f'<div class="chest-head"><h2 id="{chest.lower()}-h">{chest} Chest</h2><div class="chips">'
            f'<span class="chip">{price} per open</span><span class="chip">{len(items)} items ({today_total} today)</span>'
            f'<span class="chip">Pity: {pity}</span><span class="chip">{rng}</span></div></div>'
            f'{summary}{extra_note}{extra if chest == "Gem" else ""}'
            f'<div class="sec-head"><h3>Every item in the {chest} Chest</h3></div>{pool}</section>'
        )

    # Workshop
    ws = spec["workshop"]
    gold_n = {r: len([i for i in chests["Wood"] if i["rarity"] == r]) for r in RARITIES}
    gem_only = [i for i in chests["Gem"] if i["id"] not in in_wood]
    gem_n = {r: len([i for i in gem_only if i["rarity"] == r]) for r in RARITIES}
    wrows = []
    for r in RARITIES:
        g = ws["Gold"][r]
        m = ws["Gems"][r]
        gtxt = (f'{fmt_int(g)}<span class="cnt">{gold_n[r]} items</span>' if g is not None else '<span class="dash">&ndash;</span>')
        mtxt = (f'{fmt_int(m)}<span class="cnt">{gem_n[r]} items</span>' if m is not None else '<span class="dash">&ndash;</span>')
        wrows.append(f'<tr class="r-{r}" data-rarity="{r}" data-gold="{g if g is not None else ""}" '
                     f'data-gold-n="{gold_n[r] if g is not None else ""}" data-gems="{m if m is not None else ""}" '
                     f'data-gems-n="{gem_n[r] if m is not None else ""}"><td class="rname">{r}</td>'
                     f'<td class="num">{gtxt}</td><td class="num">{mtxt}</td></tr>')
    workshop = (
        '<section id="workshop" aria-labelledby="ws-h"><div class="sec-head"><h2 id="ws-h">Workshop prices</h2>'
        '<p>Only for players whose chests are closed (ask 69). One price per rarity (ask 70). The item counts are the '
        'items each price covers under the proposed pools with both chests closed.</p></div>'
        '<div class="scroll"><table class="ws"><thead><tr><th>Rarity</th><th>Gold <small>in a Gold chest</small></th>'
        f'<th>Gems <small>Gem Chest only</small></th></tr></thead><tbody>{"".join(wrows)}</tbody>'
        f'<tfoot><tr><td>Items sold</td><td class="num" data-total-gold="{sum(gold_n.values())}">{sum(gold_n.values())} for Gold</td>'
        f'<td class="num" data-total-gems="{len(gem_only)}">{len(gem_only)} for Gems</td></tr></tfoot></table></div>'
        '<p class="note">500 Gems is one Gem Vault, your R$399 ceiling. This week\'s featured item keeps its Shop '
        'price. Uncommon 100 and Rare 150 Gems are set but no item uses them: every Uncommon and Rare is also in the '
        'Wood Chest. If the Wood Chest stays open in restricted regions (ask 69\'s alternative), the Gold column does '
        'not apply there and the Workshop sells only the Gem column.</p></section>'
    )

    # Index
    idx = spec["index"]
    tidx = spec["today_index"]
    order = ["Classes", "Head", "Name Color", "Title", "Frame", "Kill Message", "Drop Trail", "Cape", "Kill Effect",
             "Aura", "Win Effect"]

    def first_at(n: int) -> int:
        return -(-n // 2)  # Progression.IndexThreshold(total, 1) = ceil(total * 0.5)

    irows = []
    for p in order:
        new_n = idx[p]
        old_n = tidx.get(p)
        reward = "20 / 100" if p == "Classes" else "10 / 40"
        cls = []
        if old_n is not None and old_n != new_n:
            cls.append("grow")
            items_txt = f"{old_n} &rarr; <b>{new_n}</b>"
            half = f"{first_at(old_n)} &rarr; <b>{first_at(new_n)}</b>"
        else:
            items_txt = f"{new_n}"
            half = f"{first_at(new_n)}"
        fresh = ' <i class="tag new">New page</i>' if old_n is None else ""
        irows.append(f'<tr class="{" ".join(cls)}" data-page="{p}"><td>{p}{fresh}</td><td class="num">{items_txt}</td>'
                     f'<td class="num">{half}</td><td class="num">{reward}</td></tr>')
    irows.append(f'<tr class="grow" data-page="All"><td>All</td>'
                 f'<td class="num">{tidx["All"]} &rarr; <b>{idx["All"]}</b></td>'
                 '<td class="num"><span class="dash">&ndash;</span></td><td class="num">Title at all</td></tr>')
    irows.append('<tr class="alt" data-page="Outfit"><td>Outfit, if you pick the alternative</td>'
                 '<td class="num">8</td><td class="num">4</td><td class="num">to set</td></tr>')
    index = (
        '<section id="index" aria-labelledby="idx-h"><div class="sec-head"><h2 id="idx-h">Index pages</h2>'
        '<p>Items per page, today &rarr; proposed (ask 71). A page pays its first reward when half its items are found '
        'and its second when all are. All counts the 8 classes plus every chest item, and gives the '
        'Completionist title when full. An Outfit page (the alternative) would hold the 8 Kit outfits, kept out of All, '
        'with rewards still to set.</p></div>'
        '<div class="scroll"><table class="idx"><thead><tr><th>Page</th><th class="num">Items</th>'
        '<th class="num">Half at</th><th class="num">Gems <small>half / all</small></th></tr></thead>'
        f'<tbody>{"".join(irows)}</tbody></table></div>'
        '<p class="note">The three new pages pay 150 Gems in all to a collector. Claimed rewards are never taken back; '
        'a page that grew after its rewards were claimed reads "Rewards claimed" until it is full again.</p></section>'
    )

    cards = [
        ("66", "Pool table: Wood 43, Gem 53", "#wood", "See both chest tables",
         "The 16 new hats and capes and the 21 new effects go into the chests as the wear and effect boards proposed, "
         "with two changes. The 3 new Uncommon hats and capes (Nightcap, Bolete Cap, Plaid Cloak) also go in the Gem "
         "Chest, and the 3 new Epic ones (Stargazer Hat, Antler Crown, Frost Cape) also go in the Wood Chest. No tier "
         "then holds fewer than 5 items. Wood holds 43 items and Gem 53; 23 sit in both, 73 different items in all.",
         "The boards as drawn (Wood 40, Gem 50), or name any rows you want moved.",
         "As drawn, the Wood Epic tier keeps 2 items at 1.5% each, more likely than any single Wood Rare (0.69%), "
         "and a Wood pity open gives a duplicate once you own both. The Gem Uncommon tier keeps 2 items at 17.5% each, "
         "so 35% of Gem opens become refunds once you own both. The change fixes both. Those 6 items stop belonging "
         "to one chest only."),
        ("67", "Prices, odds, pity and refunds stay as today", "#wood", "See the tier summaries",
         "Both chests keep today's price (250 Gold, 100 Gems), tier odds, pity (Wood: Epic or better within 40 "
         "opens; Gem: Legendary or better within 50) and duplicate refunds. Odds changes wait for the pricing pass "
         "after Slice 12. This also answers the odds and refunds part of ask 18.",
         "Change tier odds, pity or refunds now, together with the new pools.",
         "Tiers and pity feel the same: a Legendary or better stays 8% per Gem open. Each single item gets rarer "
         "because its tier holds more items. A given Gem Legendary goes from 0.93% to 0.50% per open, and a given "
         "Mythic from 0.375% to 0.167%. The odds sheet shows players these exact numbers."),
        ("68", "No season or Robux sets yet; Snow Flurry in Wood", "#wood", "See Snow Flurry in the Wood table",
         "All 21 effects go in the chests now. No effect set (Void, Star, Storm) becomes a season or Robux set in "
         "Release 2, 21 effect rows is the number, and Snow Flurry stays an Uncommon in the Wood Chest. The season "
         "system is built now and stays unused; the first seasonal chest comes later with its own set of 6-10 items. "
         "This answers ask 64.",
         "Hold one set back for a season or for Robux, or keep Snow Flurry for a winter season.",
         "Holding a set back gives the first season something ready to offer, but it thins the chests now and "
         "changes the tables below. A Robux set also needs its own pricing round. With Snow Flurry in the Wood Chest "
         "now, it cannot be a winter-only item later."),
        ("69", "Restricted regions: close both chests", "#workshop", "See what the Workshop sells",
         "Where Roblox restricts paid random items for a player, or does not answer, both chests close for that "
         "player and a Workshop sells every chest item at a fixed price instead (43 items for Gold, 30 for Gems). "
         "This follows your \"we follow guidelines\" as it was read on 2026-11-09. The player's Wood pity count is kept.",
         "Keep the Wood Chest open there, as the live game does today, where only the Gem Chest closes. The Workshop "
         "then sells only the 30 items that are in the Gem Chest alone.",
         "Closing both is one simple rule for every chest, and those players can still get any item directly, but "
         "they lose the fun of opening Wood Chests. Keeping Wood open keeps that fun and rests on Gold never being "
         "bought with Robux there, since the passes are already off for those players."),
        ("70", "Workshop prices by rarity", "#workshop", "See the price table",
         "An item any Gold chest holds costs Gold: Common 500, Uncommon 900, Rare 1,500, Epic 3,000. An item only "
         "the Gem Chest holds costs Gems: Epic 300, Legendary 400, Mythic 500. These match the weekly Shop where "
         "rarities overlap, and this week's featured item keeps its Shop price.",
         "Change any price. All of them are placeholders until the pricing pass.",
         "A fixed price is a much cheaper way to a chosen item than the chests: a chosen Mythic costs 500 Gems, "
         "against a 0.167% chance per 100-Gem open. Only players Roblox restricts ever see the Workshop, and a "
         "player whose answer is still loading never counts as restricted."),
        ("71", "Index: three new pages, no Outfit page", "#index", "See the Index table",
         "Add Kill Effect (6), Aura (5) and Win Effect (5) pages that pay 10 Gems at half and 40 at all, like the "
         "other item pages. Drop Trail grows from 5 to 10, Head from 5 to 15, Cape from 6 to 12, and All from 44 to "
         "81. No Outfit page, because the 8 class outfits come only with the Kits.",
         "An Outfit page of the 8 Kit outfits with its own rewards, kept out of All.",
         "Without an Outfit page, every item page can be finished from the chests or the Workshop. An Outfit page "
         "gives Kit owners a collection to finish, but only getting all 8 Kits fills it. Bigger pages need more items "
         "for a reward: Head's first reward moves from 3 of 5 to 8 of 15."),
    ]
    card_html = []
    for no, title, href, link, pro, alt, trade in cards:
        card_html.append(
            f'<article class="ask" id="ask-{no}" data-ask="{no}"><header><span class="no">Ask {no}</span><h3>{esc(title)}</h3>'
            f'</header><dl><div><dt class="pro">Proposed</dt><dd>{esc(pro)}</dd></div><div><dt>Or</dt><dd>{esc(alt)}</dd>'
            f'</div><div><dt>Trade-off</dt><dd>{esc(trade)}</dd></div></dl><a class="see" href="{href}">{link}</a></article>'
        )

    wood_n, gem_n_total = len(chests["Wood"]), len(chests["Gem"])
    distinct = len(in_wood | in_gem)
    new_items = len((in_wood | in_gem) - live_ids["Wood"] - live_ids["Gem"])
    legend = (
        '<div class="legend"><span><i class="tag new">New</i> joins the chest in Slice 12</span>'
        '<span><i class="tag old">Existing</i> in the chest today</span>'
        '<span><i class="tag chg">Spec change</i> one of the two changes to the boards</span>'
        '<span><i class="tag glow">Glows when worn</i> carries its own effect</span></div>'
    )
    page = f"""<title>VoxelWars Loot Tables</title>
<meta name="claude:viewport-fit-sides" content="cover">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Fredoka:wght@500;600&amp;family=JetBrains+Mono:wght@500;700&amp;family=Luckiest+Guy&amp;family=Nunito+Sans:wght@400;600;700&amp;display=swap">
<style>{CSS}</style>
<main class="wrap">
<header class="top" id="top">
<span class="eyebrow">VoxelWars · Release 2 Wardrobe · Slice 12 Loot</span>
<h1>Loot Tables</h1>
<p class="lede" id="lede">Slice 12 puts the 16 new hats and capes and the 21 new effects (trails, kill effects, auras and win effects) into the chests. The Wood Chest grows from 21 to 43 items and the Gem Chest from 25 to 53. Tapping a chest's odds lists every item's exact chance, a won effect plays for real in the chest reveal, the Index gains Kill Effect, Aura and Win Effect pages, and players whose region closes the chests get a Workshop that sells items at a fixed price. All of it stays off on live until the Release 2 switch-on, and every number below is a proposal for you to approve.</p>
<div class="facts">
<span class="fact wood">Wood Chest <b>{sum(len(v) for v in live["Wood"].values())} &rarr; {wood_n}</b> items</span>
<span class="fact gem">Gem Chest <b>{sum(len(v) for v in live["Gem"].values())} &rarr; {gem_n_total}</b> items</span>
<span class="fact">New items <b>{new_items}</b></span>
<span class="fact">Different items in the chests <b>{distinct}</b></span>
</div>
<nav class="jump" aria-label="Sections"><a href="#asks">Six decisions</a><a href="#wood">Wood Chest</a><a href="#gem">Gem Chest</a><a href="#workshop">Workshop</a><a href="#index">Index</a><a href="#answer">How to answer</a></nav>
</header>
<section id="asks" aria-labelledby="asks-h">
<div class="sec-head"><h2 id="asks-h">Six decisions</h2><p>Each card is one open ask, numbered as in your list. The proposal is what gets built if you say Yes.</p></div>
<div class="asks">{"".join(card_html)}</div>
</section>
<section aria-label="How to read the tables">
<div class="sec-head"><h2>How to read the chest tables</h2><p>Chances are per open. Today is the item's chance in today's live chest; a dash means the item is not in that chest today. Values are to 4 decimals, as in the spec; the game's odds sheet rounds to 2 (Yeet's 7.0000% reads 7.00%, Prism Halo's 0.1667% reads 0.17%). An item's chance is its tier's chance split evenly over the tier's items.</p></div>
{legend}
</section>
{chest_section("Wood")}
{chest_section("Gem")}
{workshop}
{index}
<section id="answer" aria-labelledby="ans-h"><div class="answer"><h2 id="ans-h">How to answer</h2>
<p>Reply in chat with the card numbers and Yes, or the change. For example: <code>66-68 Yes, 69 keep Wood open, 70 Yes, 71 add the Outfit page</code>.</p>
<p>To move an item, name it and the chest and tier you want. Any change is made to the pools, the odds checks and the Index total together.</p></div></section>
<footer>
<p>Sources: the accepted Slice 12 spec (reports/v1/roblox-architect-slice12-loot.md), asks 66-71 in state.json, and the mirrored MetaConfig for today's pools. Pictures: atlas-v6 icons; the 21 new effects show their card frame from the approved effect textures (what a card shows until the atlas-v7 upload); hosts from the Mythic and Legendary boards.</p>
<p>Checked by tools/kit/check_pool_board.py: every chance on this page re-derives from its tier chance and item count, and each chest sums to exactly 100%.</p>
</footer>
</main>
"""
    OUT.mkdir(parents=True, exist_ok=True)
    with open(OUT / "index.html", "w", encoding="utf-8", newline="\n") as f:
        f.write(page)
    n = len(list(IMG.glob("*")))
    size = sum(p.stat().st_size for p in IMG.glob("*"))
    print(f"wrote {OUT / 'index.html'} ({(OUT / 'index.html').stat().st_size} bytes); img {n} files, {size} bytes")


if __name__ == "__main__":
    build()
