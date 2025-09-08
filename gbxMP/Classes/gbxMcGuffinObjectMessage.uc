// GEARBOX 2004-06-17 JWS created
//
// usage: localized messages for McGuffin feedback
class gbxMcGuffinObjectMessage extends gbxMcGuffinMessage;

// switch 0 - McGuffin is found for the first time
var string YouFound;
var string AllyFound;
var string EnemyFound;

// switch 1 - McGuffin is dropped
var string AllyDropped;
var Sound YouDropMcGuffinSound;
var string EnemyDropped;

// switch 2 - McGuffin is picked up
var string AllyPickedUp;
var Sound YouPickUpMcGuffinSound;
var string EnemyPickedUp;

// switch 3 - McGuffin is not found at a potential spawn location
var string YouNotHere;
var string AllyNotHere;

// switch 4 - All McGuffins have been found
var string AllMcGuffinsFound;

// Removed because we decided this message is not useful. 2004-09-28 JWS
// switch 5 - Can't pickup because you are on the wrong team
//var string NoPickupWrongTeam;

// switch 6 - Can't pickup because you have too many
var string NoPickupTooMany;

// switch 7 - need more McGuffins
var string NeedMoreMcGuffins;

var Sound USHappySound;
var Sound USSadSound;
var Sound DEHappySound;
var Sound DESadSound;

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

			// McGuffin is dropped
		case 1:

			if (isself)
			{
				P.PlayOwnedSound( default.YouDropMcGuffinSound, SLOT_None,,,,, );
			}

			if (RelatedPRI_1.Team != None && ETeamIdentifier(RelatedPRI_1.Team.TeamIndex) == TEAM_US)
			{
				P.PlayOwnedSound( default.USSadSound, SLOT_None,,,,, );
			}
			else if (RelatedPRI_1.Team != None && ETeamIdentifier(RelatedPRI_1.Team.TeamIndex) == TEAM_German)
			{
				P.PlayOwnedSound( default.DESadSound, SLOT_None,,,,, );
			}
			break;

			// McGuffin is picked up
		case 2:

			if (isself && P.GameReplicationInfo.GameType != GT_SKIRMISH )
			{
				P.PlayOwnedSound( default.YouPickUpMcGuffinSound, SLOT_None,,,,, );
			}

			if (RelatedPRI_1.Team != None && ETeamIdentifier(RelatedPRI_1.Team.TeamIndex) == TEAM_US)
			{
				P.PlayOwnedSound( default.USHappySound, SLOT_None,,,,, );
			}
			else if (RelatedPRI_1.Team != None && ETeamIdentifier(RelatedPRI_1.Team.TeamIndex) == TEAM_German)
			{
				P.PlayOwnedSound( default.DEHappySound, SLOT_None,,,,, );
			}
			break;
		}
	}
}

// PRI1 is the player that generated the message
// OptionalObject is a gbxMcGuffin class
static function string GetStringForPlayer(
	int Switch,
	PlayerReplicationInfo RelatedPRI_1, 
	PlayerReplicationInfo RelatedPRI_2,
	Object OptionalObject,
	PlayerController DisplayPlayer)
{
	local string msg;
	local bool isself, isally;
	local LevelInfo level;

	msg = "";
   	
	level = DisplayPlayer.Level;

	assert(RelatedPRI_1 != None);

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
			// McGuffin is found for the first time
		case 0:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.YouFound, None, level);
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyFound, None, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyFound, None, level);
			}
			break;

			// McGuffin is dropped
		case 1:
			if (isself)
			{
				; // no message if you dropped it
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyDropped, None, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyDropped, None, level);
			}
			break;

			// McGuffin is picked up
		case 2:
			if (isself)
			{
				; // no message if you picked it up
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyPickedUp, None, level);
			}
			else
			{
				msg = GetLocalizedMissionString(default.EnemyPickedUp, None, level);
			}
			break;

			// McGuffin is not found at a potential spawn location
		case 3:
			if (isself)
			{
				// Bug 4974: Don't display this message if you are carrying a McGuffin, as it is confusing.
				if (class'gbxMcGuffinVictoryCondition'.static.CountMcGuffinsInInventory(DisplayPlayer.Pawn, '') == 0)
				{
					msg = GetLocalizedMissionString(default.YouNotHere, None, level);
				}
			}
			else if (isally)
			{
				msg = GetLocalizedMissionString(default.AllyNotHere, None, level);
			}
			// don't let the enemy know
			break;

			// All McGuffins have been found
		case 4:
			// doesn't matter who is getting it, this is a general information message
			msg = GetLocalizedMissionString(default.AllMcGuffinsFound, None, level);
			break;

			// Can't pickup because you are on the wrong team
			// Removed because we decided this message is not useful. 2004-09-28 JWS
			//		case 5:
			//			if (isself)
			//			{
			//				msg = default.NoPickupWrongTeam @ mcgc.default.ItemName;
			//			}
			//			break;

			// Can't pickup because you have too many
		case 6:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.NoPickupTooMany, None, level);
			}
			break;

			// need more McGuffins
		case 7:
			if (isself)
			{
				msg = GetLocalizedMissionString(default.NeedMoreMcGuffins, None, level);
			}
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
	MessageSectionName="McGuffinObjectMessage"

	YouFound="YOUFOUND"
	AllyFound="ALLYFOUND"
	EnemyFound="ENEMYFOUND"

	AllyDropped="ALLYDROPPED"
	EnemyDropped="ENEMYDROPPED"

	AllyPickedUp="ALLYPICKEDUP"
	EnemyPickedUp="ENEMYPICKEDUP"

	YouNotHere="YOUNOTHERE"
	AllyNotHere="ALLYNOTHERE"

	AllMcGuffinsFound="ALLMCGUFFINSFOUND"
	// Removed because we decided this message is not useful. 2004-09-28 JWS
	//NoPickupWrongTeam="Your team cannot pickup"
	NoPickupTooMany="NOPICKUPTOOMANY"
	NeedMoreMcGuffins="NEEDMOREMCGUFFINS"

	YouDropMcGuffinSound=Sound'MP_MISC.ALLY_DROP_MCGUFFIN'
	YouPickUpMcGuffinSound=Sound'MP_MISC.ALLY_PICK_UP_MCGUFFIN'

	// TODO fixme
	USHappySound=Sound'MP_MISC.US_PICKUP'
	USSadSound=Sound'MP_MISC.US_DROP'

	DEHappySound=Sound'MP_MISC.GER_PICKUP'
	DESadSound=Sound'MP_MISC.GER_DROP'
}