//=============================================================================
// Object to facilitate storing a list with active objective information
//
// << GBX/PAD:created -- entire file
//
//=============================================================================

class ObjectiveList extends Info
	placeable;



var()	export	editinline	array<ObjectiveInfo>	Objectives;		// A list of objective info structures.
var()	name										m_szSuccess;	// A tag for actors to trigger when all objectives are successful
var()	name										m_szFailure;	// A tag for actors to trigger when a critical objective fails.

// GBX:PAD: Well, it turns out that objects don't quite get their localized strings properly from the map file.
// Instead they get them from the code package .int file.  So, in order to localize these objective strings, I'm
// going to manually take care of this.
simulated function PostLoadGame()
{
	local int i;
	
	Super.PostLoadGame();
	
	for (i = 0; i < Objectives.Length; i++)
	{
		if (Level.LocalizationFileName == "")
		{
			Objectives[i].m_szShortDesc = Localize( ""$Objectives[i].Name , "m_szShortDesc", Level.GetLevelFileName() );
			Objectives[i].m_szLongDesc = Localize( ""$Objectives[i].Name , "m_szLongDesc", Level.GetLevelFileName() );
		}
		else
		{
			Objectives[i].m_szShortDesc = Localize( ""$Objectives[i].Name , "m_szShortDesc", Level.LocalizationFileName );
			Objectives[i].m_szLongDesc = Localize( ""$Objectives[i].Name , "m_szLongDesc", Level.LocalizationFileName );
		}
	}
}

simulated function SetStatus( int nIdx, EObjectiveComplete eComplete, Controller C )
{
	if (Objectives[ nIdx ].m_eComplete != eComplete)
	{
		Objectives[ nIdx ].m_eComplete = eComplete;

		switch (eComplete)
		{
			case OI_Active:
				if ((C.Pawn == None) || (C.Pawn.Health > 0))
				{
					C.TriggerEvent(Objectives[ nIdx ].m_szActivateEvent, self, C.Pawn);
				}
				break;
			case OI_Complete:
				if ((C.Pawn == None) || (C.Pawn.Health > 0))
				{
					C.TriggerEvent(Objectives[ nIdx ].m_szCompleteEvent, self, C.Pawn);
				}
				break;
			case OI_Failed:
				C.TriggerEvent(Objectives[ nIdx ].m_szFailedEvent, self, C.Pawn);
				break;
		}
	}
}

simulated function TestStatus(Controller C)
{
	local	int		i;
	local	bool	fSuccess;
	local	bool    fFailure;

	fSuccess = true;
	fFailure = false;

	for( i = 0; i < Objectives.Length; i++ )
	{
		if (Objectives[i] != None)
		{
			if ((Objectives[i].m_eComplete != OI_Complete) && Objectives[i].m_fPrimary)
				fSuccess = false;
			if ((Objectives[i].m_eComplete == OI_Failed) && Objectives[i].m_fCritical)
				fFailure = true;
		}
	}

	if (fSuccess && !fFailure)
	{
		C.TriggerEvent(m_szSuccess, self, C.Pawn);
	}

	if (fFailure)
	{
		C.TriggerEvent(m_szFailure, self, C.Pawn);
	}
}

static function ClientReceiveObjective(
	PlayerController P,
	Name szObjectiveTag,
	EObjectiveComplete nStatus,
	int nObjectiveIdx,
	bool bDisplayMessage,
	float flLifeTime,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2
	)
{
	local	ObjectiveList	anObjectiveList;
	local	gbxHUD			myHud;
	
	myHUD = gbxHUD(P.MyHud);
	
	if (nObjectiveIdx == -1)
	{
		myHud.ClearObjectiveOverlay();
	}
	else
	{
		foreach P.AllActors( class'ObjectiveList', anObjectiveList, szObjectiveTag )
		{
			if( anObjectiveList.Objectives[ nObjectiveIdx ] != None)
			{
				if (anObjectiveList.Objectives[ nObjectiveIdx ].m_eComplete != nStatus)
				{
					anObjectiveList.SetStatus( nObjectiveIdx, nStatus, P );
				}
				
				if (bDisplayMessage)
				{
					myHud.SetObjectiveString( anObjectiveList.Objectives[ nObjectiveIdx ].m_szShortDesc, anObjectiveList.Objectives[ nObjectiveIdx ].m_eComplete, flLifeTime, anObjectiveList.Objectives[ nObjectiveIdx ].m_fPrimary, false );
				}
			}
		}
	}
}

defaultproperties
{
	RemoteRole=ROLE_AutonomousProxy
	bStatic=True
	bHidden=True
	Texture=Texture'Engine.S_Keypoint'
}
