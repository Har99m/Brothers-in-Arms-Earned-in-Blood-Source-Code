class CharacterSpawnerStaticUSA extends CharacterSpawnerUSA
	placeable;

#exec OBJ LOAD FILE=..\StaticMesh\s_military_us.usx

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_us.static_pawn.static_pawn_us_standing_rifle", class'StaticMesh')));
}

defaultproperties
{
//	StaticMesh=StaticMesh's_military_us.static_pawn.static_pawn_us_standing_rifle'
	ControllerClass=class'gbxAI.StaticMind'
}
