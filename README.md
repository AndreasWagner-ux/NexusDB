# NexusDB [Forever]

Shared game data for WoW Forever addons by Andreas Wagner.

NexusDB has no window and nothing to set up. It is installed together with the addons that use it and loads its data only when one of them asks for it. It also remembers what you saw at trainers and vendors, for all your characters.

It is made for these addons only. Its functions may change at any time, so please do not build on it.

## Folders

| Folder | What is in it |
|---|---|
| `NexusDB` | the interface and the shared memory |
| `NexusDB_Professions` | recipes, ranks, profession trainers, who sells or drops recipes |
| `NexusDB_Vendors` | vendors and what they sell, anvils, forges, cooking fires |
| `NexusDB_Classes` | class spells, class trainers, quests that lead to spells |
| `NexusDB_Items` | food, armor kits, stat elixirs and scrolls, stones, ammo, bandages, potions |

All folders belong into `World of Warcraft\_forever_\Interface\AddOns\`.

## Credits

- Professions: data from [ForeverDB.net](https://foreverdb.net), partly Classic data from [CMaNGOS Classic DB](https://github.com/cmangos/classic-db) (GPL-3.0)
- Vendors: data from [ForeverDB.net](https://foreverdb.net)
- Items: data from [ForeverDB.net](https://foreverdb.net); bandages and potions: Classic values
- Anvils, forges and cooking fires: [CMaNGOS Classic DB](https://github.com/cmangos/classic-db) (GPL-3.0)
- Class spells: [What's Training?](https://www.curseforge.com/wow/addons/whats-training) by Sveng (MIT License, see `NexusDB_Classes/LICENSE-WhatsTraining.txt`)
- Quests and class trainers: [QuestieDB](https://github.com/Questie/QuestieDB) (GPLv3)

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
