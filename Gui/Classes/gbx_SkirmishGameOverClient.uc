class gbx_SkirmishGameOverClient extends gbx_SkirmishGameOver;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	hBtnA.Hide();
}

function BuildPlayerList()
{
	local array<PlayerReplicationInfo> pList;

	GetPlayerList(PlayerOwner(), pList, true);
	Players[0] = pList[0];
	Players[1] = PlayerOwner().PlayerReplicationInfo;
}

function int GetBestTimeRemaining()
{
	local int waves;
	local float bestTime1;

	if (SkirmishGetMapStats(class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), waves, bestTime1))
	{
		if (DidPlayersWin())
			bestTime1 = Max(bestTime1,GetTimeScore());

		return bestTime1;
	}

	return Super.GetBestTimeRemaining();
}

function bool NeedSavePlayerScores()
{
	if (PlayerOwner().PlayerReplicationInfo.bIsSpectator || PlayerOwner().PlayerReplicationInfo.bWaitingPlayer || PlayerOwner().PlayerReplicationInfo.bOnlySpectator)
	{
		GUILog("NeedSavePlayerScores ignoring spectator"); 
		return false;
	}

	return Super.NeedSavePlayerScores();
}

// =======================================================================================================================================================
// State management
// =======================================================================================================================================================
state SKR_Objective
{
	function bool Work_SavePlayerScores()
	{
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), 0, 0 );
		return true;
	}
}

state SKR_Time
{
	function bool Work_SavePlayerScores()
	{
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), 0, GetTimeScore() );
		return true;
	}
}

state SKR_Defense
{
	function bool Work_SavePlayerScores()
	{
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), GetWavesScore(), 0 );
		return true;
	}
}

state SKR_ToD
{
	function bool Work_SavePlayerScores()
	{
		// save the client slot (always player 0)
		class'GameProfile'.static.SetToDLevelForProfile(PlayerOwner().Level, class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), true, GRI.FinalScore);
		return true;
	}
}

defaultproperties
{
}
