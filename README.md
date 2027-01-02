# NexusDB [Forever]

Shared game data for WoW Forever addons by Andreas Wagner.

NexusDB does nothing on its own: it is the database behind the addons below, and they do not run without it. Install it once and it serves all of them.

## Addons that use NexusDB

| Addon | What it does |
|---|---|
| [CraftButler](https://github.com/AndreasWagner-ux/CraftButler) | Professions: what to craft and learn next, a workbench with prices, a gathering list, vendors and trainers with a direction arrow, and which gear you can make for your own characters |
| [Where to Train?](https://github.com/AndreasWagner-ux/WhereToTrain) | What your class and your professions can learn, what it costs and where the nearest trainer or weapon master stands, class quests included |
| [Squared Away](https://github.com/AndreasWagner-ux/SquaredAway) | Arcs and icons around your character that show whether you are ready for the next fight: buffs, food, weapon, potions, class abilities |
| [Clean Sweep](https://github.com/AndreasWagner-ux/CleanSweep) | Leads you through every quest of a zone before you move on, with a direction arrow; so far for humans |
| [SpellButler](https://github.com/AndreasWagner-ux/SpellButler) | Keeps your action bars up to date: spell ranks, new spells, potions, bandages, food and drink |

## Installation

1. Download `NexusDB-x.y.z.zip` from the [releases](https://github.com/AndreasWagner-ux/NexusDB/releases).
2. Copy all folders in it to `World of Warcraft\_forever_\Interface\AddOns\`.
3. Restart the game.

NexusDB has no window and nothing to set up. It loads its data only when one of the addons asks for it. It also remembers what you saw at trainers and vendors, for all your characters.

It is made for these addons only. Its functions may change at any time, so please do not build on it.

## Folders

| Folder | What is in it |
|---|---|
| `NexusDB` | the interface and the shared memory |
| `NexusDB_Professions` | recipes, ranks, profession trainers, who sells or drops recipes |
| `NexusDB_Vendors` | vendors and what they sell, prices in Favor, anvils, forges, cooking fires, mailboxes, auction houses |
| `NexusDB_Classes` | class spells, class trainers, quests that lead to spells |
| `NexusDB_World` | where animals to skin, herbs and ore are, and where enemies drop cloth, cooking ingredients and other materials |
| `NexusDB_Items` | food, armor kits, stat elixirs and scrolls, stones, ammo, bandages, potions |

## Credits

- Professions: data from [ForeverDB.net](https://foreverdb.net), partly Classic data from [CMaNGOS Classic DB](https://github.com/cmangos/classic-db) (GPL-3.0)
- Vendors: data from [ForeverDB.net](https://foreverdb.net)
- Items: data from [ForeverDB.net](https://foreverdb.net); bandages and potions: Classic values
- Anvils, forges, cooking fires, mailboxes and auction houses: [CMaNGOS Classic DB](https://github.com/cmangos/classic-db) (GPL-3.0)
- Animals, herbs, ore and drops: [CMaNGOS Classic DB](https://github.com/cmangos/classic-db) (GPL-3.0), Classic places and chances; map borders for the conversion from [QuestieDB](https://github.com/Questie/QuestieDB)
- Class spells: [What's Training?](https://www.curseforge.com/wow/addons/whats-training) by Sveng (MIT License, see `NexusDB_Classes/LICENSE-WhatsTraining.txt`)
- Quests and class trainers: [QuestieDB](https://github.com/Questie/QuestieDB) (GPLv3)

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
