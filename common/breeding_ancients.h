#pragma once

#include "shared_task_admission.h"
#include "strings.h"

#include <array>
#include <cstdint>
#include <vector>

namespace BreedingAncients {

constexpr uint32_t ZoneID = 757;
constexpr uint32_t Version = 21;
constexpr uint32_t RescueTask = 3040488;
constexpr uint32_t SurveyTask = 3040489;
constexpr uint32_t BaitTask = 3040490;
constexpr uint32_t MissionTask = 3040491;
constexpr uint32_t MissionTemplate = 920400;
constexpr uint32_t SukarNPC = 757003;
constexpr uint32_t SukarSpawn = 152168;
constexpr uint32_t GlimkarNPC = 757053;
constexpr uint32_t GlimkarSpawn = 152300;
constexpr uint32_t ChestNPC = 757984;
constexpr uint32_t ChestSpawn = 304102370;
constexpr int ChestActivity = 6;
constexpr uint32_t ZalikorTask = 3040492;

struct Mission {
	uint32_t task;
	uint32_t dz_template;
	uint32_t zone;
	uint32_t version;
	uint32_t requester_npc;
	uint32_t requester_spawn;
	uint32_t chest_npc;
	uint32_t chest_spawn;
	int chest_activity;
};

constexpr std::array<Mission, 2> Missions{{
	{MissionTask, MissionTemplate, ZoneID, Version, GlimkarNPC, GlimkarSpawn, ChestNPC, ChestSpawn, ChestActivity},
	{ZalikorTask, 920401, ZoneID, 22, 757047, 152281, 757989, 304102382, 6}
}};

constexpr const Mission *FindMission(uint32_t task)
{
	for (const auto &mission : Missions) {
		if (mission.task == task) {
			return &mission;
		}
	}
	return nullptr;
}

constexpr const Mission *FindChest(uint32_t npc_type)
{
	for (const auto &mission : Missions) {
		if (mission.chest_npc == npc_type) {
			return &mission;
		}
	}
	return nullptr;
}

constexpr std::array<uint32_t, 3> PersonalTasks{RescueTask, SurveyTask, BaitTask};

constexpr bool Managed(uint32_t task)
{
	return task >= RescueTask && task <= ZalikorTask;
}

constexpr bool IsRequester(uint32_t task, uint32_t zone, uint32_t version, uint32_t instance,
	uint32_t npc_type, uint32_t spawn)
{
	if (!Managed(task) || zone != ZoneID || version != 0 || instance != 0) {
		return false;
	}
	if (const auto *mission = FindMission(task)) {
		return npc_type == mission->requester_npc && spawn == mission->requester_spawn;
	}
	return npc_type == SukarNPC && spawn == SukarSpawn;
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	if (!Managed(task) || !character_id) {
		return false;
	}
	const auto end = FindMission(task) ? PersonalTasks.end() : PersonalTasks.begin() + (task - RescueTask);
	const std::vector<uint32_t> required(PersonalTasks.begin(), end);
	if (required.empty()) {
		return true;
	}

	auto completion = db.QueryDatabase(fmt::format(
		"SELECT COUNT(DISTINCT taskid) FROM completed_tasks WHERE charid = {} "
		"AND activityid = -1 AND completedtime > 0 AND taskid IN ({})",
		character_id, Strings::Join(required, ",")), false);
	if (!completion.Success() || completion.RowCount() != 1 ||
		SharedTaskAdmission::Number(completion.begin()[0]) != required.size()) {
		return false;
	}
	if (task != ZalikorTask) {
		return true;
	}
	auto rise = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM completed_shared_tasks st "
		"JOIN completed_shared_task_members m ON m.shared_task_id = st.id "
		"WHERE st.task_id = {} AND st.accepted_time IS NOT NULL AND st.completion_time >= st.accepted_time "
		"AND m.character_id = {} LIMIT 1", MissionTask, character_id), false);
	return rise.Success() && rise.RowCount() == 1;
}

} // namespace BreedingAncients
