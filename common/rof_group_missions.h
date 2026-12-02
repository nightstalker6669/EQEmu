#pragma once

#include "breeding_ancients.h"

namespace RofGroupMissions {

constexpr BreedingAncients::Mission Rivervale{
	3040493, 920402, 753, 21, 753036, 155845, 753988, 304102394, 6
};

constexpr bool Managed(uint32_t task)
{
	return task == Rivervale.task || BreedingAncients::Managed(task);
}

constexpr const BreedingAncients::Mission *FindMission(uint32_t task)
{
	return task == Rivervale.task ? &Rivervale : BreedingAncients::FindMission(task);
}

constexpr const BreedingAncients::Mission *FindChest(uint32_t npc_type)
{
	return npc_type == Rivervale.chest_npc ? &Rivervale : BreedingAncients::FindChest(npc_type);
}

constexpr bool IsRequester(uint32_t task, uint32_t zone, uint32_t version, uint32_t instance,
	uint32_t npc_type, uint32_t spawn)
{
	if (task != Rivervale.task) {
		return BreedingAncients::IsRequester(task, zone, version, instance, npc_type, spawn);
	}
	return zone == Rivervale.zone && version == 0 && instance == 0 &&
		npc_type == Rivervale.requester_npc && spawn == Rivervale.requester_spawn;
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	if (task != Rivervale.task) {
		return BreedingAncients::HasEarnedRequest(db, task, character_id);
	}
	if (!character_id) {
		return false;
	}

	auto earned = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM character_achievements a WHERE a.character_id = {} "
		"AND a.achievement_id = 2075325 AND a.completed_at > 0 AND "
		"(SELECT COUNT(DISTINCT t.taskid) FROM completed_tasks t WHERE t.charid = a.character_id "
		"AND t.taskid IN (3040474,3040475,3040476) AND t.activityid = -1 AND t.completedtime > 0) = 3",
		character_id), false);
	return earned.Success() && earned.RowCount() == 1;
}

} // namespace RofGroupMissions
