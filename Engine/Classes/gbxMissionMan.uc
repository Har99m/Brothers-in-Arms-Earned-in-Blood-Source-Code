//=============================================================================
// gbxMissionMan
// Handles mission map / mini-map cycling and stats collection
//=============================================================================
class gbxMissionMan extends Actor
	Config(storyline)
	notplaceable;


enum EChapterIconStyle
{
	ECIS_Normal,
	ECIS_Film,
	ECIS_Disabled,
};

struct MissionMapInfo
{
	var string							Map;
	var EChapterIconStyle				Style;
};

var config array<MissionMapInfo>		Missions;

var localized string					HartsockBornDate;
var string								PlayerRankName;		// filled in when the correct ranked name is determined by the gamecode

struct CachedValueInfo
{
	var		name	ValueName;
	var		int		nValue;
};
var		array<CachedValueInfo>	CachedValues;

var transient GameProfile							CachedGameProfile;

var transient bool						bSquadmateHasDied;

function CacheGameProfile( GameProfile gProfile )
{
	local int			nIdx;
//	local int			nIdx2;

	if (gProfile != None)
	{
		if (CachedGameProfile == None)
		{
			CachedGameProfile = new( Level.Outer ) class'GameProfile';
		}
		CachedGameProfile.GameName = gProfile.GameName;
		CachedGameProfile.bDisplayedVictory = gProfile.bDisplayedVictory;
		CachedGameProfile.LastMissionCompleted = gProfile.LastMissionCompleted;
		CachedGameProfile.LastDifficultyCompleted = gProfile.LastDifficultyCompleted;
		CachedGameProfile.MenuCameraView = gProfile.MenuCameraView;
		CachedGameProfile.SaveMissionName = gProfile.SaveMissionName;
		CachedGameProfile.SaveMissionDifficulty = gProfile.SaveMissionDifficulty;
		CachedGameProfile.SaveMissionCheckpoint = gProfile.SaveMissionCheckpoint;
		
		CachedGameProfile.SquadmateHasDied = gProfile.SquadmateHasDied;
		if (gProfile.SquadmateHasDied)
		{
			bSquadmateHasDied = gProfile.SquadmateHasDied;
		}
		
		CachedGameProfile.nCheckpointReloads = gProfile.nCheckpointReloads;
		CachedGameProfile.SavedPawns.Length = gProfile.SavedPawns.Length;
		for (nIdx = 0; nIdx < gProfile.SavedPawns.Length; nIdx++)
		{
			CachedGameProfile.SavedPawns[nIdx].Tag = gProfile.SavedPawns[nIdx].Tag;
			CachedGameProfile.SavedPawns[nIdx].Health = gProfile.SavedPawns[nIdx].Health;
			CachedGameProfile.SavedPawns[nIdx].default_Health = gProfile.SavedPawns[nIdx].default_Health;
			CachedGameProfile.SavedPawns[nIdx].bFriendly = gProfile.SavedPawns[nIdx].bFriendly;
		}
		CachedGameProfile.PlayerHealth = gProfile.PlayerHealth;
		CachedGameProfile.SavedWeapons.Length = gProfile.SavedWeapons.Length;
		for (nIdx = 0; nIdx < gProfile.SavedWeapons.Length; nIdx++)
		{
			CachedGameProfile.SavedWeapons[nIdx].WeaponClass = gProfile.SavedWeapons[nIdx].WeaponClass;
			CachedGameProfile.SavedWeapons[nIdx].TotalAmmo = gProfile.SavedWeapons[nIdx].TotalAmmo;
			CachedGameProfile.SavedWeapons[nIdx].ClipAmmo = gProfile.SavedWeapons[nIdx].ClipAmmo;
			CachedGameProfile.SavedWeapons[nIdx].bActive = gProfile.SavedWeapons[nIdx].bActive;
		}
		CachedGameProfile.SavedInventory.Length = gProfile.SavedInventory.Length;
		for (nIdx = 0; nIdx < gProfile.SavedInventory.Length; nIdx++)
		{
			CachedGameProfile.SavedInventory[nIdx].InventoryClass = gProfile.SavedInventory[nIdx].InventoryClass;
			CachedGameProfile.SavedInventory[nIdx].Quantity = gProfile.SavedInventory[nIdx].Quantity;
		}
		CachedGameProfile.SavedSecondaryInventory.Length = gProfile.SavedSecondaryInventory.Length;
		for (nIdx = 0; nIdx < gProfile.SavedSecondaryInventory.Length; nIdx++)
		{
			CachedGameProfile.SavedSecondaryInventory[nIdx].InventoryClass = gProfile.SavedSecondaryInventory[nIdx].InventoryClass;
			CachedGameProfile.SavedSecondaryInventory[nIdx].Quantity = gProfile.SavedSecondaryInventory[nIdx].Quantity;
		}
		CachedGameProfile.SavedValues.Length = gProfile.SavedValues.Length;
		for (nIdx = 0; nIdx < gProfile.SavedValues.Length; nIdx++)
		{
			log("CacheGameProfile() - "$gProfile.SavedValues[nIdx].ValueName$" - "$gProfile.SavedValues[nIdx].nValue);
			CachedGameProfile.SavedValues[nIdx].ValueName = gProfile.SavedValues[nIdx].ValueName;
			CachedGameProfile.SavedValues[nIdx].nValue = gProfile.SavedValues[nIdx].nValue;
		}
		
		CachedGameProfile.SkirmishMissionName = gProfile.SkirmishMissionName;
		CachedGameProfile.SkirmishMissionCheckpoint = gProfile.SkirmishMissionCheckpoint;
		CachedGameProfile.SkirmishPawnRespawn = gProfile.SkirmishPawnRespawn;
		
		CachedGameProfile.nSkirmishCheckpointReloads = gProfile.nSkirmishCheckpointReloads;
		CachedGameProfile.SkirmishSavedPawns.Length = gProfile.SkirmishSavedPawns.Length;
		for (nIdx = 0; nIdx < gProfile.SkirmishSavedPawns.Length; nIdx++)
		{
			CachedGameProfile.SkirmishSavedPawns[nIdx].nCharOwner = gProfile.SkirmishSavedPawns[nIdx].nCharOwner;
			CachedGameProfile.SkirmishSavedPawns[nIdx].Health = gProfile.SkirmishSavedPawns[nIdx].Health;
			CachedGameProfile.SkirmishSavedPawns[nIdx].nType = gProfile.SkirmishSavedPawns[nIdx].nType;
			CachedGameProfile.SkirmishSavedPawns[nIdx].bFriendly = gProfile.SkirmishSavedPawns[nIdx].bFriendly;
		}
		CachedGameProfile.SkirmishPlayerHealth.Length = gProfile.SkirmishPlayerHealth.Length;
		for (nIdx = 0; nIdx < gProfile.SkirmishPlayerHealth.Length; nIdx++)
		{
			CachedGameProfile.SkirmishPlayerHealth[nIdx].nCharOwner = gProfile.SkirmishPlayerHealth[nIdx].nCharOwner;
			CachedGameProfile.SkirmishPlayerHealth[nIdx].Health = gProfile.SkirmishPlayerHealth[nIdx].Health;
			CachedGameProfile.SkirmishPlayerHealth[nIdx].Score = gProfile.SkirmishPlayerHealth[nIdx].Score;
		}
		CachedGameProfile.SkirmishSavedWeapons.Length = gProfile.SkirmishSavedWeapons.Length;
		for (nIdx = 0; nIdx < gProfile.SkirmishSavedWeapons.Length; nIdx++)
		{
			CachedGameProfile.SkirmishSavedWeapons[nIdx].nCharOwner = gProfile.SkirmishSavedWeapons[nIdx].nCharOwner;
			CachedGameProfile.SkirmishSavedWeapons[nIdx].WeaponClass = gProfile.SkirmishSavedWeapons[nIdx].WeaponClass;
			CachedGameProfile.SkirmishSavedWeapons[nIdx].TotalAmmo = gProfile.SkirmishSavedWeapons[nIdx].TotalAmmo;
			CachedGameProfile.SkirmishSavedWeapons[nIdx].ClipAmmo = gProfile.SkirmishSavedWeapons[nIdx].ClipAmmo;
			CachedGameProfile.SkirmishSavedWeapons[nIdx].bActive = gProfile.SkirmishSavedWeapons[nIdx].bActive;
		}
		CachedGameProfile.SkirmishSavedInventory.Length = gProfile.SkirmishSavedInventory.Length;
		for (nIdx = 0; nIdx < gProfile.SkirmishSavedInventory.Length; nIdx++)
		{
			CachedGameProfile.SkirmishSavedInventory[nIdx].nCharOwner = gProfile.SkirmishSavedInventory[nIdx].nCharOwner;
			CachedGameProfile.SkirmishSavedInventory[nIdx].InventoryClass = gProfile.SkirmishSavedInventory[nIdx].InventoryClass;
			CachedGameProfile.SkirmishSavedInventory[nIdx].Quantity = gProfile.SkirmishSavedInventory[nIdx].Quantity;
		}
		CachedGameProfile.SkirmishSavedSecondaryInventory.Length = gProfile.SkirmishSavedSecondaryInventory.Length;
		for (nIdx = 0; nIdx < gProfile.SkirmishSavedSecondaryInventory.Length; nIdx++)
		{
			CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].nCharOwner = gProfile.SkirmishSavedSecondaryInventory[nIdx].nCharOwner;
			CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].InventoryClass = gProfile.SkirmishSavedSecondaryInventory[nIdx].InventoryClass;
			CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].Quantity = gProfile.SkirmishSavedSecondaryInventory[nIdx].Quantity;
		}
		CachedGameProfile.SkirmishSavedValues.Length = gProfile.SkirmishSavedValues.Length;
		for (nIdx = 0; nIdx < gProfile.SkirmishSavedValues.Length; nIdx++)
		{
			CachedGameProfile.SkirmishSavedValues[nIdx].ValueName = gProfile.SkirmishSavedValues[nIdx].ValueName;
			CachedGameProfile.SkirmishSavedValues[nIdx].nValue = gProfile.SkirmishSavedValues[nIdx].nValue;
		}
	}
}

function UncacheGameProfile( GameProfile gProfile )
{
	local int			nIdx;
//	local int			nIdx2;

	if (gProfile != None)
	{
		gProfile.GameName = CachedGameProfile.GameName;
		gProfile.bDisplayedVictory = CachedGameProfile.bDisplayedVictory;
		gProfile.LastMissionCompleted = CachedGameProfile.LastMissionCompleted;
		gProfile.LastDifficultyCompleted = CachedGameProfile.LastDifficultyCompleted;
		gProfile.MenuCameraView = CachedGameProfile.MenuCameraView;
//		for (nIdx = 0; nIdx < MISSION_COUNT; nIdx++)
//		{
//			gProfile.SetMissionStat( nIdx, CachedGameProfile.MissionStats[nIdx] );
//		}
		gProfile.SaveMissionName = CachedGameProfile.SaveMissionName;
		gProfile.SaveMissionDifficulty = CachedGameProfile.SaveMissionDifficulty;
		gProfile.SaveMissionCheckpoint = CachedGameProfile.SaveMissionCheckpoint;
		
		gProfile.SquadmateHasDied = CachedGameProfile.SquadmateHasDied;
		
		gProfile.nCheckpointReloads = CachedGameProfile.nCheckpointReloads;
		gProfile.SavedPawns.Length = CachedGameProfile.SavedPawns.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SavedPawns.Length; nIdx++)
		{
			gProfile.SavedPawns[nIdx].Tag = CachedGameProfile.SavedPawns[nIdx].Tag;
			gProfile.SavedPawns[nIdx].Health = CachedGameProfile.SavedPawns[nIdx].Health;
			gProfile.SavedPawns[nIdx].default_Health = CachedGameProfile.SavedPawns[nIdx].default_Health;
			gProfile.SavedPawns[nIdx].bFriendly = CachedGameProfile.SavedPawns[nIdx].bFriendly;
		}
		gProfile.PlayerHealth = CachedGameProfile.PlayerHealth;
		gProfile.SavedWeapons.Length = CachedGameProfile.SavedWeapons.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SavedWeapons.Length; nIdx++)
		{
			gProfile.SavedWeapons[nIdx].WeaponClass = CachedGameProfile.SavedWeapons[nIdx].WeaponClass;
			gProfile.SavedWeapons[nIdx].TotalAmmo = CachedGameProfile.SavedWeapons[nIdx].TotalAmmo;
			gProfile.SavedWeapons[nIdx].ClipAmmo = CachedGameProfile.SavedWeapons[nIdx].ClipAmmo;
			gProfile.SavedWeapons[nIdx].bActive = CachedGameProfile.SavedWeapons[nIdx].bActive;
		}
		gProfile.SavedInventory.Length = CachedGameProfile.SavedInventory.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SavedInventory.Length; nIdx++)
		{
			gProfile.SavedInventory[nIdx].InventoryClass = CachedGameProfile.SavedInventory[nIdx].InventoryClass;
			gProfile.SavedInventory[nIdx].Quantity = CachedGameProfile.SavedInventory[nIdx].Quantity;
		}
		gProfile.SavedSecondaryInventory.Length = CachedGameProfile.SavedSecondaryInventory.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SavedSecondaryInventory.Length; nIdx++)
		{
			gProfile.SavedSecondaryInventory[nIdx].InventoryClass = CachedGameProfile.SavedSecondaryInventory[nIdx].InventoryClass;
			gProfile.SavedSecondaryInventory[nIdx].Quantity = CachedGameProfile.SavedSecondaryInventory[nIdx].Quantity;
		}
		gProfile.SavedValues.Length = CachedGameProfile.SavedValues.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SavedValues.Length; nIdx++)
		{
			gProfile.SavedValues[nIdx].ValueName = CachedGameProfile.SavedValues[nIdx].ValueName;
			gProfile.SavedValues[nIdx].nValue = CachedGameProfile.SavedValues[nIdx].nValue;
		}

		gProfile.SkirmishMissionName = CachedGameProfile.SkirmishMissionName;
		gProfile.SkirmishMissionCheckpoint = CachedGameProfile.SkirmishMissionCheckpoint;
		gProfile.SkirmishPawnRespawn = CachedGameProfile.SkirmishPawnRespawn;
		
		gProfile.nSkirmishCheckpointReloads = CachedGameProfile.nSkirmishCheckpointReloads;
		gProfile.SkirmishSavedPawns.Length = CachedGameProfile.SkirmishSavedPawns.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedPawns.Length; nIdx++)
		{
			gProfile.SkirmishSavedPawns[nIdx].nCharOwner = CachedGameProfile.SkirmishSavedPawns[nIdx].nCharOwner;
			gProfile.SkirmishSavedPawns[nIdx].Health = CachedGameProfile.SkirmishSavedPawns[nIdx].Health;
			gProfile.SkirmishSavedPawns[nIdx].nType = CachedGameProfile.SkirmishSavedPawns[nIdx].nType;
			gProfile.SkirmishSavedPawns[nIdx].bFriendly = CachedGameProfile.SkirmishSavedPawns[nIdx].bFriendly;
		}
		gProfile.SkirmishPlayerHealth.Length = CachedGameProfile.SkirmishPlayerHealth.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishPlayerHealth.Length; nIdx++)
		{
			gProfile.SkirmishPlayerHealth[nIdx].nCharOwner = CachedGameProfile.SkirmishPlayerHealth[nIdx].nCharOwner;
			gProfile.SkirmishPlayerHealth[nIdx].Health = CachedGameProfile.SkirmishPlayerHealth[nIdx].Health;
			gProfile.SkirmishPlayerHealth[nIdx].Score = CachedGameProfile.SkirmishPlayerHealth[nIdx].Score;
		}
		gProfile.SkirmishSavedWeapons.Length = CachedGameProfile.SkirmishSavedWeapons.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedWeapons.Length; nIdx++)
		{
			gProfile.SkirmishSavedWeapons[nIdx].nCharOwner = CachedGameProfile.SkirmishSavedWeapons[nIdx].nCharOwner;
			gProfile.SkirmishSavedWeapons[nIdx].WeaponClass = CachedGameProfile.SkirmishSavedWeapons[nIdx].WeaponClass;
			gProfile.SkirmishSavedWeapons[nIdx].TotalAmmo = CachedGameProfile.SkirmishSavedWeapons[nIdx].TotalAmmo;
			gProfile.SkirmishSavedWeapons[nIdx].ClipAmmo = CachedGameProfile.SkirmishSavedWeapons[nIdx].ClipAmmo;
			gProfile.SkirmishSavedWeapons[nIdx].bActive = CachedGameProfile.SkirmishSavedWeapons[nIdx].bActive;
		}
		gProfile.SkirmishSavedInventory.Length = CachedGameProfile.SkirmishSavedInventory.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedInventory.Length; nIdx++)
		{
			gProfile.SkirmishSavedInventory[nIdx].nCharOwner = CachedGameProfile.SkirmishSavedInventory[nIdx].nCharOwner;
			gProfile.SkirmishSavedInventory[nIdx].InventoryClass = CachedGameProfile.SkirmishSavedInventory[nIdx].InventoryClass;
			gProfile.SkirmishSavedInventory[nIdx].Quantity = CachedGameProfile.SkirmishSavedInventory[nIdx].Quantity;
		}
		gProfile.SkirmishSavedSecondaryInventory.Length = CachedGameProfile.SkirmishSavedSecondaryInventory.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedSecondaryInventory.Length; nIdx++)
		{
			gProfile.SkirmishSavedSecondaryInventory[nIdx].nCharOwner = CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].nCharOwner;
			gProfile.SkirmishSavedSecondaryInventory[nIdx].InventoryClass = CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].InventoryClass;
			gProfile.SkirmishSavedSecondaryInventory[nIdx].Quantity = CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].Quantity;
		}
		gProfile.SkirmishSavedValues.Length = CachedGameProfile.SkirmishSavedValues.Length;
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedValues.Length; nIdx++)
		{
			gProfile.SkirmishSavedValues[nIdx].ValueName = CachedGameProfile.SkirmishSavedValues[nIdx].ValueName;
			gProfile.SkirmishSavedValues[nIdx].nValue = CachedGameProfile.SkirmishSavedValues[nIdx].nValue;
		}
	}
}

function LaunchCreditsMovie(optional bool bNoSkip)
{
	//DLEVY try captioned video playback
/*
CEK: removing threaded playback, reverting to old method until the movies render properly
	if (bNoSkip)
		ConsoleCommand("PLAYMOVIECAPTIONED ..\\media\\opening_credits.bik 0 0 0 0 0 640 480");
	else
		ConsoleCommand("PLAYMOVIECAPTIONED ..\\media\\opening_credits.bik 0 1 0 0 0 640 480");
*/
	if (bNoSkip)
		ConsoleCommand("PLAYMOVIE ..\\media\\opening_credits.bik 0 0 0 0 0 640 480");
	else
		ConsoleCommand("PLAYMOVIE ..\\media\\opening_credits.bik 0 1 0 0 0 640 480");
}

static function name GetCameraView(int currentMap)
{
	return '';
}

function int GetCheckpointID()
{
	local GameProfile	gProfile;
	
	if (Level.NetMode != NM_StandAlone)
	{
		return 0;
	}
	if (Level.DebugCheckpointID >= 0)
	{
		return Level.DebugCheckpointID;
	}
	if (Level.CheckpointID < 0)
	{
		return 0;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.GetLevelFileName() == CachedGameProfile.SaveMissionName) && (Level.DifficultyLevel == CachedGameProfile.SaveMissionDifficulty))
		return CachedGameProfile.SaveMissionCheckpoint;
	else
		return 0;
}

function int SkirmishGetCheckpointID()
{
	local GameProfile	gProfile;
	
	if (!Level.Game.IsA('WargameSkirmish'))
	{
		return 0;
	}
	log(self$".SkirmishGetCheckpointID1()");
	if (Level.SkirmishDebugCheckpointID >= 0)
	{
		return Level.SkirmishDebugCheckpointID;
	}
	log(self$".SkirmishGetCheckpointID2()");
	if (Level.SkirmishCheckpointID < 0)
	{
		return 0;
	}
	log(self$".SkirmishGetCheckpointID3()");
	if (!(Level.Game.CanUseCheckpoints( -1 )))
	{
		return 0;
	}
	log(self$".SkirmishGetCheckpointID4()");
	
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if (Level.GetLevelFileName() == CachedGameProfile.SkirmishMissionName)
	{
		log(self$".SkirmishGetCheckpointID5()");
		return CachedGameProfile.SkirmishMissionCheckpoint;
	}
	else
	{
		log(self$".SkirmishGetCheckpointID6() - "$Level.GetLevelFileName()$" - "$CachedGameProfile.SkirmishMissionName);
		return 0;
	}
}

function int SkirmishLastSavedCheckpointID()
{
	local GameProfile	gProfile;
	
	if (!Level.Game.IsA('WargameSkirmish'))
	{
		return 0;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if (Level.GetLevelFileName() == CachedGameProfile.SkirmishMissionName)
		return CachedGameProfile.SkirmishMissionCheckpoint;
	else
		return 0;
}

function ClearCheckpointData( GameProfile gProfile )
{
	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	
	if (gProfile != None)
	{
		CachedGameProfile.ClearCheckpointReload();
		if (CachedGameProfile == None)
		{
			CacheGameProfile( gProfile );
		}
		CachedGameProfile.ClearPawnSaveList();
		CachedGameProfile.ClearInventorySaveLists();
		CachedGameProfile.ClearValueSaveList();

		CachedGameProfile.SaveMissionName = "";
		CachedGameProfile.SaveMissionCheckpoint = 0;
		CachedGameProfile.SquadmateHasDied = false;
		
		UncacheGameProfile( gProfile );
	}
}

function SkirmishClearCheckpointData( GameProfile gProfile )
{
	if (gProfile != None)
	{
		CachedGameProfile.SkirmishClearCheckpointReload();
		if (CachedGameProfile == None)
		{
			CacheGameProfile( gProfile );
		}
		CachedGameProfile.SkirmishClearPawnSaveList();
		CachedGameProfile.SkirmishClearPlayerSaveList();
		CachedGameProfile.SkirmishClearInventorySaveLists();
		CachedGameProfile.SkirmishClearValueSaveList();

		CachedGameProfile.SkirmishMissionName = "";
		CachedGameProfile.SkirmishMissionCheckpoint = 0;
		CachedGameProfile.SkirmishPawnRespawn = false;
		
		UncacheGameProfile( gProfile );
	}
}

function SaveCheckpointID( int nCheckpointID )
{
	local GameProfile	gProfile;
	local Pawn			aPawn;
	local int			nIdx, nIdx2;
	local Inventory		aWeapon;
	local bool			bFound, bActive;

	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
	if (gProfile != None)
	{
		if (CachedGameProfile == None)
		{
			CacheGameProfile( gProfile );
		}
		nIdx = 0;
		if ((Level.GetLevelFileName() != CachedGameProfile.SaveMissionName) || (Level.DifficultyLevel != CachedGameProfile.SaveMissionDifficulty))
		{
			CachedGameProfile.ClearPawnSaveList();
		}
		CachedGameProfile.ClearInventorySaveLists();
		foreach DynamicActors( class'Pawn', aPawn )
		{
			if (aPawn.IsA('gbxPawn'))
			{
				if (aPawn.Controller.IsA('PlayerController'))
				{
					CachedGameProfile.AddSavedPlayer( aPawn.Health );
					aWeapon = aPawn.Inventory;
					while (aWeapon != None)
					{
						if (aWeapon.IsA('Weapon'))
						{
							if (aWeapon == aPawn.Weapon)
								bActive = true;
							else
								bActive = false;
							CachedGameProfile.AddSavedWeapon( Weapon(aWeapon).Class, Weapon(aWeapon).Ammo[0].AmmoAmount, Weapon(aWeapon).ClipAmt, bActive );
						}
						else if (aWeapon.IsA('Powerups'))
						{
							CachedGameProfile.AddSavedInventory( aWeapon.Class, Powerups(aWeapon).NumCopies );
						}
						aWeapon = aWeapon.Inventory;
					}
					for (nIdx2 = 0; nIdx2 < 4; nIdx2++)
					{
						aWeapon = aPawn.SecondaryInventory[nIdx2];
						while (aWeapon != None)
						{
							if (aWeapon.IsA('Powerups'))
							{
								CachedGameProfile.AddSavedSecondaryInventory( aWeapon.Class, Powerups(aWeapon).NumCopies );
							}
							else
							{
								CachedGameProfile.AddSavedSecondaryInventory( aWeapon.Class, 1 );
							}
							aWeapon = aWeapon.Inventory;
						}
					}
				}
				else
				{
					if (aPawn.PawnTeam == TEAM_US)
					{
						CachedGameProfile.AddSavedPawn( aPawn.Tag, aPawn.Health, aPawn.default.Health, true );
					}
					else
					{
						CachedGameProfile.AddSavedPawn( aPawn.Tag, aPawn.Health, aPawn.default.Health, false );
					}
				}
				nIdx++;
			}
		}

		for (nIdx = 0; nIdx < CachedValues.Length; nIdx++)
		{
			bFound = false;
			for (nIdx2 = 0; nIdx2 < CachedGameProfile.SavedValues.Length; nIdx2++)
			{
				if (CachedValues[nIdx].ValueName == CachedGameProfile.SavedValues[nIdx2].ValueName)
				{
					CachedGameProfile.SavedValues[nIdx2].nValue = CachedValues[nIdx].nValue;
					bFound = true;
					break;
				}
			}
			if (!bFound)
			{
				CachedGameProfile.SavedValues.Length = CachedGameProfile.SavedValues.Length + 1;
				CachedGameProfile.SavedValues[CachedGameProfile.SavedValues.Length - 1].ValueName = CachedValues[nIdx].ValueName;
				CachedGameProfile.SavedValues[CachedGameProfile.SavedValues.Length - 1].nValue = CachedValues[nIdx].nValue;
			}
		}
		
		CachedGameProfile.SaveMissionName = Level.GetLevelFileName();
		CachedGameProfile.SaveMissionDifficulty = Level.DifficultyLevel;
		CachedGameProfile.SaveMissionCheckpoint = nCheckpointID;
		if (bSquadmateHasDied)
		{
			CachedGameProfile.SquadmateHasDied = true;
		}
		CachedGameProfile.ClearCheckpointReload();
		
		UncacheGameProfile( gProfile );
		class'GameProfile'.Static.UnloadProfile( Level, gProfile, true );
	}
}

function SaveCheckpointIDCustom( int nCheckpointID, string szCustomMapName )
{
	local GameProfile	gProfile;
	local Pawn			aPawn;
	local int			nIdx, nIdx2;
	local Inventory		aWeapon;
	local bool			bFound, bActive;

	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
	if (gProfile != None)
	{
		if (CachedGameProfile == None)
		{
			CacheGameProfile( gProfile );
		}
		nIdx = 0;
		if ((Level.GetLevelFileName() != CachedGameProfile.SaveMissionName) || (Level.DifficultyLevel != CachedGameProfile.SaveMissionDifficulty))
		{
			CachedGameProfile.ClearPawnSaveList();
		}
		CachedGameProfile.ClearInventorySaveLists();
		foreach DynamicActors( class'Pawn', aPawn )
		{
			if (aPawn.IsA('gbxPawn'))
			{
				if (aPawn.Controller.IsA('PlayerController'))
				{
					CachedGameProfile.AddSavedPlayer( aPawn.Health );
					aWeapon = aPawn.Inventory;
					while (aWeapon != None)
					{
						if (aWeapon.IsA('Weapon'))
						{
							if (aWeapon == aPawn.Weapon)
								bActive = true;
							else
								bActive = false;
							// GBX:PAD: Saving a turret weapon is not so good, so filter these out.
							if (!(aWeapon.IsA('TurretWeapon')))
							{
								CachedGameProfile.AddSavedWeapon( Weapon(aWeapon).Class, Weapon(aWeapon).Ammo[0].AmmoAmount, Weapon(aWeapon).ClipAmt, bActive );
							}
						}
						else if (aWeapon.IsA('Powerups'))
						{
							CachedGameProfile.AddSavedInventory( aWeapon.Class, Powerups(aWeapon).NumCopies );
						}
						aWeapon = aWeapon.Inventory;
					}
					for (nIdx2 = 0; nIdx2 < 4; nIdx2++)
					{
						aWeapon = aPawn.SecondaryInventory[nIdx2];
						while (aWeapon != None)
						{
							if (aWeapon.IsA('Powerups'))
							{
								CachedGameProfile.AddSavedSecondaryInventory( aWeapon.Class, Powerups(aWeapon).NumCopies );
							}
							else
							{
								CachedGameProfile.AddSavedSecondaryInventory( aWeapon.Class, 1 );
							}
							aWeapon = aWeapon.Inventory;
						}
					}
				}
				else
				{
					if (aPawn.PawnTeam == TEAM_US)
					{
						CachedGameProfile.AddSavedPawn( aPawn.Tag, aPawn.Health, aPawn.default.Health, true );
					}
					else
					{
						CachedGameProfile.AddSavedPawn( aPawn.Tag, aPawn.Health, aPawn.default.Health, false );
					}
				}
				nIdx++;
			}
		}

		for (nIdx = 0; nIdx < CachedValues.Length; nIdx++)
		{
			bFound = false;
			for (nIdx2 = 0; nIdx2 < CachedGameProfile.SavedValues.Length; nIdx2++)
			{
				if (CachedValues[nIdx].ValueName == CachedGameProfile.SavedValues[nIdx2].ValueName)
				{
					CachedGameProfile.SavedValues[nIdx2].nValue = CachedValues[nIdx].nValue;
					bFound = true;
					break;
				}
			}
			if (!bFound)
			{
				CachedGameProfile.SavedValues.Length = CachedGameProfile.SavedValues.Length + 1;
				CachedGameProfile.SavedValues[CachedGameProfile.SavedValues.Length - 1].ValueName = CachedValues[nIdx].ValueName;
				CachedGameProfile.SavedValues[CachedGameProfile.SavedValues.Length - 1].nValue = CachedValues[nIdx].nValue;
			}
		}
		
		CachedGameProfile.SaveMissionName = szCustomMapName;
		CachedGameProfile.SaveMissionDifficulty = Level.DifficultyLevel;
		CachedGameProfile.SaveMissionCheckpoint = nCheckpointID;
		if (bSquadmateHasDied)
		{
			CachedGameProfile.SquadmateHasDied = true;
		}
		CachedGameProfile.ClearCheckpointReload();
		
		UncacheGameProfile( gProfile );
		class'GameProfile'.Static.UnloadProfile( Level, gProfile, true );
	}
}

function SkirmishSaveCheckpointID( int nCheckpointID )
{
	local GameProfile	gProfile;
	local Pawn			aPawn, aLeaderPawn;
	local int			nIdx, nIdx2;
	local Inventory		aWeapon;
	local bool			bFound, bActive;

	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return;
	}
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
	if (gProfile != None)
	{
		if (CachedGameProfile == None)
		{
			CacheGameProfile( gProfile );
		}
		
		nIdx = 0;
		CachedGameProfile.SkirmishClearPlayerSaveList();
		CachedGameProfile.SkirmishClearPawnSaveList();
		CachedGameProfile.SkirmishClearInventorySaveLists();
		foreach DynamicActors( class'Pawn', aPawn )
		{
			if (aPawn.IsA('gbxPawn'))
			{
				if (aPawn.Controller.IsA('PlayerController'))
				{
					if (aPawn.Controller.PlayerReplicationInfo == None)
					{
						CachedGameProfile.SkirmishAddSavedPlayer( aPawn.Controller, aPawn.Health, 0 );
					}
					else
					{
						CachedGameProfile.SkirmishAddSavedPlayer( aPawn.Controller, aPawn.Health, aPawn.Controller.PlayerReplicationInfo.Score );
					}
					aWeapon = aPawn.Inventory;
					while (aWeapon != None)
					{
						if (aWeapon.IsA('Weapon'))
						{
							if (aWeapon == aPawn.Weapon)
								bActive = true;
							else
								bActive = false;
							// GBX:PAD: Saving a turret weapon is not so good, so filter these out.
							if (!(aWeapon.IsA('TurretWeapon')))
							{
								CachedGameProfile.SkirmishAddSavedWeapon( aPawn.Controller, Weapon(aWeapon).Class, Weapon(aWeapon).Ammo[0].AmmoAmount, Weapon(aWeapon).ClipAmt, bActive );
							}
						}
						else if (aWeapon.IsA('Powerups'))
						{
							CachedGameProfile.SkirmishAddSavedInventory( aPawn.Controller, aWeapon.Class, Powerups(aWeapon).NumCopies );
						}
						aWeapon = aWeapon.Inventory;
					}
					for (nIdx2 = 0; nIdx2 < 4; nIdx2++)
					{
						aWeapon = aPawn.SecondaryInventory[nIdx2];
						while (aWeapon != None)
						{
							if (aWeapon.IsA('Powerups'))
							{
								CachedGameProfile.SkirmishAddSavedSecondaryInventory( aPawn.Controller, aWeapon.Class, Powerups(aWeapon).NumCopies );
							}
							else
							{
								CachedGameProfile.SkirmishAddSavedSecondaryInventory( aPawn.Controller, aWeapon.Class, 1 );
							}
							aWeapon = aWeapon.Inventory;
						}
					}
				}
				else
				{
					aLeaderPawn = aPawn.GetPlayerLeader();
					if (aLeaderPawn != None)
					{
						if (Level.Game.IsPawnOnSameTeamAsPlayer( aPawn ))
						{
							CachedGameProfile.SkirmishAddSavedPawn( aLeaderPawn.Controller, aPawn.Health, aPawn.GetFireTeamType(), true );
						}
					}
				}
				nIdx++;
			}
		}

		for (nIdx = 0; nIdx < CachedValues.Length; nIdx++)
		{
			bFound = false;
			for (nIdx2 = 0; nIdx2 < CachedGameProfile.SkirmishSavedValues.Length; nIdx2++)
			{
				if (CachedValues[nIdx].ValueName == CachedGameProfile.SkirmishSavedValues[nIdx2].ValueName)
				{
					CachedGameProfile.SkirmishSavedValues[nIdx2].nValue = CachedValues[nIdx].nValue;
					bFound = true;
					break;
				}
			}
			if (!bFound)
			{
				CachedGameProfile.SkirmishSavedValues.Length = CachedGameProfile.SkirmishSavedValues.Length + 1;
				CachedGameProfile.SkirmishSavedValues[CachedGameProfile.SkirmishSavedValues.Length - 1].ValueName = CachedValues[nIdx].ValueName;
				CachedGameProfile.SkirmishSavedValues[CachedGameProfile.SkirmishSavedValues.Length - 1].nValue = CachedValues[nIdx].nValue;
			}
		}
		
		CachedGameProfile.SkirmishMissionName = Level.GetLevelFileName();
		CachedGameProfile.SkirmishMissionCheckpoint = nCheckpointID;
		CachedGameProfile.SkirmishPawnRespawn = false;
		CachedGameProfile.SkirmishClearCheckpointReload();
		
		UncacheGameProfile( gProfile );
		class'GameProfile'.Static.UnloadProfile( Level, gProfile, true );
	}
}

function bool GetCheckpointPawnHealth( name szTag, out int nHealth )
{
	local GameProfile	gProfile;
	local int			nIdx;
	local bool			bReturn;

	if (Level.NetMode != NM_StandAlone)
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.DebugCheckpointID >= 0) || (CachedGameProfile.SaveMissionCheckpoint <= 0))
	{
		return false;
	}
	bReturn = false;
	
	if ((Level.GetLevelFileName() == CachedGameProfile.SaveMissionName) && (Level.DifficultyLevel == CachedGameProfile.SaveMissionDifficulty))
	{
		for( nIdx = 0; nIdx < CachedGameProfile.SavedPawns.Length; nIdx++ )
		{
			if (CachedGameProfile.SavedPawns[nIdx].Tag == szTag)
			{
				nHealth = CachedGameProfile.SavedPawns[nIdx].Health;
				bReturn = true;
			}
		}
	}
	return bReturn;
}

function bool SkirmishGetCheckpointPawnHealth( AnimPawn PlayerPawn, int nDesiredIdx, int nType, out int nHealth )
{
	local GameProfile	gProfile;
	local int			nIdx, nListIdx;
	local bool			bReturn;
	local int			nCharType;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.SkirmishDebugCheckpointID >= 0) || (CachedGameProfile.SkirmishMissionCheckpoint <= 0))
	{
		return false;
	}
	bReturn = false;
	
	if (PlayerPawn != None)
	{
		nCharType = PlayerPawn.m_nCharType;
	}

	nListIdx = 0;
	if (Level.GetLevelFileName() == CachedGameProfile.SkirmishMissionName)
	{
		for( nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedPawns.Length; nIdx++ )
		{
			if (CachedGameProfile.SkirmishSavedPawns[nIdx].nType == nType)
			{
				if (nListIdx == nDesiredIdx)
				{
					nHealth = CachedGameProfile.SkirmishSavedPawns[nIdx].Health;
					bReturn = true;
					break;
				}
				else
				{
					nListIdx++;
				}
			}
		}
	}
	return bReturn;
}

function bool GetCheckpointPlayerHealth( out int nHealth )
{
	local GameProfile	gProfile;
	local bool			bReturn;

	bReturn = false;
	if (Level.NetMode != NM_StandAlone)
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.DebugCheckpointID >= 0) || (CachedGameProfile.SaveMissionCheckpoint <= 0))
	{
		return false;
	}
	bReturn = false;
	
	if ((Level.GetLevelFileName() == CachedGameProfile.SaveMissionName) && (Level.DifficultyLevel == CachedGameProfile.SaveMissionDifficulty))
	{
		nHealth = CachedGameProfile.PlayerHealth;
		bReturn = true;
	}
	return bReturn;
}

function bool DidSquadmateDie()
{
	local GameProfile	gProfile;

	if (bSquadmateHasDied)
	{
		return true;
	}
	if (Level.NetMode != NM_StandAlone)
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	
	if ((Level.DebugCheckpointID >= 0) || (CachedGameProfile.SaveMissionCheckpoint <= 0))
	{
		return false;
	}
	
	if ((Level.GetLevelFileName() == CachedGameProfile.SaveMissionName) && (Level.DifficultyLevel == CachedGameProfile.SaveMissionDifficulty))
	{
		return CachedGameProfile.SquadmateHasDied;
	}
	return false;
}

function bool SkirmishGetCheckpointPlayerHealth( AnimPawn PlayerPawn, out int nHealth, out int nScore )
{
	local GameProfile	gProfile;
	local bool			bReturn;
	local int			nCharType, nIdx;
	
	bReturn = false;
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return false;
	}

	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.SkirmishDebugCheckpointID >= 0) || (CachedGameProfile.SkirmishMissionCheckpoint <= 0))
	{
		return false;
	}
	bReturn = false;
	
	if (PlayerPawn != None)
	{
		nCharType = PlayerPawn.m_nCharType;
	}
	
	if (Level.GetLevelFileName() == CachedGameProfile.SkirmishMissionName)
	{
		for( nIdx = 0; nIdx < CachedGameProfile.SkirmishPlayerHealth.Length; nIdx++ )
		{
			if (CachedGameProfile.SkirmishPlayerHealth[nIdx].nCharOwner == nCharType)
			{
				nHealth = CachedGameProfile.SkirmishPlayerHealth[nIdx].Health;
				nScore = CachedGameProfile.SkirmishPlayerHealth[nIdx].Score;
				bReturn = true;
				break;
			}
		}
		if (!bReturn)
		{
			nHealth = 100;
			nScore = 0;
			bReturn = true;
		}
	}
	return bReturn;
}

function bool EquipCheckpointPlayerInventory( Pawn aPlayerPawn )
{
	local GameProfile	gProfile;
	local Inventory		aWeapon, aSelectedWeapon;
	local bool			bReturn;
	local int			nIdx, nIdx2, nIdxEquipped, nQuantity;

	if (Level.NetMode != NM_StandAlone)
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.DebugCheckpointID >= 0) || (CachedGameProfile.SaveMissionCheckpoint <= 0))
	{
		return false;
	}
	bReturn = false;

	nIdx = -1;
	nIdxEquipped = -1;
	if ((Level.GetLevelFileName() == CachedGameProfile.SaveMissionName) && (Level.DifficultyLevel == CachedGameProfile.SaveMissionDifficulty))
	{
		for (nIdx = 0; nIdx < CachedGameProfile.SavedWeapons.Length; nIdx++)
		{
		    aWeapon = Weapon(aPlayerPawn.FindInventoryType(CachedGameProfile.SavedWeapons[nIdx].WeaponClass));
		    if (aWeapon == None)
		    {
				aWeapon = Spawn(CachedGameProfile.SavedWeapons[nIdx].WeaponClass);
				if ( aWeapon != None )
				{
					if (aWeapon.GiveTo(aPlayerPawn))
					{
						aWeapon.PickupFunction(aPlayerPawn);
					}
				}
			}
			if ( aWeapon != None )
			{
				Weapon(aWeapon).Ammo[0].AmmoAmount = CachedGameProfile.SavedWeapons[nIdx].TotalAmmo;
				Weapon(aWeapon).ClipAmt = CachedGameProfile.SavedWeapons[nIdx].ClipAmmo;
				aWeapon.Instigator = aPlayerPawn;
				if ((CachedGameProfile.SavedWeapons[nIdx].TotalAmmo > 0) || (CachedGameProfile.SavedWeapons[nIdx].ClipAmmo > 0))
				{
					if ((CachedGameProfile.SavedWeapons[nIdx].bActive) || (nIdxEquipped == -1))
					{
						nIdxEquipped = nIdx;
						aSelectedWeapon = aWeapon;
					}
				}
			}
		}
		
		if (nIdxEquipped >= 0)
		{
			if (aPlayerPawn.Weapon.Class != CachedGameProfile.SavedWeapons[nIdxEquipped].WeaponClass)
			{
				aPlayerPawn.Weapon.ClientState = WS_ReadyToFire;

				aPlayerPawn.PendingWeapon = Weapon(aSelectedWeapon);
				aPlayerPawn.ChangedWeapon();
			}
		}
		
		for (nIdx = 0; nIdx < CachedGameProfile.SavedInventory.Length; nIdx++)
		{
			nQuantity = CachedGameProfile.SavedInventory[nIdx].Quantity;
			
			for (nIdx2 = 0; nIdx2 < nQuantity; nIdx2++)
			{
				aWeapon = Spawn(CachedGameProfile.SavedInventory[nIdx].InventoryClass);
				if ( aWeapon != None )
				{
					if (aWeapon.GiveTo(aPlayerPawn))
					{
						aWeapon.PickupFunction(aPlayerPawn);
					}
					aWeapon.Instigator = aPlayerPawn;
				}
			}
		}
		
		for (nIdx = 0; nIdx < CachedGameProfile.SavedSecondaryInventory.Length; nIdx++)
		{
			nQuantity = CachedGameProfile.SavedSecondaryInventory[nIdx].Quantity;
			
			for (nIdx2 = 0; nIdx2 < nQuantity; nIdx2++)
			{
				aWeapon = Spawn(CachedGameProfile.SavedSecondaryInventory[nIdx].InventoryClass);
				if ( aWeapon != None )
				{
					if (aWeapon.GiveTo(aPlayerPawn))
					{
						aWeapon.PickupFunction(aPlayerPawn);
					}
					aWeapon.Instigator = aPlayerPawn;
				}
			}
		}
		
		bReturn = true;
	}
	return bReturn;
}

function bool SkirmishEquipCheckpointPlayerInventory( Pawn aPawn )
{
	local GameProfile	gProfile;
	local AnimPawn		aPlayerPawn;
	local Inventory		aWeapon, aSelectedWeapon;
	local bool			bReturn;
	local int			nIdx, nIdx2, nIdxEquipped, nQuantity;
	local int			nCharType;
	
	if (Level.NetMode == NM_Client)
	{
		return false;
	}
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.SkirmishDebugCheckpointID >= 0) || (CachedGameProfile.SkirmishMissionCheckpoint <= 0))
	{
		return false;
	}
	bReturn = false;

	aPlayerPawn = AnimPawn( aPawn );
	if (aPlayerPawn == None)
	{
		return false;
	}
	
	nCharType = aPlayerPawn.m_nCharType;
	
	nIdx = -1;
	nIdxEquipped = -1;
	if (Level.GetLevelFileName() == CachedGameProfile.SkirmishMissionName)
	{
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedWeapons.Length; nIdx++)
		{
			if (CachedGameProfile.SkirmishSavedWeapons[nIdx].nCharOwner == nCharType)
			{
				aWeapon = Weapon(aPlayerPawn.FindInventoryType(CachedGameProfile.SkirmishSavedWeapons[nIdx].WeaponClass));
				if (aWeapon == None)
				{
					aWeapon = Spawn(CachedGameProfile.SkirmishSavedWeapons[nIdx].WeaponClass, aPlayerPawn);
					if ( aWeapon != None )
					{
						if (aWeapon.GiveTo(aPlayerPawn))
						{
							aWeapon.PickupFunction(aPlayerPawn);
						}
					}
				}
				if ( aWeapon != None )
				{
					Weapon(aWeapon).Ammo[0].AmmoAmount = CachedGameProfile.SkirmishSavedWeapons[nIdx].TotalAmmo;
					Weapon(aWeapon).ClipAmt = CachedGameProfile.SkirmishSavedWeapons[nIdx].ClipAmmo;
//					aWeapon.Instigator = aPlayerPawn;
					if ((CachedGameProfile.SkirmishSavedWeapons[nIdx].TotalAmmo > 0) || (CachedGameProfile.SkirmishSavedWeapons[nIdx].ClipAmmo > 0))
					{
						if ((CachedGameProfile.SkirmishSavedWeapons[nIdx].bActive) || (nIdxEquipped == -1))
						{
							nIdxEquipped = nIdx;
							aSelectedWeapon = aWeapon;
						}
					}
				}
				bReturn = true;
			}
		}
/*
		if (nIdxEquipped >= 0)
		{
			if (aPlayerPawn.Weapon.Class != CachedGameProfile.SkirmishSavedWeapons[nIdxEquipped].WeaponClass)
			{
				aPlayerPawn.Weapon.ClientState = WS_ReadyToFire;

				aPlayerPawn.PendingWeapon = Weapon(aSelectedWeapon);
				aPlayerPawn.ChangedWeapon();
			}
		}
*/
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedInventory.Length; nIdx++)
		{
			if (CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].nCharOwner == nCharType)
			{
				nQuantity = CachedGameProfile.SkirmishSavedInventory[nIdx].Quantity;
				
				for (nIdx2 = 0; nIdx2 < nQuantity; nIdx2++)
				{
					aWeapon = Spawn(CachedGameProfile.SkirmishSavedInventory[nIdx].InventoryClass, aPlayerPawn);
					if ( aWeapon != None )
					{
						if (aWeapon.GiveTo(aPlayerPawn))
						{
							aWeapon.PickupFunction(aPlayerPawn);
						}
//						aWeapon.Instigator = aPlayerPawn;
					}
				}
				bReturn = true;
			}
		}
		
		for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedSecondaryInventory.Length; nIdx++)
		{
			if (CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].nCharOwner == nCharType)
			{
				nQuantity = CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].Quantity;
				
				for (nIdx2 = 0; nIdx2 < nQuantity; nIdx2++)
				{
					aWeapon = Spawn(CachedGameProfile.SkirmishSavedSecondaryInventory[nIdx].InventoryClass, aPlayerPawn);
					if ( aWeapon != None )
					{
						if (aWeapon.GiveTo(aPlayerPawn))
						{
							aWeapon.PickupFunction(aPlayerPawn);
						}
//						aWeapon.Instigator = aPlayerPawn;
					}
				}
				bReturn = true;
			}
		}
	}
	return bReturn;
}

function ClearCachedValues()
{
	local GameProfile	gProfile;
	
	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.SavedValues.Remove( 0, CachedGameProfile.SavedValues.Length );
	CachedValues.Remove( 0, CachedValues.Length );
}

function SkirmishClearCachedValues()
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.SkirmishSavedValues.Remove( 0, CachedGameProfile.SkirmishSavedValues.Length );
	CachedValues.Remove( 0, CachedValues.Length );
}

function AddCachedValue( name szValueName, int nValue )
{
//	local GameProfile	gProfile;
	local int	nIdx;
	
	if (!(Level.Game.CanUseCheckpoints(-1)))
	{
		return;
	}
//	if (CachedGameProfile == None)
//	{
//		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
//		if (gProfile != None)
//		{
//			CacheGameProfile( gProfile );
//			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
//		}
//	}
	for (nIdx = 0; nIdx < CachedValues.Length; nIdx++)
	{
		if (CachedValues[nIdx].ValueName == szValueName)
		{
			CachedValues[nIdx].nValue = nValue;
			return;
		}
	}
	
	CachedValues.Length = CachedValues.Length + 1;
	CachedValues[CachedValues.Length - 1].ValueName = szValueName;
	CachedValues[CachedValues.Length - 1].nValue = nValue;
}

function LoadSavedValues()
{
	local GameProfile	gProfile;
	
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
}

function bool GetCachedValue( name szValueName, out int nValue )
{
	local GameProfile	gProfile;
	local int	nIdx;
	
	if (Level.NetMode != NM_StandAlone)
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.DebugCheckpointID >= 0) || (CachedGameProfile.SaveMissionCheckpoint <= 0))
	{
		return false;
	}
	for (nIdx = 0; nIdx < CachedGameProfile.SavedValues.Length; nIdx++)
	{
		if (CachedGameProfile.SavedValues[nIdx].ValueName == szValueName)
		{
			nValue = CachedGameProfile.SavedValues[nIdx].nValue;
			return true;
		}
	}
	return false;
}

function bool SkirmishGetCachedValue( name szValueName, out int nValue )
{
	local GameProfile	gProfile;
	local int	nIdx;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	if ((Level.SkirmishDebugCheckpointID >= 0) || (CachedGameProfile.SkirmishMissionCheckpoint <= 0))
	{
		return false;
	}
	for (nIdx = 0; nIdx < CachedGameProfile.SkirmishSavedValues.Length; nIdx++)
	{
		if (CachedGameProfile.SkirmishSavedValues[nIdx].ValueName == szValueName)
		{
			nValue = CachedGameProfile.SkirmishSavedValues[nIdx].nValue;
			return true;
		}
	}
	return false;
}

function bool ShouldHelpWithCheckpoint()
{
	local GameProfile	gProfile;
	
	if ((Level.NetMode != NM_StandAlone) || (Level.DifficultyLevel == DIFF_Authentic))
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	return CachedGameProfile.ShouldHelpWithCheckpoint( Level );
}

function bool SkirmishShouldHelpWithCheckpoint()
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	return CachedGameProfile.SkirmishShouldHelpWithCheckpoint( Level );
}

function HelpWithCheckpoint()
{
	local GameProfile	gProfile;
	
	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.HelpWithCheckpoint( Level );
}

function SkirmishHelpWithCheckpoint()
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.SkirmishHelpWithCheckpoint( Level );
}

function IncrementCheckpointReload()
{
	local GameProfile	gProfile;
	
	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.IncrementCheckpointReload();
}

function SkirmishIncrementCheckpointReload()
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.SkirmishIncrementCheckpointReload();
}

function DisableCheckpointReload()
{
	local GameProfile	gProfile;
	
	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.DisableCheckpointReload();
}

function SkirmishDisableCheckpointReload()
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.SkirmishDisableCheckpointReload();
}

function ClearCheckpointReload()
{
	local GameProfile	gProfile;
	
	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.ClearCheckpointReload();
}

function SkirmishClearCheckpointReload()
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.SkirmishClearCheckpointReload();
}

function SkirmishSaveMapStats( int nMaxWaves, float flBestTime )
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	CachedGameProfile.SkirmishSaveMapStats( Level, nMaxWaves, flBestTime );
}

function bool SkirmishGetMapStats( out int nMaxWaves, out float flBestTime )
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return false;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	return CachedGameProfile.SkirmishGetMapStats( Level, nMaxWaves, flBestTime );
}

function bool SkirmishPawnRespawn()
{
	local GameProfile	gProfile;
	
	if (!(Level.Game.IsA('WargameSkirmish')))
	{
		return true;
	}
	if (CachedGameProfile == None)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
	}
	return CachedGameProfile.SkirmishPawnRespawn;
}

// =======================================================================================================================================================
// Mission list functionality
// =======================================================================================================================================================
function int FindCurrentMission()
{
    return FindMission( Level.GetLevelFileName() );
}

function int FindMission(string MapName)
{
	local int i;
	
	for (i=0; i<Missions.Length; i++)
	{
		if (MapName ~= Missions[i].Map)
			return i;
	}

	log("WARNING: gbxMissionMan unknown map " $MapName);

	return -1;
}

function bool MissionExists(int nMissionIdx)
{
	return (nMissionIdx >= 0) && (nMissionIdx < Missions.Length);
}

function bool MissionEnabled(int nMissionIdx)
{
	return GetMissionStyle(nMissionIdx) != ECIS_Disabled;
}

function string GetMissionName( int nMissionIdx )
{
	if (MissionExists(nMissionIdx))
	{
		return Missions[nMissionIdx].Map;
	}

	return "";
}

static function EChapterIconStyle sGetMissionStyle( int nMissionIdx )
{
	if ((nMissionIdx >= 0) && (nMissionIdx < default.Missions.Length))
	{
		return default.Missions[nMissionIdx].Style;
	}

	return ECIS_Disabled;
}

function EChapterIconStyle GetMissionStyle( int nMissionIdx )
{
	if (MissionExists(nMissionIdx))
	{
		return Missions[nMissionIdx].Style;
	}

	return ECIS_Disabled;
}

function string GetNextMission()
{
	return GetContinueMission( FindCurrentMission() );
}

function string GetContinueMission(int current, optional bool bWrap)
{
	local int i;
	local string result;

	i = GetContinueMissionIndex(current, bWrap);
	if (i != -1)
		result = Missions[i].Map;

	return result;
}

function int GetContinueMissionIndex(int current, optional bool bWrap)
{
	local int i, result;

	result = -1;
	for (i=current+1; i<Missions.Length; i++)
	{
		if (MissionEnabled(i))
		{
			result = i;
			break;
		}
	}

	if ((result == -1) && bWrap)
	{
		for (i=0; i<=current; i++)
		{
			if (MissionEnabled(i))
			{
				result = i;
				break;
			}
		}
	}

	return result;
}

function string GetFirstMission(int Difficulty)
{
	return GetContinueMission(-1);
}

function string MissionCompleted(optional bool bNoClearCheckpoint)
{
	local int i;
	local GameProfile gProfile;
	local string result;
	local BaseGUIController GUIController;
	local PlayerController PC;

	
	// Added for UTS Tracking.
	PC = Level.PlayerControllerList;
	if (PC != None)
	{
		GUIController = PC.GetGUIController();
	
		if (GUIController.bIsDemoVersion)
		{
			if (PC.Level.GetLevelFileName() == "D15_1130_BOOKENDS")
				ConsoleCommand("DEMO_LEVEL_END_INTRO");
		}
	}
	
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
	if (gProfile != None)
	{
		i = FindCurrentMission();
		if (i != -1)
		{
			result = gProfile.MissionCompleted( i, Level.DifficultyLevel );
			CacheGameProfile( gProfile );
			//gProfile.SetMissionInfoBaselines( i, Level.BestMissionTime, Level.TotalSquadMembersInMap );
			//gProfile.SetMissionTime( i, Level.TimeSeconds - Level.MissionStartTime );
			//gProfile.SetMissionSquadMembersInMap( i, Level.TotalSquadMembersInMap - Level.SquadMembersKilled );
			//gProfile.SetMissionPlayerShotsFired( i, Level.NumShotsFired );
			//gProfile.SetMissionPlayerShotsHit( i, Level.NumShotsHit );
			//gProfile.SetMissionPlayerShotsSuppression( i, Level.NumShotsSuppression );
			//gProfile.SetMissionAIShotsFired( i, Level.NumAIShotsFired );
			//gProfile.SetMissionAIShotsHit( i, Level.NumAIShotsHit );
			//gProfile.SetMissionAIShotsSuppression( i, Level.NumAIShotsSuppression );
		}

		if (!bNoClearCheckpoint)
			ClearCheckpointData( gProfile );

		class'GameProfile'.Static.UnloadProfile( Level, gProfile, true );
	}

	return result;
}

// rss: added new optional argument for mutator support
function LoadSPMap(string mapName, optional int difficulty, optional string mutNames)
{
	// get the map and maybe difficulty if we don't specify mapname...
	if (mapName == "")
	{
		mapName = GetNextMission();

		if (difficulty == EDifficulty.DIFF_Easy)
			difficulty = Level.DifficultyManager.GetDifficulty();
	}
    // rss: added support for mutators
	if ((mapName == CachedGameProfile.SaveMissionName) && (difficulty == CachedGameProfile.SaveMissionDifficulty))
		mapName = "open" @mapName $"?Difficulty=" $difficulty$"?Checkpoint=" $CachedGameProfile.SaveMissionDifficulty $mutNames;
	else
		mapName = "open" @mapName $"?Difficulty=" $difficulty $mutNames;
	
	log("=================================================");
	log("LoadSPMap (" $mapName $")");
	log("=================================================");
	ConsoleCommand(mapName);
}

function string GetLocalizedMissionString(int index, string key)
{
	local string result;

	if ((index >= 0) && (index < Missions.Length))
	{
		result = Localize("LevelInfo", key, Missions[index].Map);

		if (Left(result, 2) ~= "<?")
		{
			result = "";
			log("Unable to load mission string for index=" $index $", key=" $key, 'guilog');
		}
	}

	return result;
}

function string GetMissionTitle(int index)
{
	return GetLocalizedMissionString(index, "Title");
}
function string GetMissionDate(int index)
{
	return GetLocalizedMissionString(index, "TitleDate");
}
function string GetMissionCaption(int index)
{
	return GetLocalizedMissionString(index, "TitleCaption");
}
function string GetMissionImage(int index)
{
	return GetLocalizedMissionString(index, "TitleImage");
}

defaultproperties
{
	HartsockBornDate="July 26, 1922"
	PlayerRankName="Joe Hartsock"

	bHidden=true
}
