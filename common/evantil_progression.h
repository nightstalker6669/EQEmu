#pragma once

#include "breeding_ancients.h"

#include <algorithm>

namespace EvantilProgression {

constexpr uint32_t Fun = 3040520;
constexpr uint32_t Mess = 3040521;
constexpr uint32_t Fruit = 3040522;
constexpr uint32_t Cure = 3040523;
constexpr uint32_t Fear = 3040524;
constexpr uint32_t Heart = 3040525;

struct Requester {
	uint32_t zone;
	uint32_t npc;
	uint32_t spawn;
};

constexpr std::array<Requester, 6> Requesters{{
	{758, 758027, 153776},
	{758, 758052, 153911},
	{758, 758061, 154004},
	{728, 728985, 304102441},
	{728, 728985, 304102441},
	{728, 728985, 304102441},
}};

constexpr std::array<BreedingAncients::Mission, 2> Missions{{
	{Fear, 920405, 758, 21, 728985, 304102441, 758989, 304102435, 6},
	{Heart, 920406, 758, 22, 728985, 304102441, 758994, 304102440, 6},
}};

constexpr const Requester *FindRequester(uint32_t task)
{
	return task >= Fun && task <= Heart ? &Requesters[task - Fun] : nullptr;
}

constexpr const BreedingAncients::Mission *FindMission(uint32_t task)
{
	return task >= Fear && task <= Heart ? &Missions[task - Fear] : nullptr;
}

constexpr const BreedingAncients::Mission *FindChest(uint32_t npc)
{
	for (const auto &mission : Missions) {
		if (mission.chest_npc == npc) {
			return &mission;
		}
	}
	return nullptr;
}

constexpr bool IsShared(uint32_t task)
{
	return task == Fun || FindMission(task) != nullptr;
}

inline bool HasSharedCompletion(Database &db, uint32_t task, uint32_t character_id)
{
	auto result = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM completed_shared_tasks t JOIN completed_shared_task_members m "
		"ON m.shared_task_id = t.id WHERE t.task_id = {} AND m.character_id = {} "
		"AND t.accepted_time IS NOT NULL AND t.completion_time >= t.accepted_time LIMIT 1",
		task, character_id), false);
	return result.Success() && result.RowCount() == 1;
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	if (!character_id || !FindRequester(task)) {
		return false;
	}
	if (task == Fun) {
		return true;
	}
	if (!HasSharedCompletion(db, Fun, character_id)) {
		return false;
	}
	if (task == Mess) {
		return true;
	}

	const uint32_t past_personal = std::min(task, Fear);
	auto completed = db.QueryDatabase(fmt::format(
		"SELECT COUNT(DISTINCT taskid) FROM completed_tasks WHERE charid = {} "
		"AND activityid = -1 AND completedtime > 0 AND taskid >= {} AND taskid < {}",
		character_id, Mess, past_personal), false);
	if (!completed.Success() || completed.RowCount() != 1 ||
		SharedTaskAdmission::Number(completed.begin()[0]) != past_personal - Mess) {
		return false;
	}
	if (task < Fear) {
		return true;
	}

	auto partisan = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM character_achievements WHERE character_id = {} "
		"AND achievement_id = 2075820 AND completed_at > 0", character_id), false);
	if (!partisan.Success() || partisan.RowCount() != 1) {
		return false;
	}
	return task != Heart || HasSharedCompletion(db, Fear, character_id);
}

} // namespace EvantilProgression
