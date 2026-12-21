#pragma once

#include "common/hot_group_missions.h"

namespace HouseOfThuleRaid {

constexpr int InstanceVersion = 31;
constexpr uint32_t RustyGateKey = 56722;
constexpr int RustyGateKeyEffect = 7653;
constexpr const char *KeyOrigin = "hot_tier2_rusty_key";

struct Route {
	uint32_t zone;
	const char *name;
	uint32_t group_task;
	int tier;
	uint32_t event = 0;
	uint32_t cache = 0;
};

constexpr std::array Routes{
	Route{700, "Ritual of Terror", 920380, 1},
	Route{701, "Tick Tock", 920381, 1},
	Route{703, "The Roots of Evil", 920382, 2, 304137001, 304137104},
	Route{705, "Terror in the Dark", 920383, 2, 304137002, 304137114},
	Route{704, "The Librarian's Nightmare", 920384, 2, 304137003, 304137126},
	Route{706, "The Torches of Truth", 920385, 2, 304137004, 304137136},
	Route{702, "Guardian of the House", 920386, 3}
};

constexpr const Route *Find(uint32_t zone, int version)
{
	if (version == InstanceVersion) {
		for (const auto &route : Routes) {
			if (route.zone == zone) {
				return &route;
			}
		}
	}
	return nullptr;
}

constexpr const Route *FindCache(uint32_t npc)
{
	if (npc) {
		for (const auto &route : Routes) {
			if (route.cache == npc) {
				return &route;
			}
		}
	}
	return nullptr;
}

inline bool CanEnter(Database &db, uint32_t character, uint32_t instance, const Route &route)
{
	if (!instance || !HouseOfThuleGroup::HasEarnedTasks(db, character, std::array{route.group_task})) {
		return false;
	}

	const auto result = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM dynamic_zone_members m "
		"JOIN dynamic_zones d ON d.id=m.dynamic_zone_id "
		"JOIN instance_list i ON i.id=d.instance_id "
		"WHERE m.character_id={} AND i.id={} AND i.zone={} AND i.version={} "
		"AND d.type=1 AND BINARY d.name=BINARY '{}' "
		"AND (i.never_expires=1 OR i.expire_at>UNIX_TIMESTAMP()) {} {}",
		character, instance, route.zone, InstanceVersion, Strings::Escape(route.name),
		route.tier >= 2
			? "AND (SELECT COUNT(DISTINCT v.event_id) FROM hot_tier1_raid_victories v "
			  "WHERE v.character_id=m.character_id AND v.event_id IN (304136001,304136002))=2"
			: "",
		route.tier == 3
			? "AND EXISTS (SELECT 1 FROM hot_tier2_rusty_gate_flags f WHERE f.character_id=m.character_id) "
			  "AND (SELECT COUNT(DISTINCT v.event_id) FROM hot_tier2_raid_victories v "
			  "WHERE v.character_id=m.character_id AND v.event_id BETWEEN 304137001 AND 304137004)=4"
			: ""), false);
	return result.Success() && result.RowCount() == 1;
}

} // namespace HouseOfThuleRaid
