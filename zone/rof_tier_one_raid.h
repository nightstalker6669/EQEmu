#ifndef EQEMU_ZONE_ROF_TIER_ONE_RAID_H
#define EQEMU_ZONE_ROF_TIER_ONE_RAID_H

#include <array>
#include <cstdint>

namespace RofTierOneRaid {

struct Cache {
	uint32_t npc_type;
	uint32_t template_id;
	uint32_t zone_id;
	const char *name;
	int version = 31;
	uint32_t event_id = 0;
	const char *loot_event = "Victory";
	uint8_t tier = 2;
	bool shawl_cache = false;

	constexpr const char *EventTable() const
	{
		return tier == 3 ? "rof_tier_three_raid_events" : "rof_tier_two_raid_events";
	}

	constexpr const char *VictoryTable() const
	{
		return tier == 3 ? "rof_tier_three_raid_victories" : "rof_tier_two_raid_victories";
	}

	constexpr const char *CacheField() const
	{
		return shawl_cache ? "shawl_cache_opened" : "cache_opened";
	}
};

inline constexpr int ZoneVersion = 31;
inline constexpr const char *CacheLootEvent = "Victory";
inline constexpr std::array<Cache, 15> Caches{{
	{304121103, 921100, 752, "High Priest Syltetzalvek"},
	{304121123, 921101, 754, "The Madness of King Tormax"},
	{304121143, 921102, 756, "Danela's Stand"},
	{304121163, 921103, 755, "Zeixshi-Kar's Shard"},
	{304122103, 921120, 757, "A Feast for Zalikor", 31, 304122001, "A Feast for Zalikor Victory"},
	{304122115, 921121, 757, "Velishan's Revenge", 32, 304122002, "Velishan's Revenge Victory"},
	{304122127, 921122, 758, "Heart of the Oak", 31, 304122003, "Heart of the Oak Victory"},
	{304122139, 921123, 759, "Grelleth, Her Majesty the Queen", 31, 304122004, "Grelleth, Her Majesty the Queen Victory"},
	{304122151, 921124, 760, "A Matter of Life and Death", 31, 304122005, "A Matter of Life and Death Victory"},
	{304122163, 921125, 753, "Valley of King Xorbb", 31, 304122006, "Guardian of the Gate Victory"},
	{304122175, 921125, 753, "Valley of King Xorbb", 31, 304122007, "Yymp the Infernal Victory"},
	{304122187, 921125, 753, "Valley of King Xorbb", 31, 304122008, "The Return of King Xorbb Victory"},
	{304123103, 921140, 763, "Champions of the People", 31, 304123001, "Champions of the People Victory", 3},
	{304123123, 921141, 764, "Dispelling the Shadows", 31, 304123002, "Dispelling the Shadows Victory", 3},
	{304123125, 921141, 764, "Dispelling the Shadows", 31, 304123002, "Dispelling the Shadows Victory", 3, true},
}};

inline const Cache *FindHigherTierEvent(uint32_t event_id, uint8_t tier)
{
	for (const auto &cache : Caches) {
		if (cache.event_id && cache.event_id == event_id && cache.tier == tier) {
			return &cache;
		}
	}
	return nullptr;
}

inline const Cache *FindCache(uint32_t npc_type)
{
	for (const auto &cache : Caches) {
		if (cache.npc_type == npc_type) {
			return &cache;
		}
	}
	return nullptr;
}

} // namespace RofTierOneRaid

#endif
