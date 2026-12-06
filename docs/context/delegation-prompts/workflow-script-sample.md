# A multi-agent workflow script (opening 2500 of 25428 characters)

2026-11-23T16:19:50.245Z · session 4ea8ef1c

```js
export const meta = {
  name: 'voxelwars-r3-wave1-prep',
  description: 'VoxelWars Release 3 Wave 1 offline prep: contract, 4 parallel builders, tests, integrate, 3-lens review with fix loop, completeness critic (no Studio writes)',
  phases: [
    { title: 'Contract', detail: 'Config rows and the cross-file contract' },
    { title: 'Build', detail: 'combat, movement, client feel, Sky Wars in parallel' },
    { title: 'Tests', detail: 'GameplayHarness C170 and crit-aware pins' },
    { title: 'Integrate', detail: 'diffs, gate on every prefix, digest chain, apply plan' },
    { title: 'Review', detail: 'correctness, security, publish-safety lenses' },
    { title: 'Fix', detail: 'owners fix, re-integrate, failing lenses re-review' },
    { title: 'Critic', detail: 'requirements C1-C7, S1-S2 vs the prep' },
  ],
}

const A = args
const R = A.root

const OWN = {
  contract: ['ReplicatedStorage/Shared/Config.luau'],
  combat: [
    'ReplicatedStorage/Shared/KnockbackHold.luau (NEW ModuleScript)',
    'ServerScriptService/Server/Services/CombatService.luau',
    'ServerScriptService/Server/Services/StanceService.luau',
    'ServerScriptService/Server/Services/AudioEvents.luau',
    'StarterPlayer/StarterPlayerScripts/Controllers/AudioCombat.luau',
  ],
  movement: [
    'ServerScriptService/Server/Services/FallService.luau (NEW ModuleScript)',
    'ServerScriptService/Server/Main.server.luau',
    'StarterPlayer/StarterPlayerScripts/Controllers/Stance.luau',
    'ServerScriptService/Server/Services/ArenaDecor.luau (only if the C124 reach check needs a code change)',
  ],
  client: [
    'StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau',
    'StarterPlayer/StarterPlayerScripts/Controllers/FeelFx.luau (NEW ModuleScript)',
    'StarterPlayer/StarterPlayerScripts/ClientMain.client.luau',
  ],
  skywars: ['ServerScriptService/Server/Modes/SkyWars.luau'],
  tests: [
    'ServerStorage/VoxelTest/GameplayHarness.luau (NEW ModuleScript)',
    'ServerStorage/VoxelTest/AudioHarness.luau',
    'ServerStorage/VoxelTest/BotHarness.luau',
    'ServerStorage/VoxelTest/TrainingHarness.luau',
    'ServerStorage/VoxelTest/MetaHarness.luau',
  ],
}

function base(p) {
  const s = String(p || '').replace(/\\/g, '/').split(' ')[0]
  const parts = s.split('/')
  return parts[parts.length - 1].toLowerCase()
}
function ownerOf(file) {
  const b = base(file)
  if (!b) return null
  for (const [k, list] of Object.entries(OWN)) {
    for (const f of list) if (base(f) === b) 
```
