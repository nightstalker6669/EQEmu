#pragma once

#include "breeding_ancients.h"
#include "shared_tasks.h"

namespace GrellethProgression {

constexpr uint32_t Zone = 759;
constexpr uint32_t First = 3040526;
constexpr uint32_t Kotul = 3040532;
constexpr uint32_t Queen = 3040533;
constexpr uint32_t Partisan = 2075920;

struct Requester {
	uint32_t npc;
	uint32_t spawn;
};

constexpr Requester Reena{759008, 154154};
constexpr Requester Ain{759007, 154153};

constexpr std::array<BreedingAncients::Mission, 2> Missions{{
	{Kotul, 920407, Zone, 21, Ain.npc, Ain.spawn, 759985, 304104045, 7},
	{Queen, 920408, Zone, 22, Ain.npc, Ain.spawn, 759991, 304104051, 7},
}};

constexpr const Requester *FindRequester(uint32_t task)
{
	if (task >= First && task < Kotul) {
		return &Reena;
	}
	return task == Kotul || task == Queen ? &Ain : nullptr;
}

constexpr const BreedingAncients::Mission *FindMission(uint32_t task)
{
	return task >= Kotul && task <= Queen ? &Missions[task - Kotul] : nullptr;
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

inline bool AllowsRoster(uint32_t task, const SharedTaskRequest &request)
{
	const auto mission = FindMission(task);
	return request.group_type != SharedTaskRequestGroupType::Raid &&
		!request.members.empty() && request.members.size() <= 6 &&
		(!mission || (request.group_type == SharedTaskRequestGroupType::Group && request.members.size() >= 3));
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	if (!character_id || !FindRequester(task)) {
		return false;
	}
	if (task == First) {
		return true;
	}

	auto completed = db.QueryDatabase(fmt::format(
		"SELECT COUNT(DISTINCT t.task_id) FROM completed_shared_tasks t "
		"JOIN completed_shared_task_members m ON m.shared_task_id = t.id "
		"WHERE m.character_id = {} AND t.task_id >= {} AND t.task_id < {} "
		"AND t.accepted_time IS NOT NULL AND t.completion_time >= t.accepted_time",
		character_id, First, task), false);
	if (!completed.Success() || completed.RowCount() != 1 ||
		SharedTaskAdmission::Number(completed.begin()[0]) != task - First) {
		return false;
	}
	if (task < Kotul) {
		return true;
	}

	const auto partisan = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM character_achievements WHERE character_id = {} "
		"AND achievement_id = {} AND completed_at > 0", character_id, Partisan), false);
	return partisan.Success() && partisan.RowCount() == 1;
}

} // namespace GrellethProgression
