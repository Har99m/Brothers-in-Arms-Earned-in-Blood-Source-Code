// GEARBOX 2004-05-25 JWS created
//
// usage: the place that the player will take the McGuffin
class gbxMcGuffinTrigger extends gbxTrigger
	placeable;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

// properties
var() int McGuffinCount;		// the number of McGuffins needed to win
var() bool AllowUSVictory;		// allow US players to achieve victory by carrying the McGuffin into this trigger
var() bool AllowGermanVictory;	// allow German players to achieve victory by carrying the McGuffin into this trigger
var() ETeamIdentifier	DefendingTeam;	// the team that is defending an object or area
var() Name DestinationBeacon;	// The tag name of the destination beacon for this trigger

// internal state
var gbxMcGuffinVictoryCondition VictoryCondition;
var gbxMcGuffinDestinationBeacon Beacon;
var bool bActive;
var() bool bHideObjectiveIcon;	// if true, the base VC class will only draw grime graphics and derived class will be responsible for drawing icon.
								

var	bool bSameHUDIcon;			// if true, then reference the defending icon for both attack/defend
var Canvas.CanvasIcon DefendingIcon;
var Canvas.CanvasIcon AttackingIcon;


replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		bActive, bHideObjectiveIcon;

	reliable if (bNetInitial && Role == ROLE_Authority)
		DefendingIcon, AttackingIcon, DefendingTeam, bSameHUDIcon, Beacon, AllowUSVictory, AllowGermanVictory;
}

function PostBeginPlay()
{
	foreach DynamicActors(class'gbxMcGuffinVictoryCondition', VictoryCondition)
	{
		if (VictoryCondition.McGuffinTag == Tag)
		{
			break;
		}
		else
		{
			VictoryCondition = None;
		}
	}

	assert(VictoryCondition != None);

	foreach DynamicActors(class'gbxMcGuffinDestinationBeacon', Beacon, DestinationBeacon)
	{
		break;
	}

	// Setup HUD objective icons
	DefendingIcon = class'gbxMcGuffinObjectiveIcon'.default.DefendIcon;
	AttackingIcon = class'gbxMcGuffinObjectiveIcon'.default.AttackIcon;

	assert(Beacon != None);
}

function TriggerEvent( Name EventName, Actor Other, Pawn EventInstigator )
{
	Super.TriggerEvent(EventName, Other, EventInstigator);

	BroadcastLocalizedMessage(class'gbxMcGuffinTriggerMessage', 0, EventInstigator.Controller.PlayerReplicationInfo, None, Beacon);
}

function bool IsRelevant(actor Other)
{
	local bool victoryAchieved;
	local String reason;
	local Pawn p;

	victoryAchieved = false;
	p = Pawn(other);

	if (Super.IsRelevant(Other) && p != None)
	{
		Log(self $ " gbxMcGuffinTrigger::Trigger() touched by " $ p $ " on team " $ p.PawnTeam $ ", checking for victory", 'JWS');

		if ((p.PawnTeam == TEAM_US && AllowUSVictory) ||
			(p.PawnTeam == TEAM_German && AllowGermanVictory))
		{
			victoryAchieved = CheckForVictory(p, reason);
		}
		else
		{
			victoryAchieved = false;
			reason = "WrongTeam";
		}

		if (!victoryAchieved)
		{
			DenyVictory(Pawn(Other), reason);
		}
	}

	return victoryAchieved;
}

// determines if the pawn has enough McGuffins
function bool CheckForVictory(Pawn p, out String reason)
{
	local bool victoryAchieved;
	local int count;

	count = class'gbxMcGuffinVictoryCondition'.Static.CountMcGuffinsInInventory(p, Tag);

	if (count >= McGuffinCount)
	{
		Log(self $ " gbxMcGuffinTrigger::CheckForVictory() saw count=" $ count $ " >= McGuffinCount=" $ McGuffinCount $ ", victory!!", 'JWS');

		victoryAchieved = true;
	}
	else
	{
		Log(self $ " gbxMcGuffinTrigger::CheckForVictory() saw count=" $ count $ " < McGuffinCount=" $ McGuffinCount $ ", NO VICTORY!!", 'JWS');

		victoryAchieved = false;
		reason = "NotEnoughMcGuffins";
	}

	return victoryAchieved;
}

function DenyVictory(Pawn p, String reason)
{
	local PlayerController pc;

	Log(self $ " gbxMcGuffinTrigger::DenyVictory(p=" $ p $ ", reason=" $ reason $ ")", 'JWS');

	if (gbxPlayerPawn(p) != None)
	{
		pc = PlayerController(p.Controller);

		if (reason == "WrongTeam")
		{
			// Removed because we decided this message is not useful. 2004-09-28 JWS
			//pc.ReceiveLocalizedMessage(class'gbxMcGuffinTriggerMessage', 4, p.Controller.PlayerReplicationInfo, None, Beacon);
		}
		else if (reason == "NotEnoughMcGuffins")
		{
			pc.ReceiveLocalizedMessage(class'gbxMcGuffinObjectMessage', 7, p.Controller.PlayerReplicationInfo, None, VictoryCondition.McGuffinClass);

			// TODO: Battle Dialog
			VictoryCondition.EmitBattleDialogToUnits(p, VictoryCondition.McGuffinClass.default.NeedGroupName, '', '');
		}
		else // catch-all
		{
		}
	}
}

defaultproperties
{
	Tag = McGuffin
	Event = McGuffinVC
	McGuffinCount = 1
	TriggerType = TT_HumanPlayerProximity

	DefendingTeam = TEAM_German
	bSameHUDIcon = false
	bActive = true
	bHideObjectiveIcon = false

	bAlwaysRelevant = true
	Role = ROLE_Authority
	RemoteRole = ROLE_DumbProxy
	bOnlyDirtyReplication = true
	bSkipActorPropertyReplication = true
}
