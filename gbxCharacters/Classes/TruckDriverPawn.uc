//=============================================================================
// TruckDriverPawn:  Pawn that drives the Opel Blitz Truck
//=============================================================================
class TruckDriverPawn extends gbxPawn;


defaultproperties
{
	CollisionRadius=1.0
	CollisionHeight=1.0

	bBlockActors=false
	bBlockPlayers=false
	bCollideActors=false
	bCollideSkeletalMesh=false
	bCollideWorld=false
	bCollideWhenPlacing=false

	Physics=PHYS_None
	Health=100

	VoiceTypeName="gbxCharacters.VoiceTypeDefault"

	bPawnBlinks=false
	bExcludeFromOracleCam=true
	bUsesHoldRifleAnim=false
}
