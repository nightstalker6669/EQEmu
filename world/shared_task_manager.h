#include "common/sod_admission.h"
/*	EQEmu: EQEmulator

	Copyright (C) 2001-2026 EQEmu Development Team

	This program is free software; you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation; either version 3 of the License, or
	(at your option) any later version.

	This program is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
	GNU General Public License for more details.

	You should have received a copy of the GNU General Public License
	along with this program. If not, see <http://www.gnu.org/licenses/>.
*/
#pragma once

#include "common/database.h"
#include "common/repositories/character_task_timers_repository.h"
#include "common/shared_tasks.h"
#include "common/dynamic_zone_lockout.h"
#include "common/timer.h"

#include <optional>
#include <array>
#include <map>
#include <set>

namespace FireSharedCorrelation { struct Trailer; }
namespace UnderfootProgression { struct RequestProof; }
class DynamicZone;

namespace EQ {
	namespace Net {
		class DynamicPacket;
	}
}

struct SharedTaskActiveInvitation {
	uint32 shared_task_id;
	uint32 character_id;
};

class SharedTaskManager {
public:
	SharedTaskManager();

	SharedTaskManager *SetDatabase(Database *db);
	SharedTaskManager *SetContentDatabase(Database *db);

	// loads task data into memory
	SharedTaskManager *LoadTaskData();

	// loads shared task state into memory
	void LoadSharedTaskState();

	// helper, references task memory data
	TasksRepository::Tasks GetSharedTaskDataByTaskId(uint32 task_id);
	std::vector<TaskActivitiesRepository::TaskActivities> GetSharedTaskActivityDataByTaskId(uint32 task_id);

	// client attempting to create a shared task
	void AttemptSharedTaskCreation(uint32 requested_task_id, uint32 requested_character_id, uint32 npc_type_id, const FireSharedCorrelation::Trailer* fire_origin=nullptr, const SodAdmission::Proof* sod_origin=nullptr,
		const UnderfootProgression::RequestProof *underfoot_origin=nullptr);

	// shared task activity update middleware
	void SharedTaskActivityUpdate(
		uint32 source_character_id,
		uint32 task_id,
		uint32 activity_id,
		uint32 done_count,
		bool ignore_quest_update
	);

	SharedTask *FindSharedTaskByTaskIdAndCharacterId(uint32 task_id, uint32 character_id);
	SharedTask *FindSharedTaskById(int64 shared_task_id);
	SharedTask* FindSharedTaskByDzId(uint32_t dz_id);

	void DeleteSharedTask(int64 shared_task_id);
	void SaveSharedTaskActivityState(int64 shared_task_id, std::vector<SharedTaskActivityStateEntry> activity_state);

	bool IsSharedTaskLeader(SharedTask *s, uint32 character_id);
	void LockTask(SharedTask* s, bool lock);
	void SendAcceptNewSharedTaskPacket(uint32 character_id, uint32 task_id, uint32_t npc_context_id, int accept_time);
	void SendRemovePlayerFromSharedTaskPacket(uint32 character_id, uint32 task_id, bool remove_from_db);
	void SendSharedTaskFailed(uint32_t character_id, uint32_t task_id);
	void SendSharedTaskMemberList(uint32 character_id, const std::vector<SharedTaskMember> &members);
	void SendSharedTaskMemberList(uint32 character_id, const EQ::Net::DynamicPacket &serialized_members);
	void SendSharedTaskMemberChange(
		uint32 character_id,
		int64 shared_task_id,
		const std::string &player_name,
		bool removed
	);
	void RemovePlayerFromSharedTask(SharedTask *s, uint32 character_id);
	void PrintSharedTaskState();
	void Process();
	void RemoveMember(SharedTask* s, const SharedTaskMember& member, bool remove_from_db);
	void RemoveEveryoneFromSharedTask(SharedTask *s, uint32 requested_character_id);

	// caller is responsible for removing from db/cache if erase is false
	void Terminate(SharedTask& s, bool send_fail, bool erase);

	void MakeLeaderByPlayerName(SharedTask *s, const std::string &character_name);
	void AddPlayerByCharacterIdAndName(SharedTask *s, int64 character_id, const std::string &character_name);
	void InvitePlayerByPlayerName(SharedTask *s, const std::string &player_name);

	// invitations
	void QueueActiveInvitation(int64 shared_task_id, int64 character_id);
	bool IsInvitationActive(uint32 shared_task_id, uint32 character_id);
	void RemoveActiveInvitation(int64 shared_task_id, int64 character_id);
	void RemoveActiveInvitationByCharacterID(uint32_t character_id);

	// dz
	void CreateDynamicZone(SharedTask *s, DynamicZone &dz_request,
		const std::vector<DzLockout>* vergalid_inherited = nullptr);
	void EnsureKithicorPhase(SharedTask *s, const DynamicZone &request);

	void PurgeAllSharedTasks();

	// messages
	void SendLeaderMessage(SharedTask *s, int chat_type, const std::string &message);
	void SendLeaderMessageID(SharedTask *s, int chat_type, int eqstr_id, std::initializer_list<std::string> args = {});
	void SendMembersMessage(SharedTask *s, int chat_type, const std::string &message);
	void SendMembersMessageID(SharedTask *s, int chat_type, int eqstr_id, std::initializer_list<std::string> args = {});

	const std::vector<SharedTask> &GetSharedTasks() const;
	void SetSharedTasks(const std::vector<SharedTask> &shared_tasks);

	SharedTaskManager * PurgeExpiredSharedTasks();

	static SharedTaskManager* Instance()
	{
		static SharedTaskManager instance;
		return &instance;
	}
protected:
	// reference to database
	Database *m_database;
	Database *m_content_database;

	// reference to task data (all)
	std::vector<TasksRepository::Tasks> m_task_data{};
	std::vector<TaskActivitiesRepository::TaskActivities> m_task_activity_data{};

	// internal shared tasks list
	std::vector<SharedTask> m_shared_tasks{};

	// store a reference of active invitations that have been sent to players
	std::vector<SharedTaskActiveInvitation> m_active_invitations{};

	Timer m_process_timer;
	void ProcessOriginalTransforms();
 void ProcessOriginalMessageAdmissions();
 std::string m_original_message_cursor;
	std::optional<bool> m_original_transform_schema_ready;
	std::map<uint64_t,std::array<uint32_t,2>> m_original_transform_published;

	// Only successful archive commits enter this transient cache; reload revalidates.
	std::set<int64_t> m_archived_shared_tasks;

	std::optional<std::vector<CharacterTaskTimersRepository::CharacterTaskTimers>> GetCharacterTimers(
		const std::vector<uint32_t>& character_ids, const TasksRepository::Tasks& task);

	void AddReplayTimers(SharedTask *s);
	bool CanAddPlayer(SharedTask *s, uint32_t character_id, std::string player_name, bool accepted);
	bool CanRequestSharedTask(uint32_t task_id, const SharedTaskRequest& request, const SodAdmission::Proof* sod_origin=nullptr);
	void ChooseNewLeader(SharedTask *s);
	bool HandleCompletedActivities(SharedTask* s);
	bool HandleCompletedTask(SharedTask* s);
	bool EnsureCompletionArchived(SharedTask *s);
	void SendActivityUpdate(SharedTask *s, uint32_t activity_id, uint32_t done_count, bool ignore_quest_update);
	void LoadDynamicZoneTemplate(SharedTask* s, const std::vector<DzLockout>* vergalid_inherited = nullptr);
	void SendSharedTaskMemberListToAllMembers(SharedTask *s);
	void SendSharedTaskMemberAddedToAllMembers(SharedTask *s, const std::string &player_name);
	void SendSharedTaskMemberRemovedToAllMembers(SharedTask *s, const std::string &player_name);
	void SaveMembers(SharedTask *s, std::vector<SharedTaskMember> members);
	void SendSharedTaskInvitePacket(SharedTask *s, int64 invited_character_id);
	std::optional<int64_t> RecordSharedTaskCompletion(SharedTask *s, int64_t completion_time);
	void RemoveAllMembersFromDynamicZones(SharedTask *s);
	void StartTerminateTimer(SharedTask* s);

	// memory search
	std::vector<SharedTaskMember> FindCharactersInSharedTasks(const std::vector<uint32_t> &find_characters);
};
