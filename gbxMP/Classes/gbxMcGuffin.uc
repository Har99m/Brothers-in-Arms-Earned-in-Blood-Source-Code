// GEARBOX 2004-05-06 JWS created
//
// usage: an object the player must own in order to complete an objective
class gbxMcGuffin extends Powerups;

// properties
var()	Canvas.CanvasIcon	HUDIcon;	// HUD representation

// internal state
var gbxMcGuffinBeacon Beacon;

// battle dialogue
// these are the groupnames for battle dialogue that all mcguffins have
var Name VictoryGroupName;		// You win

var Name NeedGroupName;			// Need the McGuffin to win
var Name DroppedGroupName;		// Your team dropped the McGuffin
var Name OnGroundGroupName;		// The McGuffin is on the ground

var Name EnemyDroppedGroupName;	// The enemy drops the McGuffin
var Name EnemyHasGroupName;		// The enemy picks up the McGuffin

function PostBeginPlay()
{
	Log(self $ " gbxMcGuffin::PostBeginPlay() called, Owner = " $ Owner, 'JWS');

	Super.PostBeginPlay();
}

function Destroyed()
{
	Log(self $ " gbxMcGuffin::Destroyed() called, Owner = " $ Owner, 'JWS');

	Super.Destroyed();
}

// The player should be able to hold multiple copies of McGuffin objects
function bool HandlePickupQuery( Pickup Item )
{
	return false;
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

function DropFrom(vector StartLocation)
{
	local gbxMcGuffinVictoryCondition mcgvc;

	mcgvc = GetMcGuffinVictoryCondition();
	mcgvc.McGuffinDropped(Pawn(Owner));

	Super.DropFrom(StartLocation);
}

defaultproperties
{
    ItemName="The McGuffin"
    PickupClass=class'gbxMcGuffinPickup'
	//m_bItemBucket = 4
	InventoryGroup = 4
	bDropOnPawnDeath = true

	HUDIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=94,V=66,UL=34,VL=34,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=1.0,PivotV=1.0)
}