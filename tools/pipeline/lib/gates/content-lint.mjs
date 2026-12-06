// GATE: content-lint
// Data integrity for the parts of a weekly update that are pure content. Every
// rule here maps to a live Beastlands defect found on 2026-08-28.
import fs from "node:fs";
import path from "node:path";
import { lineAt, context } from "../source.mjs";

export function run({ files, gameDir, config }) {
  const findings = [];

  // C1 — placeholder monetization ids. A zero id is a product that cannot sell.
  for (const f of files) {
    const re = /(\w*(?:productId|ProductId|gamePassId|GamePassId|passId|assetId)\w*)\s*=\s*(\d+)/g;
    let m;
    while ((m = re.exec(f.text)) !== null) {
      if (m[2] !== "0") continue;
      const line = lineAt(f.text, m.index);
      findings.push({
        id: "C1",
        severity: "high",
        gate: "content-lint",
        file: f.rel,
        line,
        title: `\`${m[1]}\` is 0 — placeholder monetization id`,
        detail: "A zero id means the purchase prompt cannot open, so this item silently earns nothing.",
        remedy: "Fill in the real id from the Creator Hub, or remove the item from the shop table.",
        context: context(f, line),
      });
    }
  }

  // C2 — an item the game can sell that has no product mapping.
  //  ("No productId found for egg: Premium" — Beastlands runtime log, 28 Aug.)
  const manifestPath = path.join(gameDir, "content", "monetization.json");
  if (fs.existsSync(manifestPath)) {
    const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
    const mapped = new Set(Object.keys(manifest.products ?? {}));
    for (const [name, item] of Object.entries(manifest.items ?? {})) {
      if (item.paid && !mapped.has(name)) {
        findings.push({
          id: "C2",
          severity: "high",
          gate: "content-lint",
          file: "content/monetization.json",
          line: 0,
          title: `Paid item \`${name}\` has no entry in products`,
          detail: "The item is flagged paid but nothing maps it to a developer product, so it can never be bought.",
          remedy: `Add a products["${name}"] entry with the real developer product id.`,
        });
      }
    }
  }

  // C3 — asset ids not declared in the verified manifest.
  //  (Three Beastlands sounds fail for every player: the seller never granted them.)
  const assetsPath = path.join(gameDir, "content", "assets.json");
  const verified = fs.existsSync(assetsPath)
    ? new Set((JSON.parse(fs.readFileSync(assetsPath, "utf8")).verified ?? []).map(String))
    : null;
  if (verified) {
    for (const f of files) {
      const re = /rbxassetid:\/\/(\d+)/g;
      let m;
      while ((m = re.exec(f.text)) !== null) {
        if (verified.has(m[1])) continue;
        const line = lineAt(f.text, m.index);
        findings.push({
          id: "C3",
          severity: "medium",
          gate: "content-lint",
          file: f.rel,
          line,
          title: `Asset ${m[1]} is not in the verified asset manifest`,
          detail:
            "Unverified ids are how three Beastlands sounds shipped broken — the experience has no " +
            "permission to use them, so they fail for every player with no error the developer sees.",
          remedy: `Confirm the experience can use ${m[1]}, then add it to content/assets.json under "verified".`,
          context: context(f, line),
        });
      }
    }
  }

  return { gate: "content-lint", stats: { files: files.length }, findings };
}
