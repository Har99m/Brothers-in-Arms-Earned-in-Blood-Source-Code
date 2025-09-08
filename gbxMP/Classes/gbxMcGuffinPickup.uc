// GEARBOX 2004-05-06 JWS created
//
// usage: the pickup for the McGuffin
class gbxMcGuffinPickup extends Pickup
	notplaceable;

// properties
var float RealCollisionRadius;

// internal state
var gbxMcGuffinBeacon Beacon;
var bool FoundWhenPickedUp;

simulated function PostBeginPlay()
{
	Log(self $ " gbxMcGuffinPickup::PostBeginPlay() called", 'JWS');

	Super.PostBeginPlay();

	SetStaticMesh(StaticMesh(DynamicLoadObject("s_gib.us_paratrooper.us_paratrooper_calf", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

function Destroyed()
{
	Log(self $ " gbxMcGuffinPickup::Destroyed() called", 'JWS');

	Super.Destroyed();
}

function gbxMcGuffinVictoryCondition GetMcGuffinVictoryCondition()
{
	local gbxMcGuffinVictoryCondition mcgvc;

	foreach DynamicActors(class'gbxMcGuffinVictoryCondition', mcgvc)
	{
		if (mcgvc.McGuffinTag == Tag)
		{
			break;
		}
	}

	return mcgvc;
}

simulated event FellOutOfWorld(eKillZType KillType)
{
	Log(self $ " gbxMcGuffinPickup::FellOutOfWorld() KillType=" $ KillType $ " Location=" $ Location, 'JWS');
}

function SetFoundWhenPickedUp(bool b)
{
	Log(self $ " gbxMcGuffinPickup::SetFoundWhenPickedUp(" $ b $ ") called", 'JWS');
	FoundWhenPickedUp = b;
	bDisplayPickupMessage = !FoundWhenPickedUp;
}

// these 2 functions ensure that the McGuffin and its pickup retain the tag in order to find the controller
function InitDroppedPickupFor(Inventory Inv)
{
	local gbxMcGuffin mcg;

	Super.InitDroppedPickupFor(Inv);

	Tag = Inv.Tag;
	mcg = gbxMcGuffin(Inv);
	Beacon =  mcg.Beacon;
	Beacon.AssignToPickup(self);

	// can't do the McGuffinVictoryCondition.McGuffinDropped() call here because by now Inv.Owner and Inv.Instigator are == None. Instead, do it in gbxMcGuffin.DropFrom().
	log(self $ " gbxMcGuffinPickup::InitDroppedPickupFor() spawning McGuffin pickup Tag = " $ Tag, 'JWS');
}

function Inventory SpawnCopy(Pawn Other)
{
	local Inventory Copy;
	local gbxMcGuffin mcg;
	local gbxMcGuffinVictoryCondition mcgvc;

	Copy = Super.SpawnCopy(Other);
	Copy.Tag = Tag;
	mcg = gbxMcGuffin(Copy);
	mcg.Beacon = Beacon;
	Beacon.Team = Other.PawnTeam;   // when the McGuffin is picked up, it changes teams. when it is dropped, it still belongs to the team that last had it.
	Beacon.AssignToPlayerPawn(gbxPlayerPawn(Other));

	log(self $ " gbxMcGuffinPickup::SpawnCopy() spawning McGuffin " $ Copy $ " Tag = " $ Tag, 'JWS');

	mcgvc = GetMcGuffinVictoryCondition();
	mcgVc.McGuffinPickedUp(Other);
	
	// Check to see if this pickup represents the McGuffin being found; this only happens the first time it is picked up, since gbxMcGuffinLocation knows of the find
	if (FoundWhenPickedUp)
	{
		Log(self $ " gbxMcGuffinPickup::SpawnCopy() McGuffin found, notifying VC", 'JWS');
		mcgvc.McGuffinFound(Other);
	}

	return Copy;
}

// This strange pattern accounts for the somewhat unintuitive inheritance rules for derived states and derived classes.
// For more information see https://udn.epicgames.com/lists/showpost.php?list=unprog&id=22259	2004-09-03 JWS
function bool TheRealValidTouch( actor Other )
{
	local bool result;
	local gbxPawn gbxp;
	local gbxMcGuffinVictoryCondition mcgvc;
	local BlockingVolumeTeamSpecific v;

	result = true;
	gbxp = gbxPawn(Other);
	mcgvc = GetMcGuffinVictoryCondition();

	if (gbxp != None && mcgvc != None)
	{
		result = result && mcgvc.AllowPawnToPickupMcGuffin(gbxp);

		v = gbxp.IsTouchingTeamBlockingVolume();

		// Disallow pickups if the player is touching a team blocking volume to prevent players from hiding with the mcguffin
		if (v != None && v.bBlockPlayersSpecial)
		{
			result = false;
		}
	}
	else
	{
		result = false;
	}

	return result;
}

event Landed(vector HitLocation, Vector HitNormal)
{
	Super.Landed(HitLocation, HitNormal);

	SetCollisionSize(RealCollisionRadius, CollisionHeight);
}

auto state Pickup
{
	function bool ValidTouch( actor Other )
	{
		return TheRealValidTouch(Other) && Super.ValidTouch(other);
	}
}

state FallingPickup
{
	function bool ValidTouch( actor Other )
	{
		return TheRealValidTouch(Other) && Super.ValidTouch(other);
	}
}

State FadeOut
{
	function bool ValidTouch( actor Other )
	{
		return TheRealValidTouch(Other) && Super.ValidTouch(other);
	}

	// ignore the bs behavior most pickups have...
	function BeginState()
	{
		Log(self $ " gbxMcGuffinPickup::BeginState for state FadeOut setting state to Pickup", 'JWS');
		GotoState('Pickup');
	}
}

defaultproperties
{
	FoundWhenPickedUp=false
	RealCollisionRadius = 128.0f
	CollisionRadius = 15.0f
	CollisionHeight = 8.0f

	Physics=PHYS_Falling
	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
	InventoryType=class'gbxMcGuffin'
    MessageClass=class'PickupMessagePlus'
	PickupMessage="You got The McGuffin."
    //PickupForce="PickupUSM1_"  // jdf // what is this??? 2004-05-07 JWS

	MaxDesireability=0 // AI guys should never pickup McGuffins
//	StaticMesh=StaticMesh's_gib.us_paratrooper.us_paratrooper_calf'
//  DrawType=DT_StaticMesh
	DrawScale3D = (X=4.0,Y=2.0,Z=1.0)
    bAcceptsProjectors=false // what is this??? 2004-05-07
}