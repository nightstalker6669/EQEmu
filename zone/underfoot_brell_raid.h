#pragma once

#include <cstdint>

namespace UnderfootBrellRaid {

inline constexpr uint32_t Coin = 88391;
inline constexpr uint32_t Undying = 304131105;
inline constexpr char UndyingRune[] = "underfoot_undying_rune";
inline constexpr int CoinEffect = 7651;
inline constexpr int Version = 31;
inline constexpr uint32_t Foundation = 486;
inline constexpr char Marker[] = "underfoot_brell_victory";
inline constexpr char Masked[] = "Masked Invaders";
inline constexpr uint32_t Emblem = 88392;
inline constexpr uint32_t MaskedGreken = 304132108;
inline constexpr int EmblemEffect = 7652;
inline constexpr uint32_t Underquarry = 482;
inline constexpr uint32_t Arthicrex = 485;
inline constexpr uint32_t LichenCreep = 487;
inline constexpr char EmblemMarker[] = "underfoot_emblem_victory";
inline constexpr char Brath[] = "The Wrath of Brath";
inline constexpr char Hive[] = "Cliknar Hive Guardians";
inline constexpr char Cunning[] = "A Cunning Plan";

inline constexpr const char *KeyedRaid(uint32_t zone)
{
	switch (zone) {
	case Underquarry: return Brath;
	case Arthicrex: return Hive;
	case Foundation: return Masked;
	case LichenCreep: return Cunning;
	default: return nullptr;
	}
}

} // namespace UnderfootBrellRaid
