//=============================================================================
// gbxMPMPMissions
// Static class containing mission maps, names, descriptions, etc.
//=============================================================================
class gbxMPMissionList extends gbxDisplayList;

var config array<MissionInfo>		MPMissions;

static function int GetMissionCount()
{
	GetMPMissions();

	return default.MPMissions.Length;
}

static function string GetMissionImageName( int index )
{
	GetMPMissions();

	if (IsIndexValid(index))
		return default.MPMissions[index].Image;

	return default.strUnknownMapTexture;
}

static function string GetMap( int index )
{
	GetMPMissions();

	if (IsIndexValid(index))
		return default.MPMissions[index].Map;

	return "";
}

static function string GetMissionName( int index, optional bool bLongName )
{
	GetMPMissions();

	if (IsIndexValid(index))
	{
		if (bLongName)
			return default.MPMissions[index].NameLong;
		else
			return default.MPMissions[index].Name;
	}
		
	return "";
}

static function int GetMissionID( int index )
{
	GetMPMissions();

	if (IsIndexValid(index))
		return default.MPMissions[index].ID;

	return 0;
}

static function string GetBriefing( int index, optional string key )
{
	local string result;

	GetMPMissions();

	if (key == "") key = "MP";
	if (IsIndexValid(index))
	{
		result = GetLocalizedString(default.MPMissions[index].Map, key);
		if (result == "")
			result = default.MPMissions[index].Briefing;
	}

	return result;
}

static function string FindMissionName( string mapFileName, optional bool bLongName )
{
	local int i;

	GetMPMissions();

	i = FindMapIndex( mapFileName );
	if (i != -1)
		return GetMissionName(i, bLongName);

	return mapFileName;
}

static function int FindMissionIndexFromID(int ID)
{
	GetMPMissions();

	return GetMissionByID(ID);
}

static function int FindMapIndex( string mapFileName )
{
	local int i;

	GetMPMissions();

	for (i=0; i<default.MPMissions.Length; i++)
	{
		if (default.MPMissions[i].Map ~= mapFileName)
			return i;
	}

	return -1;
}

static function EMissionGameType GetGameType(int index)
{
	GetMPMissions();

	if (IsIndexValid(index))
		return default.MPMissions[index].GameType;

	return MGT_MP;
}

private static function int GetMissionByID(int ID)
{
	local int i;

	for (i=0; i<default.MPMissions.Length; i++)
	{
		if (default.MPMissions[i].ID == ID )
			return i;
	}

	return -1;
}


private static function bool IsIndexValid(int index)
{
	return (index < default.MPMissions.Length) && (index >= 0);
}

// localization
static function string GetLocalizedStringForIndex(int index, string key)
{
	local string result;

	if (IsIndexValid(index))
	{
		result = GetLocalizedString(default.MPMissions[index].Map, key);
	}

	return result;
}

static function string GetLocalizedString(string map, string key)
{
	local string result;

	result = Localize("MissionInfo", key, "S_" $map);

	if (Left(result, 2) ~= "<?")
	{
		log("Unable to load loc string for map=" $map $", key=" $key, 'guilog');
		result = "";
	}

	return result;
}

static function GetMPMissions(optional bool bForceReload)
{
	if (bForceReload || (!default.bLoaded && (default.MPMissions.Length == 0)))
	{
		default.bLoaded = true;
		default.MPMissions.Length = 0;

		ScanForContent();
	}
}

static function InsertMission(MissionInfo newInfo)
{
	local int i;

	for (i=0; i<default.MPMissions.Length; i++)
	{
		if (default.MPMissions[i].ID > newInfo.ID)
			break;
	}

	log("InsertMission: Inserting mission " $newInfo.Map $" at index=" $i, 'guilog');
	default.MPMissions.Insert(i, 1);
	default.MPMissions[i] = newInfo;
}

event ParseContentFileInfoLine(string key, string line, string fileName)
{
	local MissionInfo newInfo;
	local string s;

	if (!(key ~= "MPMissions"))
		return;

//	log("ParseContentFileInfoLine: key=" $key $", value=" $line, 'guilog');
	
    if( !Parse( line, "Map=", newInfo.Map) )
        return;

	if( Parse( line, "ID=", s) )
		newInfo.ID = int(s);
//  Removed check for ID rss
//	if ((newInfo.ID == 0) || (GetMissionByID(newInfo.ID) != -1))
//		return;

	Parse( line, "Briefing=", newInfo.Briefing);

	// localize some fields
	newInfo.Image = GetLocalizedString(newInfo.Map,"Image");
	newInfo.Name = GetLocalizedString(newInfo.Map,"Name");
	newInfo.NameLong = GetLocalizedString(newInfo.Map,"NameLong");

	// make sure we have sane defaults
	if (newInfo.Image == "")newInfo.Image = strUnknownMapTexture;

	if (newInfo.Name == "")
	{
		// try the old way (usually for test maps)
	    if( !Parse( line, "Name=", newInfo.Name) )
			newInfo.Name = newInfo.Map;
	}

	if (newInfo.NameLong == "")
	{
	    if( !Parse( line, "NameLong=", newInfo.NameLong) )
			newInfo.NameLong = newInfo.Name;
	}

	if (newInfo.Map ~= "SKR_Menu_Map")
		newInfo.GameType = MGT_Lobby;
	else if (Left(newInfo.Map, 6) ~= "SKR_US")
		newInfo.GameType = MGT_Skirmish_US;
	else if (Left(newInfo.Map, 6) ~= "SKR_DE")
		newInfo.GameType = MGT_Skirmish_DE;
	else
		newInfo.GameType = MGT_MP;

	InsertMission(newInfo);
}

defaultproperties
{
	strUnknownMapTexture="t_interface_mb.chaper_preview.mp_unknown_prev"
}