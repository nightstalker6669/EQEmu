#pragma once

#include <array>
#include <cstdint>

namespace RofMercenaryProgression {

struct Route {
	uint32_t zone;
	uint32_t npc;
	uint32_t spawn;
	uint32_t prerequisite;
	bool shared;
	bool prerequisite_shared;
	int32_t kill_buff;
};

inline constexpr uint32_t FirstTask = 304120100;
inline constexpr std::array<Route, 87> Routes = {{
	{752, 752118, 155279, 910000, false, false, 0},
	{752, 752152, 155375, 0, false, false, 0},
	{752, 752200, 155483, 0, false, false, 0},
	{755, 755068, 153392, 0, false, false, 0},
	{755, 755068, 153392, 0, false, false, 0},
	{755, 755042, 153279, 0, false, false, 0},
	{755, 755096, 153597, 0, false, false, 0},
	{755, 755056, 153322, 0, false, false, 0},
	{755, 755094, 153568, 0, false, false, 0},
	{755, 755072, 153422, 0, true, false, 0},
	{755, 755032, 153241, 0, true, false, 0},
	{755, 755098, 153607, 0, true, false, 0},
	{756, 756015, 152940, 0, false, false, 0},
	{756, 756013, 152933, 0, false, false, 0},
	{756, 756022, 152976, 0, false, false, 0},
	{756, 756091, 153097, 0, false, false, 0},
	{756, 756095, 153103, 0, false, false, 0},
	{756, 756062, 153051, 0, false, false, 0},
	{756, 756054, 153039, 0, false, false, 0},
	{756, 756098, 153108, 0, true, false, 0},
	{755, 755064, 153358, 0, true, false, 0},
	{202, 304120315, 304120515, 304120111, true, true, 0},
	{754, 754133, 154676, 0, false, false, 0},
	{754, 754003, 154462, 0, false, false, 0},
	{754, 754122, 154657, 0, false, false, 0},
	{754, 754168, 154743, 0, false, false, 0},
	{754, 754255, 154919, 0, false, false, 0},
	{754, 754179, 154779, 0, false, false, 0},
	{754, 754057, 154546, 0, false, false, 0},
	{754, 754066, 154564, 0, false, false, 31912},
	{754, 754000, 154459, 0, true, false, 0},
	{202, 304120315, 304120515, 304120121, true, true, 0},
	{757, 757001, 152166, 0, false, false, 0},
	{757, 757001, 152166, 0, false, false, 0},
	{757, 757001, 152166, 0, false, false, 0},
	{757, 757001, 152166, 0, false, false, 0},
	{757, 757001, 152166, 0, false, false, 0},
	{757, 757001, 152166, 0, false, false, 0},
	{757, 757035, 152223, 0, false, false, 0},
	{757, 757040, 152237, 0, true, false, 0},
	{757, 757004, 152169, 0, true, false, 0},
	{757, 757035, 152223, 0, false, false, 0},
	{757, 757060, 152358, 0, false, false, 0},
	{758, 758026, 153775, 0, false, false, 0},
	{758, 758026, 153775, 0, false, false, 0},
	{758, 758026, 153775, 0, false, false, 0},
	{758, 758026, 153775, 0, false, false, 0},
	{758, 758026, 153775, 0, false, false, 0},
	{758, 758026, 153775, 0, false, false, 0},
	{758, 758026, 153775, 0, false, false, 0},
	{758, 758029, 153780, 0, false, false, 0},
	{758, 758042, 153819, 0, true, false, 0},
	{758, 758021, 153741, 0, false, false, 0},
	{759, 759006, 154152, 0, false, false, 0},
	{759, 759006, 154152, 0, false, false, 0},
	{759, 759006, 154152, 0, false, false, 0},
	{759, 759006, 154152, 0, false, false, 0},
	{759, 759011, 154157, 0, false, false, 0},
	{759, 759011, 154157, 0, false, false, 0},
	{759, 759055, 154231, 0, false, false, 0},
	{759, 759058, 154235, 0, false, false, 0},
	{760, 760000, 152449, 0, false, false, 0},
	{760, 760000, 152449, 0, false, false, 0},
	{760, 760000, 152449, 0, false, false, 0},
	{760, 760000, 152449, 0, false, false, 0},
	{760, 760000, 152449, 0, false, false, 0},
	{760, 760000, 152449, 0, false, false, 0},
	{760, 760029, 152524, 0, false, false, 0},
	{760, 760089, 152747, 0, true, false, 0},
	{760, 760123, 152860, 0, false, false, 0},
	{763, 304120300, 304120500, 0, false, false, 0},
	{763, 304120301, 304120501, 0, false, false, 0},
	{763, 304120302, 304120502, 0, false, false, 0},
	{763, 304120303, 304120503, 0, false, false, 0},
	{763, 304120304, 304120504, 0, false, false, 0},
	{763, 304120305, 304120505, 0, false, false, 0},
	{763, 304120306, 304120506, 0, false, false, 0},
	{763, 304120307, 304120507, 0, false, false, 0},
	{764, 304120308, 304120508, 0, false, false, 0},
	{764, 304120308, 304120508, 0, false, false, 0},
	{764, 304120309, 304120509, 0, false, false, 0},
	{764, 304120308, 304120508, 0, false, false, 0},
	{764, 304120310, 304120510, 0, false, false, 0},
	{764, 304120311, 304120511, 0, false, false, 0},
	{764, 304120312, 304120512, 0, false, false, 0},
	{764, 304120313, 304120513, 0, false, false, 0},
	{764, 304120313, 304120513, 0, false, false, 0},
}};

} // namespace RofMercenaryProgression
