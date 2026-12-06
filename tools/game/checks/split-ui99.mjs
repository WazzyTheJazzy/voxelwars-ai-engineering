// Splits ui/99 into three execute_luau chunks (the transport refuses a chunk near 48 KB):
//   A = everything but room() and kits(); B = the prelude (through newHost) plus kits(); C = the prelude plus room().
// Full-line comments and blank lines are dropped; each chunk runs inside a pcall that destroys the checker's temporary
// instances on an error. usage: node split99c.mjs <ui99 file> <outA> <outB> <outC>
import fs from "node:fs";

const [file, outA, outB, outC] = process.argv.slice(2);
const src = fs.readFileSync(file, "utf8");
if (/\[=*\[/.test(src)) throw new Error("long string present: comment stripping is unsafe");
const lines = src.split("\n");
const find = (pred, what) => {
	const i = lines.findIndex(pred);
	if (i < 0) throw new Error("marker missing: " + what);
	return i;
};
const roomStart = find((l) => l.startsWith("-- ─── The dressing room"), "dressing room header");
const roomEnd = find((l) => l === "table.insert(out, room())", "room() call");
const kitsStart = find((l) => l.startsWith("-- ─── Class Kits"), "Class Kits header");
const kitsEnd = find((l) => l === "table.insert(out, kits())", "kits() call");
const preludeEnd = find((l) => l.startsWith("function P.check("), "P.check");
const tailStart = find((l) => l === "kitFolder:Destroy()", "tail");
if (!(preludeEnd < roomStart && roomEnd < kitsStart && kitsEnd < tailStart)) throw new Error("sections out of order");
const keep = (arr) => arr.filter((l) => l.trim() !== "" && !l.trim().startsWith("--"));
const wrap = (body) =>
	[
		"local __ok, __res = pcall(function()",
		...body,
		"end)",
		"if not __ok then",
		'\tfor _, x in { game:GetService("ServerStorage"):FindFirstChild("VW_MobileCheckKit"), game:GetService("StarterGui"):FindFirstChild("VW_MobileCheck") } do',
		"\t\tif x then x:Destroy() end",
		"\tend",
		'\treturn "ERROR " .. tostring(__res)',
		"end",
		"return __res",
	].join("\n");
const prelude = lines.slice(0, preludeEnd);
const tail = lines.slice(tailStart);
const a = keep([...lines.slice(0, roomStart), ...tail]);
const b = keep([...prelude, "local out = {}", ...lines.slice(kitsStart, kitsEnd + 1), ...tail]);
const c = keep([...prelude, "local out = {}", ...lines.slice(roomStart, roomEnd + 1), ...tail]);
for (const [out, body] of [[outA, a], [outB, b], [outC, c]]) {
	fs.writeFileSync(out, wrap(body));
	console.log(out, Buffer.byteLength(wrap(body)), "bytes");
}
