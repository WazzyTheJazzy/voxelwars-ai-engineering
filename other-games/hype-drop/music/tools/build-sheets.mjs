// Builds the copy-paste generator sheet (<chapter>.sheet.md) from a prompt pack (<chapter>.json).
// The JSON is the source; rebuild the sheet after every edit to it.
//   node T-Interactive/games/drop/music/tools/build-sheets.mjs prologue club
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const promptsDir = path.join(path.dirname(fileURLToPath(import.meta.url)), "..", "prompts");

const mmss = (s) => {
  const m = Math.floor(s / 60);
  return `${m}:${(s - m * 60).toFixed(1).padStart(4, "0")}`;
};
const barStart = (bar, bpm) => ((bar - 1) * 240) / bpm; // seconds after beat 1

function sheet(pack) {
  const L = [];
  const tracks = pack.tracks;
  L.push(`# HYPE DROP YuE2 sheet · ${pack.chapterName}`);
  L.push("");
  L.push(
    `Built from \`${pack.chapter}.json\` by \`tools/build-sheets.mjs\`; the JSON wins if they ever differ. ${tracks.length} tracks: ` +
      tracks.map((t) => `${t.title} (${t.flow === "song" ? "sung anthem" : "instrumental"})`).join(", ") +
      "."
  );
  if (pack.outlines?.length) {
    L.push("");
    L.push(`Not ready to generate yet (outlines only): ${pack.outlines.map((o) => o.title).join(", ")}.`);
  }
  L.push("");
  L.push("## Export steps (every track)");
  L.push("");
  L.push("1. Generate the number of takes listed for the track; note each take's seed.");
  L.push("2. Pick one take with the track's checklist. None passes? Generate 2 more; if still none, tell Claude which check fails.");
  L.push("3. Trim: start no more than 0.5 s before beat 1 (the first kick); end 2-3 s after the final hit.");
  L.push("4. Normalise to -14 LUFS integrated, true peak at or below -1 dBTP.");
  L.push("5. Export FLAC, 48 kHz, 16-bit.");
  L.push(`6. Upload from your own Roblox account, titled \`HYPE DROP – <title>\` (for example \`HYPE DROP – ${tracks[0].title}\`).`);
  L.push("7. Send back, per track: id, title, asset id, seed. Paste it in chat or save it as `T-Interactive/games/drop/music/intake/<batch>.json`:");
  L.push("");
  L.push("```json");
  L.push("[");
  tracks.forEach((t, i) => {
    L.push(`  { "id": "${t.id}", "title": "${t.title}", "assetId": 0, "seed": 0 }${i < tracks.length - 1 ? "," : ""}`);
  });
  L.push("]");
  L.push("```");
  L.push("");
  L.push(
    "At the generator: instrumentals use the **instrumental flow** with only the section tags as lyrics; anthems use the **song flow**. Paste the style and the lyrics exactly as written. If the generator asks how many segments or sections to make, give it the number of `[tags]` in the lyrics box."
  );
  L.push("");
  L.push(
    "Times: bar 1 beat 1 is the first kick, and every time below counts from it. A bar is 4 beats, so bar *b* starts (b - 1) x 240 / BPM seconds in."
  );

  tracks.forEach((t, i) => {
    const bpm = t.bpm.target;
    const bar = 240 / bpm;
    const ex = t.excerpt;
    const lengthSec = (ex.lengthBeats * 60) / bpm;
    const latestHit = lengthSec - 2;
    const tags = t.lyrics.filter((l) => /^\[.*\]$/.test(l)).length;
    const song = t.flow === "song";
    L.push("");
    L.push("---");
    L.push("");
    L.push(`## ${i + 1}. ${t.title}`);
    L.push("");
    L.push(`\`${t.id}\` · ${t.role}`);
    L.push("");
    L.push(`*${t.story}*`);
    L.push("");
    L.push(`**Flow:** ${song ? "Song (with vocals)" : "Instrumental"}`);
    L.push("");
    L.push("**Style**");
    L.push("");
    L.push("```");
    L.push(t.style);
    L.push("```");
    L.push("");
    L.push(song ? "**Lyrics**" : `**Lyrics** (section tags only, ${tags} tags)`);
    L.push("");
    L.push("```");
    for (const l of t.lyrics) L.push(l);
    L.push("```");
    L.push("");
    if (song) {
      L.push("Call-and-response: in each `[chorus]` the lead sings lines 1, 3, 5 and 7 and the crowd answers on lines 2, 4, 6 and 8.");
      L.push("");
    }
    const drops = ex.dropBars.map((d) => `bar ${d} at ${mmss(barStart(d, bpm))}`).join(" and ");
    L.push(`- **BPM:** ${bpm} (a take that measures ${t.bpm.accept[0]}-${t.bpm.accept[1]} is fine) · ${t.meter} · ${t.key}`);
    L.push(`- **Drops:** ${drops}, ${ex.dropBars.length > 1 ? "each " : ""}after one silent beat`);
    L.push(
      `- **Ending:** final hit on bar ${ex.finalHitBar} at ${mmss(barStart(ex.finalHitBar, bpm))}, then a 2 s ring-out; the plan is ${ex.lengthBeats / 4} bars = ${mmss(lengthSec)}`
    );
    L.push(`- **Takes:** ${t.takes}`);
    L.push("");
    L.push("Pick a take that:");
    L.push("");
    L.push("- [ ] keeps one steady beat from start to finish (no speeding up, slowing down or stumbling)");
    L.push("- [ ] starts with a clean kick on bar 1, beat 1 (no lead-in or pickup before it)");
    const windows = ex.dropBars
      .map((d) => `${mmss(Math.max(0, barStart(d, bpm) - bar))}-${mmss(barStart(d, bpm) + bar)}`)
      .join(" and ");
    L.push(`- [ ] drops within a bar of the plan (${windows})`);
    L.push(
      song
        ? "- [ ] sings every word on this sheet and nothing else (no extra words, ad-libs or invented lines), clearly enough to follow"
        : "- [ ] has no voice at all: no singing, humming, talking, shouts or vocal chops"
    );
    L.push(
      `- [ ] ends with one clear final hit near ${mmss(barStart(ex.finalHitBar, bpm))}, no later than ${mmss(latestHit)}, and rings out (not a fade, not cut off)`
    );
    if (song) {
      L.push("- [ ] the tune does not remind you of a song you already know (if it does, regenerate)");
      L.push("- [ ] every crowd answer is a shouted group chant, never one soft or breathy voice");
      if (t.earCheck?.length) L.push(`- [ ] these words come through clearly: ${t.earCheck.join(", ")}`);
      L.push("");
      L.push(
        `If every take runs long (final hit after ${mmss(latestHit)}), regenerate once. If it keeps happening, delete the second \`[verse]\` block (its tag and 4 lines), generate again, and tell Claude you used the short version: the second drop then lands on bar ${ex.dropBars[ex.dropBars.length - 1] - 4}.`
      );
    }
  });
  L.push("");
  return L.join("\n");
}

const chapters = process.argv.slice(2);
if (chapters.length === 0) {
  console.error("usage: node build-sheets.mjs <chapter> [...]   (e.g. prologue club)");
  process.exit(1);
}
for (const ch of chapters) {
  const pack = JSON.parse(fs.readFileSync(path.join(promptsDir, `${ch}.json`), "utf8"));
  const out = path.join(promptsDir, `${ch}.sheet.md`);
  fs.writeFileSync(out, sheet(pack), "utf8");
  console.log(`wrote ${path.relative(process.cwd(), out)} (${pack.tracks.length} tracks)`);
}
