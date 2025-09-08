// usage: base class for localized messages for network player death
class gbxPlayerDeadMessage extends LocalMessage;

var localized string OtherDeathMessageClient;
var localized string OtherDeathMessageServer;
var localized string YourDeathMessageServer;
var localized string OtherDeathMessageServerCP;
var localized string YourDeathMessageServerCP;
var localized string OtherDeathMessageTour;
var localized string YourDeathMessageTour;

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
		if (Switch == 255)
		{
			if (isself)
			{
				msg = Default.YourDeathMessageTour;
			}
			else
			{
				isally = static.IsPRIAlly(DisplayPlayer, RelatedPRI_1);
				if (isally)
				{
					msg = Default.OtherDeathMessageTour;
				}
			}
			return msg;
		}
		if (isself)
		{
			isally = false;
			if (Switch > 0)
			{
				msg = Default.YourDeathMessageServerCP;
			}
			else
			{
				msg = Default.YourDeathMessageServer;
			}
		}
		else
		{
			isally = static.IsPRIAlly(DisplayPlayer, RelatedPRI_1);
		}

		if (isally)
		{
			if (Level.NetMode == NM_ListenServer)
			{
				if (Switch > 0)
				{
					msg = Default.OtherDeathMessageServerCP;
				}
				else
				{
					msg = Default.OtherDeathMessageServer;
				}
			}
			else
			{
				msg = Default.OtherDeathMessageClient;
			}
		}
		else
		{
			msg = "";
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
	OtherDeathMessageClient="The other player has died."
	OtherDeathMessageServer="The other player has died.|You may continue playing, end the mission,|or restart the mission from the menu."
	YourDeathMessageServer="You have died.|You may continue playing, end the mission,|or restart the mission from the menu."
	OtherDeathMessageServerCP="The other player has died.|You may continue playing, end the mission,|restart the mission from the menu,|or reload from the last checkpoint."
	YourDeathMessageServerCP="You have died.|You may continue playing, end the mission,|restart the mission from the menu,|or reload from the last checkpoint."
	OtherDeathMessageTour="The other player has died.|Your tour of duty has ended."
	YourDeathMessageTour="You have died.|Your tour of duty has ended."

	bBeep=false
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=5

	DrawColor=(R=0,G=160,B=255,A=255)
	FontSize=1

	YPos=240
}