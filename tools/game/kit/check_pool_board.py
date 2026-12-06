#!/usr/bin/env python3
"""Check the Slice 12 pool-table page (reports/v1/wardrobe-art/s12-pool-board/index.html) against the spec.

It reads the page's own rows (the text a reader sees, not the build script's data), re-derives every chance from
its tier chance and item count with exact fractions, and compares the page with the accepted spec
(reports/v1/roblox-architect-slice12-loot.md) and today's pools (mirrored MetaConfig). It also checks the
Workshop and Index tables, that every number in the page's prose occurs in the spec or the asks, the pictures,
and the page contract. Exit 0 = PASS, 1 = FAIL. Run: python tools/kit/check_pool_board.py [page.html]
"""
from __future__ import annotations

import html
import json
import math
import re
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAGE = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "reports/v1/wardrobe-art/s12-pool-board/index.html"
SPEC = ROOT / "reports/v1/roblox-architect-slice12-loot.md"
STATE = ROOT / "state.json"
META = ROOT / "src-mirror/ReplicatedStorage/Shared/MetaConfig.luau"

RARITIES = ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"]
SLOT_NAMES = {"Head": "Head", "NameColor": "Name Color", "Title": "Title", "Frame": "Frame",
              "KillMessage": "Kill Message", "DropTrail": "Drop Trail", "Cape": "Cape", "KillFx": "Kill Effect",
              "Aura": "Aura", "WinFx": "Win Effect"}
CHANGE_IDS = {"Head_Nightcap", "Head_BoleteCap", "Cape_PlaidCloak", "Head_StargazerHat", "Head_AntlerCrown",
              "Cape_Frost"}

sys.stdout.reconfigure(encoding="utf-8")
fails: list[str] = []
notes: list[str] = []


def check(ok: bool, what: str) -> None:
    if not ok:
        fails.append(what)


def text_of(fragment: str) -> str:
    return " ".join(html.unescape(re.sub(r"<[^>]+>", " ", fragment)).split())


def f4(v: Fraction) -> str:
    return f"{float(v):.4f}%"


# ─── sources ───────────────────────────────────────────────────────────────────
spec_text = SPEC.read_text(encoding="utf-8")
spec_lines = spec_text.split("\n")


def spec_table(start: str, stop: str) -> list[list[str]]:
    i = next(k for k, l in enumerate(spec_lines) if l.startswith(start))
    j = next(k for k in range(i + 1, len(spec_lines)) if spec_lines[k].startswith(stop))
    rows = []
    for ln in spec_lines[i:j]:
        if ln.startswith("|") and not ln.startswith("|---") and not ln.startswith("| **"):
            rows.append([c.strip() for c in ln.strip().strip("|").split("|")])
    return rows


spec_items = {}
for chest, start, stop in (("Wood", "**Wood Chest, 43 items", "**Gem Chest"), ("Gem", "**Gem Chest, 53 items", "- **Counts:**")):
    spec_items[chest] = [r for r in spec_table(start, stop) if r[0] != "Id"]
spec_sum = {(r[0], r[1]): r for r in spec_table("| Chest | Tier |", "The boards' proposals") if r[0] != "Chest"}
_m = re.search(r"Wood: C (\d+) / U (\d+) / R (\d+) / E (\d+) Gold", spec_text)
_g = re.search(r"Gem: U (\d+) / R (\d+) / E (\d+) / L (\d+) / M (\d+) Gems", spec_text)
spec_refunds = {"Wood": dict(zip(["Common", "Uncommon", "Rare", "Epic"], map(int, _m.groups()))),
                "Gem": dict(zip(["Uncommon", "Rare", "Epic", "Legendary", "Mythic"], map(int, _g.groups())))}

meta_text = META.read_text(encoding="utf-8")
body = meta_text[meta_text.index("local W, G, WG ="):]
ids = [(m.start(), m.group(1)) for m in re.finditer(r'\bId = "([A-Za-z_]+)"', body)]
live: dict[str, dict[str, list[str]]] = {"Wood": {}, "Gem": {}}
for k, (pos, id_) in enumerate(ids):
    seg = body[pos:ids[k + 1][0] if k + 1 < len(ids) else len(body)]
    r = re.search(r'Rarity = "(\w+)"', seg)
    c = re.search(r"Crates = (WG|W|G|NONE)\b", seg)
    if r and c and c.group(1) != "NONE":
        for ch in {"W": ["Wood"], "G": ["Gem"], "WG": ["Wood", "Gem"]}[c.group(1)]:
            live[ch].setdefault(r.group(1), []).append(id_)
live_ids = {c: {i for v in live[c].values() for i in v} for c in live}
meta_odds = {}
for chest in ("Wood", "Gem"):
    m = re.search(chest + r" = \{.*?Odds = \{([^}]*)\}", meta_text, re.S)
    meta_odds[chest] = {k: Fraction(v) for k, v in re.findall(r"(\w+) = ([\d.]+)", m.group(1))}

state = json.loads(STATE.read_text(encoding="utf-8"))
asks = {w["id"]: w["ask"] for w in state["waiting_on_aiden"] if w.get("id") in range(60, 75)}

page = PAGE.read_text(encoding="utf-8")

# ─── 1. pool tables, from the page's visible text ─────────────────────────────
page_rows: dict[str, list[dict]] = {"Wood": [], "Gem": []}
tierheads: dict[str, dict[str, dict]] = {"Wood": {}, "Gem": {}}
for m in re.finditer(r'<tr class="tierhead" data-chest="(\w+)" data-rarity="(\w+)"[^>]*>(.*?)</tr>', page, re.S):
    chest, rar, inner = m.groups()
    th = re.search(r"<th[^>]*>(\w+)<small>([\d.]+)% per open, (\d+) items \((\d+) today\)</small></th>", inner)
    pcts = re.findall(r'<td class="pct">([\d.]+%)<small>each</small></td>', inner)
    check(th is not None and len(pcts) == 2, f"{chest} {rar}: tier header unreadable")
    tierheads[chest][rar] = {"weight": Fraction(th.group(2)), "count": int(th.group(3)), "today_n": int(th.group(4)),
                             "today_each": pcts[0], "each": pcts[1], "name": th.group(1)}
for m in re.finditer(r'<tr class="item[^"]*" data-chest="(\w+)" data-id="([\w]+)" data-rarity="(\w+)" '
                     r'data-status="(\w+)"([^>]*)>(.*?)</tr>', page, re.S):
    chest, iid, rar, status, extra, inner = m.groups()
    nm = text_of(re.search(r'<span class="nm">(.*?)</span>', inner).group(1))
    meta = text_of(re.search(r'<span class="meta">(.*?)</span>', inner).group(1))
    tags = [text_of(t) for t in re.findall(r'<i class="tag[^"]*">(.*?)</i>', inner)]
    today = text_of(re.search(r'<td class="pct today">(.*?)</td>', inner).group(1))
    new = text_of(re.search(r'<td class="pct newp">(.*?)</td>', inner).group(1))
    img = re.search(r'<img src="([^"]+)"', inner).group(1)
    page_rows[chest].append({"id": iid, "rarity": rar, "status": status, "name": nm, "meta": meta, "tags": tags,
                             "today": today, "new": new, "img": img, "change": 'data-change="1"' in extra})

results = {}
for chest in ("Wood", "Gem"):
    rows = page_rows[chest]
    heads = tierheads[chest]
    weights = {r: h["weight"] for r, h in heads.items()}
    check(sum(weights.values()) == 100, f"{chest}: tier chances sum to {sum(weights.values())}, not 100")
    check(weights == meta_odds[chest], f"{chest}: tier chances differ from today's MetaConfig Odds {meta_odds[chest]}")
    exact_total = Fraction(0)
    shown_total = 0.0
    for rar, h in heads.items():
        tier_rows = [r for r in rows if r["rarity"] == rar]
        n = len(tier_rows)
        check(n == h["count"], f"{chest} {rar}: header says {h['count']} items, table has {n}")
        each = h["weight"] / n
        check(h["each"] == f4(each), f"{chest} {rar}: header each {h['each']} != {f4(each)}")
        tn = len(live[chest].get(rar, []))
        check(h["today_n"] == tn, f"{chest} {rar}: header today {h['today_n']} != live {tn}")
        check(h["today_each"] == f4(h["weight"] / tn), f"{chest} {rar}: header today each {h['today_each']}")
        tier_exact = Fraction(0)
        for r in tier_rows:
            check(r["new"] == f4(each), f"{chest} {r['id']}: shows {r['new']}, derives {f4(each)}")
            tier_exact += each
            shown_total += float(r["new"].rstrip("%"))
            existing = r["id"] in live_ids[chest]
            check((r["status"] == "existing") == existing, f"{chest} {r['id']}: status {r['status']} vs live {existing}")
            check(("Existing" in r["tags"]) == existing and ("New" in r["tags"]) == (not existing),
                  f"{chest} {r['id']}: New/Existing tag wrong")
            if existing:
                check(r["today"] == f4(h["weight"] / tn), f"{chest} {r['id']}: today {r['today']} != {f4(h['weight'] / tn)}")
            else:
                check(r["today"] == "–", f"{chest} {r['id']}: new item shows a today value {r['today']}")
            check(r["meta"] == f"{r['meta'].split(' · ')[0]} · {rar}", f"{chest} {r['id']}: meta {r['meta']}")
        check(tier_exact == h["weight"], f"{chest} {rar}: items sum to {tier_exact}, tier is {h['weight']}")
        exact_total += tier_exact
    check(exact_total == 100, f"{chest}: items sum to {exact_total}, not exactly 100")
    # spec equality, in order
    srows = spec_items[chest]
    check(len(rows) == len(srows), f"{chest}: {len(rows)} rows, spec {len(srows)}")
    for pr, sr in zip(rows, srows):
        sid, sname, sslot, srar, swt, sper, sstatus = sr
        same = (pr["id"] == sid and pr["name"] == sname and pr["meta"] == f"{SLOT_NAMES[sslot]} · {srar}"
                and pr["rarity"] == srar and pr["new"] == sper + "%" and heads[srar]["weight"] == Fraction(swt))
        check(same, f"{chest}: page row {pr['id']} differs from spec row {sid}")
        check(("live" in sstatus) == (pr["status"] == "existing"), f"{chest} {sid}: spec status {sstatus}")
    # spec tier summary (today and proposed)
    for rar, h in heads.items():
        s = spec_sum[(chest, rar)]
        check(Fraction(s[2]) == h["weight"] and int(s[3]) == h["today_n"] and s[4] + "%" == h["today_each"]
              and int(s[5]) == h["count"] and s[6] + "%" == h["each"], f"{chest} {rar}: differs from spec summary {s}")
    # summary table on the page: tier cell (chance per open, refund), items today -> proposed, each today / new
    srow_n = 0
    for m in re.finditer(r'<tr class="r-(\w+)" data-chest="' + chest + r'" data-rarity="\w+">(.*?)</tr>', page, re.S):
        rar, inner = m.groups()
        srow_n += 1
        cells = [text_of(c) for c in re.findall(r"<td[^>]*>(.*?)</td>", inner, re.S)]
        h = heads[rar]
        w = text_of(re.search(r'<span class="w">(.*?)</span>', inner).group(1))
        rf = text_of(re.search(r'<span class="rf">(.*?)</span>', inner).group(1))
        nums = re.findall(r"[\d.]+%", cells[2])
        refund = spec_refunds[chest][rar]
        check(Fraction(w.rstrip("%")) == h["weight"] and cells[1] == f"{h['today_n']} → {h['count']}"
              and nums == [h["today_each"], h["each"]]
              and rf == f"{refund:,} {'Gold' if chest == 'Wood' else 'Gems'}",
              f"{chest} {rar}: summary row {cells}")
    check(srow_n == len(heads), f"{chest}: summary has {srow_n} tiers, table {len(heads)}")
    # total row
    tm = re.search(r'<tr class="total" data-chest="' + chest + r'" data-count="(\d+)"><td class="lbl">(.*?)</td>'
                   r'<td class="pct">100%</td><td class="pct">100%</td>', page)
    check(tm is not None and int(tm.group(1)) == len(rows) and f"{len(rows)} items" in tm.group(2),
          f"{chest}: total row")
    results[chest] = {"items": len(rows), "tiers": {r: len([x for x in rows if x["rarity"] == r]) for r in heads},
                      "exact_sum": str(exact_total), "shown_4dp_sum": round(shown_total, 4)}

wood_ids = {r["id"] for r in page_rows["Wood"]}
gem_ids = {r["id"] for r in page_rows["Gem"]}
both = wood_ids & gem_ids
allids = wood_ids | gem_ids
newids = allids - live_ids["Wood"] - live_ids["Gem"]
check(len(both) == 23 and len(allids) == 73 and len(newids) == 37 and len(allids - newids) == 36,
      f"counts: both {len(both)}, distinct {len(allids)}, new {len(newids)}")
check(results["Wood"]["tiers"] == {"Common": 12, "Uncommon": 13, "Rare": 13, "Epic": 5}, "Wood tiers 12/13/13/5")
check(results["Gem"]["tiers"] == {"Uncommon": 5, "Rare": 13, "Epic": 13, "Legendary": 13, "Mythic": 9},
      "Gem tiers 5/13/13/13/9")
for chest in ("Wood", "Gem"):
    marked = {r["id"] for r in page_rows[chest] if r["change"] and any(t.startswith("Spec change") for t in r["tags"])}
    check(marked == CHANGE_IDS, f"{chest}: spec-change marks {sorted(marked)}")
    nonlive_today = [r["id"] for r in page_rows[chest] if r["status"] == "new" and r["today"] != "–"]
    check(not nonlive_today, f"{chest}: new items with a today value {nonlive_today}")
# items in both chests carry the same name and rarity in each
for iid in both:
    a = next(r for r in page_rows["Wood"] if r["id"] == iid)
    b = next(r for r in page_rows["Gem"] if r["id"] == iid)
    check(a["name"] == b["name"] and a["rarity"] == b["rarity"], f"{iid}: differs between chests")

# ─── 2. Workshop ──────────────────────────────────────────────────────────────
ws_spec = {}
for r in spec_table("| Currency | Common |", "**Index after Slice 12**"):
    if r[0] == "Currency":
        continue
    cur = "Gold" if r[0].startswith("Gold") else "Gems"
    ws_spec[cur] = {k: (None if v == "-" else int(re.match(r"[\d,]+", v).group(0).replace(",", "")))
                    for k, v in zip(RARITIES, r[1:7])}
gem_only = [r for r in page_rows["Gem"] if r["id"] not in wood_ids]
for m in re.finditer(r'<tr class="r-(\w+)" data-rarity="\w+" data-gold="[^"]*" data-gold-n="[^"]*" data-gems="[^"]*" '
                     r'data-gems-n="[^"]*">(.*?)</tr>', page, re.S):
    rar, inner = m.groups()
    cells = [c for c in re.findall(r'<td class="num">(.*?)</td>', inner, re.S)]
    for cell, cur, pool in ((cells[0], "Gold", page_rows["Wood"]), (cells[1], "Gems", gem_only)):
        want = ws_spec[cur][rar]
        if want is None:
            check(text_of(cell) == "–", f"Workshop {cur} {rar}: should be empty, shows {text_of(cell)}")
            continue
        mm = re.match(r"([\d,]+)<span class=\"cnt\">(\d+) items</span>", cell)
        n = len([r for r in pool if r["rarity"] == rar])
        check(mm is not None and int(mm.group(1).replace(",", "")) == want and int(mm.group(2)) == n,
              f"Workshop {cur} {rar}: shows {text_of(cell)}, want {want} and {n} items")
tg = re.search(r'data-total-gold="(\d+)">(\d+) for Gold', page)
tm_ = re.search(r'data-total-gems="(\d+)">(\d+) for Gems', page)
check(tg is not None and int(tg.group(2)) == len(page_rows["Wood"]) == 43, "Workshop: 43 for Gold")
check(tm_ is not None and int(tm_.group(2)) == len(gem_only) == 30, "Workshop: 30 for Gems")
check("43 sell for Gold (every Wood item) and 30 for Gems (8 Epic, 13 Legendary and 9 Mythic" in spec_text,
      "spec Workshop counts sentence moved")
check({r: len([x for x in gem_only if x["rarity"] == r]) for r in ("Epic", "Legendary", "Mythic")}
      == {"Epic": 8, "Legendary": 13, "Mythic": 9}, "Workshop Gems split 8/13/9")

# ─── 3. Index ─────────────────────────────────────────────────────────────────
idx_rows = spec_table("| Page | Classes |", "- The new pages pay")
spec_idx = {p: int(re.match(r"\d+", v).group(0)) for p, v in zip(idx_rows[0][1:], idx_rows[1][1:])}
m = re.search(r"IndexEntries: All (\d+), ([\d / ]+) \|", spec_text)
spec_today = dict(zip(["Classes", "Head", "Name Color", "Title", "Frame", "Kill Message", "Drop Trail", "Cape"],
                      [int(x) for x in m.group(2).split("/")]))
spec_today["All"] = int(m.group(1))
seen_pages = {}
for m in re.finditer(r'<tr class="[^"]*" data-page="([\w ]+)">(.*?)</tr>', page, re.S):
    p, inner = m.groups()
    if p == "Outfit":
        continue  # the alternative's page (ask 71, O2): 8 Kit outfits, not in the spec's O1 table
    cells = [text_of(c) for c in re.findall(r"<td[^>]*>(.*?)</td>", inner, re.S)]
    check(cells[0].startswith(p), f"Index {p}: page cell {cells[0]}")
    if "→" in cells[1]:
        a, b = cells[1].split("→")
        today, new = int(a), int(b)
    else:
        new = int(cells[1])
        today = None if cells[0].endswith("New page") else new
    seen_pages[p] = (today, new)
    check(new == spec_idx[p], f"Index {p}: proposed {new} != spec {spec_idx[p]}")
    check(today == spec_today.get(p), f"Index {p}: today {today} != spec {spec_today.get(p)}")
    if p != "All":
        # Progression.IndexThreshold(total, 1) = ceil(total * 0.5)
        want = (f"{math.ceil(new / 2)}" if today in (None, new)
                else f"{math.ceil(today / 2)} → {math.ceil(new / 2)}")
        check(cells[2] == want, f"Index {p}: half at {cells[2]} != {want}")
        check(cells[3] == ("20 / 100" if p == "Classes" else "10 / 40"), f"Index {p}: rewards {cells[3]}")
    else:
        check(cells[2] == "–" and cells[3] == "Title at all", f"Index All: {cells}")
outfit = re.search(r'<tr class="alt" data-page="Outfit">(.*?)</tr>', page, re.S)
ocells = [text_of(c) for c in re.findall(r"<td[^>]*>(.*?)</td>", outfit.group(1), re.S)] if outfit else []
check(ocells[1:] == ["8", "4", "to set"] and len(re.findall(r'Id = "Outfit_', meta_text)) == 8
      and "8 Kit outfits, kept out of All" in page, "Outfit alternative row (8 Kit outfits, out of All)")
check(set(seen_pages) == set(spec_idx), f"Index pages {sorted(seen_pages)}")
check(sum(v[1] for p, v in seen_pages.items() if p != "All") == seen_pages["All"][1] == 81, "Index: pages sum to All 81")
check(sum(v[0] for p, v in seen_pages.items() if p != "All" and v[0] is not None) == seen_pages["All"][0] == 44,
      "Index: today's pages sum to All 44")

# ─── 4. prose numbers occur in the sources ───────────────────────────────────
# the spec, the six asks' texts and their ask numbers (the page cites them as "Ask 66" and so on)
corpus = (spec_text + "\n" + "\n".join(asks.get(i, "") for i in range(66, 72)) + "\n"
          + " ".join(str(i) for i in range(66, 72) if i in asks))
num = re.compile(r"\d[\d,]*(?:\.\d+)?")
source_nums = {t.replace(",", "") for t in num.findall(corpus)}
prose = re.sub(r"<style>.*?</style>", " ", page, flags=re.S)
prose = re.sub(r"<table.*?</table>", " ", prose, flags=re.S)
prose = re.sub(r"<(?:link|meta|img)[^>]*>", " ", prose)
prose = re.sub(r'\s(?:href|id|class|aria-labelledby|data-[\w-]+)="[^"]*"', " ", prose)
prose_text = text_of(prose)
prose_nums = [t.replace(",", "") for t in num.findall(prose_text)]
missing = sorted({t for t in prose_nums if t not in source_nums})
check(not missing, f"prose numbers not found in the spec or asks: {missing}")

# ─── 5. pictures ──────────────────────────────────────────────────────────────
srcs = re.findall(r'<img src="([^"]+)"', page)
imgdir = PAGE.parent / "img"
files = {p.name: p.stat().st_size for p in imgdir.iterdir()}
check(all((PAGE.parent / s).is_file() for s in srcs), "an <img> points at a missing file")
check(set(Path(s).name for s in srcs) == set(files), "img/ holds a file the page does not use, or the reverse")
check(len(files) <= 120 and sum(files.values()) < 4_000_000, "image budget")
check(all(r["img"] == f"img/{r['id']}.png" for c in page_rows for r in page_rows[c]), "row pictures")

# ─── 6. page contract ─────────────────────────────────────────────────────────
check(page.startswith("<title>VoxelWars Loot Tables</title>"), "page must start with its title")
check('<meta name="claude:viewport-fit-sides" content="cover">' in page[:400], "viewport-fit meta")
check(not re.search(r"<(?:html|head|body|script)\b", page, re.I), "no html/head/body/script tags")
check(all(h.startswith("https://fonts.googleapis.com") or h.startswith("https://fonts.gstatic.com")
          for h in re.findall(r'<link[^>]+href="([^"]+)"', page)), "stylesheets only from Google Fonts")
check('@media (prefers-color-scheme: dark){:root:not([data-theme="light"])' in page and ':root[data-theme="dark"]' in page,
      "dark tokens in both places")
check(re.search(r"body\{background:var\(--bg\)", page) is not None, "explicit body background")
check("padding-left:max(16px, env(safe-area-inset-left, 0px))" in page, "16 px gutter")

# ─── report ───────────────────────────────────────────────────────────────────
print(f"page: {PAGE}")
for chest in ("Wood", "Gem"):
    r = results[chest]
    print(f"{chest}: {r['items']} items {r['tiers']}; exact sum {r['exact_sum']}%; "
          f"sum of the 4-decimal values shown {r['shown_4dp_sum']}% (rounding only)")
print(f"both chests {len(both)}, distinct {len(allids)} (existing {len(allids - newids)}, new {len(newids)}); "
      f"Workshop 43 Gold + {len(gem_only)} Gems; Index All {seen_pages['All'][0]} -> {seen_pages['All'][1]}")
print(f"prose numbers checked: {len(prose_nums)} ({len(set(prose_nums))} distinct), all in the spec or asks: {not missing}")
print(f"images: {len(files)} files, {sum(files.values())} bytes, largest {max(files.values())} bytes")
if fails:
    print(f"FAIL ({len(fails)})")
    for f in fails:
        print(" -", f)
    sys.exit(1)
print("PASS")
