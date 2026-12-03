#pragma once

#include "breeding_ancients.h"
#include "shared_tasks.h"

namespace FinalRofProgression {

enum class Kind { Personal, Shared, Mission };

struct Route {
	uint32_t zone;
	uint32_t requester_npc;
	uint32_t requester_spawn;
	uint32_t prerequisite;
	uint32_t partisan;
	Kind kind;
};

constexpr uint32_t First = 3040542;
constexpr uint32_t Champions = 3040547;
constexpr uint32_t Dispelling = 3040552;
constexpr uint32_t FirstKael = 3040561;
constexpr uint32_t Traitors = 3040564;
constexpr uint32_t DragonDeathKeep = 1802;

constexpr std::array<Route, 29> Routes{{
	// Chelsith Reborn.
	{763, 304105172, 304105372, 0, 0, Kind::Personal},
	{763, 304105173, 304105373, 3040542, 0, Kind::Personal},
	{763, 304105174, 304105374, 3040543, 0, Kind::Personal},
	{763, 304105174, 304105374, 3040544, 0, Kind::Personal},
	{763, 304105175, 304105375, 0, 2076363, Kind::Mission},
	{763, 304105174, 304105374, 3040546, 2076363, Kind::Mission},
	// Plane of Shadow.
	{764, 304105176, 304105376, 0, 0, Kind::Personal},
	{764, 304105176, 304105376, 3040548, 0, Kind::Personal},
	{764, 304105177, 304105377, 3040549, 0, Kind::Personal},
	{764, 304105177, 304105377, 0, 2076443, Kind::Mission},
	{764, 304105177, 304105377, 3040551, 2076443, Kind::Mission},
	// Shard's Landing. The published personal/shared Partisan tasks are outside this allocation.
	{752, 752109, 155255, 0, 2075225, Kind::Mission},
	{752, 752109, 155255, 3040553, 2075225, Kind::Mission},
	// East Wastes.
	{755, 755021, 153206, 0, 0, Kind::Shared},
	{755, 755021, 153206, 3040555, 0, Kind::Shared},
	{755, 755021, 153206, 3040556, 0, Kind::Shared},
	{755, 755070, 153406, 3040557, 0, Kind::Shared},
	{755, 755070, 153406, 0, 2075520, Kind::Mission},
	{755, 755070, 153406, 3040559, 2075520, Kind::Mission},
	// Kael Drakkel.
	{754, 754114, 154647, 0, 0, Kind::Personal},
	{754, 754223, 154874, 3040561, 0, Kind::Personal},
	{754, 754177, 154776, 3040562, 0, Kind::Personal},
	{754, 754223, 154874, 0, 2075425, Kind::Mission},
	{754, 754177, 154776, 3040564, 2075425, Kind::Mission},
	// Crystal Caverns.
	{756, 756070, 153061, 0, 0, Kind::Personal},
	{756, 756070, 153061, 3040566, 0, Kind::Personal},
	{756, 756070, 153061, 3040567, 0, Kind::Personal},
	{756, 756070, 153061, 0, 2075625, Kind::Mission},
	{756, 756070, 153061, 3040569, 2075625, Kind::Mission},
}};

constexpr const Route *Find(uint32_t task)
{
	return task >= First && task - First < Routes.size() ? &Routes[task - First] : nullptr;
}

constexpr std::array<uint32_t, 12> MissionTasks{{
	3040546, 3040547, 3040551, 3040552, 3040553, 3040554,
	3040559, 3040560, 3040564, 3040565, 3040569, 3040570,
}};

constexpr auto Missions = [] {
	std::array<BreedingAncients::Mission, MissionTasks.size()> rows{};
	for (uint32_t i = 0; i < rows.size(); ++i) {
		const auto task = MissionTasks[i];
		const auto &route = Routes[task - First];
		const auto chest = 304105105 + i * 6;
		rows[i] = {task, 920411 + i, route.zone, 21 + i % 2,
			route.requester_npc, route.requester_spawn, chest, chest + 200, 7};
	}
	return rows;
}();

constexpr const BreedingAncients::Mission *FindMission(uint32_t task)
{
	for (const auto &mission : Missions) {
		if (mission.task == task) {
			return &mission;
		}
	}
	return nullptr;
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

inline bool AllowsRoster(const Route &route, const SharedTaskRequest &request)
{
	if (route.kind == Kind::Personal || request.members.empty() || request.members.size() > 6 ||
		request.group_type == SharedTaskRequestGroupType::Raid) {
		return false;
	}
	return route.kind == Kind::Shared ||
		(request.group_type == SharedTaskRequestGroupType::Group && request.members.size() >= 3);
}

inline bool HasSharedCompletion(Database &db, uint32_t task, uint32_t character_id)
{
	const auto result = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM completed_shared_tasks st JOIN completed_shared_task_members sm ON sm.shared_task_id=st.id "
		"WHERE st.task_id={} AND st.accepted_time IS NOT NULL AND st.completion_time>=st.accepted_time "
		"AND sm.character_id={} LIMIT 1", task, character_id), false);
	return result.Success() && result.RowCount() == 1;
}

inline bool HasPersonalCompletion(Database &db, uint32_t task, uint32_t character_id)
{
	const auto result = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM completed_tasks WHERE taskid={} AND charid={} AND activityid=-1 AND completedtime>0 LIMIT 1",
		task, character_id), false);
	return result.Success() && result.RowCount() == 1;
}

inline bool HasPartisan(Database &db, uint32_t achievement_id, uint32_t character_id)
{
	const auto award = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM character_achievements WHERE character_id={} AND achievement_id={} AND completed_at>0",
		character_id, achievement_id), false);
	if (!award.Success() || award.RowCount() == 1 || achievement_id != 2075225) {
		return award.Success() && award.RowCount() == 1;
	}

	// The documented Shard's Landing request requires the six main tasks.
	// The published local achievement also counts the two existing side assignments.
	auto originals = db.QueryDatabase(fmt::format(
		"SELECT COUNT(DISTINCT taskid) FROM completed_tasks WHERE charid={} AND activityid=-1 AND completedtime>0 "
		"AND taskid IN (910000,910021,910023,910024,910026)", character_id), false);
	return originals.Success() && originals.RowCount() == 1 &&
		SharedTaskAdmission::Number(originals.begin()[0]) == 5 &&
		HasSharedCompletion(db, 910025, character_id);
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	const auto *route = Find(task);
	if (!route || !character_id ||
		(route->partisan && !HasPartisan(db, route->partisan, character_id))) {
		return false;
	}
	if (route->prerequisite) {
		const auto &prior = Routes[route->prerequisite - First];
		const bool earned = prior.kind == Kind::Personal
			? HasPersonalCompletion(db, route->prerequisite, character_id)
			: HasSharedCompletion(db, route->prerequisite, character_id);
		if (!earned) {
			return false;
		}
	}
	if (task == Dispelling &&
		(!HasSharedCompletion(db, Champions, character_id) || !HasSharedCompletion(db, 3040494, character_id))) {
		return false;
	}
	if (task == Traitors) {
		const auto faction = db.QueryDatabase(fmt::format(
			"SELECT 1 FROM faction_values WHERE char_id={} AND faction_id={} AND current_value>0 AND temp=0",
			character_id, DragonDeathKeep), false);
		return faction.Success() && faction.RowCount() == 1;
	}
	return true;
}

} // namespace FinalRofProgression
