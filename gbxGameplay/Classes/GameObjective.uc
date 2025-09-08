class GameObjective extends NavigationPoint
	abstract;



var bool bDisabled;		// true when objective has been destroyed
var bool bFirstObjective; // First objective in list of objectives defended by same team
var() bool bTeamControlled;	// disabling changes the objectives team rather than removing it
var() bool bAccruePoints;	// controlling team accrues points
var bool bHasShootSpots;

var() byte DefenderTeamIndex;	// 0 = defended by team 0
var byte StartTeam;
var() byte DefensePriority;	// Higher priority defended/attacked first
var() int Score;			// score given to player that completes this objective
var() localized string ObjectiveName;
var() localized string DestructionMessage;
var() localized string LocationPrefix, LocationPostfix;
var() Name DefenseScriptTags;	// tags of scripts that are defense scripts

var GameObjective NextObjective;	// list of objectives defended by the same team
var ScriptedSequence DefenseScripts;
var AssaultPath AlternatePaths;
var() name AreaVolumeTag;
var Volume MyBaseVolume;
var() float BaseExitTime;		// how long it takes to get entirely away from the base
var() float BaseRadius;			// radius of base

var localized string ObjectiveStringPrefix, ObjectiveStringSuffix;

function float GetDifficulty()
{
	return 0;
}

function bool CanDoubleJump(Pawn Other)
{
	return true;
}

function PostBeginPlay()
{
	local GameObjective O, CurrentObjective;
	local AssaultPath A;

	Super.PostBeginPlay();

	StartTeam = DefenderTeamIndex;

	// add to objective list
	if ( bFirstObjective )
	{
		CurrentObjective = self;
		ForEach AllActors(class'GameObjective',O)
			if ( O != CurrentObjective )
			{
				CurrentObjective.NextObjective = O;
				O.bFirstObjective = false;
				CurrentObjective = O;
			}
	}

	// set up AssaultPaths
	ForEach AllActors(class'AssaultPath', A)
		if ( A.ObjectiveTag == Tag )
			A.AddTo(self);

	// find AreaVolume
	ForEach AllActors(class'Volume', MyBaseVolume, AreaVolumeTag)
		break;

	if ( (MyBaseVolume != None) && (MyBaseVolume.LocationName ~= "unspecified") )
		MyBaseVolume.LocationName = LocationPrefix@GetHumanReadableName()@LocationPostfix;

	if ( bAccruePoints )
		SetTimer(1.0,true);
}

function PlayAlarm();

function Timer()
{
	if ( DefenderTeamIndex < 2 )
	{
		WargameTeamGame(Level.Game).Teams[DefenderTeamIndex].Score += Score;
		Level.Game.TeamScoreEvent(DefenderTeamIndex,Score,"game_objective_score");
	}
}

simulated function string GetHumanReadableName()
{
	if ( Default.ObjectiveName != "" )
		return Default.ObjectiveName;

	return ObjectiveStringPrefix$class'TeamInfo'.Default.ColorNames[DefenderTeamIndex]$ObjectiveStringSuffix;
}

function int GetNumDefenders()
{
	return 0;
}

function DisableObjective(Pawn Instigator)
{
	if ( DestructionMessage != "" )
	{
		if ( DestructionMessage == Default.DestructionMessage )
			DestructionMessage = WargameTeamGame(Level.Game).Teams[DefenderTeamIndex].TeamName@DestructionMessage;
		Level.Game.Broadcast(self,DestructionMessage,'CriticalEvent');
	}
	if ( bTeamControlled )
		DefenderTeamIndex = Instigator.PlayerReplicationInfo.Team.TeamIndex;
	else
		bDisabled = true;

	TriggerEvent(Event, self, Instigator);
	if ( bAccruePoints )
		Level.Game.ScoreObjective(Instigator.PlayerReplicationInfo, 0);
	else
		Level.Game.ScoreObjective(Instigator.PlayerReplicationInfo, Score);

	WargameTeamGame(Level.Game).FindNewObjectives(self);
}

function bool BetterObjectiveThan(GameObjective Best, byte DesiredTeamNum, byte RequesterTeamNum)
{
	if ( bDisabled || (DefenderTeamIndex != DesiredTeamNum) )
		return false;
	if ( (Best == None) || (Best.DefensePriority < DefensePriority) )
		return true;
	return false;
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	Super.Reset();
	bDisabled = false;
	DefenderTeamIndex = StartTeam;
}

defaultproperties
{
	ObjectiveStringPrefix=""
	ObjectiveStringSuffix=" Team Base"
	BaseExitTime=+8.0
	BaseRadius=+2000.0
	bReplicateMovement=false
	bOnlyDirtyReplication=true
	bMustBeReachable=true
	DestructionMessage="Objective Disabled!"
	bFirstObjective=true
	ObjectiveName=""
	LocationPrefix="Near"
	LocationPostfix=""
}
