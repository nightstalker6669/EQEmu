#pragma once

#include "final_rof_progression.h"
#include "rof_mercenary_routes.h"
#include "shared_tasks.h"

namespace RofMercenaryProgression {

constexpr const Route *Find(uint32_t task_id)
{
	if (task_id < FirstTask || task_id - FirstTask >= Routes.size()) {
		return nullptr;
	}

	return &Routes[task_id - FirstTask];
}

constexpr bool IsRequester(const Route &route, uint32_t zone, uint32_t version,
	uint32_t instance, uint32_t npc_type, uint32_t spawn)
{
	return route.zone == zone && version == 0 && instance == 0 &&
		route.npc == npc_type && route.spawn == spawn;
}

inline bool AllowsRoster(const Route &route, const SharedTaskRequest &request)
{
	return route.shared && !request.members.empty() && request.members.size() <= 6 &&
		request.group_type != SharedTaskRequestGroupType::Raid;
}

inline bool HasEarnedRequest(Database &db, const Route &route, uint32_t character_id)
{
	if (!character_id) {
		return false;
	}

	if (!route.prerequisite) {
		return true;
	}

	if (route.prerequisite_shared) {
		return FinalRofProgression::HasSharedCompletion(db, route.prerequisite, character_id);
	}

	return FinalRofProgression::HasPersonalCompletion(db, route.prerequisite, character_id);
}

} // namespace RofMercenaryProgression
