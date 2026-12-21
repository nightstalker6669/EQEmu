#pragma once

#include "common/hot_group_missions.h"

namespace HouseOfThuleLateRaid {

constexpr int Version = 31;
constexpr uint32_t Tremulous = 56723;
constexpr uint32_t Sanctum = 56725;
constexpr int KeyEffect = 7653;
constexpr const char *KeyOrigin = "hot_late_raid_key";

struct Route {
	uint32_t zone;
	const char *name;
	uint32_t group;
	int gate;
};

constexpr std::array Routes{
	Route{702, "Guardian of the House", 920386, 0},
	Route{710, "The Force of Eternity", 920388, 0},
	Route{709, "At World's End", 920387, 0},
	Route{711, "Cazic's Final Stand", 920389, 1},
	Route{707, "The Awakening", 0, 2},
	Route{708, "Sanctum Somnium", 0, 3}
};

struct Cache {
	uint32_t npc;
	uint32_t event;
	uint32_t key;
	size_t route_index;
};

constexpr std::array Caches{
	Cache{304138106, 304138001, Tremulous, 0},
	Cache{304138116, 304138002, Tremulous, 1},
	Cache{304138126, 304138003, Tremulous, 2},
	Cache{304138136, 304138004, Sanctum, 3},
	Cache{304138146, 304138005, Sanctum, 4}
};

constexpr bool IsKey(uint32_t item)
{
	return item == Tremulous || item == Sanctum;
}

constexpr const Cache *FindCache(uint32_t npc)
{
	for (const auto &cache : Caches) if (cache.npc == npc) return &cache;
	return nullptr;
}

constexpr const Route *Find(uint32_t zone, int version)
{
	if (version == Version && zone != 702) {
		for (const auto &route : Routes) if (route.zone == zone) return &route;
	}
	return nullptr;
}

inline bool HasGroup(Database &db, uint32_t character, const Route &route)
{
	if (route.group) {
		return HouseOfThuleGroup::HasEarnedTasks(db, character, std::array{route.group});
	}
	return HouseOfThuleGroup::HasEarnedTasks(db, character, std::array<uint32_t, 10>{
		920380,920381,920382,920383,920384,920385,920386,920387,920388,920389});
}

inline bool CanEnter(Database &db, uint32_t character, uint32_t instance, const Route &route)
{
	if (!instance || !HasGroup(db, character, route)) return false;
	const uint32_t last = 304138002 + route.gate;
	const auto result = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM dynamic_zone_members m "
		"JOIN dynamic_zones d ON d.id=m.dynamic_zone_id JOIN instance_list i ON i.id=d.instance_id "
		"WHERE m.character_id={} AND i.id={} AND i.zone={} AND i.version={} "
		"AND d.type=1 AND BINARY d.name=BINARY '{}' "
		"AND (i.never_expires=1 OR i.expire_at>UNIX_TIMESTAMP()) "
		"AND (SELECT COUNT(DISTINCT p.event_id) FROM hot_tier1_raid_victories p "
		"WHERE p.character_id=m.character_id AND p.event_id BETWEEN 304136001 AND 304136002)=2 "
		"AND (SELECT COUNT(DISTINCT p.event_id) FROM hot_tier2_raid_victories p "
		"WHERE p.character_id=m.character_id AND p.event_id BETWEEN 304137001 AND 304137004)=4 "
		"AND EXISTS(SELECT 1 FROM hot_tier2_rusty_gate_flags f WHERE f.character_id=m.character_id) "
		"AND ({}=0 OR ((SELECT COUNT(DISTINCT v.event_id) FROM hot_late_raid_victories v "
		"WHERE v.character_id=m.character_id AND v.event_id BETWEEN 304138001 AND {})={} "
		"AND EXISTS(SELECT 1 FROM hot_late_gate_flags f WHERE f.character_id=m.character_id AND f.key_item=56723))) "
		"AND ({}<>3 OR EXISTS(SELECT 1 FROM hot_late_gate_flags f WHERE f.character_id=m.character_id AND f.key_item=56725))",
		character, instance, route.zone, Version, Strings::Escape(route.name), route.gate,
		last, route.gate+2, route.gate), false);
	return result.Success() && result.RowCount()==1;
}

} // namespace HouseOfThuleLateRaid
