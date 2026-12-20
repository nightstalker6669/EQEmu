#pragma once

#include "common/hot_group_missions.h"

namespace HouseOfThuleRaid {

constexpr int InstanceVersion = 31;

struct Route {
	uint32_t zone;
	const char *name;
	uint32_t group_task;
	bool requires_tier_one;
};

constexpr std::array Routes{
	Route{700, "Ritual of Terror", 920380, false},
	Route{701, "Tick Tock", 920381, false},
	Route{703, "The Roots of Evil", 920382, true}
};

constexpr const Route *Find(uint32_t zone, int version)
{
	if (version != InstanceVersion) {
		return nullptr;
	}
	for (const auto &route : Routes) {
		if (route.zone == zone) {
			return &route;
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
		"AND (i.never_expires=1 OR i.expire_at>UNIX_TIMESTAMP()) {}",
		character, instance, route.zone, InstanceVersion, route.name,
		route.requires_tier_one
			? "AND (SELECT COUNT(DISTINCT v.event_id) FROM hot_tier1_raid_victories v "
			  "WHERE v.character_id=m.character_id AND v.event_id IN (304136001,304136002))=2"
			: ""), false);
	return result.Success() && result.RowCount() == 1;
}

} // namespace HouseOfThuleRaid
