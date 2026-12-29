# Word Battler: autobattler research and redesign proposal

Written 2026-12-29. Noah approved the whole plan, and version 2 builds all of it (see README.md for the exact numbers). Balance is a first pass from AI-vs-AI fights.
Content from sources was rephrased for compliance with licensing restrictions.

## Part 1: What the best autobattlers do

### 1. Builds come from "enablers" and "payoffs" that point at each other
- **Backpack Battles** items have "star" spots: an item gets a bonus when certain other items sit next to it. Your class and your round-8 subclass item decide which combos are strong, so builds are templates you steer toward. ([BPB wiki](https://backpackbattles.wiki.gg/wiki/Game_Mechanics), [build summary](https://note.com/mmgrr/n/n14ece286e31d?hl=en))
- **The Bazaar** gives items tags (Burn, Poison, Shield, Heal, Haste, Slow, Freeze...). Many items say "when you Shield, Heal" or "when the item to the left Shields, Heal". Builds form when one item makes a thing happen and another item pays you for it. ([Bazaar wiki](https://thebazaar.wiki.gg/wiki/Wrist_Warrior), [Bazaar DB mechanics](https://bazaardb.gg/docs/mechanics))
- **Card design** calls these enablers and payoffs. "Good cards with hooks" lead players into a build without forcing them. ([Riptide Lab](https://riptidelab.com/forum/threads/synergy-cube-compendium.3799/))

### 2. Avoid "pure tribe" synergy, use layered synergy
- Magic designers found that "Goblins make Goblins stronger" makes everything else worthless and makes every game the same. The fixes that worked were cards with two types (species + job), wildcards that count as every type, and payoffs you can opt into a little or a lot. ([Lucky Paper](https://luckypaper.co/articles/the-typal-paradox-a-historical-design-survey/))
- TFT says its worst sets had narrow "deep vertical" comps. Its best had flexible units that fit many builds but were not auto-picks. ([TFT Monsters Attack learnings](https://teamfighttactics.leagueoflegends.com/en-us/news/dev/dev-teamfight-tactics-monsters-attack-learnings/))

### 3. A start choice and a mid-run choice create variety
- Backpack Battles: pick a class (own item pool and starting bag). At round 8, pick a subclass item that defines the build.
- Hearthstone Battlegrounds: pick a hero. Each match uses only a random subset of the minion types, so games differ. Their lead designer says variety is the mode's biggest strength. ([Screen Rant interview](https://screenrant.com/hearthstone-battlegrounds-blizzard-interview-2026/))
- TFT: Augments are rule-changing picks. The best ones transform how a unit plays. Plain "+stats" augments were the least fun. Players also need rerolls on those picks. ([TFT learnings](https://teamfighttactics.leagueoflegends.com/en-us/news/dev/dev-teamfight-tactics-monsters-attack-learnings/))

### 4. Combining things is the main upgrade path
- SAP and Battlegrounds merge copies into stronger versions (Battlegrounds gives a reward from a higher tier when you triple). TFT combines any two parts into a finished item. Backpack Battles crafts when recipe items sit next to each other for a round. ([BPB recipes](https://backpackbattles.wiki.gg/wiki/Recipe))
- TFT's lead designer: aim for "tough choices, not tough execution". Merging also frees up space. ([GDC 2020 summary](https://www.pockettactics.com/teamfight-tactics-design))

### 5. Space is a resource
- Backpack Battles starts you with 12-14 of 63 squares. You buy bags to unlock more. Items have shapes, and fitting them is the puzzle.
- The Bazaar has small, medium and large items with fixed slots.

### 6. Sustain is a real build, kept in check by fatigue and counters
- **The Bazaar's rules form a rock-paper-scissors:** Shield blocks damage and halves Burn. Poison ignores Shield. Healing cleanses some Burn and Poison. Regen heals every second. Haste and Slow change how fast items charge. ([Bazaar DB](https://bazaardb.gg/docs/mechanics))
- **Both games end stalls with growing damage:** Bazaar's Sandstorm starts at 30 s and its damage goes up fast. Backpack Battles has Fatigue.
- **Backpack Battles** has one health bar for the hero, and it grows every round (25 at round 1, 350 at round 18). Heals, shields, regen and vampirism all work on that one bar. Thorns ("spikes") hurt attackers.

### 7. Economy should be simple and readable
- **Stable income every round:** add only optional, visible extras such as interest, and show their cost before you commit. ([economy guide](https://www.seeles.ai/resources/blogs/how-to-add-a-complete-economy-to-combat-loop-to-your-auto-battler-with-ai))
- **Backpack Battles shop:**
  - Rarity odds change by round.
  - Rerolls cost 1 gold four times, then 2.
  - Items sometimes go on sale.
  - You can reserve items.
  - Leftover gold carries over.
- **TFT:** it removed small "drip" income traits because they warped the early game. Big one-time payouts were more fun.

### 8. Run length and losses
- **SAP and the Bazaar:** 10 wins ends the run.
- **The Bazaar:** losing costs more the later it happens, and it gives one second chance.
- **Async ghosts:** fighting saved boards of real players, with matchmaking by record, is now the standard. The Bazaar's designer chose it so people can play at their own pace. ([Noisy Pixel interview](https://noisypixel.net/the-bazaar-interview-reynad-asynchronous-pvp-deckbuilder/))

### 9. Readability
- **Players must see why a layout won or lost.** A designer's test: after a fight, can the player name one layout choice that helped? Show adjacency rules before the player commits. ([dev.to prototype notes](https://dev.to/myjoinlong/designing-spatial-synergies-for-a-4x4-auto-battler-477g))
- **Battlegrounds:** it speeds up long fights and batches repeated effects into one animation.
- **Backpack Battles:** it glows the star spots so you see a combo before buying.

### 10. Word games that work
- Bookworm Adventures: gem tiles. Earned by long words, each gem adds damage plus an effect (poison, heal, freeze, weaken, burn, shield). ([gem list](https://github.com/anayalator/Bookworm-Adventures-Word-Generator))
- Wordatro: long words (5, 7, 9+) add permanently buffed tiles to your deck. ([PC Gamer roundup via Yahoo](https://tech.yahoo.com/puzzles/wordle/articles/spent-2025-digging-word-game-200000262.html))
- TFT's lesson "embrace extreme outcomes": big combos are the fun part, so let them happen and balance around them.

## Part 2: What this means for Word Battler

### Current problems
1. **Every letter is a damage weapon,** so every build is "more damage". Shields and heals are small side boosts.
2. **Letters die one by one,** and a dead first letter stops its word. That snowballs inside a fight, and healing barely matters.
3. **Pieces are plain stat buffs.** They have no "when X happens, do Y", so no engines.
4. **Nothing pushes you toward a build** at the start or in the middle of a run.
5. **Crossings only double-count a letter.** They are the most crossword-like thing we have, yet they barely matter.

### Proposal A: one health bar per crossword (like Backpack Battles and the Bazaar)
- **Health:** your crossword has one health bar that grows each round, for example 60 + 25 per round. Letters no longer die.
- **New effects:** Shield, Heal, Regen, Burn, Poison, Thorns, Haste, Slow and Freeze all act on that bar or on words' cooldowns. This makes sustain a real strategy.
- **Fatigue:** the existing fatigue becomes a fast-growing "Ink storm" at 30 s, so pure turtles can't stall forever.
- **Trade-off:** you lose "aim at a letter". Crossings replace that as the positioning layer (Proposal C).

### Proposal B: letters are not all weapons. The first letter picks one of 6 schools
A word is an "item" with a cooldown. Its first letter decides what kind of item it is. Rarer letters are stronger, more unusual versions in their school.

| School | Does | Letters (common to rare) |
|---|---|---|
| Strike | Damage | T, S, B, K, X |
| Flame | Burn: damage over time, halved by Shield | R, F, H, Z |
| Venom | Poison: ignores Shield, doesn't decay | G, P, V, Q |
| Ward | Shield | D, M, W |
| Bloom | Heal and Regen | L, C, Y, J |
| Spark (vowels) | Support: Haste, Charge or Echo for crossing words | A, E, I, O, U, plus N |

- The other letters in a word set its size and add small boosts by school. A Flame letter inside a Strike word adds a little Burn to it. This "two types per letter" layering comes from the Magic lesson.
- Vowels start few words but sit inside almost all of them. That makes Spark a "glue" school, the flexible kind TFT says works best.

### Proposal C: crossings are the combo engine
When two words cross, they are linked, like Backpack Battles' star spots and the Bazaar's "item to the left" triggers. Each school has a crossing rule:

| School | Crossing rule |
|---|---|
| Spark | When this fires, words crossing it charge 1 s (Haste chains) |
| Ward | When a crossing word fires, gain a small Shield |
| Bloom | When a crossing word fires, heal a little |
| Flame | Crossing words' hits add Burn |
| Venom | Crossing words' hits add Poison |
| Strike | Gets +damage for each word crossing it |

- **What it rewards:** the crossword's shape becomes the build. One long word with many short words crossing it is a different build from a tight grid of short words.
- **Before you fight:** on the build screen, glowing links show which words trigger which.

### Proposal D: a start choice and a mid-run choice
- **Start:** pick 1 of 3 Writers (classes). Each one boosts a school and adds 2 or 3 pieces only it can buy:
  - Poet: long words
  - Editor: crossings
  - Alchemist: Venom and Flame
  - Monk: Bloom and Ward
  - Speedwriter: Spark
- **Round 5 and round 9:** pick 1 of 3 "Rules" (like TFT augments), with one reroll. Rules should change how you play, not just add stats. Examples:
  - "Words of 6+ letters fire twice."
  - "Healing over max health turns into Shield."
  - "Your vowels count as every school for crossing rules."
- **Variety:** each run offers only 4 of the 6 schools' rare pieces, like Battlegrounds' tribe subset.

### Proposal E: pieces become engines, plus gems and recipes
- **Pieces get triggers:** for example "Kindling: Flame words on these letters spread Burn to words crossing them". Some pieces are flexible and help any school.
- **Recipes:** two pieces touching for a round combine into a stronger one, like Backpack Battles.
- **Gems:** a single-letter socket (Bookworm style).
  - Ruby adds Burn.
  - Emerald adds healing.
  - Sapphire Slows.
  - Gold makes a letter count twice.
  - Writing a word of 7+ letters earns a free gem, which rewards long words the way Wordatro does.
- **Space:** start with a smaller grid (for example 7 x 5) and buy "Margin" pieces that open more rows and columns, like Backpack Battles' bags.

### Proposal F: economy and run
- **Rarity:** odds by round, like Backpack Battles. Common letters are cheap, and rare letters and pieces show up later.
- **Rerolls:** 1 gold four times, then 2. Small chance of sale items. Gold keeps carrying over. Add a little interest (+1 for every 10 gold saved, max +3), shown in the gold box.
- **Losses:** cost 1 life early and 2 after round 8.
- **Opponents:** AI ghosts build toward a school and a Writer, so you meet real-looking builds. Later, save real players' boards (the Google Sheet could store them) and match by record.

### Proposal G: readability
- **After a fight:** damage, healing, shielding and burn for each word, plus "what beat you" (for example "Their Venom ignored your 240 Shield").
- **During a fight:** a combat log you can open, and batched effects at high speed.
- **Before buying:** a preview of how a letter or piece would change each word.

### Build archetypes this creates
| Build | How it wins | Weak to |
|---|---|---|
| Big Strike word | One long word with huge hits | Ward walls, Slow |
| Haste chain | Many short Spark-linked words firing fast | Freeze/Slow, Thorns |
| Burn | Stacks Burn, wins mid-length fights | Ward + Bloom (cleanse) |
| Venom | Ignores shields, slow but sure | Fast Strike (dies first), heavy healing |
| Turtle | Ward + Bloom, outlasts | Venom, the Ink storm |
| Thorns wall | Punishes fast multi-hit words | Burn and Venom (no hits to reflect) |

### Suggested order
1. Proposal A (one health bar) and B (schools). Everything else depends on them.
2. Proposal C (crossing rules) and G (readability), so the new combos are visible.
3. Proposals D and E (Writers, Rules, piece triggers, recipes, gems).
4. Proposal F (economy) and smarter AI ghosts, then playtest and tune.
