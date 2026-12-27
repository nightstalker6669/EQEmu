#pragma once

#include "database.h"

#include <array>
#include <cstdint>

namespace VoaArgath {

constexpr uint32_t Zone = 724;
constexpr uint32_t FirstTask = 304139001;

struct Request {
	uint32_t npc;
	uint32_t spawn;
	uint32_t template_id;
	uint16_t version;
};

constexpr std::array Requests{
	Request{724047, 142854, 0, 0},
	Request{724030, 142760, 0, 0},
	Request{724105, 143105, 0, 0},
	Request{724047, 142854, 0, 0},
	Request{724047, 142854, 0, 0},
	Request{724073, 142979, 0, 0},
	Request{724047, 142854, 921234, 31},
	Request{724060, 142919, 921235, 32}
};

inline const Request *Find(uint32_t task)
{
	if (task < FirstTask || task - FirstTask >= Requests.size()) {
		return nullptr;
	}
	return &Requests[task - FirstTask];
}

inline bool Earned(Database &db, uint32_t task, uint32_t character)
{
	const auto *request = Find(task);
	if (!request || !character) {
		return false;
	}
	const auto solo_count = request->template_id ? 6 : task - FirstTask;
	const auto solo = db.QueryDatabase(fmt::format(
		"SELECT 1 WHERE (SELECT COUNT(DISTINCT taskid) FROM completed_tasks WHERE charid={} "
		"AND activityid=-1 AND completedtime>0 AND taskid>={} AND taskid<{})={}",
		character, FirstTask, FirstTask + solo_count, solo_count));
	if (!solo.Success() || solo.RowCount() != 1) {
		return false;
	}
	if (!request->template_id) {
		return true;
	}
	const auto language = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM voa_argath_study s JOIN character_languages l ON l.id=s.character_id "
		"WHERE s.character_id={} AND s.points>=10 AND l.lang_id=25 AND l.value>=10", character));
	if (!language.Success() || language.RowCount() != 1) {
		return false;
	}
	if (request->version == 31) {
		return true;
	}
	const auto prior = db.QueryDatabase(fmt::format(
		"SELECT 1 FROM completed_shared_tasks t JOIN completed_shared_task_members m ON m.shared_task_id=t.id "
		"WHERE m.character_id={} AND t.task_id=304139007 AND t.completion_time>0 "
		"AND t.completion_time>=t.accepted_time LIMIT 1", character));
	return prior.Success() && prior.RowCount() == 1;
}

} // namespace VoaArgath
