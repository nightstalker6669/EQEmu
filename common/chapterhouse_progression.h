#pragma once

#include "breeding_ancients.h"

namespace ChapterhouseProgression {

constexpr uint32_t Zone = 760;
constexpr uint32_t Infiltrating = 3040534;
constexpr uint32_t Operation = 3040538;
constexpr uint32_t DeadGnomes = 3040539;
constexpr uint32_t Run = 3040540;
constexpr uint32_t Matter = 3040541;
constexpr uint32_t Disguise = 37615;

struct Requester {
	uint32_t npc_type;
	uint32_t spawn;
	int infiltration_activity;
};

constexpr std::array<Requester, 8> Requesters{{
	{760079, 152716, -1},
	{760100, 152794, 1},
	{760104, 152799, 2},
	{760101, 152795, 3},
	{760018, 152481, -1},
	{760122, 152856, -1},
	{760003, 152452, -1},
	{760003, 152452, -1},
}};

constexpr std::array<BreedingAncients::Mission, 2> Missions{{
	{Run, 920409, Zone, 21, 760003, 152452, 760985, 304104145, 7},
	{Matter, 920410, Zone, 22, 760003, 152452, 760991, 304104151, 7},
}};

constexpr const Requester *FindRequester(uint32_t task)
{
	return task >= Infiltrating && task <= Matter ? &Requesters[task - Infiltrating] : nullptr;
}

constexpr const BreedingAncients::Mission *FindMission(uint32_t task)
{
	return task >= Run && task <= Matter ? &Missions[task - Run] : nullptr;
}

constexpr const BreedingAncients::Mission *FindChest(uint32_t npc_type)
{
	for (const auto &mission : Missions) {
		if (mission.chest_npc == npc_type) {
			return &mission;
		}
	}
	return nullptr;
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	if (!FindRequester(task) || !character_id) {
		return false;
	}
	if (task < Operation) {
		// Child tasks are additionally bound to the exact live parent stage in Zone.
		return true;
	}

	const unsigned required = task == Operation ? 1 : task == DeadGnomes ? 2 : 3;
	auto completed = db.QueryDatabase(fmt::format(
		"SELECT COUNT(DISTINCT taskid) FROM completed_tasks WHERE charid={} "
		"AND taskid IN ({},{},{}) AND taskid<{} AND activityid=-1 AND completedtime>0",
		character_id, Infiltrating, Operation, DeadGnomes, task), false);
	if (!completed.Success() || completed.RowCount() != 1 ||
		SharedTaskAdmission::Number(completed.begin()[0]) != required) {
		return false;
	}
	if (!FindMission(task)) {
		return true;
	}

	const auto partisan = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM character_achievements WHERE character_id={} AND achievement_id=2076020 AND completed_at>0",
		character_id), false);
	if (!partisan.Success() || partisan.RowCount() != 1) {
		return false;
	}
	if (task == Run) {
		return true;
	}

	const auto run = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM completed_shared_tasks st JOIN completed_shared_task_members sm ON sm.shared_task_id=st.id "
		"WHERE st.task_id={} AND st.accepted_time IS NOT NULL AND st.completion_time>=st.accepted_time "
		"AND sm.character_id={} LIMIT 1", Run, character_id), false);
	return run.Success() && run.RowCount() == 1;
}

} // namespace ChapterhouseProgression
