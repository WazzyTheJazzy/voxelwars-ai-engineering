const ORDER = { critical: 0, high: 1, medium: 2, low: 3, info: 4 };
const MARK = { critical: "CRIT", high: "HIGH", medium: "MED ", low: "LOW ", info: "INFO" };

export function summarize(results) {
  const findings = results.flatMap((r) => r.findings);
  findings.sort((a, b) => (ORDER[a.severity] ?? 9) - (ORDER[b.severity] ?? 9));
  const counts = {};
  for (const f of findings) counts[f.severity] = (counts[f.severity] ?? 0) + 1;
  return { findings, counts };
}

export function render(results, { blockOn = ["critical", "high"] } = {}) {
  const { findings, counts } = summarize(results);
  const blocking = findings.filter((f) => blockOn.includes(f.severity));
  const lines = [];
  lines.push("=".repeat(72));
  lines.push("FOREMAN GATE REPORT");
  lines.push("=".repeat(72));
  for (const r of results) {
    lines.push(`  ${r.gate.padEnd(16)} ${r.findings.length} finding(s)   ${JSON.stringify(r.stats)}`);
  }
  lines.push("");
  lines.push(`  totals: ${Object.entries(counts).map(([k, v]) => `${k}=${v}`).join("  ") || "clean"}`);
  lines.push(`  blocking (${blockOn.join("/")}): ${blocking.length}`);
  lines.push("");
  for (const f of findings) {
    lines.push(`[${MARK[f.severity] ?? f.severity}] ${f.id}  ${f.file}${f.line ? ":" + f.line : ""}`);
    lines.push(`       ${f.title}`);
    if (f.detail) lines.push(`       ${f.detail.replace(/\s+/g, " ").trim()}`);
    if (f.remedy) lines.push(`       FIX: ${f.remedy.replace(/\s+/g, " ").trim()}`);
    lines.push("");
  }
  return { text: lines.join("\n"), blocking, counts, findings };
}
