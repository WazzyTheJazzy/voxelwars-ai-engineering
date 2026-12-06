// Checks the music prompt packs against the rhythm-game rules and the lyric word list.
//   node T-Interactive/games/drop/music/tools/check-pack.mjs            (every pack in prompts/)
//   node T-Interactive/games/drop/music/tools/check-pack.mjs club       (one pack)
// Exit 0 = no rule failures and no word-list hits; 2 = something to fix or review.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const promptsDir = path.join(here, "..", "prompts");
const wordsPath = path.join(here, "..", "..", "..", "..", "docs", "policies", "lyric-words.json");

const CREDIT = "Original music for HYPE DROP by T-Interactive, made with YuE2";
const EXISTING_IDS = ["warmup", "groove", "neon", "bounce", "boss1"]; // Content.Tracks today
const BANDS = { set: [[96, 140]], anthem: [[104, 136]], boss: [[128, 140], [150, 158]] };
const inBand = (role, bpm) => (BANDS[role] ?? []).some(([lo, hi]) => bpm >= lo && bpm <= hi) && !(bpm >= 141 && bpm <= 149) && bpm < 160;

// ---------- word list ----------
const words = JSON.parse(fs.readFileSync(wordsPath, "utf8"));
const normalize = (s) =>
  s
    .toLowerCase()
    .replace(/[\u2018\u2019\u02bc]/g, "'")
    .replace(/[\u201c\u201d]/g, '"')
    .replace(/\[[^\]]*\]/g, " ")
    .replace(/[-/]/g, " ")
    .replace(/[^a-z0-9' ]/g, " ")
    .replace(/\s+/g, " ")
    .trim();
const matchers = [];
for (const [category, list] of Object.entries(words.categories)) {
  for (const entry of list) {
    const stem = entry.endsWith("*");
    const body = (stem ? entry.slice(0, -1) : entry).toLowerCase().replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/ /g, " +");
    matchers.push({ category, entry, re: new RegExp(`(?:^| )${body}${stem ? "[a-z0-9']*" : ""}(?= |$)`) });
  }
}
function wordHits(text, only) {
  const n = normalize(text);
  const hits = [];
  // "'s" endings: test both the raw form and the form without a trailing 's.
  const variants = [n, n.replace(/'s\b/g, "").replace(/'/g, "")];
  for (const m of matchers) {
    if (only && !only.includes(m.category)) continue;
    if (variants.some((v) => m.re.test(v))) hits.push(`${m.category}:${m.entry}`);
  }
  return hits;
}

// ---------- pack rules ----------
const failures = [];
const fail = (where, msg) => failures.push(`${where}: ${msg}`);
const lyricReport = [];
const seen = new Map(EXISTING_IDS.map((id) => [id, "Content.Tracks"]));

const chosen = process.argv.slice(2);
const files = fs
  .readdirSync(promptsDir)
  .filter((f) => f.endsWith(".json"))
  .filter((f) => chosen.length === 0 || chosen.includes(f.replace(/\.json$/, "")));

for (const file of files) {
  const pack = JSON.parse(fs.readFileSync(path.join(promptsDir, file), "utf8"));
  for (const o of pack.outlines ?? []) {
    const w = `${file} ${o.id}`;
    if (seen.has(o.id)) fail(w, `id also used in ${seen.get(o.id)}`);
    seen.set(o.id, file);
    if (!o.title || o.title.length > 20) fail(w, `title "${o.title}" is over 20 characters`);
    if (!inBand(o.role, o.bpm?.target)) fail(w, `bpm ${o.bpm?.target} is outside the ${o.role} band`);
    const meta = wordHits([o.title, o.styleIdea].join(" "), ["brands"]);
    if (meta.length) fail(w, `brand words in title or style idea: ${meta.join(", ")}`);
  }
  for (const t of pack.tracks) {
    const w = `${file} ${t.id}`;
    for (const k of ["id", "title", "role", "story", "flow", "style", "lyrics", "bpm", "meter", "key", "form", "excerpt", "game", "takes", "credit"]) {
      if (t[k] === undefined) fail(w, `missing field ${k}`);
    }
    if (seen.has(t.id)) fail(w, `id also used in ${seen.get(t.id)}`);
    seen.set(t.id, file);
    if (t.title.length > 20) fail(w, `title "${t.title}" is ${t.title.length} characters (max 20)`);
    if (!["set", "anthem", "boss"].includes(t.role)) fail(w, `role ${t.role}`);
    if (!["instrumental", "song"].includes(t.flow)) fail(w, `flow ${t.flow}`);
    if ((t.role === "anthem") !== (t.flow === "song")) fail(w, "anthems are songs and only anthems are songs");
    if (t.meter !== "4/4") fail(w, "meter must be 4/4");
    if (t.credit !== CREDIT) fail(w, "credit text");

    const bpm = t.bpm.target;
    if (!inBand(t.role, bpm)) fail(w, `bpm ${bpm} is outside the ${t.role} band`);
    const [lo, hi] = t.bpm.accept;
    if (!(lo <= bpm && bpm <= hi) || !inBand(t.role, lo) || !inBand(t.role, hi)) fail(w, `accept [${lo}, ${hi}] must hold the target and stay in the band`);

    if (t.flow === "instrumental" && !t.style.startsWith("Instrumental, no vocals")) fail(w, 'style must start with "Instrumental, no vocals"');
    if (!t.style.includes(`${bpm} BPM, steady tempo, 4/4, kick on the very first beat`)) fail(w, "style lacks the tempo phrase");
    if (!t.style.includes(t.key)) fail(w, `style lacks the key ${t.key}`);
    const meta = wordHits([t.title, t.story, t.style].join(" "), ["brands"]);
    if (meta.length) fail(w, `brand words in title, story or style: ${meta.join(", ")}`);

    // form and excerpt
    let bars = 0;
    for (const [name, n] of t.form) {
      if (n % 4 !== 0) fail(w, `form section ${name} is ${n} bars (4-bar blocks only)`);
      bars += n;
    }
    const ex = t.excerpt;
    if (ex.startBar !== 1) fail(w, "excerpt.startBar must be 1");
    if (bars * 4 !== ex.lengthBeats) fail(w, `form is ${bars} bars but lengthBeats is ${ex.lengthBeats}`);
    if (ex.lengthBeats > 160) fail(w, `lengthBeats ${ex.lengthBeats} > 160`);
    const notes = t.form.map((r) => r[2]).join(" | ");
    let last = 1;
    for (const d of ex.dropBars) {
      if (((d - 1) * 4) % 16 !== 0) fail(w, `drop bar ${d} (beat ${(d - 1) * 4}) is not on a 16-beat line`);
      if (d <= last || d > bars) fail(w, `drop bar ${d} out of order or outside the form`);
      if (!notes.includes(`DROP on bar ${d} beat 1`)) fail(w, `form notes do not place the drop on bar ${d}`);
      if (!notes.includes(`bar ${d - 1} beat 4 silent`)) fail(w, `form notes lack the silent beat before bar ${d}`);
      last = d;
    }
    const tail = ((ex.lengthBeats - (ex.finalHitBar - 1) * 4) * 60) / bpm;
    if (!(ex.finalHitBar > last && tail >= 2)) fail(w, `final hit on bar ${ex.finalHitBar} leaves ${tail.toFixed(2)} s (needs 2 s)`);
    if (!notes.includes(`final hit on bar ${ex.finalHitBar} beat 1`)) fail(w, "form notes do not place the final hit");
    if (!t.form[0][2].includes("kick on bar 1 beat 1, no pickup")) fail(w, "the first form note must put the kick on bar 1 beat 1");

    // lyrics follow the form
    const tags = t.lyrics.filter((l) => /^\[.*\]$/.test(l)).map((l) => l.slice(1, -1));
    if (tags.join(",") !== t.form.map((r) => r[0]).join(",")) fail(w, `lyric tags [${tags}] do not follow the form`);
    if (t.flow === "instrumental") {
      if (t.lyrics.some((l) => l !== "" && !/^\[.*\]$/.test(l))) fail(w, "instrumental lyrics may hold only section tags");
    } else {
      const sung = t.lyrics.filter((l) => l !== "" && !/^\[.*\]$/.test(l));
      const chorus = [];
      let inChorus = false;
      for (const l of t.lyrics) {
        if (/^\[.*\]$/.test(l)) inChorus = l === "[chorus]";
        else if (inChorus && l) chorus.push(l);
      }
      const title = normalize(t.title).replace(/^the /, "");
      if (!normalize(chorus.join(" ")).includes(title)) fail(w, "the chorus does not contain the title");
      const hits = [];
      sung.forEach((line) => {
        for (const h of wordHits(line)) hits.push(`"${line}" -> ${h}`);
      });
      const wordCount = normalize(sung.join(" ")).split(" ").length;
      lyricReport.push({ id: t.id, title: t.title, lines: sung.length, words: wordCount, hits });
    }

    // game row hints
    if (t.game.pattern !== "1" && t.role !== "boss") fail(w, 'pattern must be "1" outside boss rows');
    if (t.game.arena !== (t.flow === "instrumental")) fail(w, "arena must be true for instrumentals, false for anthems");
    if (!["Easy", "Normal"].includes(t.game.difficulty)) fail(w, `difficulty ${t.game.difficulty}`);
  }
}

console.log(`checked ${files.length} pack(s): ${files.join(", ")}`);
console.log(`word list: ${path.relative(process.cwd(), wordsPath)} (${matchers.length} entries, ${Object.keys(words.categories).length} categories)`);
console.log("");
console.log("LYRIC CHECK");
for (const r of lyricReport) {
  console.log(`  ${r.id} "${r.title}": ${r.lines} sung lines, ${r.words} words, ${r.hits.length ? r.hits.length + " hit(s)" : "clean"}`);
  for (const h of r.hits) console.log(`    ${h}`);
}
console.log("");
console.log(failures.length ? `RULE FAILURES (${failures.length})` : "RULES: all pass");
for (const f of failures) console.log(`  ${f}`);
const anyHits = lyricReport.some((r) => r.hits.length);
process.exit(failures.length || anyHits ? 2 : 0);
