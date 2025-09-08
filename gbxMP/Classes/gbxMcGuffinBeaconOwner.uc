// GEARBOX 2004-05-31 JWS created
//
// factored out the location of the beacon owner into its own object so that we can control its properties independent of the beacon
class gbxMcGuffinBeaconOwner extends Actor
	notplaceable
	native;

// indicates how the beacon is currently owned
var enum BeaconOwnerType
{
	BOT_Location,
	BOT_Pickup,
	BOT_Player
} OwnerType;

// Location property indicates the location of the player, pickup, or location that currently has the beacon

var Actor OwnerActor;

replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		OwnerType, OwnerActor;
}

function Tick(float Delta)
{
	if (OwnerActor != None)
	{
		SetLocation(OwnerActor.Location);
	}
}

function SetBeaconOwner(BeaconOwnerType type, Actor newOwner)
{
	OwnerType = type;
	OwnerActor = newOwner;

	Log(self $ " gbxMcGuffinBeaconOwner::SetBeaconOwner() type = " $ type $ " OwnerActor = " $ OwnerActor, 'JWS');
}

defaultproperties
{
	bHidden = true
	RemoteRole = ROLE_DumbProxy

	// critical; these 2 properties ensure the client will always know where the owner is
	bAlwaysRelevant = true
	bReplicateMovement = true
}