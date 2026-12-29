# Word Battler

An autobattler built on Word Survivors' letter design, inspired by Backpack Battles and Super Auto Pets.
Open `index.html` in a browser. Everything is in that file, plus `words.js` (the Scrabble word list from Word Survivors).

## Rules
- **Board:** a 9 x 7 grid. Every run of 2+ letters across or down must be a Scrabble word. Only letters in at least one real word fight.
- **Words are weapons:** the first letter picks the weapon (`WEAPONS`), each word fires on its own cooldown, and the other letters add boosts (`BOOSTS`, default +6% damage). Length bonus `(1 + L^2/10) / 1.9` (3 letters = x1).
- **Battle:** each letter has its own HP (30 base). A word stops firing when its first letter dies. Fatigue starts at 30 s; at 60 s the side with more health left wins.
- **Pieces:** Tetris-like shapes (`PIECES`, `SH`). Every square must sit on a letter, and no two pieces overlap. They tint the tiles. Two copies of the same piece at the same level merge into the next level (max 3 stars, values x1 / x1.8 / x2.6). Tiers open at rounds 1, 3 and 6.
- **Run:** 10 gold per round, unspent gold carries over (cap 30). Letters cost 2 gold (3 for F H V W Y K J X Q Z), reroll costs 1, letters sell for 1 and pieces for half their cost. You win with 10 trophies and lose at 0 of 5 lives. The shop gets more letter slots at rounds 4 and 7 and a third piece slot at round 5. Every roll has at least 2 vowels. Locked shop items stay for the next round.
- **Opponents:** AI ghosts (`genOpponent`), seeded per run and round. Target letters `5 + 2.4*(round-1)` (cap 34; the grid fits about 24 in practice). Pieces `1 + 0.75*(round-2)` from round 2, with upgraded pieces from round 4. No online play yet.
- **Save:** the run is stored in localStorage (`wb.run`) and saved again after each fight, so closing the tab can't undo a loss. Stats are in `wb.stats`, settings in `wb.settings`.

## Testing
- `index.html?test` runs AI-vs-AI fights at rounds 1-12 plus scripted shop checks (buy, drag, merge, sell, lock, move, fight, save), and prints the results top-left. Run it with headless Edge `--dump-dom`.
- `index.html?demo=shop` and `?demo=battle` set up a board for screenshots. They go in `previews/`.

## Not built yet
Online ghosts (real players' boards), sound settings beyond mute, art pass, balance pass from playtests.
