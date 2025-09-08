class MultiplayerUnit extends Unit
	placeable
	native;

var () ETeamMemberID TeamMemberID;

var bool shouldTryToJoinSuperUnit;
var	name mpSuperUnitName;

var() ETeamIdentifier Team;

var UnitReplicationInfo UnitReplicationInfo;

replication
{
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        Team;
}

simulated function bool SameTeamAsUnit(Unit aUnit)
{
	local MultiplayerUnit mpUnit; // this is pretty hacky
	mpUnit = MultiplayerUnit(aUnit);

	if (mpUnit != None && Team == mpUnit.Team)
	{
		return true;
	}
	else
	{
		return false;
	}
}

function PostBeginPlay()
{
	mpSuperUnitName = SuperUnitName;
	shouldTryToJoinSuperUnit = true;
	
	SuperUnitName = 'None';	
	
	Super.PostBeginPlay();
}

function AddMember( gbxPawn newMember )
{
	local IGbxPawnList PawnList;
	
	if ((shouldTryToJoinSuperUnit == true) && (SuperUnit == None))
	{
		if( mpSuperUnitName != 'None' )
		{
			// Find the SuperUnit.
			foreach DynamicActors( class'Unit', SuperUnit, mpSuperUnitName )
			{
				break;
			}

			if( SuperUnit != None )
			{
				SuperUnit.AddSubUnit( self );

				if( bFallInOnStartup )
					AttachToSuperUnit();
			}
		}
	}

	PawnList = Level.GetPawnList();
			
	gbxPawnList(PawnList).UnRegisterGbxPawn( newMember );
	Super.AddMember( newMember );
	gbxPawnList(PawnList).RegisterGbxPawnByTeam( newMember, Team );

	CreateUnitReplicationInfoIfNeeded();
}

function bool AllowPawnToJoin(Pawn pawn)
{
	local bool rslt;
	local PlayerReplicationInfo pri;
	
	log(self $ " MultiplayerUnit::AllowPawnToJoin(): pawn = " $ pawn, 'MP');
	
	rslt = false;
	
	if (pawn.Controller != None)
	{
		pri = pawn.Controller.PlayerReplicationInfo;
		if ((pri != None) && (pri.Team != None))
		{
			log(self $ " MultiplayerUnit::AllowPawnToJoin(): Team = " $ Team $ ", TeamMemberID = " $ TeamMemberID, 'MP');
			log(self $ " MultiplayerUnit::AllowPawnToJoin(): pri.Team.TeamIndex = " $ pri.Team.TeamIndex $ ", pri.TeamID = " $ pri.TeamID, 'MP');
			
			if ((pri.Team.TeamIndex == Team) && (pri.TeamID == TeamMemberID))
			{
				rslt = true;
			}
		}
	}
	
	log(self $ " MultiplayerUnit::AllowPawnToJoin(): rslt = " $ rslt, 'MP');

	return rslt;
}

private function CreateUnitReplicationInfoIfNeeded()
{
	if (UnitReplicationInfo == None && SuperUnit != None)
	{
		UnitReplicationInfo = Spawn(class'UnitReplicationInfo', Self,,vect(0,0,0),rot(0,0,0));

		UnitReplicationInfo.Type = UnitType;
		UnitReplicationInfo.Team = SuperUnit.Leader.Controller.PlayerReplicationInfo.Team;
		UnitReplicationInfo.TeamID = SuperUnit.Leader.Controller.PlayerReplicationInfo.TeamID;

		Log(self $ " created URI " $ UnitReplicationInfo $ " from SuperUnit Leader " $ SuperUnit.Leader $ " Team " $ UnitReplicationInfo.Team $ " TeamID " $ UnitReplicationInfo.TeamID, 'JWS');
	}
}

simulated function UnitReplicationInfo GetUnitReplicationInfo()
{
	return UnitReplicationInfo;
}

function SpeakAbout(Name SpeechGroupName)
{
	local int i;

	for( i = 0; i < NumMembers; ++i )
	{
		if (!Members[i].IsHumanControlled())
		{
			Log(self $ " SpeakAbout(" $ SpeechGroupName $ ") telling speech manager to have " $ Members[i] $ " speak", 'MPBattleDialogue');

			Level.TheAISpeechManager.PlaySpeech(
				Members[i],	
				SuperUnit.Leader,
				SpeechGroupName, 
				,
				, 
				1.0,	
				, 
				3.0, 
				2.0
			);
		}
	}
}

simulated function String GetHumanReadableName()
{
	if ((SuperUnit == None) && Leader.PlayerReplicationInfo.IsA('TeamPlayerReplicationInfo'))
		return Leader.PlayerReplicationInfo.GetHumanReadableName();
	else if ((SuperUnit == None) && Leader.IsHumanControlled())
		return Leader.GetHumanReadableName();
	else
		return class'UnitTypeInfo'.Static.GetUnitTitle( Title );	
}

defaultproperties
{
	Team = TEAM_US
	BaseSkillLevel = SKILL_Veteran
	
	shouldTryToJoinSuperUnit = false
	mpSuperUnitName = 'None'

	myInspectorClass=class'gbxInspectorUnitMP'

	MyInWorldIconClass="gbxBase.InWorldUnitIcon"
}
