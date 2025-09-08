// usage: base class for localized messages for network objective messages
class gbxObjectiveMessage extends LocalMessage;

var string MessageSectionName;

var string ObjectiveMessage;

static simulated function ClientReceive( 
	PlayerController P,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	// Need a small tweak to the base class functionality - we want to generate the message string based on the player that will get the message.
	// So this is a copy of that functionality, modified accordingly. 2004-06-17 JWS
	local string msg;
	local WargameHUD myHud;

	msg = Static.GetStringForPlayer( Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject, P );

	if ( WargameHUD(P.myHud) != None )
	{
		myHUD = WargameHUD(P.MyHud);

		myHUD.ClearObjectiveOverlay();

		if (msg != "")
		{
			myHUD.SetObjectiveString( msg, EObjectiveComplete.OI_Inactive, Default.Lifetime, false, false );
		}
	}
}

static function bool IsPRISelf(PlayerController player, PlayerReplicationInfo pri)
{
	local bool result;

	if (player.PlayerReplicationInfo == pri)
	{
		result = true;
	}
	else
	{
		result = false;
	}

	return result;
}

static function bool IsPRIAlly(PlayerController player, PlayerReplicationInfo pri)
{
	local bool result;

	if (player.PlayerReplicationInfo.Team.TeamIndex == pri.Team.TeamIndex)
	{
		result = true;
	}
	else
	{
		result = false;
	}

	return result;
}

static function string GetMessageSectionName(Object Switch)
{
	return default.MessageSectionName;
}

static function string GetLocalizedMissionString(string Key, Object Switch, LevelInfo TheLevel)
{
	local string text;

	text = TheLevel.S_Localize(Key, , static.GetMessageSectionName(Switch));

	return text;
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
	local LevelInfo level;

	msg = "";
   	
	level = DisplayPlayer.Level;

	assert(RelatedPRI_1 != None);

	if (RelatedPRI_1 != None)
	{
		msg = GetLocalizedMissionString(default.ObjectiveMessage$""$Switch, None, level);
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
	MessageSectionName="SkirmishObjectiveMessage"

	ObjectiveMessage="ObjectiveMessage"
	
	bBeep=false
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=4.0

	bIsConsoleMessage=false
	
	DrawColor=(R=0,G=160,B=255,A=255)
	FontSize=1

	YPos=240
}