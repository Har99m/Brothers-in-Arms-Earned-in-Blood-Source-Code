// the place that the player will take the explosive McGuffin
class gbxMcGuffinExplosiveTrigger extends gbxMcGuffinTrigger
	placeable;

enum EMcGuffinExplosiveObjectiveType
{
	Objective_Destroy_Artillery,
	Objective_Destroy_Bridge,
	Objective_Destroy_Vehicle
};

// properties
var() bool		bDisabled;
var() name		m_szUseTarget;		// This it the gbxMPGammonBomb that will be used when a player "uses" this trigger
var() name		MPTag;				// Since Actor.Tag isn't replicated, this is the name of trigger used by gbxMcGuffinExplosiveVictoryCondition
var() float		UseAngleCos;		// Defines the cosine of the angle at which the player must look at the bomb in order to use it

// HUD related
var() EMcGuffinExplosiveObjectiveType ObjectiveTypeIcon;

// internal state
var gbxMPGammonBomb	Explosive;				// the gammon bomb this trigger uses
var bool			bExplosivePlanted;		// true if the correct team has planted the explosive
var bool			bExplosiveDisarmed;		// true if the defending team has paused the explosive timer

// network replication
replication
{
	reliable if ( Role == ROLE_Authority )
		Explosive, bExplosivePlanted, bExplosiveDisarmed;

	reliable if ( bNetInitial && Role == ROLE_Authority )
		ObjectiveTypeIcon;
}

simulated function PostNetBeginPlay()
{
	Log( self$ " ObjectiveTypeIcon = " $ObjectiveTypeIcon, 'PSV');
	
	// Setup HUD objective icons
	switch( ObjectiveTypeIcon )
	{
		case Objective_Destroy_Artillery:
			DefendingIcon = class'gbxMcGuffinArtilleryObjectiveIcon'.default.DefendIcon;
			AttackingIcon = class'gbxMcGuffinArtilleryObjectiveIcon'.default.AttackIcon;
			break;
		case Objective_Destroy_Bridge:
			DefendingIcon = class'gbxMcGuffinBridgeObjectiveIcon'.default.DefendIcon;
			AttackingIcon = class'gbxMcGuffinBridgeObjectiveIcon'.default.AttackIcon;
			break;
		case Objective_Destroy_Vehicle:
			DefendingIcon = class'gbxMcGuffinVehicleObjectiveIcon'.default.DefendIcon;
			AttackingIcon = class'gbxMcGuffinVehicleObjectiveIcon'.default.AttackIcon;
			break;
		default:
			DefendingIcon = class'gbxMcGuffinArtilleryObjectiveIcon'.default.DefendIcon;
			AttackingIcon = class'gbxMcGuffinArtilleryObjectiveIcon'.default.AttackIcon;
	}
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Link up reference to gammon bomb
	foreach DynamicActors( class'gbxMPGammonBomb', Explosive, m_szUseTarget )
	{
		// Set TriggerToNotify to be used later when explosive communicates back to this trigger
		Explosive.TriggerToNotify = self;
		break;
	}
		
	assert(Explosive != None);
}

// Display context use message depending on the player's team and current status of the bomb
function Touch( Actor Other )
{
	local Pawn TouchedBy;
	
	TouchedBy = Pawn( Other );

	//log(self$".Touch( "$Other$" ) - "$TouchedBy, 'MP');

	if( !bDisabled &&
		Other.Instigator != None &&
		Explosive != None &&
		TouchedBy != None &&
		TouchedBy.IsHumanControlled() &&
		!TouchedBy.IsDead() )
	{
		WargamePlayerController(TouchedBy.Controller).SetRelevantMPExplosive(Explosive);
	}
}

function UnTouch( Actor Other )
{
	local Pawn TouchedBy;
	
	TouchedBy = Pawn( Other );

	//log(self$".UnTouch( "$Other$" ) - "$TouchedBy, 'MP');

	if( !bDisabled &&
		Other.Instigator != None &&
		Explosive != None &&
		TouchedBy != None &&
		TouchedBy.IsHumanControlled() )
	{
		WargamePlayerController(TouchedBy.Controller).SetRelevantMPExplosive(None);
	}

}


event bool UsedBy( Pawn User )
{
	//Log( self$ " gbxMcGuffinExplosiveTrigger::UsedBy() User: " $User$ " Explosive: " $Explosive, 'MP');

	if (bDisabled)
	{
		return false;
	}

	if ( Level.Game.GameReplicationInfo.GameType != GT_SKIRMISH )
	{
	// Make sure user is looking at target.
	if (Explosive != None)
	{
		if (User.IsPawnLookingAtActor(Explosive, UseAngleCos) == false)  // about 60 degrees from straight ahead
		{
			//Log( self$ " gbxMcGuffinExplosiveTrigger::UsedBy() Not facing the bomb yo!", 'MP');
			return false;
		}
	}
	}

	// CheckRelevant decides what action will modify the bomb's state, if any. 
	if ( CheckRelevant( User ) )
	{
		TriggerEvent(Event, self, User);

		WargamePlayerController(User.Controller).MPExplosiveUsed();

		return true;
	}
	else
	{
		return false;
	}
}


function TriggerEvent( Name EventName, Actor Other, Pawn EventInstigator )
{
	//Log( self$ " gbxMcGuffinExplosiveTrigger::TriggerEvent() EventName: " $EventName$ " Other: " $Other$ " Instigator: " $EventInstigator, 'MP');
	
	Super(gbxTrigger).TriggerEvent(EventName, Other, EventInstigator);
}

function bool CheckRelevant(actor Other)
{
	local bool victoryAchieved;
	local String reason;
	local Pawn p;

	victoryAchieved = false;
	p = Pawn(other);

	// TODO: remove redundant functionality inherited from parent class
	if (Super(gbxTrigger).IsRelevant(Other) && p != None && !p.IsDead() )
	{
		//Log(self $ " gbxMcGuffinExplosiveTrigger::Trigger() touched by " $ p $ " on team " $ p.PawnTeam $ ", checking for victory", 'MP');

		if ((p.PawnTeam == TEAM_US && AllowUSVictory) ||
			(p.PawnTeam == TEAM_German && AllowGermanVictory))
		{
			victoryAchieved = CheckForVictory(p, reason);
			if ( !victoryAchieved )
				DenyVictory(Pawn(Other), reason);
		}
		else
		{
			victoryAchieved = CheckForDisarm(p, reason);
			if ( !victoryAchieved )
				DenyDisarm(Pawn(Other), reason);
		}
	}

	//Log(self $ " gbxMcGuffinExplosiveTrigger::Trigger() victoryAchieved: " $victoryAchieved, 'PSV');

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
		//Log(self $ " gbxMcGuffinExplosiveTrigger::CheckForVictory() saw count=" $ count $ " >= McGuffinCount=" $ McGuffinCount $ ", victory!!", 'PSV');

		// We have enough McGuffins, but has explosive already been planted?
		if ( !bExplosivePlanted )
		{
			// Plant teh explosive
			//( self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() Planted teh bomb!", 'PSV');
			Explosive.Plant( p );	
			victoryAchieved = true;

			//log( self$ " CheckForVictory() bExplosivePlanted == true!  Level.Game.GameReplicationInfo.GameType: "$Level.Game.GameReplicationInfo.GameType, 'MP' );

			// Skirmish mode wants this to be false so that the background grime and timer will draw
			if ( Level.Game.GameReplicationInfo.GameType != GT_SKIRMISH )
			bHideObjectiveIcon = true;
			else
				bHideObjectiveIcon = false;

			BroadcastLocalizedMessage(class'gbxMcGuffinTriggerMessage', 1, p.Controller.PlayerReplicationInfo, None, Beacon);

			BombSet(p);
		}
		else if ( bExplosiveDisarmed )
		{
			// Rearm explosive
			//( self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() Rearmed teh bomb!", 'PSV');
			Explosive.ReactivateBomb( p );
			victoryAchieved = true;
			BroadcastLocalizedMessage(class'gbxMcGuffinTriggerMessage', 7, p.Controller.PlayerReplicationInfo, None, Beacon);

			BombSet(p);
		}
		else
		{
			// Figure out why you can't do either
			victoryAchieved = false;
			if ( bExplosivePlanted )
			{
				//Log( self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() Bomb already planted!", 'PSV');
				reason = "ExplosiveAlreadyPlanted";
			}
			else if ( !bExplosiveDisarmed )
			{
				//Log( self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() Explosived not paused!", 'PSV');
				reason = "ExplosiveNotPaused";
			}
		}
	}
	else 
	{
		//Log(self $ " gbxMcGuffinExplosiveTrigger::CheckForVictory() saw count=" $ count $ " < McGuffinCount=" $ McGuffinCount $ ", NO VICTORY!!", 'PSV');

		// Check for rearming of explosive
		if ( !bExplosivePlanted )
		{
			// cant plant explosive
			//Log(self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() Can't plant explosive " $reason, 'PSV');
			victoryAchieved = false;
			reason = "NotEnoughMcGuffins";	
		}
		else if ( bExplosiveDisarmed )
		{
			// rearm explosive
			//Log(self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() Rearmed explosive " $reason, 'PSV');
			Explosive.ReactivateBomb( p );
			victoryAchieved = true;
			BroadcastLocalizedMessage(class'gbxMcGuffinTriggerMessage', 7, p.Controller.PlayerReplicationInfo, None, Beacon);

			BombSet(p);
		}
		else
		{
			// Figure out why you can't do either
			victoryAchieved = false;
			if ( bExplosivePlanted )
			{
				//Log(self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() " $reason, 'PSV');
				reason = "ExplosiveAlreadyPlanted";
			}
			else if ( !bExplosiveDisarmed )
			{
				//Log(self$ " gbxMcGuffinExplosiveTrigger::CheckForVictory() " $reason, 'PSV');
				reason = "ExplosiveNotPaused";
			}
		}
	}

	return victoryAchieved;
}

function DenyVictory(Pawn p, String reason)
{
	local PlayerController pc;

	//Log(self $ " gbxMcGuffinExplosiveTrigger::DenyVictory(p=" $ p $ ", reason=" $ reason $ ")", 'PSV');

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
		}
		else // catch-all
		{
		}
	}
}

function bool CheckForDisarm(Pawn p, out String reason)
{
	local bool disarmAchieved;

	//Log( self$ " gbxMcGuffinExplosiveTrigger::CheckForDisarm() p: " $p, 'PSV');

	if ( !bExplosivePlanted )
	{
		disarmAchieved = false;
		reason = "ExplosiveNotPlantedYet";
	}
	else
	{
		if ( bExplosiveDisarmed ) 
		{
			disarmAchieved = false;
			reason = "ExplosiveAlreadyDisarmed";
		}
		else
		{
			Explosive.DeactivateBomb( p );
			disarmAchieved = true;
			BroadcastLocalizedMessage(class'gbxMcGuffinTriggerMessage', 2, p.Controller.PlayerReplicationInfo, None, Beacon);

			BombDefused(p);
		}
	}
	
	//Log( self$ " gbxMcGuffinExplosiveTrigger::CheckForDisarm() bExplosivePlanted: " $bExplosivePlanted$ " bExplosiveDisarmed: " $bExplosiveDisarmed$ " disarmAchieved: " $disarmAchieved, 'PSV');

	return disarmAchieved;
}

function DenyDisarm(Pawn p, String reason)
{
	// I deleted all the code in this function in response to Bug 2659. These messages are not useful. 2004-11-03 JWS
}

function BombSet(Pawn p)
{
	gbxMcGuffinExplosiveVictoryCondition(VictoryCondition).ExplosivesSet(p);
}

function BombDefused(Pawn p)
{
	gbxMcGuffinExplosiveVictoryCondition(VictoryCondition).ExplosivesDefused(p);
}

function BombExploded(PlayerController BombingPlayer)
{
	// Once the explosive has detonated, this trigger is no longer an objective.
	bActive = false;

	bDisabled = true;

	BroadcastLocalizedMessage(class'gbxMcGuffinTriggerMessage', 3, BombingPlayer.PlayerReplicationInfo, None, Beacon);

	//set the unit back to a combat state
	gbxMcGuffinExplosiveVictoryCondition(VictoryCondition).ExplosivesExploded(BombingPlayer);
	gbxPawn(BombingPlayer.Pawn).MyUnit.MyUnitController.TNTResumeCombat();
}


defaultproperties
{
	Texture=Texture'Engine.S_TriggerContextUse'

	bExplosivePlanted = false
	bExplosiveDisarmed = false
	bDisabled = false
	UseAngleCos=0.65f // corresponds to about 50deg on either side of straight ahead

	ObjectiveTypeIcon = Objective_Destroy_Artillery
	bSameHUDIcon = true
}


