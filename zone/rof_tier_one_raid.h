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
};

inline constexpr int ZoneVersion = 31;
inline constexpr const char *CacheLootEvent = "Victory";
inline constexpr std::array<Cache, 4> Caches{{
	{304121103, 921100, 752, "High Priest Syltetzalvek"},
	{304121123, 921101, 754, "The Madness of King Tormax"},
	{304121143, 921102, 756, "Danela's Stand"},
	{304121163, 921103, 755, "Zeixshi-Kar's Shard"},
}};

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
