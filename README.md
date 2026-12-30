# Word Battler

An autobattler built on Word Survivors' letters, inspired by Backpack Battles, the Bazaar and Super Auto Pets.
Open `index.html` in a browser. Everything is in that file, plus `words.js` (the Scrabble word list).
The research and reasons behind the design are in `DESIGN_RESEARCH.md`.

## Rules (version 3: colors)
- **Colors:** every letter tile has a color (Red hits, Blue shields, Green poisons, Pink heals, Orange burns, Yellow speeds up crossing words). A word takes its tiles' main color (tie: first letter). Power = sum of (Scrabble points + 2) x length x (1 + 0.2 per extra matching tile) x crossings (+15% each) x 0.65. Off-color tiles add a small flat effect of their own color. Counter loop: Blue > Red > Pink > Green > Blue. Paint (2 gold) recolors a tile. Income is 5 in round 1, +1 a round up to 10. Letters cost 2/3/4 by points. Saves use key `wb3.run`.

## Older rules (version 2, partly replaced)
- **Board:** the grid starts at 7 x 5 and grows to 11 x 8 when you buy "Bigger grid" (4 gold, then +2 each time). Every run of 2+ letters across or down must be a Scrabble word. Letters outside real words do nothing.
- **Words are items:** the first letter picks the word's school and action (`LETTERS`). Each word fires on its own cooldown, and power scales with length: `(1 + L^2/10) / 1.9`.
  - Strike (T S B K X): hits.
  - Flame (R F H Z): Burn.
  - Venom (G P V Q): Poison.
  - Ward (D M W): Shield.
  - Bloom (L C Y J): Heal and Regen.
  - Spark (A E I O U N): helps other words. It charges, hastes or echoes linked words, and freezes or slows enemy words.
- **Inside letters:** a letter inside a word adds a small boost from its school (`SCHOOLS[].inner`).
- **Links:** words that cross are linked (`SCHOOLS[].pass`).
  - Strike gets +15% power per link.
  - Ward and Bloom words give Shield or Heal whenever a linked word fires.
  - Flame and Venom words add Burn or Poison to linked words' fires.
  - Spark words make linked words fire 6% faster.
- **Health:** one bar per side, the same for both, set by round (`hpFor`: 90 at round 1, about 910 at round 12).
  - Shield blocks hits and halves Burn.
  - Burn ticks every 0.5 s for 30% of its stack and fades 10% per tick.
  - Poison ticks every 1 s for its full stack, ignores Shield and doesn't fade.
  - Healing cleanses 10% of its amount from Burn and Poison.
  - Thorns hurt the attacker on each hit.
  - The Ink storm starts at 30 s and grows. At 60 s, the side with the most health left wins.
- **Pieces (`PIECES`):** Tetris shapes that sit on letters.
  - Tiers 1-3 come in by round (`TIER_ODDS`).
  - Writer-only pieces appear only for that Writer.
  - Two of the same piece at the same stars merge (max 3 stars).
  - Recipe pairs (`RECIPES`) left touching combine at the start of the next round. The result keeps the position of the ingredient with the same shape.
- **Gems (`GEMS`):** a single-letter socket. One gem slot opens in the shop from round 2, and each new word of 7+ letters earns a free gem.
- **Writers (`WRITERS`):** you pick 1 of 3 at the start of a run. AI ghosts also have a Writer.
- **Rules (`RULES`):** at rounds 5 and 9 you pick 1 of 3, with one free reroll. AI ghosts get Rules at the same rounds.
- **Economy:** 10 gold a round plus 1 interest per 10 saved (cap 3, or 6 with Banker). Gold caps at 40. Rerolls cost 1 for the first 4 each round, then 2. Items are on sale 10% of the time. Letters cost 2 (3 for F H V W Y K J X Q Z).
- **Run:** 10 trophies wins. You have 5 lives, and from round 9 a loss costs 2.
- **Opponents (`genOpponent`):** seeded AI ghosts that favor 2 schools, grow their grid by round, and get pieces, gems, a Writer and Rules.
- **Save:** localStorage `wb2.run`, saved after every fight.

## Testing
- `index.html?test` runs AI-vs-AI fights at rounds 1-12 (fight length, Ink storm finishes, damage by type) and 20 scripted shop checks. Run it with headless Edge `--dump-dom`.
- `?demo=shop`, `?demo=rule`, `?demo=battle` and `?demo=result` set up screens for screenshots. They go in `previews/`.

## Known gaps
No real-player ghosts yet. Balance is a first pass from AI-vs-AI fights only, and it needs playtests.
