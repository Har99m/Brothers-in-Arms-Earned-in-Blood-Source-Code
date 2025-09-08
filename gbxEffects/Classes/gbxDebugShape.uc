class gbxDebugShape extends Actor;

#exec OBJ LOAD FILE=..\staticmesh\S_npc_weapon_us.usx



defaultproperties
{
	// GBX:naj - removed 2/13/04 - S_debug is no longer with us.  If you want to use gbxDebugShape,
	// you need to make a new diamond staticmesh + its associated texture.
	StaticMesh = StaticMesh's_npc_weapon_us.us_grenade'
	DrawType = DT_StaticMesh
	//DrawScale=150.0;
}
