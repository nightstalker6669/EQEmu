#pragma once

#include "breeding_ancients.h"
#include "chapterhouse_progression.h"
#include "evantil_progression.h"
#include "final_rof_progression.h"
#include "grelleth_progression.h"

namespace RofGroupMissions {

constexpr std::array<BreedingAncients::Mission, 3> XorbbMissions{{
	{3040493, 920402, 753, 21, 753036, 155845, 753988, 304102394, 6},
	{3040494, 920403, 753, 22, 753036, 155845, 753994, 304102410, 6},
	{3040495, 920404, 753, 23, 753191, 156118, 753999, 304102415, 6}
}};
constexpr uint32_t RivervaleTask = XorbbMissions[0].task;
constexpr uint32_t ReturnTask = XorbbMissions[1].task;
constexpr uint32_t GemsTask = XorbbMissions[2].task;

constexpr const BreedingAncients::Mission *FindXorbbMission(uint32_t task)
{
	for (const auto &mission : XorbbMissions) {
		if (mission.task == task) {
			return &mission;
		}
	}
	return nullptr;
}

constexpr bool Managed(uint32_t task)
{
	return FindXorbbMission(task) || ChapterhouseProgression::FindRequester(task) || BreedingAncients::Managed(task);
}

constexpr const BreedingAncients::Mission *FindMission(uint32_t task)
{
	if (const auto *mission = FindXorbbMission(task)) {
		return mission;
	}
	const auto *mission = ChapterhouseProgression::FindMission(task);
	return mission ? mission : BreedingAncients::FindMission(task);
}

constexpr const BreedingAncients::Mission *FindChest(uint32_t npc_type)
{
	for (const auto &mission : XorbbMissions) {
		if (mission.chest_npc == npc_type) {
			return &mission;
		}
	}
	if (const auto *grelleth = GrellethProgression::FindChest(npc_type)) {
		return grelleth;
	}
	if (const auto *chapterhouse = ChapterhouseProgression::FindChest(npc_type)) {
		return chapterhouse;
	}
	if (const auto *final_rof = FinalRofProgression::FindChest(npc_type)) {
		return final_rof;
	}
	const auto *evantil = EvantilProgression::FindChest(npc_type);
	return evantil ? evantil : BreedingAncients::FindChest(npc_type);
}

constexpr bool IsRequester(uint32_t task, uint32_t zone, uint32_t version, uint32_t instance,
	uint32_t npc_type, uint32_t spawn)
{
	if (const auto *requester = ChapterhouseProgression::FindRequester(task)) {
		return zone == ChapterhouseProgression::Zone && version == 0 && instance == 0 &&
			npc_type == requester->npc_type && spawn == requester->spawn;
	}
	const auto *mission = FindXorbbMission(task);
	if (!mission) {
		return BreedingAncients::IsRequester(task, zone, version, instance, npc_type, spawn);
	}
	return zone == mission->zone && version == 0 && instance == 0 &&
		npc_type == mission->requester_npc && spawn == mission->requester_spawn;
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	if (ChapterhouseProgression::FindRequester(task)) {
		return ChapterhouseProgression::HasEarnedRequest(db, task, character_id);
	}
	if (!FindXorbbMission(task)) {
		return BreedingAncients::HasEarnedRequest(db, task, character_id);
	}
	if (!character_id || task == GemsTask) {
		return character_id != 0;
	}

	auto earned = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM character_achievements a WHERE a.character_id = {} "
		"AND a.achievement_id = 2075325 AND a.completed_at > 0 AND "
		"(SELECT COUNT(DISTINCT t.taskid) FROM completed_tasks t WHERE t.charid = a.character_id "
		"AND t.taskid IN (3040474,3040475,3040476) AND t.activityid = -1 AND t.completedtime > 0) = 3",
		character_id), false);
	if (!earned.Success() || earned.RowCount() != 1) {
		return false;
	}
	if (task != ReturnTask) {
		return true;
	}

	auto rivervale = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM completed_shared_tasks st "
		"JOIN completed_shared_task_members sm ON sm.shared_task_id = st.id "
		"WHERE st.task_id = {} AND st.accepted_time IS NOT NULL AND st.completion_time >= st.accepted_time "
		"AND sm.character_id = {} LIMIT 1", RivervaleTask, character_id), false);
	return rivervale.Success() && rivervale.RowCount() == 1;
}

} // namespace RofGroupMissions
