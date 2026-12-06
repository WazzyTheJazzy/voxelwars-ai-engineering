// GATE: remote-audit
// Cross-references every server-side remote handler against the client code that
// fires it. This exists because of a real, expensive near-miss: on Beastlands
// (2026-08-28) two server-side hardening fixes compiled cleanly and would have
// broken live monetization, because both paid flows grant their reward from the
// CLIENT after PromptPurchaseFinished. A server gate on those remotes rejects
// every legitimate paid purchase — Robux taken, nothing delivered.
//
// So this gate answers, mechanically, the question that was missed by hand:
// "who fires this remote, and under what condition?"
//
// Test roots (foreman.json `remoteAudit.testRoots`, folders relative to the mirror root, e.g.
// "ServerStorage/VoxelTest"): a Studio-only harness there may listen on a remote it names at run
// time (a test counter on a remote the game already handles). Only that below-the-line R1 is
// skipped and counted in stats.testRootSkipped; a literal-named handler nobody fires still blocks,
// wherever it lives. The game must load the folder only in Studio (VoxelWars: Main requires the
// harnesses under `if Config.IsStudio`).
import { lineAt, context, stripComments, extractBlock } from "../source.mjs";

/** The configured test roots as "/"-joined folder paths; empty, "." or non-string entries are dropped. */
function testRootsOf(config) {
  const roots = config && config.remoteAudit && config.remoteAudit.testRoots;
  if (!Array.isArray(roots)) return [];
  return roots
    .filter((r) => typeof r === "string")
    .map((r) => r.replace(/\\/g, "/").replace(/^\/+|\/+$/g, ""))
    .filter((r) => r.length > 0 && r !== ".");
}

/** True when the mirror-relative file path lies inside one of the roots (a whole folder, not a prefix). */
function inTestRoot(rel, roots) {
  const p = rel.replace(/\\/g, "/");
  return roots.some((r) => p.startsWith(r + "/"));
}

// ── What a remote reference looks like ─────────────────────────────────────────
// A name (or a cast `(x :: RemoteEvent)`), then any chain of `.Field`, `["Field"]`,
// `[NAME]`, `:Method(args)` or `(args)`. Arguments stay simple on purpose (strings,
// names, dotted names, numbers): that covers `Remotes.X`, `Net.Get("X")`,
// `Remotes:WaitForChild("X", 5)`, `:FindFirstChild("X", true)`, `Remotes.get("X")` and
// any helper of that shape. Until 2026-11-11 the capture was `[\w.\[\]"']+?`, so the
// `)` of a call never matched and VoxelWars (every remote is `Net.Get("X")`) showed
// 0 handlers: R1 and R3 never ran on it.
const STR = String.raw`"(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)*'`;
const ID = String.raw`[A-Za-z_]\w*`;
const ARG = String.raw`(?:${STR}|${ID}(?:\s*\.\s*${ID})*|-?\d+(?:\.\d+)?)`;
const ARGS = String.raw`\s*(?:${ARG}(?:\s*,\s*${ARG})*\s*)?`;
const SEG = String.raw`\s*(?:\.\s*${ID}|\[\s*(?:${STR}|${ID})\s*\]|:\s*${ID}\s*\(${ARGS}\)|\(${ARGS}\))`;
const TYPE = String.raw`[\w.]+\??`;
const KEYWORD = String.raw`(?:and|or|not|then|else|elseif|do|end|return|local|in|if|while|until|repeat|for|function)\b`;
const CAST = String.raw`\(\s*${ID}(?:${SEG})*\s*::\s*${TYPE}\s*\)`;
const REF = String.raw`(?:${CAST}|(?!${KEYWORD})${ID})(?:${SEG})*`;
// The reference starts where an expression can start; m.index is its first character.
const BEFORE = String.raw`(?<![\w.])`;

const RE_SERVER_EVENT = new RegExp(String.raw`${BEFORE}(${REF})\s*\.\s*OnServerEvent\s*:\s*Connect\s*\(`, "g");
const RE_SERVER_FN = new RegExp(String.raw`${BEFORE}(${REF})\s*\.\s*OnServerInvoke\s*=`, "g");
const RE_CLIENT_FIRE = new RegExp(String.raw`${BEFORE}(${REF})\s*:\s*(FireServer|InvokeServer)\s*\(`, "g");
const RE_PURCHASE_CONNECT =
  /Prompt(?:Product|GamePass|Bundle|Subscription)?PurchaseFinished\s*:\s*Connect\s*\(\s*([^)\n]*)/g;
// The handler function written right after `:Connect(` or `OnServerInvoke =`. A named
// handler (`:Connect(onBuy)`) has no inline parameters, so R3 does not read it.
const RE_INLINE_FN = /^\s*function\s*\(([^)]*)\)/;

const VALIDATION_HINTS = /\b(assert|error\s*\(|typeof|type\s*\(|tonumber|tostring|table\.find|VALID|ALLOWED|WHITELIST|if\s+not\s+|Validate|sanitiz|clamp|math\.min|math\.max)/i;
const REWARD_WORDS = /\b(reward|amount|price|cost|coins?|gems?|cash|money|currency|value|qty|quantity|count|multiplier|prize|payout)\b/i;

/** The last name of a dotted path (`ui_functions.PurchaseFinished` -> `PurchaseFinished`). */
function leaf(ref) {
  const cleaned = ref.replace(/\["|"\]|\['|'\]/g, ".").replace(/\.+/g, ".").replace(/\.$/, "");
  const parts = cleaned.split(".").filter(Boolean);
  return parts[parts.length - 1] || cleaned;
}

// ── Which remote a reference names ─────────────────────────────────────────────
const HEAD_CAST_RE = new RegExp(String.raw`^\(\s*(${ID}(?:${SEG})*)\s*::\s*${TYPE}\s*\)`);
const HEAD_ID_RE = new RegExp(`^${ID}`);
const SEG_RE = new RegExp(String.raw`\s*(?:\.\s*(${ID})|\[\s*(${STR}|${ID})\s*\]|:\s*(${ID})\s*\((${ARGS})\)|\((${ARGS})\))`, "y");
const ARG_RE = new RegExp(ARG, "g");
const STR_RE = new RegExp(`^(?:${STR})$`);
const ID_RE = new RegExp(`^${ID}$`);
const BARE_RE = new RegExp(String.raw`^(?:(${ID})|\(\s*(${ID})\s*::\s*${TYPE}\s*\))$`);
const IF_EXPR_RE = /^if\s+[\s\S]+?\s+then\s+([\s\S]+?)\s+else\s+([\s\S]+)$/;
const TRAILING_CAST_RE = new RegExp(String.raw`\s*::\s*${TYPE}\s*;?\s*$`);
/** Calls whose first argument is a class, a service or a module, never a remote's name. */
const NOT_BY_NAME = new Set([
  "new", "GetService", "FindService", "FindFirstChildOfClass", "FindFirstChildWhichIsA",
  "FindFirstAncestorOfClass", "FindFirstAncestorWhichIsA", "IsA", "require", "GetAttribute",
]);
const MAX_DEPTH = 6;

/** A captured reference as { head | inner, segs: [{field} | {index} | {call, args}] }, or null. */
function parseRef(text) {
  let pos, head = null, inner = null;
  const cast = HEAD_CAST_RE.exec(text);
  if (cast) { inner = cast[1]; pos = cast[0].length; }
  else {
    const id = HEAD_ID_RE.exec(text);
    if (!id) return null;
    head = id[0];
    pos = id[0].length;
  }
  const segs = [];
  let callee = head; // a plain call `(args)` calls the name just before it: Net.Get("X") calls Get
  while (pos < text.length) {
    SEG_RE.lastIndex = pos;
    const m = SEG_RE.exec(text);
    if (!m) break;
    if (m[1] !== undefined) { segs.push({ field: m[1] }); callee = m[1]; }
    else if (m[2] !== undefined) { segs.push({ index: m[2] }); callee = null; }
    else if (m[3] !== undefined) { segs.push({ call: m[3], args: m[4].match(ARG_RE) ?? [] }); callee = null; }
    else { segs.push({ call: callee, args: m[5].match(ARG_RE) ?? [] }); callee = null; }
    pos = SEG_RE.lastIndex;
  }
  if (text.slice(pos).trim() !== "") return null;
  return { head, inner, segs };
}

/** Every place `id` is bound in the file, in source order. Cached per file. */
function bindingsOf(file, id) {
  file._bindings ??= new Map();
  if (file._bindings.has(id)) return file._bindings.get(id);
  const text = file.clean;
  const out = [];
  let m;
  // `local id[: T] = rhs`, `id = rhs` (not ==, not a field), and `local id[: T]` with no value.
  const assign = new RegExp(String.raw`(?<![\w.:])(?:local\s+${id}\s*(?::\s*[^=\n]+?)?|${id})\s*=(?!=)[ \t]*([^\n]*)`, "g");
  while ((m = assign.exec(text)) !== null) out.push({ index: m.index, kind: "assign", rhs: m[1].trim() });
  const declare = new RegExp(String.raw`(?<![\w.:])local\s+${id}\s*(?::\s*[^=\n]+?)?[ \t]*(?=\n|$)`, "g");
  while ((m = declare.exec(text)) !== null) out.push({ index: m.index, kind: "assign", rhs: "nil" });
  // Function parameters and loop variables: a value chosen at run time, inside their own block only.
  const fn = /\bfunction\b[^(\n]*\(([^)]*)\)/g;
  const inList = new RegExp(String.raw`(?:^|,)\s*${id}\s*(?::|,|$)`);
  while ((m = fn.exec(text)) !== null) {
    if (inList.test(m[1])) out.push({ index: m.index, kind: "param", end: extractBlock(text, m.index)[1] });
  }
  const loop = new RegExp(String.raw`\bfor[ \t]+(?:${ID}[ \t]*,[ \t]*)*${id}[ \t]*(?:,[ \t]*${ID}[ \t]*)*(?:\bin\b|=)`, "g");
  while ((m = loop.exec(text)) !== null) out.push({ index: m.index, kind: "param", end: extractBlock(text, m.index)[1] });
  out.sort((a, b) => a.index - b.index);
  file._bindings.set(id, out);
  return out;
}

/** Remote names an assigned value stands for. `mode` "ref": the value is the remote; "name": it is its name. */
function valueNames(rhs, file, pos, depth, mode) {
  const v = rhs.replace(TRAILING_CAST_RE, "").replace(/;\s*$/, "").trim();
  if (v === "" || v === "nil") return [];
  const branch = IF_EXPR_RE.exec(v);
  if (branch) return union(valueNames(branch[1], file, pos, depth, mode), valueNames(branch[2], file, pos, depth, mode));
  if (mode === "name") {
    if (STR_RE.test(v)) return [v.slice(1, -1)];
    if (ID_RE.test(v)) return followName(v, file, pos, depth + 1, "name");
    return [];
  }
  return refNames(v, file, pos, depth + 1);
}

/**
 * What a bare name stands for: the nearest binding before `pos`. A parameter or loop
 * variable is chosen at run time (nothing). A forward declaration (`local x: RemoteEvent? = nil`,
 * assigned later in an init function) stands for every assignment in the file that resolves.
 */
function followName(id, file, pos, depth, mode) {
  if (depth > MAX_DEPTH) return [];
  const all = bindingsOf(file, id);
  const near = all.filter((b) => b.index <= pos && (b.kind !== "param" || pos < b.end)).pop();
  if (near?.kind === "param") return [];
  if (near && near.rhs !== "nil") return valueNames(near.rhs, file, near.index, depth, mode);
  return union(...all.filter((b) => b.kind === "assign" && b.rhs !== "nil").map((b) => valueNames(b.rhs, file, b.index, depth, mode)));
}

/** Literal remote names a reference resolves to; [] when the gate cannot tell. */
function refNames(text, file, pos, depth = 0) {
  if (depth > MAX_DEPTH) return [];
  const ref = parseRef(text.trim());
  if (!ref) return [];
  const last = ref.segs[ref.segs.length - 1];
  if (!last) return ref.inner !== null ? refNames(ref.inner, file, pos, depth + 1) : followName(ref.head, file, pos, depth + 1, "ref");
  if (last.field !== undefined) return [last.field];
  if (last.index !== undefined) return valueNames(last.index, file, pos, depth, "name");
  if (NOT_BY_NAME.has(last.call) || last.args.length === 0) return [];
  return valueNames(last.args[0], file, pos, depth, "name");
}

function union(...lists) {
  return [...new Set(lists.flat())];
}

/**
 * The remote(s) a captured reference names. `resolved` is false when the gate could
 * not follow it to a literal; a bare name then keeps its own name as its key (two files
 * that call it `placementRequest` still pair, as before), and anything else pairs with nothing.
 */
function resolveRef(file, ref, index) {
  const names = refNames(ref, file, index);
  if (names.length > 0) return { names, resolved: true, name: names.join(" | ") };
  const bare = BARE_RE.exec(ref.trim());
  if (bare) return { names: [bare[1] ?? bare[2]], resolved: false, name: bare[1] ?? bare[2] };
  return { names: [], resolved: false, name: ref.replace(/\s+/g, " ").trim() };
}

function collect(files, regex, sideFilter) {
  const hits = [];
  for (const f of files) {
    if (sideFilter && !sideFilter.includes(f.side)) continue;
    regex.lastIndex = 0;
    let m;
    while ((m = regex.exec(f.clean)) !== null) {
      const end = m.index + m[0].length;
      const fn = RE_INLINE_FN.exec(f.clean.slice(end, end + 400));
      hits.push({
        file: f, ref: m[1], ...resolveRef(f, m[1], m.index), index: m.index, line: lineAt(f.clean, m.index),
        fnIndex: fn ? end + fn[0].indexOf("function") : null, params: fn ? fn[1] : null,
      });
    }
  }
  return hits;
}

/**
 * Every region of client code that runs *because a purchase completed*.
 * Handles both shapes seen in real kits:
 *   inline   MarketplaceService.PromptProductPurchaseFinished:Connect(function(...) ... end)
 *   indirect MarketplaceService.PromptProductPurchaseFinished:Connect(module.PurchaseFinished)
 * The indirect form is why a same-file proximity check is not enough — the kit
 * centralises its handler in ui_functions and the paid flows live elsewhere.
 */
function purchaseRegions(files) {
  const regions = [];
  const named = new Set();

  for (const f of files) {
    if (!["client", "shared", "unknown"].includes(f.side)) continue;
    RE_PURCHASE_CONNECT.lastIndex = 0;
    let m;
    while ((m = RE_PURCHASE_CONNECT.exec(f.clean)) !== null) {
      const arg = m[1].trim();
      if (/^function\b/.test(arg)) {
        const fnStart = f.clean.indexOf("function", m.index);
        const [s, e] = extractBlock(f.clean, fnStart);
        regions.push({ file: f, start: s, end: e, via: "inline handler" });
      } else if (arg) {
        named.add(leaf(arg.replace(/[^\w.]/g, "")));
      }
    }
  }

  // Resolve indirect handlers to their definitions, wherever they live.
  for (const f of files) {
    if (!["client", "shared", "unknown"].includes(f.side)) continue;
    for (const name of named) {
      const def = new RegExp(`function\\s+[\\w.:]*\\b${name}\\b\\s*\\(`, "g");
      let m;
      while ((m = def.exec(f.clean)) !== null) {
        const fnStart = f.clean.lastIndexOf("function", m.index + 8);
        const [s, e] = extractBlock(f.clean, fnStart);
        regions.push({ file: f, start: s, end: e, via: `handler ${name}()` });
      }
    }
  }
  return regions;
}

export function run({ files, config }) {
  for (const f of files) if (!f.clean) f.clean = stripComments(f.text);
  const findings = [];
  const testRoots = testRootsOf(config);
  let testRootSkipped = 0;

  const handlers = [
    ...collect(files, RE_SERVER_EVENT, ["server", "shared", "unknown"]).map((h) => ({ ...h, kind: "event" })),
    ...collect(files, RE_SERVER_FN, ["server", "shared", "unknown"]).map((h) => ({ ...h, kind: "function" })),
  ];
  const callers = collect(files, RE_CLIENT_FIRE, ["client", "shared", "unknown"]);

  const callersByName = new Map();
  for (const c of callers) {
    for (const name of c.names) {
      if (!callersByName.has(name)) callersByName.set(name, []);
      callersByName.get(name).push(c);
    }
  }

  // R2 — a paid reward that only the client vouches for.
  const regions = purchaseRegions(files);
  const seenR2 = new Set();
  for (const c of callers) {
    const region = regions.find((r) => r.file === c.file && c.index >= r.start && c.index < r.end);
    if (!region) continue;
    const key = `${c.file.rel}:${c.name}`;
    if (seenR2.has(key)) continue;
    seenR2.add(key);
    findings.push({
      id: "R2",
      severity: "critical",
      gate: "remote-audit",
      file: c.file.rel,
      line: c.line,
      title: `Paid reward is granted from the client via \`${c.name}\``,
      detail:
        `${c.file.rel}:${c.line} fires \`${c.name}\` from inside a purchase-completion ${region.via}. ` +
        `The server only learns a purchase happened because the client said so, so the reward can be ` +
        `claimed without paying.`,
      remedy:
        `Move the grant into MarketplaceService.ProcessReceipt on the server. Do NOT simply add a ` +
        `server-side gate to \`${c.name}\` — that rejects legitimate paid purchases too (Robux taken, ` +
        `nothing delivered). Ship the ProcessReceipt path and the client-call removal in the SAME build.`,
      context: context(c.file, c.line),
    });
  }

  // R1 — server handler nobody calls: an attack surface with no legitimate user.
  const seenOrphan = new Set();
  for (const h of handlers) {
    // A handler whose remote the gate could not name: it cannot claim "never fired", so it
    // reports what it cannot see, below the blocking line (the reviewer judges it).
    if (!h.resolved && !h.names.some((n) => callersByName.has(n))) {
      if (inTestRoot(h.file.rel, testRoots)) {
        testRootSkipped += 1; // a Studio-only harness listener (see "Test roots" above)
        continue;
      }
      const key = `${h.file.rel}:?:${h.name}`;
      if (seenOrphan.has(key)) continue;
      seenOrphan.add(key);
      findings.push({
        id: "R1",
        severity: "medium",
        gate: "remote-audit",
        file: h.file.rel,
        line: h.line,
        title: `Handler for \`${h.name}\` names its remote at run time; the gate cannot pair it with a client caller`,
        detail:
          `\`${h.name}\` does not resolve to a string literal in this file (a parameter, a loop variable, ` +
          `a table field or a call), so remote-audit can neither find who fires it nor call it dead.`,
        remedy:
          `Name the remote with a string literal or a constant in this file (\`Net.Get("Domain_Action")\`, ` +
          `\`local REMOTE = "Domain_Action"\`), or confirm by hand who fires it.`,
        context: context(h.file, h.line),
      });
      continue;
    }
    for (const name of h.names) {
      if (callersByName.has(name)) continue;
      const key = `${h.file.rel}:${name}`;
      if (seenOrphan.has(key)) continue;
      seenOrphan.add(key);
      findings.push({
        id: "R1",
        severity: "high",
        gate: "remote-audit",
        file: h.file.rel,
        line: h.line,
        title: `Remote \`${name}\` is handled on the server but never fired by any client file`,
        detail:
          `No FireServer/InvokeServer call site for \`${name}\` exists in client code. It is either ` +
          `dead code or a surface only an exploiter would ever reach.`,
        remedy: `Delete the handler, or document why it is reachable (Cmdr, admin panel, another server).`,
        context: context(h.file, h.line),
      });
    }
  }

  // R3 — the handler trusts a client-supplied reward/amount identifier. Only an inline
  // handler (`:Connect(function(player, ...)`) is read; its own body is the scope.
  const seenR3 = new Set();
  for (const h of handlers) {
    if (h.fnIndex === null) continue;
    const [bs, be] = extractBlock(h.file.clean, h.fnIndex);
    const body = h.file.clean.slice(bs, be);
    const argList = h.params.split(",").map((s) => s.trim()).filter(Boolean);
    const clientArgs = argList.slice(1); // arg 1 is the Player, supplied by the engine
    const suspicious = clientArgs.filter((a) => REWARD_WORDS.test(a));
    if (suspicious.length === 0) continue;
    if (VALIDATION_HINTS.test(body)) continue;
    const key = `${h.file.rel}:${h.name}`;
    if (seenR3.has(key)) continue;
    seenR3.add(key);
    findings.push({
      id: "R3",
      severity: "critical",
      gate: "remote-audit",
      file: h.file.rel,
      line: h.line,
      title: `\`${h.name}\` accepts client-named value(s) ${suspicious.map((s) => `\`${s}\``).join(", ")} with no visible validation`,
      detail:
        `The client chooses ${suspicious.join(", ")} and the handler shows no whitelist, range check or ` +
        `type assertion before using it. This is the shape of the Beastlands wheel exploit, where the ` +
        `client named its own prize and was paid it, without limit.`,
      remedy:
        `Have the server decide the value and store it (e.g. pendingReward[player]), then pay from the ` +
        `stored value and ignore the client's argument entirely.`,
      context: context(h.file, h.line),
    });
  }

  return {
    gate: "remote-audit",
    stats: {
      handlers: handlers.length,
      callers: callers.length,
      purchaseRegions: regions.length,
      unresolvedHandlers: handlers.filter((h) => !h.resolved).length,
      unresolvedCallers: callers.filter((c) => !c.resolved).length,
      namedHandlerFns: handlers.filter((h) => h.fnIndex === null).length, // R3 does not read these
      testRootSkipped,
    },
    findings,
  };
}
