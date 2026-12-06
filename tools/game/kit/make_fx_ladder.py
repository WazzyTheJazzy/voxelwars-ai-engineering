"""VoxelWars Slice 11 F round 2 budgets: the Python twin of the one nearest-first ledger (CosFx.Allocate), its Min tier
and the synthetic crowds of CosFx.SceneSum and CosFx.MaxCrowd, counted from the real templates.

Plain Python 3, no Blender. Run it isolated from the game folder (T-Interactive/games/voxelwars):
  python -I tools/kit/make_fx_ladder.py            writes art/kit/fx/f2/ladder-checks.json and prints the reproduction
  python -I tools/kit/make_fx_ladder.py --check    exit 1 if ladder-checks.json on disk differs from a fresh run; writes
                                                   nothing
  --out <file.json>                                writes (or checks) that file instead (a rerun into scratch)
Exit 2: a spec number did not reproduce (the json is still written, with each difference), or an input disagrees with
another (the witness, the Theme rows, the spec's own tables); exit 3: the output is a file frozen.json pins.

Spec: reports/v1/roblox-architect-s11-f2-budgets.md (approved by Aiden 2026-11-19): D1 the tiers and the Min definition,
D2 the ledger and the ladder, D3 every worst case, the 200.38 no-ledger control and MaxCrowd. Build Order 1a named it
`make_fx_tex.py -- --f2 --ladder`; it is this sibling instead, because the ledger is arithmetic on the filed templates
(make_fx_filing.py's plan, plain Python), while make_fx_tex.py paints textures under Blender's numpy and its source is
itself an input of 43f and 43g (make_fx_filing reads its tables and roblox_props by ast), so it stays untouched.

What it reads (nothing else is written; f2-checks.json and every frozen file stay as they are):
  the templates   make_fx_filing.build_plans(f2=True): the frozen manifests (fx-manifest and fx-checks capsMix, mythic,
                  legendary, their hosts-r2) with art/kit/fx/f2/f2-manifest.json put in by key, and uploaded-fx.json: the
                  34 templates exactly as 43f and 43g build them (each emitter's attachment, Rate, Lifetime and attributes)
  the witness     world/43f_file_fx.luau with world/43g_redo_fx.luau's 10 redone templates, read back by
                  make_fx_filing.canon_texts (every value the builder sets, as Studio holds it); their ALL must be the
                  value in 43g's expected line (the djb2 48g read in Studio on 2026-11-18), and every template must count
                  the same as the plan on every tier and path
  Theme today     src-mirror/ReplicatedStorage/Shared/Theme.luau: Fx.Cos (Caps, Range, Quotas, Item) and
                  Fx.MaxFlashesPerSecond, parsed as Luau table literals; Range and Item.LowEndRate are the spec's too
                  (unchanged). Today's count quotas (Slice 11 decision 10, the D3 "today" columns) come from
                  f2-checks.json's quota record, so they survive 1b; while the mirror still holds them they must agree
  Theme after     the spec's Theme block (Script Modifications, Theme), parsed the same way: Caps, Quotas, Ladder and the
                  Item row's PauseAtWin; every other row is today's. Once luau-scripter's Theme (Build Order 1b) is in the
                  mirror, its Caps, Quotas and Ladder must equal the spec's (exit 2 if not)
  the spec values D1's Min line, D3's three tables, its worst rows and reserves, the control, the limits, Room, the
                  Overview's 80-cap sum, and FxHarness's BUDGETS, CROWD, MAXCROWD and CONTROL_NOLEDGER rows
  f2-checks.json  the PARTICLE TABLE (costs.after) and the crowd scenarios (scenarios.after): each must be this tool's count

Counting (CosFx.TemplateLive, with the spec's Min branch): Off 0. Full and Quiet as today: a burst is EmitCount (LowCount
on low-end) times its EmitAt emits; a loop is its rate times Lifetime.Max, the rate being RateFull (Full) or RateQuiet
(Quiet), else the Rate attribute, else the Rate property, and on low-end LowRate, else that rate x Item.LowEndRate. Min:
only the lead counts (Role in Ladder.LeadRoles, or the parent Attachment's name starting with a Ladder.LeadAttachments
prefix), as RateQuiet x Item.LowEndRate x Lifetime.Max for an item emitter or LowRate x Lifetime.Max for a loop, on both
paths, never with a burst; every sum rounded as round2 (floor(x * 100 + 0.5) / 100). Luau's `a or b` keeps a 0, so every
fallback here tests for a missing value, never for a falsy one.

The ledger (D2, steps 1-7): in range = your own or Distance <= Range; order = own first, then Distance, then
Ladder.KindOrder, then Index; the floor puts every in-range candidate with Cost.Min > 0 at Min (Ladder.Floor[scene]);
the hard stop turns the farthest other character Off while reserve + floor + your own Full upgrades pass the cap; then
each Ladder[scene] step walks the order, grants its tier to each candidate of its Who and Kind that ranks below it and has
a cost for it, ends at the first one that would pass the cap (no skipping) or after Count grants (0 = no limit). The
control (`CosFx._SetLedger(false)`) grants every step whatever the cap.
The synthetic crowd (SceneSum 7): you at 0 studs, the others at 2, 4, ...; each carries the slot's worst cost per tier
(Full and Quiet the templates' Budget attributes, as CosFx.Worst reads them, proved equal to TemplateLive; Min the worst
TemplateLive at Min); matches have no aura; low-end has no stream; MatchWin has no stream, and no item when
Item.PauseAtWin; reserve MatchFight = Quota(Match, KillFx) x Worst(KillFx), MatchWin adds Quota(Match, WinFx) x
Worst(WinFx); caps Caps[scene] x LowEndShare on low-end. MaxCrowd = the largest n with reserve + n x the per-player floor +
your own Full upgrades within the cap, proved on the ledger itself with a crowd spread inside Range (hard stop 0 at n,
1 at n + 1).
A reference vector (VECTOR): D3's uniform crowds cannot tell break-on-fail from skipping past a refusal (every candidate
of a step costs the same), so a mixed 24-player town (Ember Spiral and Static Crackle in turn) is allocated both ways and
its break-on-fail tiers are recorded, for CosFx.Allocate's review (Build Order 1c). D3 cannot see Ladder.KindOrder either:
your own entries always fit (the hard stop), and every other step names one kind.
Output: art/kit/fx/f2/ladder-checks.json, LF, deterministic (no time stamp; the input sha1s are recorded).
"""

import argparse
import hashlib
import json
import math
import os
import re
import sys

sys.dont_write_bytecode = True
KIT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, KIT)
import make_filing as mf  # noqa: E402  (GAME, djb2, LF writes)
import make_fx_filing as ff  # noqa: E402  (build_plans, canon_texts, canon_all: the templates as 43f and 43g build them)

GAME = mf.GAME
FX_ART = os.path.join(GAME, "art", "kit", "fx")
OUT = os.path.join(FX_ART, "f2", "ladder-checks.json")
FROZEN = os.path.join(FX_ART, "frozen.json")
F2_CHECKS = os.path.join(FX_ART, "f2", "f2-checks.json")
SPEC = os.path.join(GAME, "reports", "v1", "roblox-architect-s11-f2-budgets.md")
THEME = os.path.join(GAME, "src-mirror", "ReplicatedStorage", "Shared", "Theme.luau")
WORLD = os.path.join(GAME, "world")
TOLERANCE = 0.011  # the spec's "each to 0.011" (C134's tolerance: one rounding step)
EDGE = 0.1  # a ledger decision this close to its cap is listed (a small cost change would flip it)
SPACING = 2  # studs between the synthetic crowd's players (SceneSum 7)
FULL, QUIET, MIN, OFF = "Full", "Quiet", "Min", "Off"
RANK = {OFF: 0, MIN: 1, QUIET: 2, FULL: 3}  # D2 step 6
TIERS = (FULL, QUIET, MIN)
ITEM, AURA, STREAM = "Item", "Aura", "Stream"
KIND_SLOT = {ITEM: "ItemFx", AURA: "Aura", STREAM: "DropTrail"}
SCENES = ("Hub", "MatchFight", "MatchWin")
PATHS = (("normal", False), ("lowEnd", True))


class Stop(Exception):
    def __init__(self, problems):
        super().__init__("\n".join(problems))
        self.problems = problems


def sha1_of(path):
    with open(path, "rb") as handle:
        return hashlib.sha1(handle.read()).hexdigest()


def rel(path):
    """A path under the game folder as the repo names it; any other path as it is."""
    inside = os.path.normcase(os.path.abspath(path)).startswith(os.path.normcase(GAME) + os.sep)
    return os.path.relpath(path, GAME).replace("\\", "/") if inside else os.path.abspath(path)


def round2(value):
    """CosFx's round2: math.floor(value * 100 + 0.5) / 100."""
    return math.floor(value * 100 + 0.5) / 100


def fix(value, places=4):
    """A reported number: rounded, never -0."""
    out = round(value + 0.0, places)
    return 0.0 if out == 0 else out


# ─── Luau table literals (Theme's Fx.Cos block and the spec's Theme block) ──────────────────────────────────────────────

LEX = re.compile(r"""
 (?P<space>\s+)
|(?P<long>--\[(?P<eq>=*)\[.*?\](?P=eq)\])
|(?P<comment>--[^\n]*)
|(?P<string>"(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)*')
|(?P<number>0[xX][0-9a-fA-F]+|(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)
|(?P<name>[A-Za-z_][A-Za-z0-9_]*)
|(?P<op>::|\.\.\.|\.\.|==|~=|<=|>=|.)
""", re.S | re.X)


def lex(text, start=0):
    """Tokens (kind, text) from start; spaces and comments dropped."""
    pos = start
    while pos < len(text):
        m = LEX.match(text, pos)
        kind = m.lastgroup if m.lastgroup != "eq" else "long"
        pos = m.end()
        if kind in ("space", "long", "comment"):
            continue
        yield kind, m.group(kind if kind != "long" else 0)


def table_tokens(text, start):
    """The tokens of the table constructor whose "{" is the first token at or after start."""
    out, depth = [], 0
    for tok in lex(text, start):
        if not out and tok[1] != "{":
            raise Stop(["luau: expected a table at %d, got %r" % (start, tok[1])])
        out.append(tok)
        if tok[1] == "{":
            depth += 1
        elif tok[1] == "}":
            depth -= 1
            if depth == 0:
                return out + [("end", "")]
    raise Stop(["luau: a table at %d never closes" % start])


def lua_value(toks, i):
    kind, text = toks[i]
    if text == "{":
        return lua_table(toks, i + 1)
    if kind == "string":
        return json.loads('"' + text[1:-1].replace('\\"', '"').replace("\\'", "'") + '"'), i + 1
    if kind == "number":
        return (int(text, 0) if re.match(r"^(0[xX][0-9a-fA-F]+|\d+)\Z", text) else float(text)), i + 1
    if text == "-" and toks[i + 1][0] == "number":
        value, j = lua_value(toks, i + 1)
        return -value, j
    if kind == "name" and text in ("true", "false", "nil"):
        return {"true": True, "false": False, "nil": None}[text], i + 1
    raise Stop(["luau: %r is not a literal (this reader takes tables, strings, numbers and booleans only)" % text])


def skip_type(toks, i):
    """Past a `:: <type>` cast: to the "," ";" or "}" that ends the field."""
    depth = 0
    while True:
        text = toks[i][1]
        if text in ("{", "(", "["):
            depth += 1
        elif text in ("}", ")", "]"):
            if depth == 0:
                return i
            depth -= 1
        elif text in (",", ";") and depth == 0:
            return i
        elif toks[i][0] == "end":
            raise Stop(["luau: a type cast runs off the table"])
        i += 1


def lua_table(toks, i):
    keyed, items = {}, []
    while toks[i][1] != "}":
        kind, text = toks[i]
        if kind == "name" and toks[i + 1][1] == "=":
            key, (value, i) = text, lua_value(toks, i + 2)
        elif text == "[":
            key, i = lua_value(toks, i + 1)
            if toks[i][1] != "]" or toks[i + 1][1] != "=":
                raise Stop(["luau: a [key] without ] ="])
            value, i = lua_value(toks, i + 2)
        else:
            key, (value, i) = None, lua_value(toks, i)
        if toks[i][1] == "::":
            i = skip_type(toks, i + 1)
        if key is None:
            items.append(value)
        elif key in keyed:
            raise Stop(["luau: key %r twice in one table" % (key,)])
        else:
            keyed[key] = value
        if toks[i][1] in (",", ";"):
            i += 1
        elif toks[i][1] != "}":
            raise Stop(["luau: %r where a , or } belongs" % toks[i][1]])
    if keyed and items:
        keyed.update({n: v for n, v in enumerate(items, 1)})
    return (keyed if keyed or not items else items), i + 1


def lua_parse(text, start=0):
    value, _ = lua_table(table_tokens(text, start), 1)
    return value


def theme_today(path, problems):
    """Theme.luau's Fx.Cos (the table that holds TemplatePrefix) and Fx.MaxFlashesPerSecond."""
    text = mf.read_text(path)
    cos = [m.end() - 1 for m in re.finditer(r"\bCos = \{", text) if "TemplatePrefix" in text[m.end():m.end() + 400]]
    flash = re.findall(r"\bMaxFlashesPerSecond = (\d+)", text)
    if len(cos) != 1 or len(flash) != 1:
        problems.append("%s: %d Fx.Cos tables and %d MaxFlashesPerSecond rows (one each expected)" % (rel(path), len(cos),
                                                                                                       len(flash)))
        raise Stop(problems)
    out = lua_parse(text, cos[0])
    out["MaxFlashesPerSecond"] = int(flash[0])
    return out


def theme_spec(doc, problems):
    """The spec's Theme block (Script Modifications, Theme): Caps, Quotas, Ladder, and the Item row's PauseAtWin."""
    blocks = [b for b in re.findall(r"```lua\n(.*?)```", doc, re.S) if re.match(r"\s*Caps = \{", b) and "Ladder = {" in b]
    if len(blocks) != 1:
        problems.append("spec: %d Theme blocks (Caps ... Ladder) where one is expected" % len(blocks))
        raise Stop(problems)
    block = blocks[0]
    out = lua_parse("{" + block + "}")
    pause = re.findall(r"PauseAtWin = (true|false)", block)
    if len(pause) != 1:
        problems.append("spec: the Theme block names Item.PauseAtWin %d times" % len(pause))
        raise Stop(problems)
    out["PauseAtWin"] = pause[0] == "true"
    return out


def check_ladder(spec, problems):
    lad = spec.get("Ladder", {})
    for scene in ("Hub", "Match"):
        for n, step in enumerate(lad.get(scene, []), 1):
            if (sorted(step) != ["Count", "Kind", "Tier", "Who"] or step["Who"] not in ("Own", "Other")
                    or step["Kind"] not in ("All", ITEM, AURA, STREAM) or step["Tier"] not in RANK
                    or not isinstance(step["Count"], int) or step["Count"] < 0):
                problems.append("spec: Ladder.%s step %d %s is not { Who, Kind, Tier, Count }" % (scene, n, step))
    for key in ("Floor", "KindOrder", "LeadRoles", "LeadAttachments", "DesignCrowd"):
        if key not in lad:
            problems.append("spec: Ladder has no %s" % key)
    if sorted(lad.get("KindOrder", [])) != sorted([ITEM, AURA, STREAM]):
        problems.append("spec: Ladder.KindOrder %s is not the three kinds" % lad.get("KindOrder"))


# ─── The templates, counted as CosFx.TemplateLive counts them ─────────────────────────────────────────────────────

def number_attr(attrs, name):
    """numberAttr: a number attribute (not a bool, not NaN), else None."""
    value = attrs.get(name)
    if isinstance(value, bool) or not isinstance(value, (int, float)) or value != value:
        return None
    return float(value)


def is_lead(emitter, lad):
    """CosFx.IsLead: Role in Ladder.LeadRoles, or the parent Attachment's name starts with a Ladder.LeadAttachments prefix."""
    role = emitter["attributes"].get("Role")
    return (isinstance(role, str) and role in lad["LeadRoles"]) or any(
        emitter["holder"].startswith(prefix) for prefix in lad["LeadAttachments"])


def emitter_live(e, tier, low_end, theme):
    """emitterLive, with the spec's Min branch (CosFx change 3)."""
    a = e["attributes"]
    count = number_attr(a, "EmitCount")
    if tier == MIN:
        if not e["lead"] or count is not None:
            return 0.0
        rate_quiet = number_attr(a, "RateQuiet")
        if rate_quiet is not None:
            return rate_quiet * theme["ItemLowEndRate"] * e["lifeMax"]
        low_rate = number_attr(a, "LowRate")
        return low_rate * e["lifeMax"] if low_rate is not None else 0.0
    if count is not None:
        low_count = number_attr(a, "LowCount")
        n = low_count if (low_end and low_count is not None) else count
        at = a.get("EmitAt")
        return n * (len(at.split(";")) if isinstance(at, str) else 1)
    rate_attr = number_attr(a, "Rate")
    loop = rate_attr if rate_attr is not None else e["rate"]
    pick = number_attr(a, "RateFull" if tier == FULL else "RateQuiet")
    base = pick if pick is not None else loop
    low_rate = number_attr(a, "LowRate")
    rate = base if not low_end else (low_rate if low_rate is not None else base * theme["ItemLowEndRate"])
    return rate * e["lifeMax"]


def template_live(emitters, tier, low_end, theme):
    if tier == OFF:
        return 0.0
    return round2(sum(emitter_live(e, tier, low_end, theme) for e in emitters))


def counts_of(emitters, theme):
    """{ full, quiet, low, lowQuiet, min, minLow }: TemplateLive at each tier and path."""
    return {"full": template_live(emitters, FULL, False, theme), "quiet": template_live(emitters, QUIET, False, theme),
            "low": template_live(emitters, FULL, True, theme), "lowQuiet": template_live(emitters, QUIET, True, theme),
            "min": template_live(emitters, MIN, False, theme), "minLow": template_live(emitters, MIN, True, theme)}


def plan_emitters(template, lad):
    out = []
    for p in template["plans"]:
        e = {"holder": p["attachment"], "texture": p["texture"], "rate": float(p["props"]["Rate"]), "lifeMax": float(p["life"]),
             "attributes": dict(p["attributes"])}
        e["lead"] = is_lead(e, lad)
        out.append(e)
    return out


def canon_attrs(text):
    out = {}
    for word in text.split(" ") if text else []:
        name, value = word.split("=", 1)
        if value in ("true", "false"):
            out[name] = value == "true"
        elif name in ff.STRING_ATTRIBUTES or name in ff.VECTOR_ATTRIBUTES:
            out[name] = value
        else:
            out[name] = float(value)
    return out


def canon_emitters(text, lad):
    """The emitters and the orbit attachments of one canonical text (make_fx_filing.canon_texts' E and A lines)."""
    emitters, orbits = [], set()
    for line in text.split("\n"):
        parts = line.split("|")
        if parts[0] == "A":
            if "OrbitR" in canon_attrs(parts[4]):
                orbits.add(parts[1])
        elif parts[0] == "E":
            if len(parts) != 26:
                raise Stop(["witness: an emitter line with %d fields: %s" % (len(parts), line[:80])])
            holder, texture = parts[1].split("/", 1)
            life = [float(v) for v in parts[4].split(",")]
            e = {"holder": holder, "texture": texture, "rate": float(parts[3]), "lifeMax": max(life),
                 "attributes": canon_attrs(parts[25])}
            e["lead"] = is_lead(e, lad)
            emitters.append(e)
    return emitters, orbits


def lead_faults(key, slot, emitters, orbits, counts):
    """Validate (CosFx change 9): exactly 1 lead per Aura and ItemFx template and 0 elsewhere; no lead with Flash or
    EmitCount; no lead under an orbit attachment; Min > 0 for every Aura and ItemFx, and Min below Quiet for items."""
    out = []
    leads = [e for e in emitters if e["lead"]]
    want = 1 if slot in ("Aura", "ItemFx") else 0
    if len(leads) != want:
        out.append("%s: %d leads (%d wanted)" % (key, len(leads), want))
    for e in leads:
        if number_attr(e["attributes"], "Flash") or number_attr(e["attributes"], "EmitCount") is not None:
            out.append("%s: lead %s/%s has Flash or EmitCount" % (key, e["holder"], e["texture"]))
        if e["holder"] in orbits:
            out.append("%s: lead %s/%s sits on an orbit attachment" % (key, e["holder"], e["texture"]))
    if slot in ("Aura", "ItemFx") and not (counts["min"] > 0 and counts["minLow"] > 0):
        out.append("%s: Min %s / %s is not above 0" % (key, counts["min"], counts["minLow"]))
    if slot == "ItemFx" and not (counts["min"] < counts["quiet"] and counts["minLow"] < counts["lowQuiet"]):
        out.append("%s: Min %s / %s is not below Quiet %s / %s" % (key, counts["min"], counts["minLow"], counts["quiet"],
                                                                  counts["lowQuiet"]))
    return out


def load_templates(theme, lad, problems):
    """The F2 plan's 34 templates, counted; the witness (43f + 43g read back) must count the same."""
    class Args:
        art = world = uploaded = None
    where = ff.Where(Args())
    try:
        plan, ids, digest, _sha, _used, _common, pending = ff.build_plans(where, False, f2=True)
    except ff.Problems as stop:
        raise Stop(["templates: " + p for p in stop.problems])
    if pending:
        problems.append("templates: uploads still pending %s (43g has not run with them)" % pending)
    canon = ff.canon_texts(mf.read_text(os.path.join(WORLD, ff.CHUNK)))
    redo_text = mf.read_text(os.path.join(WORLD, ff.F2_CHUNK))
    redone = ff.canon_texts(redo_text)
    canon.update(redone)
    want_all = re.findall(r"all (\d+), plan ([0-9a-f]{40})", redo_text)
    witness_all = ff.canon_all(canon)
    witness = {"chunks": [rel(os.path.join(WORLD, ff.CHUNK)), rel(os.path.join(WORLD, ff.F2_CHUNK))], "redone": sorted(redone),
               "all": witness_all, "studioAll": int(want_all[0][0]) if want_all else None,
               "plan": digest, "studioPlan": want_all[0][1] if want_all else None}
    if not want_all or witness["studioAll"] != witness_all or witness["studioPlan"] != digest:
        problems.append("witness: 43f + 43g read back as all %d plan %s; 43g's expected line says %s" % (
            witness_all, digest, want_all[:1]))
    out, faults, same = {}, [], 0
    for t in plan:
        key = t["key"]
        emitters = plan_emitters(t, lad)
        counts = counts_of(emitters, theme)
        w_emitters, w_orbits = canon_emitters(canon[key], lad)
        w_counts = counts_of(w_emitters, theme)
        orbits = {p["name"] for p in t["parts"] if "OrbitR" in p["attributes"]}
        leads_of = lambda es: sorted("%s/%s" % (e["holder"], e["texture"]) for e in es if e["lead"])  # noqa: E731
        if w_counts != counts or w_orbits != orbits or leads_of(w_emitters) != leads_of(emitters):
            problems.append("witness: %s counts %s in the plan, %s as built" % (key, counts, w_counts))
        else:
            same += 1
        budget = [float(b) for b in t["budget"]]
        if not all(abs(a - b) <= TOLERANCE for a, b in zip(budget, (counts["full"], counts["quiet"], counts["low"],
                                                                      counts["lowQuiet"]))):
            problems.append("templates: %s Fx* attributes %s are not its emitters' %s (C134 Rows)" % (key, budget, counts))
        faults += lead_faults(key, t["slot"], emitters, orbits, counts)
        out[key] = dict({"slot": t["slot"], "source": t["source"], "rarity": t["rarity"], "budget": budget}, **counts)
        out[key]["lead"] = ["%s/%s" % (e["holder"], e["texture"]) for e in emitters if e["lead"]]
    witness["templatesEqual"] = same
    return out, witness, {"pass": not faults, "faults": faults}


# ─── The ledger (D2) and its crowds (D3) ───────────────────────────────────────────────────────────────────────

def cost_at(c, tier):
    return 0.0 if tier == OFF else c["Cost"][tier]


def allocate(cands, scene_ladder, floor_on, cap, reserve, rules, ledger=True, break_on_fail=True):
    """CosFx.Allocate, D2 steps 1-7: ({ Key: Tier }, Ledger, decisions). ledger False is _SetLedger(false) (step 5 ignores
    the cap); break_on_fail False is the wrong rule the reference vector contrasts (a refusal skips instead of ending)."""
    lad = rules["Ladder"]
    kind_at = {k: n for n, k in enumerate(lad["KindOrder"])}
    tiers = {c["Key"]: OFF for c in cands}
    order = sorted((c for c in cands if c["Own"] or c["Distance"] <= rules["Range"]),
                   key=lambda c: (not c["Own"], c["Distance"], kind_at[c["Kind"]], c["Index"]))
    spent, floor = reserve, 0.0
    for c in order:  # step 3
        if floor_on and c["Cost"][MIN] > 0:
            tiers[c["Key"]] = MIN
            spent += c["Cost"][MIN]
            floor += c["Cost"][MIN]
    hard, stopped = 0, set()

    def own_upgrades():
        return sum(c["Cost"][FULL] - cost_at(c, tiers[c["Key"]]) for c in order
                   if c["Own"] and c["Cost"].get(FULL) is not None and RANK[tiers[c["Key"]]] < RANK[FULL])

    while spent + own_upgrades() > cap:  # step 4
        hosts = {}
        for c in order:
            if not c["Own"] and c["Host"] not in stopped and tiers[c["Key"]] != OFF:
                hosts.setdefault(c["Host"], (c["Distance"], c["Index"]))
        if not hosts:
            break
        far = max(hosts, key=lambda h: hosts[h])
        for c in order:
            if c["Host"] == far:
                spent -= cost_at(c, tiers[c["Key"]])
                floor -= cost_at(c, tiers[c["Key"]])
                tiers[c["Key"]] = OFF
        stopped.add(far)
        hard += 1
    granted, decisions = [], []
    for n_step, step in enumerate(scene_ladder, 1):  # step 5
        n = 0
        for c in order:
            if c["Host"] in stopped or (step["Who"] == "Own") != c["Own"]:
                continue
            if step["Kind"] != "All" and c["Kind"] != step["Kind"]:
                continue
            tier = tiers[c["Key"]]
            if RANK[tier] >= RANK[step["Tier"]] or c["Cost"].get(step["Tier"]) is None:
                continue
            delta = c["Cost"][step["Tier"]] - cost_at(c, tier)
            if ledger and spent + delta > cap:
                decisions.append({"step": n_step, "kind": c["Kind"], "distance": c["Distance"], "to": step["Tier"],
                                  "granted": False, "margin": fix(spent + delta - cap)})
                if break_on_fail:
                    break
                continue
            tiers[c["Key"]] = step["Tier"]
            spent += delta
            n += 1
            decisions.append({"step": n_step, "kind": c["Kind"], "distance": c["Distance"], "to": step["Tier"],
                              "granted": True, "margin": fix(cap - spent)})
            if step["Count"] > 0 and n >= step["Count"]:
                break
        granted.append(n)
    return tiers, {"cap": cap, "reserve": reserve, "floor": floor, "spent": spent, "hardStop": hard, "granted": granted}, decisions


def scene_kinds(scene, low_end, rules):
    kinds = {"Hub": [ITEM, AURA, STREAM], "MatchFight": [ITEM, STREAM],
             "MatchWin": [] if rules["PauseAtWin"] else [ITEM]}[scene]
    return [k for k in kinds if not (low_end and k == STREAM)]


def synthetic(scene, low_end, n, worst, rules, distances=None):
    """SceneSum 7's crowd: you at 0, the others at 2, 4, ... (or the given distances), each with the worst costs."""
    lad = rules["Ladder"]
    kinds = [k for k in lad["KindOrder"] if k in scene_kinds(scene, low_end, rules)]
    path = "lowEnd" if low_end else "normal"
    cands, index = [], 0
    for host in range(n):
        d = 0.0 if host == 0 else (distances[host] if distances else float(SPACING * host))
        for kind in kinds:
            index += 1
            cands.append({"Key": (host, kind), "Host": host, "Kind": kind, "Distance": d, "Own": host == 0,
                          "Index": index, "Cost": dict(worst[path][kind])})
    return cands


def scene_cap(scene, low_end, rules):
    caps = rules["Caps"]
    return (caps["Hub"] if scene == "Hub" else caps["Match"]) * (caps["LowEndShare"] if low_end else 1)


def scene_reserve(scene, low_end, worst, rules):
    q = rules["Quotas"]["Match"]
    path = "lowEnd" if low_end else "normal"
    if scene == "Hub":
        return 0.0
    out = q["KillFx"] * worst[path]["KillFx"]
    return out + (q["WinFx"] * worst[path]["WinFx"] if scene == "MatchWin" else 0.0)


def tier_counts(cands, tiers):
    out = {}
    for c in cands:
        row = out.setdefault(c["Kind"], {FULL: 0, QUIET: 0, MIN: 0, OFF: 0})
        row[tiers[c["Key"]]] += 1
    return out


def spend_by_kind(cands, tiers):
    out = {}
    for c in cands:
        out[c["Kind"]] = out.get(c["Kind"], 0.0) + cost_at(c, tiers[c["Key"]])
    return {k: fix(v) for k, v in out.items()}


def run_crowd(scene, low_end, n, worst, rules, ledger=True, distances=None):
    cands = synthetic(scene, low_end, n, worst, rules, distances)
    lad = rules["Ladder"]
    ladder = lad["Hub" if scene == "Hub" else "Match"]
    floor_on = bool(lad["Floor"].get("Hub" if scene == "Hub" else "Match"))
    cap = scene_cap(scene, low_end, rules)
    tiers, ledger_out, decisions = allocate(cands, ladder, floor_on, cap, scene_reserve(scene, low_end, worst, rules),
                                            rules, ledger)
    in_range = sum(1 for h in range(n) if h == 0 or (distances[h] if distances else SPACING * h) <= rules["Range"])
    return {"live": fix(ledger_out["spent"], 2), "spent": fix(ledger_out["spent"]), "cap": cap,
            "reserve": fix(ledger_out["reserve"]), "floor": fix(ledger_out["floor"]), "hardStop": ledger_out["hardStop"],
            "granted": ledger_out["granted"], "within": ledger_out["spent"] <= cap, "inRange": in_range,
            "tiers": tier_counts(cands, tiers), "byKind": spend_by_kind(cands, tiers),
            "closest": sorted((d for d in decisions), key=lambda d: d["margin"])[:2]}


def today_rank(scene, low_end, n, worst, quotas, rules):
    """Today's CosFx.Rank on the same crowd (the count quotas): the D3 "today" columns, and who is shown."""
    path = "lowEnd" if low_end else "normal"
    q = quotas["Hub" if scene == "Hub" else "Match"]
    total, shown = 0.0, set()
    kinds = {"Hub": (ITEM, AURA, STREAM), "MatchFight": (ITEM, STREAM), "MatchWin": ()}[scene]
    for kind in kinds:
        full_q = q["ItemFull" if kind == ITEM else kind]
        quiet_q = q["ItemQuiet"] if kind == ITEM else 0
        full = quiet = 0
        for host in range(n):
            if host and SPACING * host > rules["Range"]:
                continue
            if full < full_q:
                full += 1
                total += worst[path][kind][FULL]
            elif quiet < quiet_q:
                quiet += 1
                total += worst[path][kind][QUIET]
            else:
                continue
            if kind != STREAM:
                shown.add(host)
    if scene != "Hub":
        total += q["KillFx"] * worst[path]["KillFx"] + (q["WinFx"] * worst[path]["WinFx"] if scene == "MatchWin" else 0)
    return fix(total, 2), len(shown)


def max_crowd(scene, low_end, worst, rules):
    """CosFx.MaxCrowd: the largest n whose reserve + n x the per-player floor + your own Full upgrades fit the cap."""
    path = "lowEnd" if low_end else "normal"
    kinds = scene_kinds(scene, low_end, rules)
    per = sum(worst[path][k][MIN] for k in kinds if worst[path][k][MIN] > 0)
    own = sum(worst[path][k][FULL] - (worst[path][k][MIN] if worst[path][k][MIN] > 0 else 0) for k in kinds)
    cap, reserve = scene_cap(scene, low_end, rules), scene_reserve(scene, low_end, worst, rules)
    if per <= 0:
        return None, per, own
    n = 0
    while reserve + (n + 1) * per + own <= cap:
        n += 1
    return n, per, own


def spread(n, rules):
    """A crowd of n inside Range: the others at min(2, Range / (n - 1)) apart (the farthest at most Range)."""
    step = min(float(SPACING), rules["Range"] / max(1, n - 1))
    return [0.0] + [min(step * i, float(rules["Range"])) for i in range(1, n)]  # no rounding step past Range


# A mixed crowd (real per-template costs): D3's uniform worst rows give every candidate of a step one cost, so they cannot
# tell break-on-fail (D2 step 5, "no skipping") from skipping past a refusal; this vector can, and the twin records both.
VECTOR = {"scene": "Hub", "path": "normal", "players": 24, "own": ("Fx_Mythic_FlameHalo", "Fx_Aura_Void", "Fx_Trail_Void"),
          "items": ("Fx_Mythic_FlameHalo", "Fx_Legendary_Thunder"), "aura": "Fx_Aura_Fireflies", "stream": "Fx_Trail_Void"}


def vector(templates, rules):
    """VECTOR's crowd: you at 0 wearing VECTOR.own; the others at 2, 4, ... wearing VECTOR.items in turn, VECTOR.aura and
    VECTOR.stream; each candidate costs its own template's TemplateLive (CosmeticFx's Costs). Allocate with break-on-fail
    (the spec) and with skipping (the wrong rule), and say whether they differ."""
    low = VECTOR["path"] == "lowEnd"
    fields = ("low", "lowQuiet", "minLow") if low else ("full", "quiet", "min")

    def cost(key):
        return dict(zip((FULL, QUIET, MIN), (templates[key][f] for f in fields)))

    cands, index = [], 0
    for host in range(VECTOR["players"]):
        wear = VECTOR["own"] if host == 0 else (VECTOR["items"][(host - 1) % len(VECTOR["items"])], VECTOR["aura"], VECTOR["stream"])
        for kind, key in zip((ITEM, AURA, STREAM), wear):
            if kind not in scene_kinds(VECTOR["scene"], low, rules):
                continue
            index += 1
            cands.append({"Key": (host, kind), "Host": host, "Kind": kind, "Distance": float(SPACING * host), "Own": host == 0,
                          "Index": index, "Cost": cost(key), "Template": key})
    lad = rules["Ladder"]
    cap = scene_cap(VECTOR["scene"], low, rules)
    out = {"what": VECTOR, "cap": cap}
    for name, rule in (("breakOnFail", True), ("skipping", False)):
        tiers, ledger, _ = allocate(cands, lad["Hub"], bool(lad["Floor"]["Hub"]), cap, 0.0, rules, break_on_fail=rule)
        out[name] = {"live": fix(ledger["spent"], 2), "granted": ledger["granted"],
                     "tiers": [[c["Distance"], c["Kind"], c["Template"], tiers[c["Key"]]] for c in cands]}
    out["differs"] = out["breakOnFail"]["tiers"] != out["skipping"]["tiers"]
    return out


# ─── The spec's numbers ─────────────────────────────────────────────────────────────────────────────────────

def numbers(text):
    return [float(x) for x in re.findall(r"\d+(?:\.\d+)?", text)]


def ints(text):
    return [int(x) for x in re.findall(r"\d+", text)]


def section(doc, start, end, problems):
    a = doc.find(start)
    b = doc.find(end, a + len(start)) if a >= 0 else -1
    if a < 0 or b < 0:
        problems.append("spec: no section from %r to %r" % (start, end))
        raise Stop(problems)
    return doc[a:b]


def table_rows(text):
    out = {}
    for line in text.split("\n"):
        m = re.match(r"^\| (\d+) \|(.*)\|\s*$", line)
        if m:
            out[int(m.group(1))] = [c.strip() for c in m.group(2).split("|")]
    return out


def one(pattern, text, what, problems):
    """The match of pattern in text, each "#" in it a number group (the spec's sentences, read as written)."""
    m = re.search(pattern.replace("#", r"(\d+(?:\.\d+)?)"), text)
    if not m:
        problems.append("spec: no %s (%s)" % (what, pattern))
        raise Stop(problems)
    return m


def floats(m):
    return [float(x) for x in m.groups()]


def spec_numbers(doc, problems):
    """Every number the spec states that this tool reproduces (D1's Min line, D3, the Overview's 80-cap sum, FxHarness)."""
    d3 = section(doc, "### D3.", "### D4.", problems)
    town_n = section(d3, "Town, normal path", "Town, low-end path", problems)
    town_l = section(d3, "Town, low-end path", "Match, Mythic full", problems)
    match = section(d3, "Match, Mythic full", "Limits (", problems)
    spec = {"town": {"normal": {}, "lowEnd": {}}, "match": {}}
    for n, c in table_rows(town_n).items():  # players | design | items F/Q/Min | auras F/Min | streams | today | approved | full
        today = numbers(c[4])
        spec["town"]["normal"][n] = {"live": numbers(c[0])[0], "items": ints(c[1]), "auras": ints(c[2]),
                                     "streams": ints(c[3]), "today": today[0], "todayShown": int(today[1]),
                                     "approved": numbers(c[5])[0], "allFull": numbers(c[6])[0]}
    for n, c in table_rows(town_l).items():  # players | design | items F/Q/Min | auras F/Min | approved | full
        spec["town"]["lowEnd"][n] = {"live": numbers(c[0])[0], "items": ints(c[1]), "auras": ints(c[2]),
                                     "approved": numbers(c[3])[0], "allFull": numbers(c[4])[0]}
    for n, c in table_rows(match).items():  # players | fight | items, streams | win | items | low fight | low win | today | full
        lf, lw, every = numbers(c[4]), numbers(c[5]), c[7]
        row = {"fight": numbers(c[0])[0], "fightItems": ints(c[1])[:3], "fightStreams": ints(c[1])[3],
               "win": numbers(c[2])[0], "winItems": ints(c[3]), "lowFight": lf[0], "lowFightItems": [int(x) for x in lf[1:]],
               "lowWin": lw[0], "lowWinItems": [int(x) for x in lw[1:]], "todayFight": numbers(c[6])[0],
               "todayWin": numbers(c[6])[1], "fullEveryone": numbers(every)[0],
               "fullEveryoneLow": floats(one(r"low-end #", every, "low-end full on every wearer", problems))[0]}
        if "with all streams" in every:
            row["fullEveryoneEveryStream"] = floats(one(r"\(# with all streams", every, "all streams", problems))[0]
        spec["match"][n] = row
    w = floats(one(r"aura # / # Min; stream #; item # / # / # Min; KillFx # \(#\); WinFx # \(#\)", d3, "D3 worst rows",
                   problems))
    spec["worst"] = dict(zip(("auraFull", "auraMin", "stream", "itemFull", "itemQuiet", "itemMin", "killFx", "killFxLow",
                              "winFx", "winFxLow"), w))
    spec["reserve"] = dict(zip(("fight", "fightLow", "win", "winLow"), floats(one(
        r"\(# / #\)\. Reserve at the win: \+ 1 WinFx \(# / #\)", d3, "D3 reserves", problems))))
    g = [int(x) for x in floats(one(r"Hub # / # low-end; MatchFight # / #; MatchWin # / #", d3, "D3 limits", problems))]
    spec["maxCrowd"] = {"Hub": g[0:2], "MatchFight": g[2:4], "MatchWin": g[4:6]}
    spec["control"] = dict(zip(("items", "auras", "streams", "live", "cap"), floats(one(
        r"gives # items \+ # auras \+ # streams = \*\*# > #\*\*", d3, "D3 control", problems))))
    spec["room"] = floats(one(r"Room: unchanged at # / #", d3, "D3 Room", problems))
    d1 = re.search(r"Min live per template \(FxHarness MIN column\):([^\n]*)", doc)
    if not d1:
        problems.append("spec: no D1 Min line")
        raise Stop(problems)
    d1 = d1.group(1)
    aura = floats(one(r"Aura_Fireflies, Leaves, Frost, Ember, Void # each", d1, "D1 aura Min", problems))[0]
    spec["min"] = {"Fx_Aura_" + name: aura for name in ("Fireflies", "Leaves", "Frost", "Ember", "Void")}
    spec["min"].update({"Fx_Mythic_" + name: float(v) for name, v in re.findall(r"Mythic_(\w+) (\d+(?:\.\d+)?) \(", d1)})
    spec["minLegendary"] = floats(one(r"the 4 Legendary # each", d1, "D1 Legendary Min", problems))[0]
    spec["minTrail"] = floats(one(r"every trail #", d1, "D1 trail Min", problems))[0]
    spec["cap80"] = dict(zip(("reserve", "floor", "own", "total"), floats(one(
        r"\(# reserved \+ # \+ # = #\)", doc, "Overview's 80-cap sum", problems))))
    harness = re.search(r"\*\*FxHarness\*\*([^\n]*)", doc)
    if not harness:
        problems.append("spec: no FxHarness line")
        raise Stop(problems)
    harness = harness.group(1)
    spec["harnessBudgets"] = {name: [float(v) for v in values.split(",")]
                              for names, values in re.findall(r"((?:Fx_\w+(?:, | and )?)+) \{ ([\d., ]+) \}", harness)
                              for name in re.findall(r"Fx_\w+", names)}
    spec["harnessCrowd"] = {scene: {int(n): [float(a), float(b)] for n, a, b in re.findall(r"(\d+) = ([\d.]+\d) / ([\d.]+\d)", body)}
                            for scene, body in re.findall(r"(Hub|MatchFight|MatchWin) \{ ((?:\d+ = [\d.]+ / [\d.]+(?:, )?)+) \}",
                                                          harness)}
    spec["harnessRoom"] = floats(one(r"Room \{ # / # \}", harness, "FxHarness Room", problems))
    g = [int(x) for x in floats(one(r"MAXCROWD \{ Hub # / #, MatchFight # / #, MatchWin # / # \}", harness, "MAXCROWD",
                                    problems))]
    spec["harnessMaxCrowd"] = {"Hub": g[0:2], "MatchFight": g[2:4], "MatchWin": g[4:6]}
    spec["harnessControl"] = floats(one(r"CONTROL_NOLEDGER = #", harness, "CONTROL_NOLEDGER", problems))[0]
    return spec


# ─── The run ────────────────────────────────────────────────────────────────────────────────────────────────

def worst_rows(templates):
    """Per path and kind the worst cost per tier: Full and Quiet from the Budget attributes (CosFx.Worst), Min from
    TemplateLive; and the KillFx and WinFx worst Budget (the reserves)."""
    def by_slot(slot):
        return [t for t in templates.values() if t["slot"] == slot]

    out = {}
    for path, low in PATHS:
        fields = (2, 3) if low else (0, 1)
        row = {}
        for kind, slot in KIND_SLOT.items():
            ts = by_slot(slot)
            row[kind] = {FULL: max(t["budget"][fields[0]] for t in ts), QUIET: max(t["budget"][fields[1]] for t in ts),
                         MIN: max(t["minLow" if low else "min"] for t in ts)}
            live = (max(t["low" if low else "full"] for t in ts), max(t["lowQuiet" if low else "quiet"] for t in ts))
            if (row[kind][FULL], row[kind][QUIET]) != live:
                raise Stop(["worst %s %s: Budget attributes %s, TemplateLive %s" % (path, kind, row[kind], live)])
        for slot in ("KillFx", "WinFx"):
            row[slot] = max(t["budget"][2 if low else 0] for t in by_slot(slot))
        out[path] = row
    return out


class Repro:
    def __init__(self):
        self.rows = []

    def add(self, what, spec, computed, source):
        """Counts (int lists) must be equal; numbers (and float lists) within TOLERANCE."""
        if (computed is None or (isinstance(computed, list) and None in computed)):
            self.rows.append({"what": what, "source": source, "spec": spec, "computed": computed, "diff": None, "pass": False})
            return
        if isinstance(spec, list) or isinstance(computed, list):
            exact = all(isinstance(v, int) for v in list(spec) + list(computed))
            diff = [(c - s) if exact else fix(c - s) for s, c in zip(spec, computed)] if len(spec) == len(computed) else None
            ok = diff is not None and all(abs(d) <= (0 if exact else TOLERANCE) for d in diff)
        else:
            diff = fix(computed - spec)
            ok = abs(computed - spec) <= TOLERANCE
        self.rows.append({"what": what, "source": source, "spec": spec, "computed": computed, "diff": diff, "pass": ok})


def build(problems):
    doc = mf.read_text(SPEC)
    today = theme_today(THEME, problems)
    spec_theme = theme_spec(doc, problems)
    check_ladder(spec_theme, problems)
    if problems:
        raise Stop(problems)
    rules = {"Caps": spec_theme["Caps"], "Quotas": spec_theme["Quotas"], "Ladder": spec_theme["Ladder"],
             "PauseAtWin": spec_theme["PauseAtWin"], "Range": today["Range"], "ItemLowEndRate": today["Item"]["LowEndRate"]}
    mirror = {k: today.get(k) for k in ("Caps", "Quotas", "Ladder")}
    if "Ladder" in today:
        same = mirror == {k: spec_theme[k] for k in mirror} and today["Item"].get("PauseAtWin") == spec_theme["PauseAtWin"]
        if not same:
            problems.append("theme: the mirror's Caps, Quotas, Ladder or Item.PauseAtWin are not the spec's")
        mirror_state = "the mirror's Theme carries the Ladder; Caps, Quotas, Ladder and PauseAtWin %s the spec's" % (
            "equal" if same else "DIFFER FROM")
    else:
        mirror_state = ("the mirror's Theme has no Ladder yet (Build Order 1b prepares it); today it reads Caps %s" %
                        json.dumps(today["Caps"], sort_keys=True))
    # Today's count quotas (Slice 11 decision 10) as f2-checks.json records them, so the "today" columns survive 1b; while
    # the mirror's Theme still holds the count quotas they must be the same rows
    f2 = json.loads(mf.read_text(F2_CHECKS))
    quotas_today = f2["quotas"]["after"]["quotas"]
    if "Aura" in today["Quotas"].get("Hub", {}) and today["Quotas"] != quotas_today:
        problems.append("theme: the mirror's count quotas %s are not f2-checks.json's %s" % (today["Quotas"], quotas_today))
    templates, witness, leads = load_templates(rules, spec_theme["Ladder"], problems)
    spec = spec_numbers(doc, problems)
    worst = worst_rows(templates)
    r = Repro()
    lad = rules["Ladder"]
    crowds = {}

    # D3: every crowd, both paths, with the ledger
    for scene in SCENES:
        crowds[scene] = {}
        for path, low in PATHS:
            sizes = lad["DesignCrowd"]["Hub" if scene == "Hub" else "Match"]
            crowds[scene][path] = {str(n): run_crowd(scene, low, n, worst, rules) for n in sizes}
            for n in sizes:
                row = crowds[scene][path][str(n)]
                t, q = today_rank(scene, low, n, worst, quotas_today, rules)
                row["today"], row["todayShown"] = t, q
                if scene == "Hub":
                    a, s, i = worst[path][AURA], worst[path][STREAM], worst[path][ITEM]
                    s_full = 0.0 if low else s[FULL]
                    row["approved"] = fix(sum(a[FULL] + s_full + (i[FULL] if h < 2 else i[QUIET]) for h in range(n)), 2)
                    row["allFull"] = fix(n * (a[FULL] + s_full + i[FULL]), 2)
                elif scene == "MatchFight":
                    s_full = 0.0 if low else worst[path][STREAM][FULL]
                    res = scene_reserve("MatchFight", low, worst, rules)
                    streams = min(n, quotas_today["Match"]["Stream"])
                    row["fullEveryone"] = fix(res + streams * s_full + n * worst[path][ITEM][FULL], 2)
                    row["fullEveryoneEveryStream"] = fix(res + n * s_full + n * worst[path][ITEM][FULL], 2)

    def tc(row, kind, tiers_):
        return [row["tiers"].get(kind, {}).get(x, 0) for x in tiers_]

    for n, s in sorted(spec["town"]["normal"].items()):
        row = crowds["Hub"]["normal"].get(str(n))
        if row is None:
            problems.append("spec: town %d is not a DesignCrowd" % n)
            continue
        src = "D3 town normal"
        r.add("town normal %d: this design" % n, s["live"], row["live"], src)
        r.add("town normal %d: items F/Q/Min" % n, s["items"], tc(row, ITEM, TIERS), src)
        r.add("town normal %d: auras F/Min" % n, s["auras"], tc(row, AURA, (FULL, MIN)), src)
        r.add("town normal %d: streams" % n, s["streams"], tc(row, STREAM, (FULL,)), src)
        r.add("town normal %d: today's 6/6 guard" % n, s["today"], row["today"], src)
        r.add("town normal %d: today shown" % n, [s["todayShown"]], [row["todayShown"]], src)
        r.add("town normal %d: everyone at approved strength" % n, s["approved"], row["approved"], src)
        r.add("town normal %d: everyone full" % n, s["allFull"], row["allFull"], src)
    for n, s in sorted(spec["town"]["lowEnd"].items()):
        row = crowds["Hub"]["lowEnd"][str(n)]
        src = "D3 town low-end"
        r.add("town low-end %d: this design" % n, s["live"], row["live"], src)
        r.add("town low-end %d: items F/Q/Min" % n, s["items"], tc(row, ITEM, TIERS), src)
        r.add("town low-end %d: auras F/Min" % n, s["auras"], tc(row, AURA, (FULL, MIN)), src)
        r.add("town low-end %d: approved strength" % n, s["approved"], row["approved"], src)
        r.add("town low-end %d: everyone full" % n, s["allFull"], row["allFull"], src)
    for n, s in sorted(spec["match"].items()):
        fn, wn = crowds["MatchFight"]["normal"][str(n)], crowds["MatchWin"]["normal"][str(n)]
        fl, wl = crowds["MatchFight"]["lowEnd"][str(n)], crowds["MatchWin"]["lowEnd"][str(n)]
        src = "D3 match"
        r.add("match %d: fight" % n, s["fight"], fn["live"], src)
        r.add("match %d: fight items F/Q/Min" % n, s["fightItems"], tc(fn, ITEM, TIERS), src)
        r.add("match %d: fight streams" % n, [s["fightStreams"]], tc(fn, STREAM, (FULL,)), src)
        r.add("match %d: win" % n, s["win"], wn["live"], src)
        r.add("match %d: win items F/Q/Min" % n, s["winItems"], tc(wn, ITEM, TIERS), src)
        r.add("match %d: low-end fight" % n, s["lowFight"], fl["live"], src)
        r.add("match %d: low-end fight items F/Q/Min" % n, s["lowFightItems"], tc(fl, ITEM, TIERS), src)
        r.add("match %d: low-end win" % n, s["lowWin"], wl["live"], src)
        r.add("match %d: low-end win items F/Q/Min" % n, s["lowWinItems"], tc(wl, ITEM, TIERS), src)
        r.add("match %d: today fight (quiet x2)" % n, s["todayFight"], fn["today"], src)
        r.add("match %d: today win" % n, s["todayWin"], wn["today"], src)
        r.add("match %d: full on every wearer" % n, s["fullEveryone"], fn["fullEveryone"], src)
        r.add("match %d: full on every wearer, low-end" % n, s["fullEveryoneLow"], fl["fullEveryone"], src)
        if "fullEveryoneEveryStream" in s:
            r.add("match %d: full on every wearer, every stream" % n, s["fullEveryoneEveryStream"],
                  fn["fullEveryoneEveryStream"], src)

    # D3 header: the worst rows and the reserves
    nw, lw = worst["normal"], worst["lowEnd"]
    for what, s, c in (("aura Full", "auraFull", nw[AURA][FULL]), ("aura Min", "auraMin", nw[AURA][MIN]),
                       ("stream Full", "stream", nw[STREAM][FULL]), ("item Full", "itemFull", nw[ITEM][FULL]),
                       ("item Quiet", "itemQuiet", nw[ITEM][QUIET]), ("item Min", "itemMin", nw[ITEM][MIN]),
                       ("KillFx", "killFx", nw["KillFx"]), ("KillFx low-end", "killFxLow", lw["KillFx"]),
                       ("WinFx", "winFx", nw["WinFx"]), ("WinFx low-end", "winFxLow", lw["WinFx"])):
        r.add("worst row: " + what, spec["worst"][s], c, "D3 header")
    for what, s, scene, low in (("MatchFight", "fight", "MatchFight", False), ("MatchFight low-end", "fightLow", "MatchFight", True),
                                ("MatchWin", "win", "MatchWin", False), ("MatchWin low-end", "winLow", "MatchWin", True)):
        r.add("reserve: " + what, spec["reserve"][s], scene_reserve(scene, low, worst, rules), "D3 match")

    # The control: _SetLedger(false), Hub 24, normal
    ctl_n = max(lad["DesignCrowd"]["Hub"])
    ctl = run_crowd("Hub", False, ctl_n, worst, rules, ledger=False)
    control = {"scene": "Hub", "players": ctl_n, "path": "normal", "live": ctl["live"], "cap": ctl["cap"],
               "over": ctl["spent"] > ctl["cap"], "byKind": ctl["byKind"], "tiers": ctl["tiers"], "granted": ctl["granted"]}
    r.add("control Hub %d no ledger: live" % ctl_n, spec["control"]["live"], ctl["live"], "D3 control")
    r.add("control Hub %d no ledger: items" % ctl_n, spec["control"]["items"], ctl["byKind"].get(ITEM, 0), "D3 control")
    r.add("control Hub %d no ledger: auras" % ctl_n, spec["control"]["auras"], ctl["byKind"].get(AURA, 0), "D3 control")
    r.add("control Hub %d no ledger: streams" % ctl_n, spec["control"]["streams"], ctl["byKind"].get(STREAM, 0), "D3 control")
    r.add("control Hub %d no ledger: over the cap" % ctl_n, [1], [1 if control["over"] else 0], "D3 control")
    r.add("FxHarness CONTROL_NOLEDGER", spec["harnessControl"], ctl["live"], "FxHarness")

    # MaxCrowd, by the formula and on the ledger (a crowd spread inside Range)
    limits = {}
    for scene in SCENES:
        limits[scene] = {}
        for path, low in PATHS:
            n, per, own = max_crowd(scene, low, worst, rules)
            limits[scene][path] = {"maxCrowd": n, "floorPerPlayer": fix(per), "ownFullUpgrades": fix(own),
                                   "reserve": fix(scene_reserve(scene, low, worst, rules)), "cap": scene_cap(scene, low, rules)}
            if n is None:  # no candidate has a floor (e.g. PauseAtWin): no crowd size ever hard-stops
                limits[scene][path].update(unbounded=True, proved=True)
            else:
                at = run_crowd(scene, low, n, worst, rules, distances=spread(n, rules))
                past = run_crowd(scene, low, n + 1, worst, rules, distances=spread(n + 1, rules))
                shown = all(v.get(OFF, 0) == 0 for k, v in at["tiers"].items() if k in (ITEM, AURA))
                limits[scene][path].update(
                    ledgerAtMax={"hardStop": at["hardStop"], "live": at["live"], "everyItemAndAuraShown": shown},
                    ledgerPastMax={"hardStop": past["hardStop"], "live": past["live"]},
                    proved=at["hardStop"] == 0 and past["hardStop"] >= 1 and shown)
            if not limits[scene][path]["proved"]:
                problems.append("maxCrowd %s %s: the ledger does not hard-stop exactly past %s" % (scene, path, n))
            k = 0 if path == "normal" else 1
            r.add("MaxCrowd %s %s" % (scene, path), [spec["maxCrowd"][scene][k]], [n], "D3 limits")
            r.add("FxHarness MAXCROWD %s %s" % (scene, path), [spec["harnessMaxCrowd"][scene][k]], [n], "FxHarness")
    largest_mode = max(lad["DesignCrowd"]["Match"])
    holds = lambda s, p, need: limits[s][p]["maxCrowd"] is None or limits[s][p]["maxCrowd"] >= need  # noqa: E731
    never_in_modes = all(holds(s, p, largest_mode) for s in ("MatchFight", "MatchWin") for p, _ in PATHS)
    hub_holds = all(holds("Hub", p, max(lad["DesignCrowd"]["Hub"])) for p, _ in PATHS)

    # Room (the quota sum, unchanged) and the Overview's 80-cap sum
    room = {}
    for path, low in PATHS:
        q = rules["Quotas"]["Room"]
        w = worst[path]
        share = rules["Caps"]["LowEndShare"] if low else 1
        room[path] = fix(q["Aura"] * w[AURA][FULL] + q["Stream"] * w[STREAM][FULL] + q["ItemFull"] * w[ITEM][FULL]
                         + q["KillFx"] * w["KillFx"] + q["WinFx"] * w["WinFx"] + q["Sparkle"] * share, 2)
    r.add("Room normal", spec["room"][0], room["normal"], "D3 Room")
    r.add("Room low-end", spec["room"][1], room["lowEnd"], "D3 Room")
    r.add("FxHarness Room normal", spec["harnessRoom"][0], room["normal"], "FxHarness")
    r.add("FxHarness Room low-end", spec["harnessRoom"][1], room["lowEnd"], "FxHarness")
    cap80_n = largest_mode
    cap80 = {"reserve": scene_reserve("MatchWin", False, worst, rules), "floor": cap80_n * nw[ITEM][MIN],
             "own": nw[ITEM][FULL] - nw[ITEM][MIN]}
    cap80["total"] = fix(cap80["reserve"] + cap80["floor"] + cap80["own"], 2)
    r.add("Overview: MatchWin %d at the old cap 80 (reserve + floor + your Full)" % cap80_n, spec["cap80"]["total"],
          cap80["total"], "Overview")

    # FxHarness CROWD (the spec's second copy of D3's design column)
    for scene, rows in sorted(spec["harnessCrowd"].items()):
        for n, (normal, low) in sorted(rows.items()):
            got = crowds[scene]
            r.add("FxHarness CROWD %s %d normal" % (scene, n), normal, got["normal"][str(n)]["live"], "FxHarness")
            r.add("FxHarness CROWD %s %d low-end" % (scene, n), low, got["lowEnd"][str(n)]["live"], "FxHarness")

    # D1 Min and FxHarness BUDGETS, per template
    for key, t in sorted(templates.items()):
        want = spec["min"].get(key)
        if want is None and t["slot"] == "ItemFx" and t["rarity"] == "Legendary":
            want = spec["minLegendary"]
        if want is None and t["slot"] == "DropTrail":
            want = spec["minTrail"]
        if want is not None:
            r.add("D1 Min %s normal" % key, want, t["min"], "D1")
            r.add("D1 Min %s low-end" % key, want, t["minLow"], "D1")
    for key, want in sorted(spec["harnessBudgets"].items()):
        t = templates.get(key)
        if t is None:
            problems.append("spec: FxHarness BUDGETS names %s, no template" % key)
            continue
        r.add("FxHarness BUDGETS %s full/quiet/low/lowQuiet" % key, want,
              [float(t[f]) for f in ("full", "quiet", "low", "lowQuiet")], "FxHarness")

    # My round 2 numbers: f2-checks.json's PARTICLE TABLE and crowd scenarios
    by_source = {t["source"]: (k, t) for k, t in templates.items()}
    table_same = 0
    for source, c in sorted(f2["costs"]["after"].items()):
        key, t = by_source[source]
        got = [t["full"], t["quiet"], t["low"], t["lowQuiet"]]
        want = [c["full"], c["quiet"], c["low"], c["lowQuiet"]]
        if all(abs(a - b) <= TOLERANCE for a, b in zip(got, want)):
            table_same += 1
        else:
            problems.append("f2-checks: %s costs %s, TemplateLive %s" % (source, want, got))
    scen = f2["scenarios"]["after"]
    scen_same = 0
    for n, s in scen["town"].items():
        for field, path, col in (("rank", "normal", "approved"), ("rankLow", "lowEnd", "approved"),
                                 ("allFull", "normal", "allFull"), ("allFullLow", "lowEnd", "allFull")):
            got = crowds["Hub"][path].get(n, {}).get(col)
            scen_same += got is not None and abs(got - s[field]) <= TOLERANCE
            if got is None or abs(got - s[field]) > TOLERANCE:
                problems.append("f2-checks: town %s %s %s, this tool %s" % (n, field, s[field], got))
    for n, s in scen["match"].items():
        for field, path, col in (("fullEveryone", "normal", "fullEveryone"), ("fullEveryoneLow", "lowEnd", "fullEveryone"),
                                 ("fullEveryoneEveryStream", "normal", "fullEveryoneEveryStream"),
                                 ("quietRank", "normal", "today")):
            got = crowds["MatchFight"][path].get(n, {}).get(col)
            scen_same += got is not None and abs(got - s[field]) <= TOLERANCE
            if got is None or abs(got - s[field]) > TOLERANCE:
                problems.append("f2-checks: match %s %s %s, this tool %s" % (n, field, s[field], got))

    vec = vector(templates, rules)
    edges = []
    for scene in SCENES:
        for path, _ in PATHS:
            for n, row in crowds[scene][path].items():
                for d in row["closest"]:
                    if d["margin"] < EDGE:
                        edges.append(dict({"scene": scene, "path": path, "players": int(n)}, **d))
    design_within = all(row["within"] and row["hardStop"] == 0 for s in SCENES for p, _ in PATHS
                        for row in crowds[s][p].values())
    reproduced = all(x["pass"] for x in r.rows)
    summary = {
        "reproduced": "PASS" if reproduced else "FAIL",
        "rows": "%d of %d" % (sum(1 for x in r.rows if x["pass"]), len(r.rows)),
        "witness": "PASS" if witness["templatesEqual"] == len(templates) and witness["all"] == witness["studioAll"] else "FAIL",
        "leadRules": "PASS" if leads["pass"] else "FAIL",
        "everyDesignCrowdWithinItsCap": "PASS" if design_within else "FAIL",
        "maxCrowdProvedOnTheLedger": "PASS" if all(limits[s][p]["proved"] for s in SCENES for p, _ in PATHS) else "FAIL",
        "hardStopNeverInAMode": "PASS" if never_in_modes else "FAIL",
        "hubHoldsEveryDesignCrowd": "PASS" if hub_holds else "FAIL",
        "f2ChecksParticleTable": "PASS" if table_same == len(f2["costs"]["after"]) else "FAIL",
        "f2ChecksScenarios": "PASS" if scen_same == 4 * len(scen["town"]) + 4 * len(scen["match"]) else "FAIL",
        "breakOnFailVectorDistinguishes": "PASS" if vec["differs"] else "FAIL",
        "inputsAgree": "PASS" if not problems else "FAIL",
    }
    inputs = {rel(p): sha1_of(p) for p in [SPEC, THEME, F2_CHECKS, os.path.join(WORLD, ff.CHUNK), os.path.join(WORLD, ff.F2_CHUNK)]
              + [os.path.join(FX_ART, x) for x in ("fx-manifest.json", "fx-checks.json", "mythic/mythic-manifest.json",
                                                    "mythic/hosts-r2/hosts-manifest.json", "legendary/legendary-manifest.json",
                                                    "legendary/hosts-r2/hosts-manifest.json", "f2/f2-manifest.json",
                                                    "uploaded-fx.json")]
              + [os.path.join(KIT, x) for x in ("make_fx_tex.py", "make_fx_filing.py", "make_filing.py")]}
    out = {
        "version": 1,
        "what": "Slice 11 F round 2 budgets (roblox-architect-s11-f2-budgets.md D1-D3, approved 2026-11-19): the Min tier, the "
                "one nearest-first ledger over SceneSum's synthetic crowds, the no-ledger control and MaxCrowd, counted from "
                "the 34 templates as 43f and 43g build them (CosFx.TemplateLive units). Written by tools/kit/make_fx_ladder.py.",
        "inputs": dict(sorted(inputs.items())),
        "theme": {"rules": {k: rules[k] for k in ("Caps", "Quotas", "Range", "ItemLowEndRate", "PauseAtWin")},
                  "ladder": rules["Ladder"], "today": {"Caps": today["Caps"], "Range": today["Range"],
                                                       "countQuotas": quotas_today},
                  "todayMaxFlashesPerSecond": today["MaxFlashesPerSecond"], "mirror": mirror_state},
        "witness": witness,
        "templates": dict(sorted(templates.items())),
        "leadRules": leads,
        "worst": {p: {k: (v if not isinstance(v, dict) else {t: v[t] for t in TIERS}) for k, v in w.items()}
                  for p, w in worst.items()},
        "reserve": {s: {p: fix(scene_reserve(s, low, worst, rules)) for p, low in PATHS} for s in ("MatchFight", "MatchWin")},
        "caps": {s: {p: scene_cap(s, low, rules) for p, low in PATHS} for s in SCENES},
        "crowds": crowds,
        "control": control,
        "maxCrowd": limits,
        "room": room,
        "cap80": {k: fix(v) for k, v in cap80.items()},
        "edges": edges,
        "vectors": {"breakOnFail": vec},
        "reproduction": r.rows,
        "problems": problems,
        "summary": summary,
    }
    return out, r.rows, summary, edges


def frozen_pins():
    if not os.path.exists(FROZEN):
        return set()
    tiers = json.loads(mf.read_text(FROZEN))["tiers"]
    return {os.path.normcase(os.path.abspath(os.path.join(GAME, p))) for t in tiers.values() for p in t["files"]}


def text_of(result):
    return json.dumps(result, indent=1) + "\n"


def show(value):
    if isinstance(value, list):
        return "/".join(str(v) for v in value)
    return "%g" % value


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--check", action="store_true", help="exit 1 if the json on disk differs from a fresh run")
    parser.add_argument("--out", help="the json to write or check (default art/kit/fx/f2/ladder-checks.json)")
    args = parser.parse_args()
    out_path = os.path.abspath(args.out) if args.out else OUT
    if not out_path.endswith(".json"):
        parser.error("--out must name a .json file")
    if os.path.normcase(out_path) in frozen_pins():
        print("FROZEN: %s is pinned in %s and is never written" % (rel(out_path), rel(FROZEN)))
        return 3
    problems = []
    try:
        result, rows, summary, edges = build(problems)
    except Stop as stop:
        for line in stop.problems:
            print(line)
        print("refused; nothing written")
        return 2
    for x in rows:
        print("%-4s %-70s spec %-12s computed %-12s diff %s" % ("ok" if x["pass"] else "DIFF", x["what"], show(x["spec"]),
                                                              show(x["computed"]), show(x["diff"]) if x["diff"] is not None else "-"))
    for e in edges:
        print("edge: %s %s %d step %d %s at %s studs -> %s %s by %s" % (
            e["scene"], e["path"], e["players"], e["step"], e["kind"], e["distance"], e["to"],
            "granted, slack" if e["granted"] else "refused, over", e["margin"]))
    for line in problems:
        print("problem:", line)
    print("summary:", json.dumps(summary))
    text = text_of(result)
    if args.check:
        same = os.path.exists(out_path) and mf.read_text(out_path) == text
        print("check: %s %s" % (rel(out_path), "matches" if same else "differs from a fresh run"))
        print("check ok" if same else "check FAILED")
        if not same:
            return 1
    else:
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        mf.write_lf(out_path, text)
        print("%s: %d bytes, sha1 %s" % (rel(out_path), len(text.encode("utf-8")), hashlib.sha1(text.encode("utf-8")).hexdigest()))
    return 0 if all(v == "PASS" for k, v in summary.items() if k != "rows") else 2


if __name__ == "__main__":
    raise SystemExit(main())
