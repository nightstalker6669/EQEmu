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
constexpr std::array<uint32_t, 3> PersonalTasks{RescueTask, SurveyTask, BaitTask};

constexpr bool Managed(uint32_t task)
{
	return task >= RescueTask && task <= MissionTask;
}

constexpr bool IsRequester(uint32_t task, uint32_t zone, uint32_t version, uint32_t instance,
	uint32_t npc_type, uint32_t spawn)
{
	if (!Managed(task) || zone != ZoneID || version != 0 || instance != 0) {
		return false;
	}
	return task == MissionTask
		? npc_type == GlimkarNPC && spawn == GlimkarSpawn
		: npc_type == SukarNPC && spawn == SukarSpawn;
}

inline bool HasEarnedRequest(Database &db, uint32_t task, uint32_t character_id)
{
	if (!Managed(task) || !character_id) {
		return false;
	}
	const std::vector<uint32_t> required(PersonalTasks.begin(), PersonalTasks.begin() + (task - RescueTask));
	if (required.empty()) {
		return true;
	}

	auto completion = db.QueryDatabase(fmt::format(
		"SELECT COUNT(DISTINCT taskid) FROM completed_tasks WHERE charid = {} "
		"AND activityid = -1 AND completedtime > 0 AND taskid IN ({})",
		character_id, Strings::Join(required, ",")), false);
	return completion.Success() && completion.RowCount() == 1 &&
		SharedTaskAdmission::Number(completion.begin()[0]) == required.size();
}

} // namespace BreedingAncients
