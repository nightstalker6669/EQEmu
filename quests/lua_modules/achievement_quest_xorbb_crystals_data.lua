-- The existing eight public routes establish the visibility-totem boundary.
-- The route footprint and aura margin are local reconstruction parameters.
return {npc=753253,aura_npc=753901,profile_ready=true,aura_profile_ready=true,
 mines_geometry_ready=true,visible_race=425,visible_gender=2,hidden_race=127,hidden_gender=0,
 min_x=-928,max_x=377,min_y=561,max_y=2920,min_z=-432,max_z=-146,
 timer='rof2_xorbb_crystal_aura',interval=1,lifetime=120,
 radius_xy=60,radius_z=30,max_owned_auras=4,head_interval=5,
 min_facets=1,max_facets=3}
-- Radius, vertical extent, lifetime, aura cap, head interval and uniform drop
-- roll are configurable emulator defaults. Current guide:1–3 facets/kill.
-- Stock May Xorbb imports the neutral CRS crystal shard.
-- The hidden state uses the global male Invisible Man model.
