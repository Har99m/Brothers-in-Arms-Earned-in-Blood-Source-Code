// GEARBOX 2004-09-29 JWS created
class gbxLocalizedWaypointBeacon extends gbxWaypointBeacon
	native;

// properties
var() string LocalizationSectionName;	// Name of the section in the map's int file that contains the data for this beacon. Notably, the TitleString field
										// will be used to lookup in the int file

replication
{
	reliable if (bNetInitial && Role == ROLE_Authority)
		LocalizationSectionName;
}

simulated function String GetHumanReadableName()
{
	return Level.S_Localize(TitleString, , GetLocalizationSectionName());
}

simulated function string GetLocalizationSectionName()
{
	return LocalizationSectionName;
}

defaultproperties
{
	TitleString="BEACONNAME"
}