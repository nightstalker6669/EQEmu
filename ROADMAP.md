# EQEmu restoration roadmap

A capability map of our additions to EQEmu and ProjectEQ for the May 10, 2013 RoF2 client. This is the first reviewed inventory, not a promise that all content through Rain of Fear is complete.

**Snapshot: November 15, 2026.** [Interactive map](docs/rof2/roadmap/index.html) · [Project overview](README.md) · [Feature source](extensions/rof2/)

The sections below expand directly on GitHub. GitHub displays the interactive HTML as source: download that file and open it in a browser for the clickable map. Hosting through GitHub Pages is a separate optional step; no hosted URL is claimed here.

```mermaid
flowchart TD
    Base["EQEmu + ProjectEQ"] --> Systems["Player systems"]
    Base --> Zones["Quests and zones"]
    Base --> Tools["Server and tools"]
    Systems --> Social["Housing / Fellowships / Mercenaries"]
    Systems --> Growth["Shrouds / Achievements / Spells / AA / Tradeskills"]
    Zones --> TSS["The Serpent’s Spine / Hero’s Journey"]
    Zones --> TBS["The Buried Sea / Secrets of Faydwer"]
    Zones --> SoD["Seeds of Destruction"]
    Zones --> RoF["Rain of Fear"]
    Tools --> Admin["EverForge / Shared foundation / Compatibility"]
```

## Reading the status

| Status | Meaning |
| --- | --- |
| Published scope/package | Available in public source or reviewed content packages; supported scope varies. This alone is not proof of activation or every gameplay variation. |
| Published + ongoing | Reviewed work exists, with further families or batches unfinished. |
| Native accepted · local | The recorded local gameplay scope passed; it is not yet a published download. |
| Source package · acceptance pending | Implementation is available for review; activation or gameplay acceptance remains pending. |

## Player systems

<details>
<summary>Housing — Published scope</summary>

Personal and guild homes built around the native RoF2 housing interface.

- **Neighborhoods & plots:** Sunrise Hills neighborhoods, plot purchase, upkeep and property access.
- **Homes & guild halls:** Place houses and halls, enter their interiors, and route guild members through the Guild Lobby.
- **Decoration & layouts:** Move, rotate and scale furnishings; wall and ceiling placement; save and restore layouts.
- **Storage & services:** Closets, vaults, sheds and moving crates; parcel returns; supported bankers, vendors and travel services.

**Remaining / qualified scope:** Supported item identity and contents are preserved across moves. This is a substantial native housing implementation, not a claim of every Live housing feature.

[Source and scope notes](extensions/rof2/housing/)

</details>

<details>
<summary>Fellowships — Published scope</summary>

Small-group social features, camps and shared experience.

- **Membership & chat:** Up to 12 members, invitations, leadership, MOTD, native window and cross-zone fellowship chat.
- **Campsites:** Free and paid camps, kit/lumber costs, expiry and nearby combat or utility effects.
- **Travel & access:** Insignia travel with instance admission checks; fellowship-aware housing permissions.
- **Experience sharing:** Normal and AA experience sharing, offline vitality banks, redemption and native gauges.

**Remaining / qualified scope:** Broad lifecycle checks were exercised with three native clients. Every individual camp recipe and exact Live balance are not claimed.

[Source and scope notes](extensions/rof2/fellowship/)

</details>

<details>
<summary>RoF2 Guild Banners — Published in r41</summary>

- **Planting:** The native Banner tab offered Standard of Honor and eligible upgrades. In Buried Sea, one nearby guild member was denied and two could plant under the temporary QA rule. An ordinary member’s Plant control was disabled. The production rule rejects 11 and accepts 12 nearby members within 150 units in deterministic checks. QA removed the temporary override and verified the restored value of 12 after worker refresh.
- **Travel:** An ordinary guild member entered the basic Guild Hall through the Guild Lobby’s stock left entrance, used a real Splinter at the merchant and confirmed geode travel to the existing Buried Sea banner. A subsequent static portal alignment and confirmation reached North Karana. Public Loping Plains planting and placed Guild Hall travel are implemented and source-checked. Native witnesses covered Buried Sea and the basic hall.
- **Upgrade and removal:** The leader removed Standard of Honor and planted Simple Standard of Celerity. The Banner tab countdown, consumption of one kit and one dye, and the one-hour upgrade deadline were verified. Native spell 7613 raised observed haste from 145 to 148. The buff and haste increase faded outside the radius, returned on re-entry and faded after native banner removal.
- **Catalogue and limits:** Recipe and spell bindings were verified for 556 upgrade choices. Celerity was the native effect witness. Forty discipline-grade bindings with uncertain formula levels are excluded. The 100-unit aura radius and rolling base lifetime are reconstructed. Full-hour and natural expiry, cross-guild attempts, stale popup acceptance and the historical timed planting ritual remain unverified. QA used a temporary guild, GM travel staging and a brief invulnerability toggle for the beneficial spell test.

The paired database adds one initially empty guild deployment table in the fresh-install image. The release includes 470 quest pins and RoF2 opcode overlay `f198b36c`.

[Server r41](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r41-a1-3223c9fb6892) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-27-guild-banners) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/16bc41554e132ac3fe4c77b361ba19cdf3d9e3ab/releases/peq-rof2-2026-11-27-guild-banners/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>Mercenaries — Published scope</summary>

Native hiring and management with four roles and progression through level 100.

- **Four roles:** Tank, healer, melee damage and caster damage, with level 86–100 stat and spell support.
- **Management:** Hire, suspend, revive, select stances and manage persistent contracts in the native interface.
- **Combat & upkeep:** Role-aware assistance, healer behavior, coin upkeep and Bayle Mark fallback.
- **Ownership & progression:** Configurable multiple owned contracts with one active; earned Journeyman II acquisition in the accepted Oceangreen slice.

**Remaining / qualified scope:** Some scaling is reconstructed. Marketplace slot/rename commerce, later mercenary AAs and player-equipped mercenary gear are not implemented. Earned J3 progression has local native acceptance for one ordinary level-100 healer hire; its matched source, database and server download are published. See Kithicor in Quests & zones. Field of Scale adds recorded Journeyman IV Human Healer offer/one-hire acceptance; final consumer QA retained developer access with GM mode off, not ordinary-status-0 positive certification. Other race/role coverage is not inferred.

[Source and scope notes](extensions/rof2/mercenaries/)

</details>

<details>
<summary>Spirit Shrouds — Published scope</summary>

Native transformation, original-character restoration and earned shroud progression.

- **Selection & transformation:** Native selection and preview, original-character escrow and restoration.
- **Enabled forms:** Eight starting forms, in level steps from 5 through 70: 112 enabled combinations.
- **Abilities & rewards:** Monster Point purchases, 47 paid AA groups / 329 ranks, and earned-item retrieval.
- **Persistent accounting:** Original character XP/AA accounting and recovery for corpse and transformation state.

**Remaining / qualified scope:** Later branches remain disabled or incomplete. Enabled catalogue coverage does not establish gameplay acceptance of every form and level.

[Source and scope notes](extensions/rof2/spirit-shrouds/)

</details>

<details>
<summary>Achievements — Published scope</summary>

Native achievement tracking connected to restored quest routes.

- **Native display:** Definitions, categories, progress, comparisons and completion notifications.
- **Durable progress:** Persistent achievement and task state, with event hooks for quest authors.
- **Reward choices:** Persistent reward options, permanent-class filtering and common reward claims.
- **Content packages:** Scoped Hero’s Journey and Rain of Fear quest groups; select Quests & zones for the content breakdown.

**Remaining / qualified scope:** The researched achievement inventory is larger than the playable catalogue. Entire expansion completion is not claimed.

[Source and scope notes](extensions/rof2/achievements/)

</details>

<details>
<summary>Spells &amp; acquisition — Published scope</summary>

Published restorations affect 5,327 existing player-spell IDs across 5,629 class memberships. No new spell definitions are claimed.

- **Class and level catalogue:** All indexed names and ranks, sorted by retained native learning level, with links to the source-qualified routes.
- **Acquisition and scrolls:** Merchant stock, faction/language gates, original exchanges and restored scroll items; a scroll-only restoration does not establish a working route.
- **Support content:** Summoned items and optional estimated pet/aura support, separated from ordinary baseline spell definitions.
- **Earned Void access:** 77 existing stock IDs remain distinct from earned B8 + C14 + D18 =40 cumulative. D access and one175-Chronobine purchase/learn passed with developer-access QA qualifications; E–G ordinary progression remains held.

**Remaining / qualified scope:** Source publication is separate from activation and native proof. Categories overlap and are not additive; shared-class display rows are not new spell IDs. Two House of Thule exchange routes remain on hold. Optional support is estimated, unchanged baseline spells and NPC/helper references are excluded, and class levels are retained metadata rather than a new historical audit.

[Restorations by class and learning level](docs/rof2/roadmap/spells/README.md) · [Portable searchable catalogue](docs/rof2/roadmap/spells.html)

| Class | Class spell IDs |
| --- | ---: |
| [Bard](docs/rof2/roadmap/spells/bard.md) | 324 |
| [Beastlord](docs/rof2/roadmap/spells/beastlord.md) | 338 |
| [Berserker](docs/rof2/roadmap/spells/berserker.md) | 173 |
| [Cleric](docs/rof2/roadmap/spells/cleric.md) | 516 |
| [Druid](docs/rof2/roadmap/spells/druid.md) | 494 |
| [Enchanter](docs/rof2/roadmap/spells/enchanter.md) | 510 |
| [Magician](docs/rof2/roadmap/spells/magician.md) | 434 |
| [Monk](docs/rof2/roadmap/spells/monk.md) | 152 |
| [Necromancer](docs/rof2/roadmap/spells/necromancer.md) | 443 |
| [Paladin](docs/rof2/roadmap/spells/paladin.md) | 379 |
| [Ranger](docs/rof2/roadmap/spells/ranger.md) | 370 |
| [Rogue](docs/rof2/roadmap/spells/rogue.md) | 200 |
| [Shadow Knight](docs/rof2/roadmap/spells/shadow-knight.md) | 330 |
| [Shaman](docs/rof2/roadmap/spells/shaman.md) | 391 |
| [Warrior](docs/rof2/roadmap/spells/warrior.md) | 145 |
| [Wizard](docs/rof2/roadmap/spells/wizard.md) | 430 |

[Source and scope notes](extensions/rof2/spells/)

</details>

<details>
<summary>Alternate Abilities — Published named changes; partial coverage</summary>

75 changed ability families and 198 distinct rank IDs: 125 added/restored plus 73 existing ranks affected. Shared ranks repeat in 1,804 class entries.

- **Class and rank catalogue:** Sixteen readable class lists, sorted by native required level, name and rank; acquisition minimum is a separate requirement.
- **Restorations and corrections:** Named rank additions, eligibility fixes, effect/core-bonus corrections, book acquisition, entitlement source and bot-duration work; categories overlap.
- **Race and acquisition gates:** Drakkin breaths remain race/heritage-specific; Gnome tinkering and Enchanter books retain their prerequisites and acquisition rules.
- **Held and reference scope:** Hero’s Barracks is an unchanged-definition finite-H reference; Pack Hunt rank 8 is held. Unresolved incidental consumers and disabled drafts are excluded from named totals.

**Remaining / qualified scope:** Finite published-source named-change inventory, not all-AAs-complete proof. No rank is marked native-gameplay-proven in this packet. Source publication, applied data, install/cache receipts and serving activation remain distinct. Preserve race/heritage, grant/book requirements, unknown metadata and approved numerical reconstruction limits.

[AA changes by class](docs/rof2/roadmap/aa/README.md) · [Portable searchable catalogue](docs/rof2/roadmap/aa.html)

| Class | Changed families | Rank entries |
| --- | ---: | ---: |
| [Bard](docs/rof2/roadmap/aa/bard.md) | 23 | 107 |
| [Beastlord](docs/rof2/roadmap/aa/beastlord.md) | 25 | 113 |
| [Berserker](docs/rof2/roadmap/aa/berserker.md) | 16 | 100 |
| [Cleric](docs/rof2/roadmap/aa/cleric.md) | 25 | 115 |
| [Druid](docs/rof2/roadmap/aa/druid.md) | 24 | 112 |
| [Enchanter](docs/rof2/roadmap/aa/enchanter.md) | 39 | 132 |
| [Magician](docs/rof2/roadmap/aa/magician.md) | 24 | 110 |
| [Monk](docs/rof2/roadmap/aa/monk.md) | 17 | 113 |
| [Necromancer](docs/rof2/roadmap/aa/necromancer.md) | 22 | 108 |
| [Paladin](docs/rof2/roadmap/aa/paladin.md) | 24 | 123 |
| [Ranger](docs/rof2/roadmap/aa/ranger.md) | 37 | 125 |
| [Rogue](docs/rof2/roadmap/aa/rogue.md) | 16 | 102 |
| [Shadowknight](docs/rof2/roadmap/aa/shadowknight.md) | 22 | 121 |
| [Shaman](docs/rof2/roadmap/aa/shaman.md) | 24 | 112 |
| [Warrior](docs/rof2/roadmap/aa/warrior.md) | 17 | 103 |
| [Wizard](docs/rof2/roadmap/aa/wizard.md) | 22 | 108 |

[Source and scope notes](extensions/rof2/aa/)

</details>

<details>
<summary>Tradeskills — Published + ongoing</summary>

11,662 distinct added recipe IDs, grouped by craft; existing recipe fixes and access changes are listed separately.

- **Added recipe catalogue:** Alphabetical craft lists include physical recipe variants, names, IDs, families and accepted trivial values.
- **Existing recipe changes:** Corrections to ingredients, yields, containers, recipe availability and access are separate from additions; overlapping counts are not summed.
- **Special crafting:** Charged items, eight reviewed recharges and quest crafting consumer support; recharge gameplay acceptance is not established.
- **Scope limits:** Three exact-trivial variants remain unsupported; approved local scalar choices and source-unconfirmed stew remain qualified.

**Remaining / qualified scope:** Finite accepted/published owner inventory, not a complete through-RoF audit. Counts are distinct added IDs, not unique output names or the full PEQ database. Fletcher Ceramic Clay remains unclassified stored skill 62. Application/publication evidence is not native gameplay proof.

[Added recipes by craft](docs/rof2/roadmap/tradeskills/README.md) · [Portable searchable catalogue](docs/rof2/roadmap/tradeskills.html)

| Tradeskill | Added recipe IDs |
| --- | ---: |
| [Alchemy](docs/rof2/roadmap/tradeskills/alchemy.md) | 788 |
| [Baking](docs/rof2/roadmap/tradeskills/baking.md) | 1,300 |
| [Blacksmithing](docs/rof2/roadmap/tradeskills/blacksmithing.md) | 2,091 |
| [Brewing](docs/rof2/roadmap/tradeskills/brewing.md) | 143 |
| [Fishing](docs/rof2/roadmap/tradeskills/fishing.md) | 26 |
| [Fletching](docs/rof2/roadmap/tradeskills/fletching.md) | 637 |
| [Jewelry Making](docs/rof2/roadmap/tradeskills/jewelry-making.md) | 1,393 |
| [Make Poison](docs/rof2/roadmap/tradeskills/make-poison.md) | 15 |
| [No Skill / quest and container combines](docs/rof2/roadmap/tradeskills/no-skill-quest-and-container-combines.md) | 102 |
| [Pottery](docs/rof2/roadmap/tradeskills/pottery.md) | 1,846 |
| [Research](docs/rof2/roadmap/tradeskills/research.md) | 1,209 |
| [Tailoring](docs/rof2/roadmap/tradeskills/tailoring.md) | 1,589 |
| [Tinkering](docs/rof2/roadmap/tradeskills/tinkering.md) | 522 |
| [Unclassified stored skill 62](docs/rof2/roadmap/tradeskills/unclassified-stored-skill-62.md) | 1 |

[Source and scope notes](extensions/rof2/tradeskills/)

</details>

<details>
<summary>RoF2 Offline Bazaar Trader — Published in r38</summary>

- **Opt-in:** `Bazaar:EnableOfflineTraders` defaults to `false`. RoF2 Trader sessions opened with the rule enabled use in-person counter checkout. Parcel purchases are rejected before charging the buyer.
- **Native verification:** Both listings stayed active after the seller used Offline Mode and returned to Character Select. A second ordinary RoF2 client in the same Bazaar instance bought one item at the counter for 1 platinum. The item and coin transfers matched. The seller used Enter World on the same client to reclaim the trader in the same instance, kept the proceeds and unsold item, and cleared the old listing. Ordinary camp cleared an active listing in a separate check.
- **Limits:** Offline listings clear on Bazaar worker restart. Counter sales lack crash-atomic settlement. Sold-out retirement, separate desktop login, native parcel rejection and crash recovery remain unverified. QA used GM positioning for setup and native RoF2 controls for the transaction and re-entry.

The paired database release changes metadata only. The published SQL and all 467 quest pins are unchanged.

[Server r38](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r38-a2-e855ae6eda17) · [Matching database release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-25-offline-bazaar) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/ceb6b28a137fd2c8d3641e5437acad5c2db0b105/releases/peq-rof2-2026-11-25-offline-bazaar/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>RoF2 Offline Bazaar parcel checkout — Published in r43</summary>

- **Cross-zone checkout:** Builds on r38’s counter-only offline trading. Parcel checkout requires the existing offline trader, Bazaar parcel delivery and parcel merchant settings. Ordinary counter and online checkout remain available under their existing conditions.
- **Native verification:** The seller left listings active at Character Select. An ordinary buyer in Plane of Knowledge bought three of five items using the native Parcel option. One parcel held the three items, the buyer paid the price and fee once, the seller was credited once, and two items remained. The buyer collected the exact stack from a parcel merchant. An ordinary counter sale and seller reclaim through Enter World also passed. A separate one-of-two native purchase on the final Zone binary charged one platinum plus two gold. The displayed and saved balances matched, and the buyer collected the item.
- **Replay and interruption checks:** Parcel settlement records the debit, seller credit, stock change, parcel and receipt in one transaction. A guarded server-side replay on the development server returned the original result after pickup without writing or changing balances, stock, receipt or parcel state. The native client refreshed the quote after checkout. Isolated checks verified rollback on a late write failure and precommit disconnect, one completed sale from concurrent buyers, and unchanged state for rejected transactions.
- **Limits:** Parcel checkout serves items supported by the existing parcel format. Unsupported instance state such as custom dyes, containers, evolving items and unlimited charges stays on the counter path where eligible. Receipts survive claim, and unsold listings clear on Bazaar worker restart. Legacy counter crash atomicity and interrupted merchant pickup were outside verification. QA used approved travel staging and ordinary native controls for search, checkout, pickup and reclaim.

[Server r43](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r43-a1-107bfcc6c593) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-28-offline-bazaar-parcels) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/dece3611b2d82025204d33567fd9f92219e4f60d/releases/peq-rof2-2026-11-28-offline-bazaar-parcels/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>RoF2 Offline Bazaar stall recovery — Published in r45</summary>

In r43, unsold offline listings cleared when the Bazaar worker restarted. This update adds recovery for eligible stalls.

- **Restart recovery:** The Offline Mode opt-in now restores eligible Trader’s Satchel stock at the saved stall location in the public Bazaar or a matching permanent global Bazaar shard. Native QA supervised a full stop and start of the same development game with MariaDB online. World and all 12 Zone workers had new process IDs, and the seller stayed logged out. Three unsold Bat Wings, both balances, the earlier parcel and its sale receipt survived.
- **Native sales and reclaim:** An ordinary buyer entered through Nexus, browsed the restored stall at its original price and bought one wing at the counter. The item went directly to inventory, the seller was credited once, stock dropped to two and checkout created no parcel. A second buyer bought another wing from a different zone and collected it through a native parcel merchant. The seller stayed offline for both sales, then used ordinary Enter World to reclaim one unsold wing and the proceeds. Cleanup cleared the stall and listings and retained historical sale records.
- **Settlement and custody:** Recovered counter checkout commits the delivered item, buyer debit, seller credit, stock and receipt together. Isolated MariaDB checks covered concurrent recovery, stale pending quotes, completed-sale replay, rollback on interruption and late errors, competition for the last item and a sale racing seller reclaim. Stock already sold or withdrawn did not return. Recovery rejected a changed satchel and an unrelated instance with reused identifiers.
- **Limits:** The restored stall uses a generic player-shaped actor at the saved location. One counter confirmation displayed its numeric suffix. Unsupported item properties and unresolved custody are ineligible. Native evidence covers a supervised full restart. Abrupt whole-game loss and individual live Zone replacement remain unverified natively. Existing parcel rules and legacy checkout scope carry forward. The fresh-empty database ships the schema without saved stalls.

[Server r45](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r45-a1-cda5550927b4) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-28-offline-bazaar-stall-persistence-r2) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/3bd28cd695d6f26eb87005df12312f25e124ebdb/releases/peq-rof2-2026-11-28-offline-bazaar-stall-persistence-r2/NATIVE-QUALIFICATIONS.json)

</details>

## Quests & zones

[Browse the alphabetical quest-route catalogue](docs/rof2/roadmap/quests/README.md) · [Portable searchable catalogue](docs/rof2/roadmap/quests.html)

**356 documented named task routes, five descriptive scripted exchange routes and twelve held/source-only appendix entries.** These counts distinguish source work, accepted tasks and held content; they are not 373 completed or newly added quests. Multi-zone crosslinks do not increase global totals. The Achievements subset retains its 108 exact saved receipt / eleven coherent-source summary / 172 older-overlay unresolved-receipt tiers. Existing zone-package scope and native limitations below remain unchanged.

- **Prophecy of Ro group progression through Theater of Blood.** RoF2 native core acceptance includes scoped positioning and combat assistance. Earned chime and AA entry passed. The Library v10 exit, standalone level gates and automatic Sverag rotation remain unverified. The r32 Deathknell release covers earned Tower entry. The paired r33 releases cover all four Tower encounters and durable Twisted Harp String access, with documented RoF2 QA limits. The paired r34 releases cover the four Tunare’s Shrine stages, the Chalice reward and achievement, and the restored route to Shalowen. [Zone, spell and raid progression](docs/rof2/roadmap/PROPHECY-OF-RO.md).

### The Serpent’s Spine / Hero’s Journey

<details>
<summary>Crescent Reach — Published package</summary>

Scoped starter and achievement quest restoration.

- **Main routes:** Council of Six, Making a Name for Yourself and Becoming a Hero.
- **Supporting content:** Starter definitions, prerequisites, recipes, objects, drops and merchant supplies.
- **Baker Shivra:** Both Baker routes, native hand-ins, rewards and persistent achievement checks.

**Remaining / qualified scope:** Graduate of Crescent Reach is not fully native-validated; unrecovered rewards are not invented.

[Source and scope notes](extensions/rof2/achievements/content/crescent/)

</details>

<details>
<summary>Blightfire Moors — Published packages</summary>

Several restored quest families within one zone.

- **General quest routes:** Core Moors package and its achievement groups.
- **Bixies & Makesn:** Bixie-related routes and supporting quest objectives.
- **Spirits & combat:** Battling the Blightfire Spirits and combat-focused quest routes.
- **Welcome & Champion:** Welcome to the Moors and Champion routes, with parent reward dependencies.

**Remaining / qualified scope:** Package families overlap zone content; their counts are not added together as a unique zone-wide completion total.

[Source and scope notes](extensions/rof2/achievements/content/)

</details>

<details>
<summary>Stone Hive — Published packages</summary>

Quest and achievement routes, including A Short Sharp Sting.

- **Core package:** 16 quest routes and four achievement groups in the scoped package.
- **A Short Sharp Sting:** Journal/container work, recipes, faction and copied encounters.
- **Rewards & objectives:** Quest-object interactions, component progression and restored reward paths.

**Remaining / qualified scope:** Package inclusion is separate from native Windows acceptance. Exact scope and provenance remain in each package.

[Source and scope notes](extensions/rof2/achievements/content/stonehive/)

</details>

<details>
<summary>Goru’kar Mesa — Published packages</summary>

Core routes plus additional Mesa quest families and encounters.

- **Core quest routes:** 19 routes with native completion recorded; the twentieth capture quest remains disabled.
- **Additional families:** Armor, paid gifts, centaur and Bring Friends-related content.
- **Scripted encounters:** Kathryn’s defense, corpse-note work and Simu’s escort.
- **Supporting crafting:** Additional task activities, quest recipes and historical achievement definitions.

**Remaining / qualified scope:** Missing head rewards, Berserker Pranks and the disabled capture route remain distinct gaps.

[Source and scope notes](extensions/rof2/achievements/content/mesa/)

</details>

<details>
<summary>Blackfeather Roost — Published package</summary>

Restored quest routes, jewelry reward paths and nest encounters.

- **Quest coverage:** 15 scoped quests and their activities and achievement definitions.
- **Rewards:** Three parent jewelry reward sets.
- **Encounters:** Nest combat and lifecycle scripting.

**Remaining / qualified scope:** Two armor reward-choice sets remain unresolved.

[Source and scope notes](extensions/rof2/achievements/content/roost/)

</details>

<details>
<summary>The Steppes — Published package</summary>

Quest routes and shared crypt content.

- **Quest & rewards:** 13 scoped routes, achievement definitions and four reward sets.
- **Shared crypt:** Three-player native checks, shared rejoin and completed-member reconnect behavior.

**Remaining / qualified scope:** Late joining and pickup behavior retain documented limitations.

[Source and scope notes](extensions/rof2/achievements/content/steppes/)

</details>

<details>
<summary>Sunderock Springs — Published package</summary>

Restored quest routes with item reward paths.

- **Quest routes:** 15 scoped routes and 56 objectives.
- **Rewards:** Four parent-item reward paths and supporting quest state.

**Remaining / qualified scope:** Numeric faction rewards remain unfinished. The restored Mines raid-access route is documented below.

[Source and scope notes](extensions/rof2/achievements/content/sunderock/)

</details>

<details>
<summary>Vergalid Mines — Published package</summary>

Quest objectives, restored actors and persistent key/object interactions.

- **Quest routes:** 17 scoped quests, four parent reward paths and seven restored actor types.
- **Interactive objects:** Chest and bait behavior, charged-shard statue and shared orb.
- **Persistence:** Key state and shared quest progress handling.

**Remaining / qualified scope:** Multiplayer and Windows gameplay acceptance retain package-specific limits.

[Source and scope notes](extensions/rof2/achievements/content/vergalid/)

</details>

<details>
<summary>Captain Zheren, Kellak and Vergalid’s End — Published in r36</summary>

- **Captain Zheren and public access:** The requester earned all four original tasks and reported back to Zheren after the public Sunderock–Vergalid Mines round trip. The run used the original entrance and return switches and rode the physical lift in both directions. Sergeant Kazzar responded to the normal client Hail key for the lead-in to *Into the Leviathan’s Lair*.
- **Kellak:** All six entered through the original switch. Kellak cast in combat, spawned three offspring at 45% health and died to a player attack. The raid recovered corpse loot and verified the archive and 36-hour replay timer for all six.
- **Vergalid’s End:** The earned roster requested and entered through the original switch. A Rogue used stock Sense and Disarm on an old chest and a moving contraption. The raid completed Nurtha’s three machines, defeated her and earned corpse loot and an 84-hour lockout.
- **Goru and the inner shrine:** The original Goru challenge started the waves. The raid killed 35 undead, observed Goru’s half-health reinforcement, defeated him and recovered corpse loot with a 60-hour lockout. After all six shrine protectors fell, the repaired original gate admitted the raid.
- **Vergalid:** Six nearby members awakened him. Destroying an infused crystal cleared an active Breed of Corruption. The raid defeated Vergalid, verified all six completion records and the 84-hour lockout, and looted two gear items and one Glowing Obsidian Rune from the corrected chest.

**Verification limits.** QA used fixture invulnerability, a test weapon for some attacks and scoped public travel staging. One witness temporarily dropped protection for the curse and cure. Kills, task progression and loot used normal game paths. The reverse shrine crossing, gate rejection, inherited and conflicting lockouts, and the revised exact-name Hail dialogue branches for Nurtha and Goru were checked offline. Goru’s original challenge ran in game. A second native raid and natural expiry of Dooming Exile or Breed of Corruption remain unobserved. The first Nurtha kill preceded the rune-roll fix. The corrected roll was witnessed natively in Vergalid’s chest.

**Reconstruction.** Kellak allows six to 24 players at average level 75. Historical accounts also cite an 18-player requirement, and the timing of the change is unresolved. Vergalid’s End allows six to 54, with six in Sunderock for the request and six nearby for the awakening. Some NPC stats, appearance, timing, placement, the exile pit boundary and exact loot weights are reconstructed.

The prior [Vergalid Mines group package](docs/rof2/roadmap/quests/vergalid-mines.md) has its own scope. Ashengate North and Frostcrypt remain future work.

[Server r36](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r36-a1-baa1b78b1bb4) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-23-vergalid-raids-r2) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/77cc309c61b1c7d3299249813f29816d89a039c6/releases/peq-rof2-2026-11-23-vergalid-raids-r2/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>Ashengate East and West — Published in r37</summary>

- **Direwind faction and Vergalid prerequisites:** RoF2 verified Zhubis’s Sabotage, Project Disarm and The Weakest Link, and Jenray’s Children of Flame, A Daring Rescue and Under Pressure. The original Incubator hatched and captured drakes, the four-item hand-in passed, and Jenray answered the normal Hail key. The personal Vergalid’s End quests The Pretender and Severing the Strings both completed.
- **West:** All seven entered, including a level-70 attendee through six-of-seven raid-in. The raid defeated Ambersnout, the Attendants of Sothgar and Sothgar, earned event credits and lockouts, looted from all three events, and finished Ghosts from the Past.
- **East:** All six defeated Ayna’Rym and both griffons, cleared Stitch’s timed Ambush through Krait, and defeated Stitch after the spider threshold. All six earned each event credit and lockout. Real loot came from Ayna’Rym’s corpse and both original chests. A Complex Diversion archived after three discoveries, ten Scarlet Legion kills and Stitch.
- **Mark of Vergalid:** The level-70 witness earned Scholars of Solusek faction from Sothgar and looted a genuine one-charge Mark. Holding the Mark left five-of-six re-entry denied. The original in-game self-click spent the charge and granted durable Vergalid kill equivalence, admitting the witness to the same West instance. The witness had no Vergalid’s End completion before or after the click.

**Verification limits.** QA used GM leveling to 74 for one attendance fixture, public travel staging, one scoped reset of prior Vergalid lockouts, fixture invulnerability and a test melee weapon. Invulnerability was briefly removed for the Mark click and restored before re-entry. Normal raid difficulty, optional loot outcomes, natural expiry of the 108-hour lockouts, and exhaustive reset and inherited-state paths remain untested.

**Reconstruction.** Raid-in uses a rounded-up 85% of the assigned roster, including the later level-74 attendance allowance. The six-hour expedition lifetime, selected appearance and placement, reachable under-bridge egg and brood route, room boundaries, wave cadences, Ambersnout’s 12-add threshold, Sothgar’s 135-second pauses and optional loot chances include local reconstruction. Stitch grants +1500 faction through the stock hate list. The original faction amount, Attendant glow, reported chest trap difficulty and exact historical lava tick remain unresolved.

[Server r37](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r37-a1-17edda9213f0) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-23-ashengate-east-west) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/bdd011614f83dffd41a2b529edb2f770773ea6d0/releases/peq-rof2-2026-11-23-ashengate-east-west/NATIVE-QUALIFICATIONS.json)

</details>

### The Buried Sea / Secrets of Faydwer

<details>
<summary>The Buried Sea — Published scope</summary>

Island quest progression, the skeletal-hand collection and a real group mission.

- **Island routes:** 39 scoped island quests and seven armor reward sets.
- **Jonas Dagmire’s hand:** All 27 bones and seven native compound recipes.
- **Mer’s mission:** Real three-member mission, member rewards and Halon stock.
- **Travel:** Ferries and rowboats, with native completion and login persistence checks.

**Remaining / qualified scope:** This is the reviewed island/mission slice, not a claim that the whole expansion is restored.

[Source and scope notes](extensions/rof2/achievements/README.md)

</details>

<details>
<summary>Dragonscale Hills — Published package</summary>

Quest routes spanning three achievement families.

- **Quest families:** Strike Force, Challenges and Ladies of the Light.
- **Quest objects & scenes:** Farm gears, banner, crystal canvas and rescue interactions.
- **Acceptance:** Native completion of all three scoped achievement families and relog persistence recorded.

**Remaining / qualified scope:** Scope covers the 15-route package, not every quest or encounter in Dragonscale Hills.

[Source and scope notes](extensions/rof2/achievements/content/dragonscale/)

</details>

### Seeds of Destruction

<details>
<summary>Oceangreen → Void B / J2 — Published · native accepted</summary>

The newly accepted ten-task village and Blackburrow progression slice.

- **Ten tasks:** Six personal tasks and four shared missions, completed on the matched local server.
- **Shared missions:** Stop the Contamination, A Dread Challenger, Freedom! and Beat the Blackburrow Boss; once-only rewards for two real recipients.
- **Earned progression:** Void B admission, real scroll purchase and scribing, and ordinary level-100 Journeyman II healer hiring.
- **Travel & persistence:** Hills/Blackburrow travel and mission returns; history, currency, rewards and mercenary state checked through fresh logins.

**Remaining / qualified scope:** Upper-ward physical blocking remains LIMITED. Encounter numbers are local reconstruction. Linux native acceptance does not establish Windows gameplay acceptance.

[Source and scope notes](docs/rof2/OCEANGREEN.md)

</details>

<details>
<summary>Kithicor → Void C / J3 — Published batch · native scope qualified</summary>

Matched source, database and r25 server downloads are published. Recorded native gameplay acceptance remains the matched local Linux scope.

- **Six tasks & shared rewards:** Charges of Treason, Vengeance and Deliverance, Destroy the Impostor, Rain of Ruin, Safe Passage and Bitter Victuals. Both physical escort stages, refugees and rewards passed; 31 reward components were paid, with two real shared-mission recipients.
- **Earned Void C:** Original door progression into Void C and 22 cumulative vendor rows checked through the native client.
- **Scroll & Journeyman III:** One 165-Chronobine Mindfreeze scroll purchase and spell scribing, then one ordinary level-100 Journeyman III healer hire. Existing contracts, spells and items were preserved.
- **Published matched batch:** Source 5a9d8a0, the peq-rof2-2026-11-15-kithicor database and server release rof2-ci-r25-a1-5a9d8a0b3c8b are public. Windows/Linux CI passed; native gameplay coverage retains its existing limits.

**Remaining / qualified scope:** Native acceptance used the matched local Linux cohort and r8 physical escort revision. The r11 escort-homing fix has focused mock and exact staging evidence only, pending a future fresh load; a full r11 escort walk and every guard route are not proved. Earlier 615/616 guard behavior causes and the peer NPC ready path remain unproved. The owned AA exit and main NPC ready path passed. Numeric reconstruction is user-approved, not exact historical parity. Windows native gameplay is not established by CI. Oceangreen geometry limits continue to apply.

[Source and scope notes](https://github.com/nightstalker6669/EQEmu/blob/5a9d8a0b3c8bfc7a2c5728cc9c006d640e2d33d6/docs/rof2/KITHICOR.md)

</details>

<details>
<summary>Field of Scale → Void D / J4 — Native accepted · QA qualified</summary>

Nineteen authored tasks completed and their recipient rewards paid. The five ordered group missions earn Void D and Journeyman IV eligibility; source publication and matching server-package availability are separate.

- **Nineteen stable tasks:** Shared and personal routes, including three distinct Sarnak Recovery note branches, with native completion and original recipient rewards.
- **Earned Void D:** 18 existing D stock IDs at175Chronobines; B8 + C14 + D18 =40 cumulative of77 indexed stock IDs. One item119438 purchase and existing spell19688 learn passed.
- **Journeyman IV:** One Human Healer TierIV offer and hire passed while existing owned contracts/player-earned state were retained. This is not an all-role/race mercenary acceptance claim.
- **Original progression:** Requester-side history and the five-mission sequence, authored owned entrances, native entry credit and once-only archival/reward delivery retain their documented scope.

**Remaining / qualified scope:** Final positive consumer QA retained developer-level access with GM mode off; it is not ordinary-status-0 positive access certification. One existing Wizard scroll purchase/learn and one Human Healer Journeyman IV offer/hire passed; this does not certify all spells/classes/roles. QA used maximum-level geared characters, a test weapon for routine kills and approved position assistance. Real spell cycles established the 60/30/20-percent mechanics; no forced HP/race/cast/RNG/task counters or completion-history edits established acceptance. Assisted movement does not prove full ordinary travel, collision or path coverage. Food used four natural carcasses and sixteen seeded QA ingredients. Some Sarnak actors/note sources were approved NPC-type fixtures with real loot RNG and actual combat; Burynai note provenance was natural, while the final Kurn note used a post-cache-refresh fixture. These are not wholly natural drop/respawn proofs. Required item definitions must be present in the deployed item cache before ordinary loot testing. Approved local reward floors/caps, population-decay policy, XP/faction bases, NPC balance, bounds and placement geometry are reconstructions, not authenticated original Live values or coordinates. Existing Oceangreen geometry, Kithicor r8/r11 and other held qualifications remain unchanged.

[Accepted Field of Scale guide](docs/rof2/FIELD-OF-SCALE.md) · [Quest list by zone](docs/rof2/roadmap/quests/field-of-scale.md)

</details>

<details>
<summary>Seeds of Destruction — Void G in r64</summary>

Adds the Stardouser request chain, three normal-mode Korafax raid events, and seven Tower of Discord raid events. Six players earned six Tower keys through ordinary Korafax caches and used the original Tower entrance. The Wizard with earned Void F reached Void G after Brekt, bought Mindfreeze for 165 Chronobines, scribed it, and retained the spell after relog.

Native QA used assisted combat and temporary prior access for five helpers. Those helper records were removed after testing. Encounter mechanics, placements and loot weights are project-authored. The final catalog makes the affected Stardouser and Pallorax NPCs faction-neutral on future kills. A native kill after the correction confirmed the neutral behavior.

[Server r64](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r64-a1-3d9f761dc6a2) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-11-sod-void-g) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/4ed48b873679f8d85ca8e73d9668fd601ced081c/releases/peq-rof2-2026-12-11-sod-void-g/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

### Underfoot

<details>
<summary>Argath progression in r75</summary>

Adds six personal tasks, two group missions, and Bastion Muster. Native QA covered earned Alaran, five scoped achievements, and first Record credit with replay protection. QA used public travel staging and a mallet. NPC appearance checks covered sampled views.

[Server r75](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r75-a1-38d1b053c099) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-26-voa-argath) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/66daebeac7d86f99d1bc1465cf58f62c509cc513/releases/peq-rof2-2026-12-26-voa-argath/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>House of Thule Tier 2–4 raid progression in r74</summary>

Adds four Tier 2 raids, five Tier 3 raids, and seven ordered Sanctum encounters, with genuine key progression and saved raid achievement credit. The Awakening uses Twereus in place of Melbur. The later two requesters use installed group mission archives and earned keys and raid progression. Native QA included same-instance relog. Guardian used ordinary equipment, and a QA mallet accelerated the other eleven late encounters. Travel assistance was limited to public staging.

[Server r74](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r74-a1-4826ea8ed285) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-20-hot-tier2-through-tier4) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/43528f04124fba5e390563e0f3b7fc0fd5642655/releases/peq-rof2-2026-12-20-hot-tier2-through-tier4/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>


<details>
<summary>House of Thule Tier 1 raid progression in r73</summary>

Adds Ritual of Terror and Tick Tock. Native RoF2 QA recorded both clears and six earned player victories with ordinary combat and public travel assistance only. Roots of Evil admission denied a request after one raid win. Once both wins were earned, all three players entered normally and QA verified same-instance relog and ordinary return. The Roots of Evil encounter remains outside this release. NPC visual QA captured eleven paired views and recognized five models.

[Server r73](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r73-a1-d09c2289de18) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-20-hot-tier1) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/1a9017730b5bab03608d4892aca0c57236149ba8/releases/peq-rof2-2026-12-20-hot-tier1/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>


<details>
<summary>Convorteum raid progression in r72</summary>

Adds seven original encounters in the existing Convorteum expedition. Three players cleared all seven stages in one native RoF2 expedition with ordinary combat and public travel assistance only. Checks covered same-instance relog and refusal to replay the completed sequence. Prior Audience progression and access were preserved. Visual QA confirmed 13 actor appearances including the escort, with two partial observations and one stale basalt capture.

[Server r72](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r72-a1-c0f8540758fa) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-20-underfoot-convorteum) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/78db7cd09ce12592ec919b1a15740cb4d3583d03/releases/peq-rof2-2026-12-20-underfoot-convorteum/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>


<details>
<summary>An Audience with Brell Serilis raid progression in r71</summary>

Adds the Audience encounter and earned entry to the private Convorteum vestibule. Three players cleared Audience in native RoF2 using ordinary combat. QA assistance was limited to public travel. Native checks covered vestibule admission, relog, and return. Convorteum combat and the unqualified outsider denial were outside the native test.

[Server r71](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r71-a1-281f135a25d9) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-20-underfoot-audience) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/c24a15f738c98917f053be9233311a1abac13c91/releases/peq-rof2-2026-12-20-underfoot-audience/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>


<details>
<summary>Amulet of Brell raid progression in r70</summary>

Adds The Fungal Corruption, Trial of Deconstruction, Trial of Creation, and A Cunning Plan. Assisted native QA verified individual wins and Amulet redemption for the three eligible attendees.

Fungal harvest uses targeted dialogue with the equipped tool. Creation uses manual Experiment. A focused RoF2 public-forge check confirmed that auto-combine refused Trial Bracers with no ingredients loaded. An isolated compiled test covered all six recipes and neighboring controls. A separate native check verified the corrected Rusted Skitterer appearance. Native testing of An Audience with Brell Serilis covered admission, re-entry after relog, and return.

[Server r70](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r70-a1-7ad7d428ba3e) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-15-underfoot-amulet) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/7a338a241d7406c0b48899e46ad895c73f8cbd4e/releases/peq-rof2-2026-12-15-underfoot-amulet/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Emblem of Brell raid progression in r69</summary>

Adds Masked Invaders, Wrath of Brath, the Guardians, and the Queen to Emblem of Brell progression. Assisted native testing confirmed four victories, opened caches, and Emblem use. The original Wrath of Brath expedition completed after assisted recovery from an underfloor summon. A separate isolated RoF2 retest verified that the revised summon landed on the third deck and that the character could walk afterward.

Borga denied entry while one group member had yet to use their Emblem. Admission and return passed after that member used it. Native testing of A Cunning Plan covered access.

[Server r69](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r69-a1-2ac0f1c20089) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-15-underfoot-emblem) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/86d07b3e4fc6792ba7423da0eb70baf75f5653f0/releases/peq-rof2-2026-12-15-underfoot-emblem/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Coin of Brell raid progression in r68</summary>

Adds Fippy’s Revenge, The Unburrowing, and The Beast Below, with individual raid wins and Coin of Brell progression. Native testing used travel and combat assistance. The Unburrowing completed in its original expedition after private checkpoint recovery for the barrel. The published update includes the permanent callback fix.

Players right-click the looted Coin of Brell to redeem it. Greph checks eligibility for Masked Invaders. Admission, return, and persistence after relog passed. Masked Invaders encounter completion was outside the test scope.

[Server r68](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r68-a1-556fec57bc0c) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-14-underfoot-coin) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/ff47d5eb12fcf3f23f0d24e7161a64d0746df0b5/releases/peq-rof2-2026-12-14-underfoot-coin/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Underfoot Tier 9 group progression in r67</summary>

Adds five requester tasks, Kill the Hatchlings, individual attendance credit, and the earned Convorteum access check. Native testing covered denial before eligibility, mission completion, ordinary entry and return, and persistence after relog.

The Fibros dialogue consumes one stock globule for the taste step. The other four are delivered natively. Both Clockwork summons and the scoped NPC and disguise appearances were verified in the client. Cleanup behavior was tested offline. Native QA used assisted travel and combat.

[Server r67](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r67-a1-a4d97ab9a819) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-13-underfoot-t9) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/a9a6ad2ced363d89d4b8ba42422a0ed1c47637bf/releases/peq-rof2-2026-12-13-underfoot-t9/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Underfoot Tier 8 group progression in r66</summary>

Adds four Tier 8 shared missions and persistent attendance credit for eligible participants. Native testing covered denied Volska access before earning four wins and a successful entry and return after completion. Convorteum also requires Kill the Hatchlings.

A focused native retest in an isolated fixture confirmed that the closed Fire barrier denied passage and ordinary clicks crossed the open barrier in both directions after access was staged. The accepted Fire run used dev assistance. Its original cache and vault key were looted in the mission. The Keymaster was repositioned during that run and a separate focused check verified the final spawn and approach. Silent Schism recovered from a cache callback fault using the original chest and occurrence.

[Server r66](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r66-a1-16f66f6da024) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-13-underfoot-t8) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/064cf36276aa05b265b791955df9205cc73a95b1/releases/peq-rof2-2026-12-13-underfoot-t8/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Underfoot Tier 6 and 7 group progression in r65</summary>

Adds six group missions, persistent attendance credit for eligible participants, and earned Tier 8 access checks for Fungal Forest, Kernagir, Lichen Creep, and Brell’s Temple. Both Fungal Forest return switches lead back to Pellucid Grotto.

Native QA completed all six missions and verified saved attendance and access. Testing used prepared characters and assisted positioning and combat. The Sporali test recovered the original chest and actors in the running instance before completing the mission. The release includes the corrected positions for new instances.

[Server r65](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r65-a1-4734ca6f70b7) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-12-underfoot-t67) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/d56de9ce6ec8abee57941c3af8004b7e43af8937/releases/peq-rof2-2026-12-12-underfoot-t67/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

### House of Thule / Hunter and Slayer

<details>
<summary>House of Thule progression, Hunter and Slayer — Published in r42</summary>

- **House of Thule progression:** RoF2 QA completed 47/47 tasks: 34 personal quests, three shared quests and ten group missions. Six opening missions earned Tier 3 access and four Tier 3 missions earned Tier 4 access. Both earned achievements and ordinary public admission persisted after relog. The opening shared mission request rejected a player before the prerequisites were met. QA verified native hand-ins, mission chest opening and representative gear loot.
- **Earned public access:** The six destinations were House of Thule, Upper Floors, Al’Kabor’s Nightmare, Miragul’s Nightmare, Fear Itself, Morell’s Castle and Sanctum Somnium. The same repaired Lower Floors gate denied entry without the earned achievement and admitted a player who had earned it. Al’Kabor’s four existing island contacts offer project-authored travel after Tier 3 access.
- **Authored content:** May-era evidence supports the titles, prerequisite order, group sizes and access requirements. Thirty new public quests and ten group missions use project-authored dialogue, objectives, encounters and layouts. Six prerequisite drafts and An Expedition Gone Awry reuse project-owned work. Coin, faction, Dream Motes and item identities use sourced values where available. Experience rewards with unknown amounts were omitted.
- **Hunter:** Offline checks covered all 562 exact targets for 33 zone achievements across 35 zone IDs, including 554 catalogued placements and eight script-bound targets. Native credit was verified for Cragbeak and Rotticus, and a Cragbeak placeholder kill awarded no credit. Sarith and Rubak Oseka public doors worked both ways. The Pillars statue phase was consistent across clients and updated from Shadow to Nature. Neither of two bounded kills spawned a Peacekeeper. All four phases, spawn conditions and credit bindings were checked offline.
- **Slayer and rewards:** Offline checks covered 142 achievements, 807 race criteria, 157 distinct components, and the exact bindings for 14 bags and six title sets across Hunter and Slayer. Five native skunk kills completed It Stinks! and earned active Banestrike rank 1. A mastered target accepted it, an unmastered race was rejected, and the AA persisted after relog. Hastened ranks and higher thresholds were checked offline. Higher-count bag delivery, title selection, the spirit visual and numeric damage were outside the native evidence.

QA used approved travel staging, protection and a QA weapon for incidental combat. Task credit, kills, chest claims and final gate crossings used the native game path. Some rare placements, combat values, loot odds and damage breakpoints are reconstructed, including the Pillars six-hour in-game phase and 10% eligible kill roll.

[Server r42](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r42-a1-0f4fa26d4df6) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-27-hot-hunter-slayer) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/616737e8ff113f8b1cb48dd69898d4e63333dbb1/releases/peq-rof2-2026-11-27-hot-hunter-slayer/NATIVE-QUALIFICATIONS.json)

</details>

### Rain of Fear

<details>
<summary>Shard’s Landing — Published package</summary>

Partisan progression and portal prerequisites.

- **Partisan arc:** Nine scoped tasks, including portal prerequisite content.
- **Achievement links:** All eight configured Partisan components checked natively.
- **Group behavior:** Additional multiplayer checks retained with the package evidence.

**Remaining / qualified scope:** This package does not establish completion of every Shard’s Landing quest or encounter.

[Source and scope notes](extensions/rof2/achievements/content/shards-landing/)

</details>

<details>
<summary>Shard’s Landing native Collections — Published in r39</summary>

The May 2013 RoF2 Collections engine registers items through ordinary inventory right-click and displays progress in the native Achievements window. This release supplies two Shard’s Landing sets using 16 existing items.

- **Fear in Pieces:** All eight yellow ground pickups registered. Completion awarded exactly 16,610,406 normal XP once. A duplicate stayed in inventory without repeat credit, and the eight components, completion and award persisted through a normal relog. Duplicate use after relog also preserved the item.
- **Alaran in Chains:** The set draws from four established lower-arena NPC types. QA looted a Glass Flask from a native arena corpse, used it and saw 1/8 in Achievements. Full set completion remains unverified.
- **Verification limits:** QA used GM positioning and existing fixture invulnerability. The ordinary Runed Circlet began casting without updating collection progress. Invulnerability blocked the self-buff from landing. Registration rollback was verified in isolated MariaDB. Native crash recovery remains untested.
- **Reconstruction:** The level-95 XP calculation, individual ground placements, 300-second ground respawn and 20% arena drop roll across eight equally weighted items are reconstructed.

The paired release retains all 467 quest pins and the existing RoF2 opcode overlay.

[Server r39](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r39-a1-26c2c4ad98db) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-26-collections) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/7605e294ba0127e27ef166f0429de1684d1e8c82/releases/peq-rof2-2026-11-26-collections/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>May 2013 RoF2 Collections and playable-zone access — Published in r40</summary>

- **Released catalogue:** 389 collectible sources, 45 sets, 15 meta-achievements and 69 reward bindings across 11 public zones. July Heart of Fear definitions are outside the May client scope.
- **Native progression:** QA registered 386 items, completed 43 sets and 10 metas, and observed 61 once-only reward deliveries. Coverage includes all ground collectibles, both April public round trips, the Chelsith aqueduct crossings, corpse loot in all 11 donor families, both rare Dark Secrets items and ordinary right-click registration. Duplicate items were retained and native stacking conserved quantities. All nine Stalking Fear items were earned with the Collector’s Edition entitlement, and the completed set and single reward persisted after the entitlement was removed and the character relogged.
- **Catalogue and isolated progression checks:** The remaining three items (77467, 77469 and 81438) share donor tables with items observed in native play. Isolated SQL readback and deterministic progression checks covered their seven dependent set or meta completions and eight reward bindings. Those items, completions and awards remain outside native coverage.
- **Playable-zone access:** The fresh-install database removes staff-status requirements from 64 approved playable zone records. Native access was witnessed in Valley of King Xorbb, The Breeding Grounds, Evantil, the Vile Oak, Grelleth’s Palace and Chapterhouse of the Fallen. Broader access was verified by catalogue and live cache readback. The release database restores Theater of Blood’s public minimum to level 68, matching the prior route.
- **QA and reconstruction:** Protected fixtures and GM positioning assisted QA. Repeat fights used a QA mallet only after ordinary combat, corpse and item evidence for that donor family. Unassisted difficulty and exact kill times remain unverified. Exact placements, rotation, combat profiles, drop tuning and fixed XP tiers include reconstruction. Dark Secrets has no additional reward binding because its exact reward remains unconfirmed.

All 467 quest pins and the RoF2 opcode overlay are carried forward.

[Server r40](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r40-a1-92ace7b7829d) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-26-may-collections) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/bb9dffedef2afcc9fffa937a58dd87d376591e97/releases/peq-rof2-2026-11-26-may-collections/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>Valley of King Xorbb — Source package · acceptance pending</summary>

An inactive source package containing partisan and mercenary quest components.

- **Quest package:** 14 quest definitions and 120 objective source paths.
- **Actors & scenes:** NPC profiles, caster bindings and owned scenes for Lurr, Grolak and Gronk.
- **Objects & crafting:** Garden pickups, colored crystal interactions and the Hollowflesh coffin recipe.
- **Shared support:** Native delivery, run persistence and fixed reward definitions.

**Remaining / qualified scope:** The package README records inactive content and pending native acceptance. Do not equate published source with installed or playable quest completion; this area needs receipt reconciliation.

[Source and scope notes](extensions/rof2/achievements/content/xorbb/)

</details>

<details>
<summary>Valley of King Xorbb — Three Partisan quests in r46</summary>

- **The Halfling Trail:** Earned and climbed the stock ladder, collected the Forest Note, descended to the live bat wave and completed the route.
- **We Have to Go Deeper:** Completed all seven shelters, cooking and hand-ins, the Totem reveal and Facet loot, and the ring returns. Native checks showed the stock canvas tent, earned torch damage with shelter credit preserved, and the same crystal revealing its stock blue shard under the Totem and hiding again outside the aura.
- **Escape From the Prison of Xorbb:** Defeated Sviir, followed the spirit, looted 15 lenses, defeated Syrkl, recovered the rings and key, opened both original cell doors, and returned both rings. The last hand-in earned Partisan of the Valley of King Xorbb.
- **Rewards:** Native claims gave 225 platinum and 3 AA for each of the three quests. The two successors each awarded a reconstructed 1,768,176 normal XP based on the period level-98 report. The Halfling Trail has no configured normal XP pending evidence, and the achievement has no separate payout.

**Verification limits.** An ordinary RoF2 player completed all three quests in order with scoped travel and combat assistance and resumed the same saved occurrences after fixes. The first Syrkl win had an early test-weapon riposte. A separate fight after ordinary respawn and full regeneration verified 3, 6 and 9 skulls at 80%, 50% and 30% with paced QA damage. Native play verified lens loot. In-stage lens lethality against an eligible skull was verified in isolation.

The ladder pose, dialogue, timing and some placement and loot values are locally reconstructed. Stock tent and crystal models were observed in game. Historical tent variation by placement remains unverified. This entry covers the three Partisan quests and their 47 catalogued objectives.

[Server r46](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r46-a1-05e03620ab8e) · [Matching database for fresh empty installs](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-28-xorbb-partisan) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/49435a986254cd8c02c6481a5df2ae7d5951ccec/releases/peq-rof2-2026-11-28-xorbb-partisan/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>The Breeding Grounds — Partisan and The Rise of the Ancients in r48</summary>

Foreman Sukar’s **A Chilling Rescue**, **Treading Lightly**, and **Eggs as Bait** earn Partisan and unlock the group leader’s request for **The Rise of the Ancients**. A three-player RoF2 group completed all seven mission objectives. The cache required objective completion, and all three players earned the Rise Hero component and received a six-hour replay timer. The cache loot persisted after return and camp.

The mission uses project-authored scenes and placements, with local loot weights. QA assisted incidental travel and combat. Original regular XP and optional challenges remain unverified.

[Server r48](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r48-a1-7c71fdd3191e) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-02-breeding-ancients) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/f8923fd78366e8f91bbc56231ff9f8de837e67a6/releases/peq-rof2-2026-12-02-breeding-ancients/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>The Breeding Grounds — Zalikor’s Lair in r49</summary>

Eyska offers **Zalikor’s Lair** to a qualified leader after Sukar’s three Partisan quests and Rise. Native QA checked the gate, all seven objectives, the cache, 150 platinum and 2 AA per eligible member, and a six-hour replay timer. Both Hero components persisted after relog.

The instance route, dialogue, combat tuning, and loot weights are project-authored. QA assisted incidental travel and combat. Original regular XP remains unset.

[Server r49](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r49-a1-60161ec1831d) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-02-zalikors-lair) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/0c03d1f0472be3dc21f8f9fcadf286ea98587e41/releases/peq-rof2-2026-12-02-zalikors-lair/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>Valley of King Xorbb — The Battle for Rivervale in r50</summary>

A leader who has earned Xorbb Partisan can request **The Battle for Rivervale** from Thistlebrush. Native QA checked the leadership gate, seven courier-defense objectives, the gated supply cache, the first Hero component, and a six-hour replay timer. Cache loot persisted after relog. Direct completion coin, AA, and XP are unset.

The encounter and dialogue are project-authored on existing terrain, with local loot weights. QA assisted staging and incidental combat.

[Server r50](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r50-a1-9b7e60661fb6) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-02-battle-for-rivervale) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/167f4f469ca15a233a61074cb23fda1920e2526d/releases/peq-rof2-2026-12-02-battle-for-rivervale/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>Valley of King Xorbb — Remaining Hero missions in r51</summary>

**The Return of King Xorbb** uses Thistlebrush’s earned progression gate. **Find the Gems… Or Die!** is independently available from Shimsham. Its two sample gems require looting the intended corpses. A three-player group earned all objectives and cache loot for both missions. With Rivervale already earned, all three players completed Xorbb Hero, and their credit and six-hour replay timers persisted after relog.

The encounters and dialogue are project-authored on existing terrain. QA assisted travel and combat. Original completion coin, AA, XP, and optional challenges remain outside the verified scope.

[Server r51](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r51-a1-635a2bb15cb1) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-02-xorbb-hero) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/70349894efae062488e693dbe6d3b3626c172c13/releases/peq-rof2-2026-12-02-xorbb-hero/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>Evantil, the Vile Oak — Partisan and Hero in r53</summary>

**Fun with Fungus**, **What a Mess**, **Forbidden Fruit**, and **Searching for a Cure** form the Evantil Partisan chain. Native QA completed the shared and personal tasks and verified the ordinary no-key crossing from Evantil to Beasts’ Domain and Yioan’s request. A three-player group completed **Fear Not** and **Heart of the Oak**, verified earned admission, caches, cash rewards, six-hour replay timers, and persistent Hero credit.

The fieldwork, dialogue, encounters, and loot weights are project-authored. QA assisted selected canopy and instance travel and used a QA combat tool. Unassisted traversal and difficulty remain unverified. Regular XP and the What a Mess payout remain unset. Optional challenges and the raid are outside this release.

[Server r53](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r53-a1-efafbf284b81) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-02-evantil) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/6700959e4477501000c553f0d585f2d4994257c7/releases/peq-rof2-2026-12-02-evantil/NATIVE-QUALIFICATIONS.json)

</details>

<details>
<summary>Grelleth’s Palace — Partisan and Hero in r54</summary>

Reena’s six shared Partisan tasks are **Rise of the Swinetor**, **Dirty Tactics**, **Double Trouble**, **Halt of Decay**, **Raw Aggression**, and **The Art of War**. Ain offers **The Machinations of Kotul** and **The Queen’s Decree** as the two Hero missions. A three-player May 2013 RoF2 group used the ordinary Shard’s Landing portal and completed all eight tasks and their 43 objectives. Native checks covered earned admission, early cache denial, loot, six-hour mission replay timers, and Hero credit that persisted after relog.

The group received 1,200 platinum per member across the chain. Double Trouble’s cash reward and regular XP remain unset, and the release makes no separate AA award claim. Fieldwork, dialogue, and encounters are project-authored, and cache weights are local. QA assisted travel and combat. Optional challenges and the raid are outside this release.

[Server r54](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r54-a1-fa570755c390) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-02-grelleths-palace) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/071580667d3ab922e2ede7e6960d7db11a17b89e/releases/peq-rof2-2026-12-02-grelleths-palace/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Chapterhouse of the Fallen — Partisan and Hero in r55</summary>

**Infiltrating the Burning Dead**, **Operation**, and **Dead Gnomes Tell No Tales... Or Do They?** form the Partisan chain. **Undead Maintenance**, **Breaking Bones**, and **Organ Trail** provide required credit for Infiltrating. Native QA verified the existing Chapterhouse portal from Shard’s Landing, the Burning Dead disguise gate, completion of all six personal tasks, the Operation item, and persistence of the issued robe.

Holy Defender Ioris offers **Run, You Fools!** and **A Matter of Life and Death**. A three-player May 2013 RoF2 group verified the earned request and entry gates, 40 objectives across the full batch, gated caches, ordinary mission exits, six-hour replay timers, and Hero credit that persisted after relog.

The dialogue, fieldwork, encounters, and loot weights are project-authored. QA assisted positioning and combat. The test used the ordinary Chapterhouse portal after staging at Shard’s Landing because the inherited Grelleth return portal failed during setup. Regular XP, fixed AA, child-task payouts, optional challenges, and the raid remain outside the verified scope.

[Server r55](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r55-a1-0fa5f8174e3b) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-03-chapterhouse-of-the-fallen) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/14258600711e303fc7c62bf5dc619cefd53cc791/releases/peq-rof2-2026-12-03-chapterhouse-of-the-fallen/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>May 2013 Rain of Fear — Six-zone Partisan and Hero progression in r56</summary>

The release adds 29 tasks across Chelsith Reborn, Plane of Shadow, Shard’s Landing, East Wastes: Zeixshi-Kar’s Awakening, Kael Drakkel: The King’s Madness, and Crystal Caverns: Fragment of Fear. It adds 17 Partisan tasks and two Hero missions per zone. Shard’s Landing retains its existing Partisan progress. Sleepless Nights also accepts completion of the six main tasks recorded in the period walkthrough. Dispelling the Shadows requires the Plane of Shadow chain and Breaking the Seal, plus Champions of the People and The Return of King Xorbb.

**Aggregate achievements.** Lesser Hero uses its nine existing zone Hero prerequisites. Hero of the Shadow of Fear uses the existing Chelsith Reborn and Plane of Shadow Hero prerequisites. Two testers earned Lesser Hero. A third remained incomplete without all required prior Hero credit. All three earned Hero of the Shadow of Fear after completing both qualifying zone Hero achievements.

**Implementation scope.** The encounters, dialogue, surveys, and placements are project-authored. In Kael, a qualifying Frost Giant Commoner kill can earn enough Dragon Death Keep merit for the mission gate, with a bounded award that stops at eligibility. East Wastes uses the existing dormant fear crystal as an entry route after assignment, with spoken entry still available. The original click actor is unconfirmed. Cash is configured for 21 tasks. The other eight cash awards, numeric regular XP, and fixed AA are unset. Cache gear and Dreadmotes use named catalog items with local weights. Raids, Mercenary progression, optional challenges, and July Heart of Fear are outside scope.

May RoF2 testing covered all 29 tasks and 144 objectives across 13 personal quests, four public shared quests, and 12 group missions. It verified earned admission, six-hour replay timers, both bonus progression items, and saved outcomes after relog. QA verified ordinary East Wastes and Crystal Caverns crossings during this pass. Chelsith and Plane of Shadow retain earlier portal verification. This run used directed staging for those zones and for incidental Kael travel. All 12 mission entries and exits were native. QA assisted selected travel and combat. Unassisted traversal and encounter difficulty remain outside this verification.

[Server r56](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r56-a1-60dafd6d87fe) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-03-rof-partisan-hero) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/b8df5526acb0f038bdec1a115aac56e4153852db/releases/peq-rof2-2026-12-03-rof-partisan-hero/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>May 2013 Rain of Fear — Ten-zone Mercenary progression in r57</summary>

Adds 87 tasks and achievement credit for eight existing Master Hunter Jilare tasks, covering all 95 required slots across Shard’s Landing, East Wastes, Crystal Caverns, Kael Drakkel, the Breeding Grounds, Evantil, Grelleth’s Palace, Chapterhouse of the Fallen, Chelsith Reborn, and Plane of Shadow. The batch includes 354 new objectives, 15 public quest contacts, and 12 public shared tasks. The existing Valley of King Xorbb Mercenary chain remains in place.

May 2013 RoF2 testing verified all ten zone Mercenary achievements and saved completion after normal relog. Champion of Shadow of Fear was earned with all four child achievements. Lesser Champion of Rain of Fear remained at 14 of 18 prerequisites on the test character. Its existing prerequisites still apply.

The compatible routes and dialogue are project-authored. QA used supported staging and combat aids. Asupi’s delivery dialogue can replace a missing garlic or onion during the corresponding active hand-in. The Otherworldly Vision timed eligibility gate passed native testing. Its inherited client post-effects remain unsupported. Unverified cash, numeric XP, fixed AA, and historical multi-faction awards for Fear Begins at Home are unset. Optional challenges and July Heart of Fear are outside this release.

[Server r57](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r57-a1-59fb556ec062) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-03-rof-mercenary) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/c401e24e946cd542673c173c10401c76c3aeaa02/releases/peq-rof2-2026-12-03-rof-mercenary/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Rain of Fear — Four Tier 1 raid expeditions in r59</summary>

High Priest Syltetzalvek, The Madness of King Tormax, Danela’s Stand, and Zeixshi-Kar’s Shard have raid requests, reward caches, and persistent victory receipts. The East Wastes raid requires earned victories in both Kael and Crystal Caverns.

May 2013 RoF2 testing verified all four wins and cache runs, 23 earned victory receipts with matching Conqueror awards, and five-day victory and replay timers through the standard expedition lockout system. Relog and independent database readback confirmed saved credit and loot. The test verified that an absent member did not receive the missed victory. The RoF2 client verified East Wastes denial with one credential and admission with both. A pinned LuaJIT test covered denial with zero credentials.

The encounters, routes, and loot weights are project-authored. Native QA exercised the six-player admission floor with assisted movement and combat. Large-roster load and unassisted tuning were outside the test. Victory and currency persist across camp and relog. Unlooted cache contents can be lost if the zone process stops after a cache opens.

[Server r59](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r59-a2-46d77827f527) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-04-rof-tier1-raids-corrected) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/febea3d4cfe08700202a40bc018919176cb874be/releases/peq-rof2-2026-12-04-rof-tier1-raids-corrected/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Rain of Fear — Tier 2 raids in r60</summary>

Adds six expeditions covering eight raid events, with persistent victory credit and reward caches. Native RoF2 testing covered all eight events and verified that Valley of King Xorbb denied entry with three qualifying wins and admitted the raid with four.

Hero of Fear now evaluates four qualifying victories before Velishan. The focused test used the production evaluator with saved native checkpoints to verify denial at three and eligibility at four. The native raid run preceded this correction.

See the release qualifications for the evidence and implementation limits.

[Server r60](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r60-a1-7d035845ea5e) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-05-rof-tier2-raids) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/ee58c875f4b7ebf7606f13b682fcb13b9a1e934c/releases/peq-rof2-2026-12-05-rof-tier2-raids/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Rain of Fear — Tier 3 raids in r61</summary>

Adds Champions of the People in Chelsith Reborn and Dispelling the Shadows in Plane of Shadow. Both expeditions award persistent victory credit. The six-player RoF2 test verified both local Conquerors, Conqueror of Shadow of Fear after the second raid, 20 Shadowstone per winner, five-day lockouts, and one representative item from each of the three caches.

The same six players held all three native Xorbb victories. The Plane of Shadow request denied them before Chelsith and admitted them after they earned the Chelsith win. Isolated tests covered each missing Xorbb victory and verified that earlier raid tiers are not part of the gate.

The encounters are project-authored. Native testing used travel and combat assistance. The historical loot roll distribution was outside the test.

[Server r61](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r61-a2-df1af55a0133) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-05-rof-tier3-raids) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/7e8b435c79bb26a2b3ed29b8e51a981f9095547f/releases/peq-rof2-2026-12-05-rof-tier3-raids/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

<details>
<summary>Rain of Fear — Corrupted Temple of Veeshan in r62</summary>

Adds the thirteen Corrupted Temple of Veeshan raid encounters. An ordinary leader with no prior raid victories used the Western Wastes crystal and custodian to request and enter with a mixed six-player raid. The native test cleared all thirteen encounters, opened and looted three caches, and confirmed the five-day lockouts. Vulak alone awarded Crystallized Fear. All six earned the local Conqueror. Four also finished Lesser Conqueror and two remained partial.

Isolated tests covered admission for an entirely unflagged roster and Vulak availability without the preliminary wins. The native roster defeated Vulak last. The encounters are project-authored and the native test used travel and combat assistance.

[Server r62](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r62-a1-423d82a2b18d) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-05-corrupted-tov) · [Native qualifications](https://github.com/nightstalker6669/EQEmu-Database/blob/bb56ec7e2f8813d48e0571494b2b1e291a1b1c9b/releases/peq-rof2-2026-12-05-corrupted-tov/NATIVE-QUALIFICATIONS.json) · [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

</details>

## Server & tools

<details>
<summary>Rain of Fear defaults for fresh installs — Published in r47</summary>

- **Fresh installs:** The matched PEQ seed sets Rain of Fear (19) as the default era and keeps the AA era cap enabled. Normal quest and mission prerequisites still apply. The 587 pinned quest scripts carry forward.
- **Housing setup:** Both platform archives include the two missing geometry catalogs. The installation guide lists the original EQGs and maps operators supply locally.
- **Verification:** A clean MariaDB 10.11 import and Linux startup passed with Login, World and two registered Zones. Representative AA ranks through Rain of Fear passed the server eligibility check, and a later-era rank was excluded. In-client AA grants remain untested.

The full PEQ dump is for a new, empty database only. Importing it into an existing database replaces tables and can destroy player data.

[Server r47](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r47-a1-d7ac36f9b3a6) · [Matching PEQ database](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-29-default-era) · [Clean-install verification](https://github.com/nightstalker6669/EQEmu-Database/blob/3043f613b8a6b0a00bd0233564a39881cdd9712e/releases/peq-rof2-2026-11-29-default-era/FRESH-INSTALL-VERIFICATION.json)

</details>

<details>
<summary>Public zone access — Nine staff thresholds corrected in r52</summary>

The matched PEQ release removes the staff-status requirement from the public base versions of Jewel of Atiiki, Bloodmoon Keep, Thalassius, Fungal Forest, Kernagir, Lichen Creep, Volska’s Husk, Brell’s Temple, and the Convorteum. Fresh and populated upgrade checks verified the nine rows and 73 protected controls. Existing level, expansion, flag, and instance rules still apply. Some zones still lack a working public entrance.

[Server r52](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r52-a1-9bb972073981) · [Matching PEQ release](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-12-02-public-zone-access) · [Verification scope](https://github.com/nightstalker6669/EQEmu-Database/blob/fb58040bacb0d20230ed21c778fadf7960f094f3/releases/peq-rof2-2026-12-02-public-zone-access/NATIVE-QUALIFICATIONS.json)

</details>

**Database installation and upgrades.** Import the full seed only into a new, empty database. For compatible existing databases, use the guarded standalone MariaDB or EverForge procedures for the matching release pair. [PEQ Database Upgrades](https://github.com/nightstalker6669/EQEmu/wiki/PEQ-Database-Upgrades)

<details>
<summary>EverForge — Published · 0.3.0</summary>

A packaged server stack with our administration tools and persistent installations.

- **Server stack:** Published RoF2 server, setup and matched database contracts in Docker.
- **Administration:** Source-built Spire and PEQ Editor forks, real World administration and phpMyAdmin.
- **Access utilities:** SSH/SFTP and FTPS, with documented ports and network setup.
- **Backup & upgrades:** Complete private backup/restore, retained data volumes and deliberate release selection.

**Remaining / qualified scope:** Authorized original resources are supplied separately. Existing installations retain their data; ordinary restart is not a database reseed or server upgrade.

[Source and scope notes](docs/rof2/EVERFORGE.md)

</details>

<details>
<summary>Shared feature foundation — Published scope</summary>

Reusable server improvements connecting the restored systems.

- **Reward & task delivery:** Persistent reward choices, class eligibility, task credit and shared rewards.
- **Inventory custody:** Item identity, contents and delivery handling used by housing, quests and exchanges.
- **Native world interactions:** Owned click objects, transient doors, quest pickup identity and transport passenger state.
- **Quest authoring:** Supporting hooks and APIs for the restored content packages.

**Remaining / qualified scope:** Infrastructure support does not prove that every dependent scene or quest has passed native acceptance.

[Source and scope notes](extensions/rof2/shared-core/)

</details>

<details>
<summary>Client stability & releases — Published scope</summary>

Targeted compatibility repairs and matched release packaging.

- **Character selection:** Published RoF2 character-selection crash repair.
- **Interrupt messages:** Measured repair to the interrupt-message packet writer, included in the accepted Oceangreen source.
- **Release delivery:** Linux and Windows build/package workflows, server downloads and matching database references.

**Remaining / qualified scope:** Compilation, publication and native gameplay acceptance are separate evidence. A bounded repair is not a guarantee that all crashes or CI failures are resolved.

[Source and scope notes](docs/rof2/OCEANGREEN.md)

</details>

## Next roadmap refinements

- Reconcile the remaining source packages against accepted installation and release receipts.
- Keep the finite AA class catalogue aligned with accepted owner handoffs; wider AA coverage remains incomplete.
- Keep the craft-sorted recipe catalogue and class/level spell index aligned with accepted owner handoffs.
- Add individual quest names and acceptance evidence beneath each zone.
- Keep native acceptance, source publication and released downloads separate; add dates only when an actual milestone exists.

## Provenance and upkeep

The published overview was checked at [`99c1162`](https://github.com/nightstalker6669/EQEmu/tree/99c11623c2cf5ed15b0f0830a3aecea28528fc21). Content-package notes have different validation histories. Kithicor source is published at [5a9d8a0](https://github.com/nightstalker6669/EQEmu/commit/5a9d8a0b3c8bfc7a2c5728cc9c006d640e2d33d6), with the [matching database](https://github.com/nightstalker6669/EQEmu-Database/releases/tag/peq-rof2-2026-11-15-kithicor) and [r25 server release](https://github.com/nightstalker6669/EQEmu/releases/tag/rof2-ci-r25-a1-5a9d8a0b3c8b). Local Linux native acceptance retains the r8 escort / r11 focused-mock distinction, unresolved guard and peer NPC ready qualifications, approved local reconstruction and continuing Oceangreen geometry limits. CI and publication do not widen gameplay acceptance.

Original or uncertain encounter values that were reconstructed locally are not presented as authenticated historical Live values. Original EQEmu and ProjectEQ work retains its community attribution.

Roadmap Chat maintains this inventory using accepted-scope handoffs. Update this document and the interactive map together when publication or acceptance changes. Do not attach private operational receipts, credentials, character records or proprietary client assets.

[Back to project overview](README.md)

