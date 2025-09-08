//Extended Version of the MPMissionList to build a single player mission list JER



class gbxSPMissionList extends gbxDisplayList;

var config array<MissionInfo>		SPMissions;

static function int GetMissionCount()
{
	GetSPMissions();

	return default.SPMissions.Length;
}

static function string GetMissionImageName( int index )
{
	GetSPMissions();

	if (IsIndexValid(index))
		return default.SPMissions[index].Image;

	return default.strUnknownMapTexture;
}

static function string GetMap( int index )
{
	GetSPMissions();

	if (IsIndexValid(index))
		return default.SPMissions[index].Map;

	return "";
}

static function string GetMissionName( int index, optional bool bLongName )
{
	GetSPMissions();

	if (IsIndexValid(index))
	{
		if (bLongName)
			return default.SPMissions[index].NameLong;
		else
			return default.SPMissions[index].Name;
	}

	return "";
}

static function int GetMissionID( int index )
{
	GetSPMissions();

	if (IsIndexValid(index))
		return default.SPMissions[index].ID;

	return 0;
}

static function string GetBriefing( int index )
{
	GetSPMissions();

	if (IsIndexValid(index))
		return default.SPMissions[index].Briefing;

	return "";
}

static function string FindMissionName( string mapFileName, optional bool bLongName )
{
	local int i;

	GetSPMissions();

	i = FindMapIndex( mapFileName );
	if (i != -1)
		return GetMissionName(i, bLongName);

	return mapFileName;
}

static function int FindMissionIndexFromID(int ID)
{
	GetSPMissions();

	return GetMissionByID(ID);
}

static function int FindMapIndex( string mapFileName )
{
	local int i;

	GetSPMissions();

	for (i=0; i<default.SPMissions.Length; i++)
	{
		if (default.SPMissions[i].Map ~= mapFileName)
			return i;
	}

	return -1;
}

private static function int GetMissionByID(int ID)
{
	local int i;

	for (i=0; i<default.SPMissions.Length; i++)
	{
		if (default.SPMissions[i].ID == ID )
			return i;
	}

	return -1;
}


private static function bool IsIndexValid(int index)
{
	return (index < default.SPMissions.Length) && (index >= 0);
}


static function GetSPMissions(optional bool bForceReload)
{
		default.bLoaded = true;
		default.SPMissions.Length = 0;

		ScanForContent();
}

static function InsertMission(MissionInfo newInfo)
{
	local int i;

	for (i=0; i<default.SPMissions.Length; i++)
	{
		if (default.SPMissions[i].Map ~= newInfo.Map)
			break;
	}

	log("InsertMission: Inserting mission " $newInfo.Map $" at index=" $i, 'guilog');
	default.SPMissions.Insert(i, 1);
	default.SPMissions[i] = newInfo;
}


event ParseContentFileInfoLine(string key, string line, string fileName)
{
	local MissionInfo newInfo;
	local string s;

	if (!(key ~= "SPMissions"))
		return;

	log("ParseContentFileInfoLine: key=" $key $", value=" $line, 'guilog');

    if( !Parse( line, "Map=", newInfo.Map) )
        return;

	if( Parse( line, "ID=", s) )
		newInfo.ID = int(s);

    if( !Parse( line, "Name=", newInfo.Name) )
        newInfo.Name = newInfo.Map;

    if( !Parse( line, "NameLong=", newInfo.NameLong) )
        newInfo.NameLong = newInfo.Name;

	Parse( line, "Image=", newInfo.Image);
	Parse( line, "Briefing=", newInfo.Briefing);

	InsertMission(newInfo);
}


