// GEARBOX 2004-06-17 JWS created
//
// usage: base class for localized messages for McGuffin feedback
class gbxMcGuffinMessage extends LocalMessage
	abstract;

var string MessageSectionName;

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

	msg = Static.GetStringForPlayer( Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject, P );

	if ( P.myHud != None )
	P.myHUD.LocalizedMessage( Default.Class, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject, msg );

    if ( Default.bIsConsoleMessage && (P.Player != None) && (P.Player.Console != None) )
		P.Player.InteractionMaster.Process_Message( msg, 6.0, P.Player.LocalInteractions);
}

static function string GetStringForPlayer(
	int Switch,
	PlayerReplicationInfo RelatedPRI_1, 
	PlayerReplicationInfo RelatedPRI_2,
	Object OptionalObject,
	PlayerController DisplayPlayer);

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

defaultproperties
{
	bBeep=false
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=5

	DrawColor=(R=0,G=160,B=255,A=255)
	FontSize=1

	YPos=240
}