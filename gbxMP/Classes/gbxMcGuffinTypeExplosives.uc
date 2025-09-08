// GEARBOX 2004-10-22 JWS created
//
// usage: the explosives for MP missions
class gbxMcGuffinTypeExplosives extends gbxMcGuffin;

// battle dialogue
// the explosives has extra battle dialogue for the events regular McGuffins don't deal with
var Name SetGroupName;				// The player has set the explosives
var Name DefuseGroupName;			// The player has defused the explosives

var Name NeedDefuseGroupName;		// The player needs to defuse the explosives
var Name NeedSetGroupName;			// The player needs to set the explosives

var Name EnemyDefusedGroupName;		// The enemy has defused the explosives
var Name EnemySetGroupName;			// The enemy has set the explosives

var Name ExplodedOneGroupName;		// You or your ally blew up one of two objectives
var Name ExplodedAllGroupName;		// You or your ally blew up the only objective

var Name EnemyExplodedOneGroupName;	// You blew up one of two objectives
var Name EnemyExplodedAllGroupName;	// You blew up the only objective

defaultproperties
{
    ItemName="The Explosives"
    PickupClass=class'gbxMcGuffinTypeExplosivesPickup'

	HUDIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=1,V=221,UL=34,VL=34,DrawColor=(R=255,G=255,B=255,A=225),ScaleX=1.0,ScaleY=1.0,PivotU=1.0,PivotV=1.0)

	VictoryGroupName=
	NeedGroupName=ExplosivesNeeded
	DroppedGroupName=ExplosivesDropped
	OnGroundGroupName=ExplosivesOnGround
	EnemyDroppedGroupName=ExplosivesEnemyDropped
	EnemyHasGroupName=ExplosivesEnemyHas

	SetGroupName=ExplosivesSet
	DefuseGroupName=ExplosivesDefused
	NeedDefuseGroupName=ExplosivesNeedDefuse
	NeedSetGroupName=ExplosivesNeedSet
	EnemyDefusedGroupName=ExplosivesEnemyDefused
	EnemySetGroupName=ExplosivesEnemySet

	ExplodedOneGroupName=ExplodedOne
	ExplodedAllGroupName=ExplodedAll

	EnemyExplodedOneGroupName=EnemyExplodedOne
	EnemyExplodedAllGroupName=EnemyExplodedAll
}