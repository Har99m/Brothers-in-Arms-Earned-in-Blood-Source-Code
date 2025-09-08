class Manifest extends Object
    native;

struct native MaaSkirmishMapStats
{
	var		string		MapName;
	var		int			nMaxWaves;
	var		int			flBestTime[4];
	var		int			HighestDifficulty;
};

const cNumLadders = 4;

struct native ManifestEntry
{
    var Object  		gProfile;
    var string  		GameName;
    var string  		ProfileName;
	var byte			bCompleted[4];			// has entire difficulty been completed?
	var byte			bCompletedFilm[4];		// how many film chapters have been completed?
	var int				LastMissionCompleted;	// mirrors GetContinueMission from profile

    var int     		Size; 
    var string  		Date;
    var string  		Time;
    var int     		Corrupt;

	// skirmish high-scores
	var int				SkirmishToDLevelSolo[2];	// US/DE
	var int				SkirmishToDLevelCoop[2];
	var	array<MaaSkirmishMapStats>	SkirmishMapStatsSaved;
};

var() transient const array<ManifestEntry> ManifestEntries;

event FillSavedGameInfo(int manifestIndex)
{
    local GameProfile gProfile;
    local ManifestEntry entry;
	local int i;

    entry = ManifestEntries[manifestIndex];

    gProfile = GameProfile(entry.gProfile);

	entry.ProfileName = gProfile.GetGameName();
	entry.LastMissionCompleted = gProfile.LastMissionCompleted;
	for (i=0; i<4; i++)
	{
		entry.bCompleted[i] = gProfile.CompletedDifficulty(EDifficulty(i));
		entry.bCompletedFilm[i] = gProfile.CompletedDifficulty(EDifficulty(i), true);
	}

	// skirmish high-score cache
	entry.SkirmishToDLevelSolo[0] = gProfile.SkirmishToDLevelSolo[0];
	entry.SkirmishToDLevelSolo[1] = gProfile.SkirmishToDLevelSolo[1];
	entry.SkirmishToDLevelCoop[0] = gProfile.SkirmishToDLevelCoop[0];
	entry.SkirmishToDLevelCoop[1] = gProfile.SkirmishToDLevelCoop[1];

	entry.SkirmishMapStatsSaved.Length = gProfile.SkirmishMapStatsSaved.Length;
	for (i=0; i<gProfile.SkirmishMapStatsSaved.Length; i++)
	{
		entry.SkirmishMapStatsSaved[i].MapName = gProfile.SkirmishMapStatsSaved[i].MapName;
		entry.SkirmishMapStatsSaved[i].nMaxWaves = gProfile.SkirmishMapStatsSaved[i].nMaxWaves;
		entry.SkirmishMapStatsSaved[i].flBestTime[0] = gProfile.SkirmishMapStatsSaved[i].flBestTime[0];
		entry.SkirmishMapStatsSaved[i].flBestTime[1] = gProfile.SkirmishMapStatsSaved[i].flBestTime[1];
		entry.SkirmishMapStatsSaved[i].flBestTime[2] = gProfile.SkirmishMapStatsSaved[i].flBestTime[2];
		entry.SkirmishMapStatsSaved[i].flBestTime[3] = gProfile.SkirmishMapStatsSaved[i].flBestTime[3];
		entry.SkirmishMapStatsSaved[i].HighestDifficulty = gProfile.SkirmishMapStatsSaved[i].HighestDifficulty;
	}

	ManifestEntries[manifestIndex] = entry;
}

function bool GetManifestEntry(out ManifestEntry entry, string ProfileName)
{
	local int i;

	for (i=0; i<ManifestEntries.Length; i++)
	{
		if (ManifestEntries[i].ProfileName == ProfileName)
		{
			entry = ManifestEntries[i];
			return true;
		}
	}

	log("Failed to find profile " $ProfileName $" in manifest.", 'guilog');
	return false;
}
function bool FindMapScores(out MaaSkirmishMapStats MapStats, Manifest.ManifestEntry mEntry, string mapName)
{
	local int i;

	for (i=0; i<mEntry.SkirmishMapStatsSaved.Length; i++)
	{
		if (mapName ~= mEntry.SkirmishMapStatsSaved[i].MapName)
		{
//			log("FindMapScores found " $mapName, 'guilog');
			MapStats = mEntry.SkirmishMapStatsSaved[i];
			return true;
		}
	}

//	log("FindMapScores failed for " $mapName, 'guilog');
	return false;
}

function int GetScore(Manifest.ManifestEntry mEntry, int modeChoice, string mapName, optional bool bCoop, optional int ToDIndex)
{
	local int result;
	local MaaSkirmishMapStats MapStats;

	result = -1;
	switch(modeChoice)
	{
		case 1:	// SGT_TimeChallenge
			if ((ToDIndex >= 0) && (ToDIndex <= 3) && FindMapScores(MapStats, mEntry, mapName))
				result = MapStats.flBestTime[ToDIndex];
			else
				result = 0;
			break;
		case 2:	// SGT_Defense
			if (FindMapScores(MapStats, mEntry, mapName))
				result = MapStats.nMaxWaves;
			else
				result = 0;
			break;

		case 3:	// SGT_TourOfDuty
			if (ToDIndex == 0)
			{
				if ( Left(mapName, 6) ~= "SKR_DE" )
					ToDIndex = 2;
				else
					ToDIndex = 1;
			}

			ToDIndex--;

			if (bCoop)
				result = mEntry.SkirmishToDLevelCoop[ToDIndex];
			else
				result = mEntry.SkirmishToDLevelSolo[ToDIndex];

			break;

		case 0:	// SGT_Objective
			if (FindMapScores(MapStats, mEntry, mapName))
				result = MapStats.HighestDifficulty;
			else
				result = 0;

			break;

		default:
			break;
	}

	return result;
}
