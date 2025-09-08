// GEARBOX 2004-06-17 JWS created
//
// usage: localized messages for McGuffin feedback when the trigger is hit
class gbxMcGuffinTriggerMessage extends gbxMcGuffinMessage;

// switch 0 - trigger hit (for a touch exit)
var string YouTouched;
var string AllyTouched;
var string EnemyTouched;

// switch 1 - explosives planted
var string YouPlanted;
var string AllyPlanted;
var Sound PlantedMcGuffinSound;
var string EnemyPlanted;

// switch 2 - explosives defused
var string YouDefused;
var string AllyDefused;
var Sound DefusedMcGuffinSound;
var string EnemyDefused;

// switch 3 - explosives exploded
var string YouExploded;
var string AllyExploded;
var string EnemyExploded;

// Removed because we decided this message is not useful. 2004-09-28 JWS
// switch 4 - your team can't win
//var localized string WrongTeam;

// Removed because this message is not used. 2004-09-29 JWS
// switch 5 - explosive already planted
//var string ExplosiveAlreadyPlanted;

// Removed because this message is not used - see Bug 2659. 2004-11-03 JWS
// switch 6 - explosive can't be defused
//var string ExplosiveCantBeDefused;

// switch 7 - explosives rearmed
var string YouRearmed;
var string AllyRearmed;
var Sound RearmedMcGuffinSound;
var string EnemyRearmed;

static simulated function ClientReceive( 
	PlayerController P,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	local bool isself, isally;
	
	Super.ClientReceive(P, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
	
	if (RelatedPRI_1 != None)
	{
		isself = static.IsPRISelf(P, RelatedPRI_1);

		if (isself)
		{
			isally = false;
		}
		else
		{
			isally = static.IsPRIAlly(P, RelatedPRI_1);
		}

		switch( Switch )
		{

			// explosives planted
		case 1:
			P.PlayOwnedSound( default.PlantedMcGuffinSound, SLOT_None,,,,, );
			break;


			// explosives defused
		case 2:
			P.PlayOwnedSound( default.DefusedMcGuffinSound, SLOT_None,,,,, );
			break;

			// explosives rearmed
		case 7:
			P.PlayOwnedSound( default.RearmedMcGuffinSound, SLOT_None,,,,, );
			break;
		}
	}
}

static function string GetMessageSectionName(Object Switch)
{
	local gbxMcGuffinDestinationBeacon beacon;
	local string sectionName;

	sectionName = default.MessageSectionName;

	if (Switch != None)
	{
		beacon = gbxMcGuffinDestinationBeacon(Switch);

		if (beacon != None)
		{
			sectionName = beacon.GetLocalizationSectionName();
		}
	}

	return sectionName;
}

// PRI1 is the player that generated the message
// OptionalObject is a gbxMcGuffinDestinationBeacon instance
static function string GetStringForPlayer(
	int Switch,
	PlayerReplicationInfo RelatedPRI_1, 
	PlayerReplicationInfo RelatedPRI_2,
	Object OptionalObject,
	PlayerController DisplayPlayer)
{
	local string msg;
	local gbxMcGuffinDestinationBeacon beacon;
	local bool isself, isally;
	local LevelInfo level;

	msg = "";
   	
	level = DisplayPlayer.Level;
   	
	beacon = gbxMcGuffinDestinationBeacon(OptionalObject);

	assert(beacon != None);
	
	if (RelatedPRI_1 != None)
	{
		isself = static.IsPRISelf(DisplayPlayer, RelatedPRI_1);

		if (isself)
		{
			isally = false;
		}
		else
		{
			isally = static.IsPRIAlly(DisplayPlayer, RelatedPRI_1);
		}

		switch (Switch)
		{
			// trigger hit (for a touch exit)
		case 0:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.YouTouched, beacon, level);
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyTouched, beacon, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyTouched, beacon, level);
			}
			break;

			// explosives planted
		case 1:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.YouPlanted, beacon, level);
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyPlanted, beacon, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyPlanted, beacon, level);
			}
			break;

			// explosives defused
		case 2:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.YouDefused, beacon, level);
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyDefused, beacon, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyDefused, beacon, level);
			}
			break;

			// explosives exploded
		case 3:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.YouExploded, beacon, level);
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyExploded, beacon, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyExploded, beacon, level);
			}
			break;

			// your team can't win
			// Removed because we decided this message is not useful. 2004-09-28 JWS
			//		case 4:
			//			if (isself)
			//			{
			//				msg = default.WrongTeam;
			//			}
			//			break;

			// explosive already planted

			// Removed because this message is not used. 2004-09-29 JWS
			//		case 5: 
			//			if (isself)
			//			{
			//				msg = GetLocalizedMissionString(default.ExplosiveAlreadyPlanted, beacon, level);
			//			}
			//			break;

			// Removed because this message is not used - see Bug 2659. 2004-11-03 JWS
			// explosive can't be defused
			//		case 6:
			//			if (isself)
			//			{
			//				msg = GetLocalizedMissionString(default.ExplosiveCantBeDefused, beacon, level);
			//			}
			//			break;

			// explosives rearmed
		case 7:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.YouRearmed, beacon, level);
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyRearmed, beacon, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyRearmed, beacon, level);
			}
			break;
		}
	}
	else
	{
		// Fall back for cases where the player is no longer around. This sucks, but there's not much else we can do except ignore the message
		msg = "";
	}

	return msg;
}

defaultproperties
{
	MessageSectionName="McGuffinTriggerMessage"

	YouTouched="YOUTOUCHED"
	AllyTouched="ALLYTOUCHED"
	EnemyTouched="ENEMYTOUCHED"

	YouPlanted="YOUPLANTED"
	AllyPlanted="ALLYPLANTED"
	EnemyPlanted="ENEMYPLANTED"

	YouDefused="YOUDEFUSED"
	AllyDefused="ALLYDEFUSED"
	EnemyDefused="ENEMYDEFUSED"

	YouExploded="YOUEXPLODED"
	AllyExploded="ALLYEXPLODED"
	EnemyExploded="ENEMYEXPLODED"

	// Removed because we decided this message is not useful. 2004-09-28 JWS
	//WrongTeam="You cannot win here"
	// Removed because this message is not used. 2004-09-29 JWS
	//ExplosiveAlreadyPlanted="EXPLOSIVEALREADYPLANTED"
	// Removed because this message is not used - see Bug 2659. 2004-11-03 JWS
	//ExplosiveCantBeDefused="EXPLOSIVECANTBEDEFUSED"

	YouRearmed="YOUREARMED"
	AllyRearmed="ALLYREARMED"
	EnemyRearmed="ENEMYREARMED"

	PlantedMcGuffinSound=Sound'MP_MISC.ALLY_PLANT_BOMB'
	DefusedMcGuffinSound=Sound'MP_MISC.ALLY_DIFFUSE_BOMB'
	RearmedMcGuffinSound=Sound'MP_MISC.ALLY_RESET_BOMB'
}