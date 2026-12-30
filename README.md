# Word Battler

An autobattler built on Word Survivors' letters, inspired by Backpack Battles, the Bazaar and Super Auto Pets.
Open `index.html` in a browser. Everything is in that file, plus `words.js` (the Scrabble word list).
The research and reasons behind the design are in `DESIGN_RESEARCH.md`.

## Rules (version 4: color groups)
- **Groups:** same-color letters that touch (up, down, left, right) form one group that fires as one. Only letters in real words count. A letter's value is (Scrabble points + 2) x stars (1 / 1.8 / 2.6) x its longest word's length bonus x 1.5 if two words cross on it (x0.7 for two-color letters). Group power = sum of values x (1 + 0.15 per extra letter) x pieces x 0.65.
- **Colors:** attacks are Red hits, Orange burn (it also cuts enemy healing to 60%), Green poison (goes through Shield) and Blue ice (a hit that slows one enemy group). Defenses are Yellow shield and Pink heal (it also washes off Poison and Burn). Defenses do no damage, and Fight warns if you have no attack.
- **Reactions** (`REACT`): touching groups of these pairs get extras: Orange+Green Toxic smoke, Orange+Blue Steam, Red+Yellow Spikes, Pink+Green Leech, Blue+Red Shatter, Pink+Yellow Blessing.
- **Two-color letters** (12% of shop letters, +1 gold) join both colors' groups. **Combine:** drop the same letter (same colors, same stars) on it to add a star, up to 3.
- **Run colors:** each run's shop favors 2 attack colors and 1 defense (80%). Starter words have 2 colors.
- Balance test: `tools\balance.ps1 -n 8` (attack ties 0.85-1.18, defense swap 42-67%, reactions +4 to +23). Parts test: `index.html?parts&n=8`.

## Older rules (version 3, replaced)
- **Colors:** every letter tile has a color (Red hits, Blue shields, Green poisons, Pink heals, Orange burns, Yellow speeds up crossing words). A word takes the color of its first letter. Power = sum of (Scrabble points + 2) x length x (1 + 0.2 per extra matching tile) x crossings (+15% each) x 0.65. Off-color tiles add a small flat effect of their own color. Counter loop: Blue > Red > Pink > Green > Blue. Paint (2 gold) recolors a tile. Income is 5 in round 1, +1 a round up to 10. Letters cost 2/3/4 by points. Saves use key `wb3.run`.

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

## Color balance (2026-12-29)
Run `tools\balance.ps1 -n 10` (about 5 seconds). It paints AI boards one color and fights every pair.
Main measure: how much more power the losing color needs to tie. Targets: loop counters 1.3-1.6, other pairs about 0.8-1.25.
Result after tuning: Blue>Red 1.31, Red>Pink 1.34, Pink>Green 1.66, Green>Blue 1.63. Red-Green 1.0. Orange is 0.8-1.23 against everyone.
Blue also beats Pink a little (1.43), so the wheel says so. A Yellow hub word on a Red board wins about 50% against plain Red.
Planned colors beat random colors on the same letters 73% of the time.
Numbers: HP is 2.4x the old curve. Red 0.7 hit/2.5s. Blue 0.62 shield + 0.55 hit/3s. Green 0.12 poison/3.5s. Pink 0.8 heal + 0.48 hit/3.5s, and it cleans 0.12 Poison and 0.18 Burn per point healed. Orange 0.45 burn/3s. Yellow 0.45 hit + 1.4s charge to crossing words every 3s. Red's Wound cuts healing to 35%. Healing is halved during the Ink storm. Shield blocks half of Burn.

## Parts balance (2026-12-29)
Run `index.html?parts&n=8` (about 2 seconds). It gives each piece, Writer and Rule's win-rate gain on the same random board. Target: about 2-4% per gold for pieces, about 8-15% for Writers and Rules. Color-specific parts (Lotus, Catalyst, Toxic Shock, Monk) test low on random boards because they only help one color.
