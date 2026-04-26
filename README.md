# Claude Token Pack

> 50–65% token megtakarítás Claude Code-ban. Egy parancs, minden beállítva.

Benchmark: 284K token baseline → 160K token, azonos feladaton.  
Forrás: [computingforgeeks.com tesztek](https://computingforgeeks.com/reduce-claude-code-token-usage-tools/), 2026. április.

---

## Telepítés

```bash
git clone https://github.com/[te]/claude-token-pack
cd claude-token-pack
bash install.sh
```

Majd indítsd újra a Claude Code-ot.

**Követelmény:** `jq` a settings merge-hez (`brew install jq` / `apt install jq`).

---

## Mi települ

### `~/.claude/settings.json` (merge)

| Beállítás | Érték | Hatás |
|-----------|-------|-------|
| `MAX_THINKING_TOKENS` | `8000` | Extended thinking cap — alapból korlátlan, nehéz feladatnál 64K tokent is ehet |
| `CLAUDE_CODE_SUBAGENT_MODEL` | `haiku` | Subagentsek Haikun futnak, nem Opuson (3-5× olcsóbb) |
| `contextCompactionThreshold` | `80` | Compact 80%-nál, ne 93%-nál (auto-compaction trap elkerülése) |
| `statusLine` | `ctx XX%` | Context window töltöttség folyamatosan látható |
| `hooks.PostToolUse` | bash-filter | Bash output ANSI strip + dedupe + 500 soros csonkítás |

### `~/.claude/hooks/bash-filter.sh`

Automatikusan szűri a bash outputot mielőtt Claude látja:
- ANSI escape kódok eltávolítása
- Ismétlő sorok deduplikálása  
- Maximum 500 sor (npm install, pip, terraform plan zaját eliminálva)

### `~/.claude/skills/caveman/`

Tömör válasz mód skill. Aktiválás: `/caveman`

- Kihagyja: bevezető/záró fordulatokat, körülírásokat, töltelékszavakat
- Megőrzi: kódot, fájl útvonalakat, hibaüzeneteket, számokat — pontosan
- Kikapcsolás: "normál módba vissza"

### `~/.claude/agents/researcher.yaml`

Haiku-alapú kutatói subagent. Használat:
```
"Használd a researcher agenst hogy találd meg az összes fetchRetry() hívást"
```
A fő kontextusba csak egy bekezdésnyi összefoglaló jön vissza, nem 40K token tool output.

### `.claudeignore` (projekt gyökerében)

Template: `.claudeignore.template` — másold a projekted gyökerébe.  
Kizárja: `node_modules/`, build fájlok, binárisok, `.env` fájlok.

---

## Hasznos parancsok

```
/usage          → token használat az aktuális sessionben
/compact        → manuális tömörítés (futtasd 70%-nál, ne várd meg a 93%-ot)
/caveman        → tömör mód be
/effort none    → extended thinking ki (egyszerű feladatokhoz)
/effort high    → extended thinking max (komplex döntésekhez)
/clear          → session törlése feladatváltás előtt
```

---

## CLAUDE.md szabályok (opcionális, adj hozzá a projektedhez)

```markdown
## Token szabályok

- Ha 3+ parallel agenst indítasz: minden agent teljes outputja fájlba kerüljön.
  Visszaadás: csak fájl útvonal + 1 soros összefoglaló.
- Nagy dokumentum (>50KB) olvasáskor: írj kivonatot diskre, ne töltsd be a kontextusba.
- Ne olvasd újra az unchanged fájlokat ugyanazon sessionön belül.
- Feladatváltás előtt: /clear
```

---

## Miért működik

| Probléma | Megoldás |
|----------|----------|
| Extended thinking feladatonként 64K tokent ehet | `MAX_THINKING_TOKENS=8000` cap |
| Subagensek Opuson futnak alapból | Blanket Haiku routing |
| Auto-compaction 93%-nál vakul tömörít | Küszöb 80%-ra, manuális `/compact` |
| `npm install` 500 soros noise Claude kontextusba kerül | PostToolUse bash hook |
| CLAUDE.md minden menetbe betölt teljesen | Skills → csak frontmatter tölt be alapból |
| Parallel agensek 500 sort dumpálnak a fő kontextusba | Researcher agent: Haiku + összefoglaló |

---

## Licenc

MIT
