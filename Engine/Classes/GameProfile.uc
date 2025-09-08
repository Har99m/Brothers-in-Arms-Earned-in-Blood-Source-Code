class GameProfile extends ProfileBase;

struct MissionStats_s
{
	var byte	bCompleted[4];	// one for each difficulty level
	var float	BestMissionTime;
	var float	MissionTime;
	var int		TotalSquadMembersInMap;
	var int		SquadMembersInMap;
	var float	PlayerShotsFired;
	var float	PlayerShotsHit;
	var float	PlayerShotsSuppression;
	var float	AIShotsFired;
	var float	AIShotsHit;
	var float	AIShotsSuppression;
	var float	PlayerKills;
	var float	SquadKills;
};

const MAX_MISSION_COUNT	= 20;

var string						GameName;
var bool						bDisplayedVictory;
var int							LastMissionCompleted;
var EDifficulty					LastDifficultyCompleted;
var name						MenuCameraView;

var MissionStats_s				MissionStats[MAX_MISSION_COUNT];
var int							MissionCount;					// the real number of missions in the game

// GBX:PAD: This is new information for the new checkpoint save system
var string						SaveMissionName;
var EDifficulty					SaveMissionDifficulty;
var int							SaveMissionCheckpoint;

// GBX:PAD: This is new information for the new checkpoint save system for Skirmish mode
var string						SkirmishMissionName;
var int							SkirmishMissionCheckpoint;
var bool						SkirmishPawnRespawn;

var bool						SquadmateHasDied;

var int							SkirmishToDLevelSolo[2];	// US/DE
var int							SkirmishToDLevelCoop[2];

struct SavedPawnInfo
{
	var		name	Tag;
	var		int		Health;
	var		int		default_Health;  // because not all Pawns have the same default.Health (tanks for example)
	var		bool	bFriendly;
};

struct SkirmishSavedPawnInfo
{
	var		int		nCharOwner;
	var		int		Health;
	var		int		nType;
	var		bool	bFriendly;
};

struct SkirmishSavedPlayerInfo
{
	var		int		nCharOwner;
	var		int		Health;
	var		int		Score;
};

struct SavedWeaponInfo
{
	var		class<Weapon>	WeaponClass;
	var		int		TotalAmmo;
	var		int		ClipAmmo;
	var		bool	bActive;
};

struct SkirmishSavedWeaponInfo
{
	var		int		nCharOwner;
	var		class<Weapon>	WeaponClass;
	var		int		TotalAmmo;
	var		int		ClipAmmo;
	var		bool	bActive;
};

struct SavedInventoryInfo
{
	var		class<Inventory>	InventoryClass;
	var		int		Quantity;
};

struct SkirmishSavedInventoryInfo
{
	var		int		nCharOwner;
	var		class<Inventory>	InventoryClass;
	var		int		Quantity;
};

struct SavedValueInfo
{
	var		name	ValueName;
	var		int		nValue;
};

var		int						nCheckpointReloads;
var		array<SavedPawnInfo>	SavedPawns;
var		int						PlayerHealth;
var		array<SavedWeaponInfo>	SavedWeapons;
var		array<SavedInventoryInfo>	SavedInventory;
var		array<SavedInventoryInfo>	SavedSecondaryInventory;
var		array<SavedValueInfo>	SavedValues;

var		int						nSkirmishCheckpointReloads;
var		array<SkirmishSavedPawnInfo>	SkirmishSavedPawns;
var		array<SkirmishSavedPlayerInfo>	SkirmishPlayerHealth;
var		array<SkirmishSavedWeaponInfo>	SkirmishSavedWeapons;
var		array<SkirmishSavedInventoryInfo>	SkirmishSavedInventory;
var		array<SkirmishSavedInventoryInfo>	SkirmishSavedSecondaryInventory;
var		array<SavedValueInfo>	SkirmishSavedValues;

struct SkirmishMapStats
{
	var		string		MapName;
	var		int			nMaxWaves;
	var		int			flBestTime[4];
	var		int			HighestDifficulty;
};

var		array<SkirmishMapStats>		SkirmishMapStatsSaved;

simulated function SetGameName(string inName)
{
    GameName = CapStringLen(inName);
}

simulated function string GetGameName()
{
    return GameName;
}

simulated function SetMissionStat( int nIdx, MissionStats_s aStat )
{
	local int	nIdx2;
	
	for (nIdx2 = 0; nIdx2 < 4; nIdx2++)
	{
		MissionStats[nIdx].bCompleted[nIdx2] = aStat.bCompleted[nIdx2];
	}
	MissionStats[nIdx].BestMissionTime = aStat.BestMissionTime;
	MissionStats[nIdx].MissionTime = aStat.MissionTime;
	MissionStats[nIdx].TotalSquadMembersInMap = aStat.TotalSquadMembersInMap;
	MissionStats[nIdx].SquadMembersInMap = aStat.SquadMembersInMap;
	MissionStats[nIdx].PlayerShotsFired = aStat.PlayerShotsFired;
	MissionStats[nIdx].PlayerShotsHit = aStat.PlayerShotsHit;
	MissionStats[nIdx].PlayerShotsSuppression = aStat.PlayerShotsSuppression;
	MissionStats[nIdx].AIShotsFired = aStat.AIShotsFired;
	MissionStats[nIdx].AIShotsHit = aStat.AIShotsHit;
	MissionStats[nIdx].AIShotsSuppression = aStat.AIShotsSuppression;
	MissionStats[nIdx].PlayerKills = aStat.PlayerKills;
	MissionStats[nIdx].SquadKills = aStat.SquadKills;
}

// =======================================================================================================================================================
// Game Profile helper functions
// =======================================================================================================================================================
static simulated function CreateGameProfile(LevelInfo Level, string inProfileName)
{
    local GameProfile   gProfile;
	local int i;

	inProfileName = CapStringLen(inProfileName);

	gProfile = Level.SaveGameCreateObject(class'GameProfile', "#TEMP#");

    gProfile.SetGameName(inProfileName);
	gProfile.MenuCameraView = '';

	// store the mission count
	gProfile.MissionCount = Level.MissionManager.Missions.Length;

	// if we have any "disabled" chapters, unlock the ones that are not disabled
	for (i=0; i<gProfile.MissionCount; i++)
	{
		if (Level.MissionManager.MissionExists(i) && !Level.MissionManager.MissionEnabled(i))
			break;
	}
	if (i != gProfile.MissionCount)
	{
		for (i=0; i<gProfile.MissionCount; i++)
		{
			if (Level.MissionManager.MissionExists(i) && Level.MissionManager.MissionEnabled(i))
			{
				gProfile.MissionCompleted(i, DIFF_Authentic);
			}
		}
	}

	gProfile.LastMissionCompleted = -1;
	gProfile.LastDifficultyCompleted = DIFF_Easy;

	gProfile.SkirmishToDLevelSolo[0] = 0;
	gProfile.SkirmishToDLevelSolo[1] = 0;
	gProfile.SkirmishToDLevelCoop[0] = 0;
	gProfile.SkirmishToDLevelCoop[1] = 0;

	inProfileName = FormatGameName(inProfileName);

	Level.SaveGameSavePackage(inProfileName, true );
	Level.SaveGameUnloadPackage(inProfileName);

	// RSC: if this profile name is entered, unlock all content - CHEAT CODE
		if( inProfileName ~= "2NDSQUAD" ) {
		UnlockProfile( Level, inProfileName, false );
	}
}

static simulated function bool CreateDefaultGameProfile(LevelInfo Level, string inProfileName)
{
//    local GameProfile   gProfile;

	if (CreatePlayerProfile(Level, inProfileName))
	{
		return true;
/*
// CEK:FIRSTBOOT
		gProfile = LoadGameProfile(Level, inProfileName);
		if (gProfile != None)
		{
			gProfile.MissionCompleted(0, DIFF_Easy);
			UnloadProfile(Level, gProfile, true);

			return true;
		}
*/
	}

	return false;
}

static simulated function int GetProfileCount(LevelInfo Level, optional bool bValidOnly)
{
	if (bValidOnly)
		return int( Level.ConsoleCommand("LOADSAVE PROFILE VALID_COUNT") );
	else
		return int( Level.ConsoleCommand("LOADSAVE PROFILE COUNT") );
}

static simulated function string GetCurrentGameProfile(LevelInfo Level)
{
	return Level.ConsoleCommand("LOADSAVE PROFILE GETCURRENTPLAYER DEVICE=0");
}

static simulated function bool VerifyProfile(LevelInfo Level, string inProfileName)
{
	return int( Level.ConsoleCommand("LOADSAVE VERIFY_PROFILE NAME=\"" $inProfileName $"\"") ) == 1;
}

static simulated function bool ProfileExists(LevelInfo Level, optional string inProfileName)
{
	if (GetProfileCount(Level) == 0)
		return false;

	return int( Level.ConsoleCommand("LOADSAVE PROFILE INLIST NAME=\"" $inProfileName $"\"") ) != 0;
}

static simulated function GameProfile LoadCurrentGameProfile(LevelInfo Level)
{
	local GameProfile	gProfile;
	
	gProfile = LoadGameProfile( Level, GetCurrentGameProfile(Level) );
	log("LoadCurrentGameProfile() - "$gProfile$" - "$gProfile.GetGameName()$" - "$GetCurrentGameProfile(Level));
//	return LoadGameProfile( Level, GetCurrentGameProfile(Level) );
	return gProfile;
}

static simulated function GameProfile LoadGameProfile(LevelInfo Level, string inProfileName)
{
	local GameProfile	gProfile;
	
	if (!ProfileExists(Level, inProfileName))
		return None;

	gProfile = Level.SaveGameLoadPackage( FormatGameName(inProfileName) );
	if (gProfile != None)
	{
		Level.MissionManager.CacheGameProfile( gProfile );
	}
	
	return gProfile;
}

static simulated function UnloadProfile(LevelInfo Level, GameProfile profile, optional bool bSave)
{
	local string S;

	if (profile != None)
	{
		S = FormatGameName(profile.GetGameName());

		if (bSave)
			Level.SaveGameSavePackage(S, false );

		Level.SaveGameUnloadPackage( S );
	}
}

static simulated function string FormatGameName(string inProfileName)
{
	return inProfileName;
}

static simulated function name GetProfileCameraView(LevelInfo Level, string inProfileName)
{
    local GameProfile   gProfile;
	local name result;

	gProfile = LoadGameProfile(Level, inProfileName);
	if (gProfile != None)
	{
		result = gProfile.MenuCameraView;
		UnloadProfile(Level, gProfile);
	}

	if (result == '')
	{
		result = class'Engine.gbxMissionMan'.Static.GetCameraView(0);
	}

	return result;
}

// =======================================================================================================================================================
// Player Profile helper functions
// =======================================================================================================================================================
static simulated function bool CreatePlayerProfile(LevelInfo Level, string inProfileName)
{
	if (!ProfileNameValid(Level, inProfileName))
		return false;

	if ( bool(Level.ConsoleCommand("LOADSAVE PROFILE NEW DEVICE=0 NAME=\"" $inProfileName $"\"")) )
	{
		CreateGameProfile(Level, inProfileName);
		return true;
	}

	return false;
}

static simulated function DeletePlayerProfile(LevelInfo Level, string inProfileName, optional bool bDelCurrent)
{
	// delete the gameprofile
	Level.SaveGameDeletePackage( FormatGameName(inProfileName), false );

	// delete the player profile
	Level.ConsoleCommand( "LOADSAVE PROFILE DELETE DEVICE=0 NAME=\"" $inProfileName $"\" CURRENT=" $int(bDelCurrent) );
}

static simulated function bool ProfileNameValid(LevelInfo Level, string inProfileName)
{
	if (InProfileName == "")
		return false;

	if (Level.ConsoleCommand("LOADSAVE CHECK_NAME NAME=" $inProfileName) ~= inProfileName)
		return true;

	return false;
}

simulated static function ProfileCheckpoints(LevelInfo Level, string operation, optional string inProfileName)
{
/*
	if (inProfileName == "")
		inProfileName = GetCurrentGameProfile(Level);

	Level.ConsoleCommand( "LOADSAVE PROFILE CHECKPOINT NUM=1 NAME=\"" $inProfileName $"\" CMD=" $operation );
*/
}

static function bool ProfileHasCheckpoint(LevelInfo Level, bool bSkirmish, optional string inProfileName)
{
	local GameProfile gProfile;
	local bool result;

	if (inProfileName == "")
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
	else
		gProfile = class'GameProfile'.Static.LoadGameProfile( Level, inProfileName );

	if (gProfile != None)
	{
		if (bSkirmish)
			result = gProfile.SkirmishMissionName != "";
		else
			result = gProfile.SaveMissionName != "";

		class'GameProfile'.Static.UnloadProfile( Level, gProfile );
	}

	return result;
}

static function ClearProfileCheckpoint(LevelInfo Level, bool bSkirmish, optional string inProfileName)
{
	local GameProfile	gProfile;

	if (inProfileName == "")
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
	else
		gProfile = class'GameProfile'.Static.LoadGameProfile( Level, inProfileName );

	if (gProfile != None)
	{
		if (bSkirmish)
			Level.MissionManager.SkirmishClearCheckpointData( gProfile );
		else
			Level.MissionManager.ClearCheckpointData( gProfile );

		Level.MissionManager.CacheGameProfile(gProfile);
		class'GameProfile'.Static.UnloadProfile( Level, gProfile, true );
	}
}

/*
// =======================================================================================================================================================
// Mission stats functions
// =======================================================================================================================================================
function SetMissionInfoBaselines( int nMissionIdx, float flBestMissionTime, int nTotalSquadMembersInMap )
{
	MissionStats[nMissionIdx].BestMissionTime = flBestMissionTime;
	MissionStats[nMissionIdx].TotalSquadMembersInMap = nTotalSquadMembersInMap;
}

function GetMissionInfoBaseLines( int nMissionIdx, out float flBestMissionTime, out int nTotalSquadMembersInMap )
{
	flBestMissionTime = MissionStats[nMissionIdx].BestMissionTime;
	nTotalSquadMembersInMap = MissionStats[nMissionIdx].TotalSquadMembersInMap;
}

function SetMissionTime( int nMissionIdx, float flMissionTime )
{
	MissionStats[nMissionIdx].MissionTime = flMissionTime;
}

function float GetMissionTime( int nMissionIdx )
{
	return MissionStats[nMissionIdx].MissionTime;
}

function SetMissionSquadMembersInMap( int nMissionIdx, int nSquadMembersInMap )
{
	MissionStats[nMissionIdx].SquadMembersInMap = nSquadMembersInMap;
}

function int GetMissionSquadMembersInMap( int nMissionIdx )
{
	return MissionStats[nMissionIdx].SquadMembersInMap;
}

function SetMissionPlayerShotsFired( int nMissionIdx, float flPlayerShotsFired )
{
	MissionStats[nMissionIdx].PlayerShotsFired = flPlayerShotsFired;
}

function float GetMissionPlayerShotsFired( int nMissionIdx )
{
	return MissionStats[nMissionIdx].PlayerShotsFired;
}

function SetMissionPlayerShotsHit( int nMissionIdx, float flPlayerShotsHit )
{
	MissionStats[nMissionIdx].PlayerShotsHit = flPlayerShotsHit;
}

function float GetMissionPlayerShotsHit( int nMissionIdx )
{
	return MissionStats[nMissionIdx].PlayerShotsHit;
}

function SetMissionPlayerShotsSuppression( int nMissionIdx, float flPlayerShotsSuppression )
{
	MissionStats[nMissionIdx].PlayerShotsSuppression = flPlayerShotsSuppression;
}

function float GetMissionPlayerShotsSuppression( int nMissionIdx )
{
	return MissionStats[nMissionIdx].PlayerShotsSuppression;
}

function SetMissionAIShotsFired( int nMissionIdx, float flAIShotsFired )
{
	MissionStats[nMissionIdx].AIShotsFired = flAIShotsFired;
}

function float GetMissionAIShotsFired( int nMissionIdx )
{
	return MissionStats[nMissionIdx].AIShotsFired;
}

function SetMissionAIShotsHit( int nMissionIdx, float flAIShotsHit )
{
	MissionStats[nMissionIdx].AIShotsHit = flAIShotsHit;
}

function float GetMissionAIShotsHit( int nMissionIdx )
{
	return MissionStats[nMissionIdx].AIShotsHit;
}

function SetMissionAIShotsSuppression( int nMissionIdx, float flAIShotsSuppression )
{
	MissionStats[nMissionIdx].AIShotsSuppression = flAIShotsSuppression;
}

function float GetMissionAIShotsSuppression( int nMissionIdx )
{
	return MissionStats[nMissionIdx].AIShotsSuppression;
}
*/
// =======================================================================================================================================================
// Mission progression functions
// =======================================================================================================================================================
simulated function string MissionCompleted( int nMissionIdx, EDifficulty completedDiff )
{
	local string result;
	local EDifficulty diff;

	// result is a number if any medals were awarded for this completion.
	if (!CompletedMissionDifficulty(nMIssionIdx, completedDiff))
	{
		result = String(int(completedDiff));
	}

	// if the next chapter is a film chapter, unlock the same levels in that chapter.
	if (class'gbxMissionMan'.static.sGetMissionStyle(nMissionIdx+1) == ECIS_Film)
	{
		MissionCompleted(nMissionIdx+1, completedDiff);
	}

	// unlock all difficulties for the first chapter when it is completed.
	if (nMissionIdx == 0)
		diff = DIFF_Authentic;
	else
		diff = completedDiff;

	// mark as completed - also mark any missions in lower difficulty as complete
	switch( diff ) {
		case DIFF_Easy:
			MissionStats[nMissionIdx].bCompleted[ int(diff) ] = 1;
		break;

		case DIFF_Normal:
			MissionStats[nMissionIdx].bCompleted[ int(diff)-1 ] = 1;
			MissionStats[nMissionIdx].bCompleted[ int(diff) ] = 1;
		break;

		case DIFF_Hard:
			MissionStats[nMissionIdx].bCompleted[ int(diff)-2 ] = 1;
			MissionStats[nMissionIdx].bCompleted[ int(diff)-1 ] = 1;
			MissionStats[nMissionIdx].bCompleted[ int(diff) ] = 1;
		break;

		case DIFF_Authentic:
			MissionStats[nMissionIdx].bCompleted[ int(diff)-3 ] = 1;
			MissionStats[nMissionIdx].bCompleted[ int(diff)-2 ] = 1;
			MissionStats[nMissionIdx].bCompleted[ int(diff)-1 ] = 1;
			MissionStats[nMissionIdx].bCompleted[ int(diff) ] = 1;
		break;
	};

	log(self$".MissionCompleted( "$nMissionIdx$", "$diff$" )");
	LastMissionCompleted = nMissionIdx;
	LastDifficultyCompleted = completedDiff;

	MenuCameraView = class'Engine.gbxMissionMan'.Static.GetCameraView(nMissionIdx + 1);

	// mark bDisplayedVictory if this is the last mission
	if (nMissionIdx == MissionCount-1)
	{
		bDisplayedVictory = true;
		LastMissionCompleted = -1;	// force a restart from the top
	}

	return result;
}

simulated function int FindFirstIncompleteMission()
{
	local int i;
	
	for (i=0; i<MissionCount; i++)
	{
		if (CompletedMission(i) == 0)
			return i;
	}

	return -1;
}

simulated function int CompletedMission(int nMissionIdx)
{
	local int diff, count;
	
	count = 0;
	if ((nMissionIdx >= 0) && (nMissionIdx < MissionCount))
	{
		for (diff=EDifficulty.DIFF_Easy; diff<=EDifficulty.DIFF_Authentic; diff++)
		{
			if (MissionStats[nMissionIdx].bCompleted[diff] != 0)
				count++;
		}
	}
		
	return count;
}

simulated function int CompletedDifficulty(EDifficulty diff, optional bool bOnlyFilmChapters)
{
	local int i, count;

	count = 0;
	for (i=0; i<MissionCount; i++)
	{
		if (MissionStats[i].bCompleted[int(diff)] != 0)
		{
			if (!bOnlyFilmChapters || (class'gbxMissionMan'.static.sGetMissionStyle(i) == ECIS_Film))
				count++;
		}
	}

	return count;
}

simulated function int HighestCompletedDifficulty(int nMissionIdx)
{
	local int diff;
	
	if ((nMissionIdx >= 0) && (nMissionIdx < MissionCount))
	{
		for (diff=EDifficulty.DIFF_Authentic; diff>=EDifficulty.DIFF_Easy; diff--)
		{
			if (MissionStats[nMissionIdx].bCompleted[diff] != 0)
				return diff;
		}
	}
		
	return -1;
}

simulated function bool IsAuthenticUnlocked()
{
	return (CompletedDifficulty(DIFF_Easy) == MissionCount) && (CompletedDifficulty(DIFF_Normal) == MissionCount) && (CompletedDifficulty(DIFF_Hard) == MissionCount);
}

simulated function bool CompletedMissionDifficulty(int nMissionIdx, EDifficulty diff)
{
	if ((nMissionIdx >= 0) && (nMissionIdx < MissionCount))
	{
		return MissionStats[nMissionIdx].bCompleted[ int(diff) ] != 0;
	}

	return false;
}

simulated function bool IsMissionUnlocked(int nMissionIdx)
{
	local int i;
	local bool result;

	if ((nMissionIdx >= 0) && (nMissionIdx < MissionCount))
	{
		result = true;
		for (i=0; i<nMissionIdx; i++)
		{
			if (CompletedMission(i) == 0)
			{
				result = false;
				break;
			}
		}
	}
	else
	{
		result = false;
	}

	return result;
}

simulated function int GetContinueMission()
{
	if ((LastMissionCompleted == -1) || (LastMissionCompleted == MissionCount-1))
	{
		return 0;
	}
	else
		return LastMissionCompleted+1;
}

simulated function SetMissionComplete(int nMissionIdx, EDifficulty diff, byte bComplete)
{
	MissionStats[nMissionIdx].bCompleted[ int(diff) ] = bComplete;
}

static simulated function UnlockProfile(LevelInfo Level, string inProfileName, optional bool bRandom)
{
    local GameProfile gProfile;
	local int i, diff;

	gProfile = LoadGameProfile(Level, inProfileName);
	if (gProfile != None)
	{
		for (i=0; i<Level.MissionManager.Missions.Length; i++)
		{
			for (diff=EDifficulty.DIFF_Easy; diff<=EDifficulty.DIFF_Authentic; diff++)
			{
				if (!bRandom || (gProfile.IsMissionUnlocked(i) && (Rand(2) == 1)))
				{
					gProfile.SetMissionComplete(i, EDifficulty(diff), 1);
				}
				else
				{
					gProfile.SetMissionComplete(i, EDifficulty(diff), 0);
				}
			}
		}

		gProfile.bDisplayedVictory = false;
		UnloadProfile(Level, gProfile, true);
	}
}

function ClearPawnSaveList()
{
	if (SavedPawns.Length > 0)
	{
		SavedPawns.Remove( 0, SavedPawns.Length );
	}
}

function SkirmishClearPawnSaveList()
{
	if (SkirmishSavedPawns.Length > 0)
	{
		SkirmishSavedPawns.Remove( 0, SkirmishSavedPawns.Length );
	}
}

function SkirmishClearPlayerSaveList()
{
	if (SkirmishPlayerHealth.Length > 0)
	{
		SkirmishPlayerHealth.Remove( 0, SkirmishPlayerHealth.Length );
	}
}

function ClearInventorySaveLists()
{
	if (SavedWeapons.Length > 0)
	{
		SavedWeapons.Remove( 0, SavedWeapons.Length );
	}
	if (SavedInventory.Length > 0)
	{
		SavedInventory.Remove( 0, SavedInventory.Length );
	}
	if (SavedSecondaryInventory.Length > 0)
	{
		SavedSecondaryInventory.Remove( 0, SavedSecondaryInventory.Length );
	}
}

function SkirmishClearInventorySaveLists()
{
	if (SkirmishSavedWeapons.Length > 0)
	{
		SkirmishSavedWeapons.Remove( 0, SkirmishSavedWeapons.Length );
	}
	if (SkirmishSavedInventory.Length > 0)
	{
		SkirmishSavedInventory.Remove( 0, SkirmishSavedInventory.Length );
	}
	if (SkirmishSavedSecondaryInventory.Length > 0)
	{
		SkirmishSavedSecondaryInventory.Remove( 0, SkirmishSavedSecondaryInventory.Length );
	}
}

function ClearValueSaveList()
{
	if (SavedValues.Length > 0)
	{
		SavedValues.Remove( 0, SavedValues.Length );
	}
}

function SkirmishClearValueSaveList()
{
	if (SkirmishSavedValues.Length > 0)
	{
		SkirmishSavedValues.Remove( 0, SkirmishSavedValues.Length );
	}
}

function AddSavedPlayer( int nHealth )
{
	PlayerHealth = nHealth;
}

function SkirmishAddSavedPlayer( Controller PlayerOwner, int nHealth, int nScore )
{
	local	int	nCharType;
	
	if (AnimPawn(PlayerOwner.Pawn) != None)
	{
		nCharType = AnimPawn(PlayerOwner.Pawn).m_nCharType;
	}
	SkirmishPlayerHealth.Length = SkirmishPlayerHealth.Length + 1;
	SkirmishPlayerHealth[SkirmishPlayerHealth.Length - 1].nCharOwner = nCharType;
	SkirmishPlayerHealth[SkirmishPlayerHealth.Length - 1].Health = nHealth;
	SkirmishPlayerHealth[SkirmishPlayerHealth.Length - 1].Score = nScore;
}

function AddSavedPawn( name szTag, int nHealth, int default_Health, bool bFriendly )
{
	local int	nIdx;

	if (szTag == '')
	{
		return;
	}	
	for (nIdx = 0; nIdx < SavedPawns.Length; nIdx++)
	{
		if (SavedPawns[nIdx].Tag == szTag)
		{
			SavedPawns[nIdx].Health = nHealth;
			SavedPawns[nIdx].default_Health = default_Health;
			SavedPawns[nIdx].bFriendly = bFriendly;
			return;
		}
	}
	SavedPawns.Length = SavedPawns.Length + 1;
	SavedPawns[SavedPawns.Length - 1].Tag = szTag;
	SavedPawns[SavedPawns.Length - 1].Health = nHealth;
	SavedPawns[SavedPawns.Length - 1].default_Health = default_Health;
	SavedPawns[SavedPawns.Length - 1].bFriendly = bFriendly;
}

function SkirmishAddSavedPawn( Controller PlayerOwner, int nHealth, int nType, bool bFriendly )
{
	local	int	nCharType;
	
	if (AnimPawn(PlayerOwner.Pawn) != None)
	{
		nCharType = AnimPawn(PlayerOwner.Pawn).m_nCharType;
	}
	SkirmishSavedPawns.Length = SkirmishSavedPawns.Length + 1;
	SkirmishSavedPawns[SkirmishSavedPawns.Length - 1].nCharOwner = nCharType;
	SkirmishSavedPawns[SkirmishSavedPawns.Length - 1].Health = nHealth;
	SkirmishSavedPawns[SkirmishSavedPawns.Length - 1].nType = nType;
	SkirmishSavedPawns[SkirmishSavedPawns.Length - 1].bFriendly = bFriendly;
}

function AddSavedWeapon( class<Weapon> aClass, int nTotalAmmo, int nClipAmmo, bool bActive )
{
	SavedWeapons.Length = SavedWeapons.Length + 1;
	SavedWeapons[SavedWeapons.Length - 1].WeaponClass = aClass;
	SavedWeapons[SavedWeapons.Length - 1].TotalAmmo = nTotalAmmo;
	SavedWeapons[SavedWeapons.Length - 1].ClipAmmo = nClipAmmo;
	SavedWeapons[SavedWeapons.Length - 1].bActive = bActive;
}

function SkirmishAddSavedWeapon( Controller PlayerOwner, class<Weapon> aClass, int nTotalAmmo, int nClipAmmo, bool bActive )
{
	local	int	nCharType;
	
	if (AnimPawn(PlayerOwner.Pawn) != None)
	{
		nCharType = AnimPawn(PlayerOwner.Pawn).m_nCharType;
	}
	SkirmishSavedWeapons.Length = SkirmishSavedWeapons.Length + 1;
	SkirmishSavedWeapons[SkirmishSavedWeapons.Length - 1].nCharOwner = nCharType;
	SkirmishSavedWeapons[SkirmishSavedWeapons.Length - 1].WeaponClass = aClass;
	SkirmishSavedWeapons[SkirmishSavedWeapons.Length - 1].TotalAmmo = nTotalAmmo;
	SkirmishSavedWeapons[SkirmishSavedWeapons.Length - 1].ClipAmmo = nClipAmmo;
	SkirmishSavedWeapons[SkirmishSavedWeapons.Length - 1].bActive = bActive;
}

function AddSavedInventory( class<Inventory> aClass, int nQuantity )
{
	SavedInventory.Length = SavedInventory.Length + 1;
	SavedInventory[SavedInventory.Length - 1].InventoryClass = aClass;
	SavedInventory[SavedInventory.Length - 1].Quantity = nQuantity;
}

function SkirmishAddSavedInventory( Controller PlayerOwner, class<Inventory> aClass, int nQuantity )
{
	local	int	nCharType;
	
	if (AnimPawn(PlayerOwner.Pawn) != None)
	{
		nCharType = AnimPawn(PlayerOwner.Pawn).m_nCharType;
	}
	SkirmishSavedInventory.Length = SkirmishSavedInventory.Length + 1;
	SkirmishSavedInventory[SkirmishSavedInventory.Length - 1].nCharOwner = nCharType;
	SkirmishSavedInventory[SkirmishSavedInventory.Length - 1].InventoryClass = aClass;
	SkirmishSavedInventory[SkirmishSavedInventory.Length - 1].Quantity = nQuantity;
}

function AddSavedSecondaryInventory( class<Inventory> aClass, int nQuantity )
{
	SavedSecondaryInventory.Length = SavedSecondaryInventory.Length + 1;
	SavedSecondaryInventory[SavedSecondaryInventory.Length - 1].InventoryClass = aClass;
	SavedSecondaryInventory[SavedSecondaryInventory.Length - 1].Quantity = nQuantity;
}

function SkirmishAddSavedSecondaryInventory( Controller PlayerOwner, class<Inventory> aClass, int nQuantity )
{
	local	int	nCharType;
	
	if (AnimPawn(PlayerOwner.Pawn) != None)
	{
		nCharType = AnimPawn(PlayerOwner.Pawn).m_nCharType;
	}
	SkirmishSavedSecondaryInventory.Length = SkirmishSavedSecondaryInventory.Length + 1;
	SkirmishSavedSecondaryInventory[SkirmishSavedSecondaryInventory.Length - 1].nCharOwner = nCharType;
	SkirmishSavedSecondaryInventory[SkirmishSavedSecondaryInventory.Length - 1].InventoryClass = aClass;
	SkirmishSavedSecondaryInventory[SkirmishSavedSecondaryInventory.Length - 1].Quantity = nQuantity;
}

function AddSavedValue( name szValueName, int nValue )
{
	SavedValues.Length = SavedValues.Length + 1;
	SavedValues[SavedValues.Length - 1].ValueName = szValueName;
	SavedValues[SavedValues.Length - 1].nValue = nValue;
}

function SkirmishAddSavedValue( name szValueName, int nValue )
{
	SkirmishSavedValues.Length = SkirmishSavedValues.Length + 1;
	SkirmishSavedValues[SkirmishSavedValues.Length - 1].ValueName = szValueName;
	SkirmishSavedValues[SkirmishSavedValues.Length - 1].nValue = nValue;
}

function bool ShouldHelpWithCheckpoint( LevelInfo Level)
{
	local int	i;
	local int	nReloadsToTest;
	
	switch( Level.DifficultyLevel )
	{
		case DIFF_Easy:
			nReloadsToTest = 1;
			break;
		case DIFF_Normal:
			nReloadsToTest = 2;
			break;
		case DIFF_Hard:
			nReloadsToTest = 3;
			break;
		default:
			nReloadsToTest = 2;
			break;
	}
	if (nCheckpointReloads >= nReloadsToTest)
	{
		if (Level.DifficultyLevel <= DIFF_Hard)
		{
			if (PlayerHealth < 100)
			{
				return true;
			}
			for( i = 0; i < SavedPawns.Length; i++ )
			{
				if (SavedPawns[ i ].bFriendly)
				{
					if (SavedPawns[ i ].Health < SavedPawns[ i ].default_Health)
					{
						return true;
					}
				}
			}
		}
	}
	return false;
}

function bool SkirmishShouldHelpWithCheckpoint( LevelInfo Level)
{
	local int	i;
	
	if (nSkirmishCheckpointReloads >= 2)
	{
		for( i = 0; i < SkirmishPlayerHealth.Length; i++ )
		{
			if (SkirmishPlayerHealth[i].Health < 100)
			{
				return true;
			}
		}
		// GBX:PAD: OK.  This is fucked up, but since pawns aren't necessarily saved in Skirmish, I need to make some
		// assumptions, so if the length of this list is less than 4, it pretty much means at least one guy is dead,
		// so flag this for help.
		if (SkirmishSavedPawns.Length < 4)
		{
			return true;
		}
		for( i = 0; i < SkirmishSavedPawns.Length; i++ )
		{
			if (SkirmishSavedPawns[ i ].bFriendly)
			{
				if (SkirmishSavedPawns[ i ].Health < 100)
				{
					return true;
				}
			}
		}
	}
	return false;
}

function HelpWithCheckpoint( LevelInfo Level )
{
	local	int	nPlayerHealth, i;
	
	nPlayerHealth = 100;
	
	if (PlayerHealth < nPlayerHealth)
	{
		PlayerHealth = nPlayerHealth;
	}

	for( i = 0; i < SavedWeapons.Length; i++ )
	{
		if (SavedWeapons[i].TotalAmmo < SavedWeapons[i].WeaponClass.Default.DefaultAmmoCount[0])
		{
			SavedWeapons[i].TotalAmmo = SavedWeapons[i].WeaponClass.Default.DefaultAmmoCount[0];
			SavedWeapons[i].ClipAmmo = SavedWeapons[i].WeaponClass.Default.AmmoClipSize;
		}
	}

	for( i = 0; i < SavedPawns.Length; i++ )
	{
		if (SavedPawns[ i ].bFriendly)
		{
			if (SavedPawns[ i ].Health < SavedPawns[ i ].default_Health)
			{
				SavedPawns[ i ].Health = SavedPawns[ i ].default_Health;
			}
		}
	}

	SquadmateHasDied = false;
}

function SkirmishHelpWithCheckpoint( LevelInfo Level )
{
	local	int	nPlayerHealth, nPawnHealth, i;
	
	nPlayerHealth = 100;
	nPawnHealth = 100;
	
	for( i = 0; i < SkirmishPlayerHealth.Length; i++ )
	{
		if (SkirmishPlayerHealth[i].Health < nPlayerHealth)
		{
			SkirmishPlayerHealth[i].Health = nPlayerHealth;
		}
	}

	for( i = 0; i < SkirmishSavedWeapons.Length; i++ )
	{
		if (SkirmishSavedWeapons[i].TotalAmmo < SkirmishSavedWeapons[i].WeaponClass.Default.DefaultAmmoCount[0])
		{
			SkirmishSavedWeapons[i].TotalAmmo = SkirmishSavedWeapons[i].WeaponClass.Default.DefaultAmmoCount[0];
			SkirmishSavedWeapons[i].ClipAmmo = SkirmishSavedWeapons[i].WeaponClass.Default.AmmoClipSize;
		}
	}
	
	for( i = 0; i < SkirmishSavedPawns.Length; i++ )
	{
		if (SkirmishSavedPawns[ i ].bFriendly)
		{
			if (SkirmishSavedPawns[ i ].Health < nPawnHealth)
			{
				SkirmishSavedPawns[ i ].Health = nPawnHealth;
			}
		}
	}

	SkirmishPawnRespawn = true;
}

function IncrementCheckpointReload()
{
	if (nCheckpointReloads != -1)
		nCheckpointReloads++;
}

function SkirmishIncrementCheckpointReload()
{
	if (nSkirmishCheckpointReloads != -1)
		nSkirmishCheckpointReloads++;
}

function DisableCheckpointReload()
{
	nCheckpointReloads = -1;
}

function SkirmishDisableCheckpointReload()
{
	nSkirmishCheckpointReloads = -1;
}

function ClearCheckpointReload()
{
	nCheckpointReloads = 0;
}

function SkirmishClearCheckpointReload()
{
	nSkirmishCheckpointReloads = 0;
}

// =======================================================================================================================================================
// skirmish scoring
// =======================================================================================================================================================
static function SetToDLevelForProfile(LevelInfo Level, string profileName, bool bWantCoop, int newLevel)
{
	local GameProfile gProfile;
	local bool bSave;
	local int index;

	newLevel++;
	gProfile = LoadGameProfile( Level, profileName );
	if (gProfile != None)
	{
		index = 0;
		if ( Left(Level.GetLevelFileName(), 6) ~= "SKR_DE" )
			index++;

		if (bWantCoop)
		{
			if (newLevel > gProfile.SkirmishToDLevelCoop[index])
			{
				bSave = true;
				gProfile.SkirmishToDLevelCoop[index] = newLevel;
			}
		}
		else
		{
			if (newLevel > gProfile.SkirmishToDLevelSolo[index])
			{
				bSave = true;
				gProfile.SkirmishToDLevelSolo[index] = newLevel;
			}
		}
	}
	UnloadProfile( Level, gProfile, bSave );
}

function bool SkirmishSetCompleted( LevelInfo Level, int difficulty )
{
	local	int		nIdx;
	local	bool	fFound, result;
	
	fFound = false;
	for( nIdx = 0; nIdx < SkirmishMapStatsSaved.Length; nIdx++ )
	{
		if (SkirmishMapStatsSaved[nIdx].MapName == Level.GetLevelFileName())
		{
			fFound = true;
			break;
		}
	}
	
	if (fFound)
	{
		if (difficulty > SkirmishMapStatsSaved[nIdx].HighestDifficulty)
		{
			SkirmishMapStatsSaved[nIdx].HighestDifficulty = difficulty;
			result = true;
		}
	}
	else
	{
		nIdx = SkirmishMapStatsSaved.Length;
		SkirmishMapStatsSaved.Length = nIdx + 1;
		SkirmishMapStatsSaved[nIdx].HighestDifficulty = difficulty;
		SkirmishMapStatsSaved[nIdx].MapName = Level.GetLevelFileName();
		result = true;
	}

	return result;
}

function bool SkirmishSaveMapStats( LevelInfo Level, int nMaxWaves, float flBestTime, optional int skillLevel )
{
	local	int		nIdx;
	local	bool	fFound, result;
	
	fFound = false;
	for( nIdx = 0; nIdx < SkirmishMapStatsSaved.Length; nIdx++ )
	{
		if (SkirmishMapStatsSaved[nIdx].MapName == Level.GetLevelFileName())
		{
			fFound = true;
			break;
		}
	}
	
	if (fFound)
	{
		if (nMaxWaves > SkirmishMapStatsSaved[nIdx].nMaxWaves)
		{
			SkirmishMapStatsSaved[nIdx].nMaxWaves = nMaxWaves;
			result = true;
		}
		if (flBestTime > SkirmishMapStatsSaved[nIdx].flBestTime[skillLevel])
		{
			SkirmishMapStatsSaved[nIdx].flBestTime[skillLevel] = flBestTime;
			result = true;
		}
	}
	else
	{
		nIdx = SkirmishMapStatsSaved.Length;
		SkirmishMapStatsSaved.Length = nIdx + 1;
		SkirmishMapStatsSaved[nIdx].nMaxWaves = nMaxWaves;
		SkirmishMapStatsSaved[nIdx].flBestTime[skillLevel] = flBestTime;
		SkirmishMapStatsSaved[nIdx].MapName = Level.GetLevelFileName();
		result = true;
	}

	return result;
}

function bool SkirmishGetMapStats( LevelInfo Level, out int nMaxWaves, out float flBestTime, optional int skillLevel )
{
	local	int		nIdx;
	local	bool	fFound;
	
	fFound = false;
	for( nIdx = 0; nIdx < SkirmishMapStatsSaved.Length; nIdx++ )
	{
		if (SkirmishMapStatsSaved[nIdx].MapName == Level.GetLevelFileName())
		{
			nMaxWaves = SkirmishMapStatsSaved[nIdx].nMaxWaves;
			flBestTime = SkirmishMapStatsSaved[nIdx].flBestTime[skillLevel];
			return true;
		}
	}
	
	return false;
}

function bool CompletedSkirmishMission()
{
	 return (SkirmishMapStatsSaved.Length != 0)
		|| (SkirmishToDLevelSolo[0] != 0) 
		|| (SkirmishToDLevelSolo[1] != 0) 
		|| (SkirmishToDLevelCoop[0] != 0) 
		|| (SkirmishToDLevelCoop[1] != 0);
}

defaultproperties
{
}
