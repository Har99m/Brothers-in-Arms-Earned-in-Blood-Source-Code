// GEARBOX 2004-06-23 JWS created
//
// usage: handles the display of the victory message when the game ends
//
// * Switch is the packed victory reason

class gbxMPVictoryMessage extends LocalMessage;

var sound USVictorySound, GermanVictorySound;
var sound USFailureSound, GermanFailureSound;

static function ClientReceive(
	PlayerController P,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	local WargamePlayerController pc;
	local string msg;
	local int WinningTeam;
	local bool bPlayVictorySound;

	Log("gbxMPVictoryMessage::ClientReceive(" $ P $ ", " $ Switch $ ", " $ RelatedPRI_1 $ ", " $ RelatedPRI_2 $ ", " $ OptionalObject $ ") called", 'MP');

	bPlayVictorySound = true;

	pc = WargamePlayerController(P);
	WinningTeam = pc.UnpackVictoryReason(Switch, msg);

	// Skirmish guys don't want the victory text displayed
	if ( P.GameReplicationInfo.GameType != GT_SKIRMISH )
	{
		if ( P.myHud != None )
		{
			P.myHUD.LocalizedMessage( Default.Class, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject, msg );
		}
	}
	else
	{
		// Did the skirmish player's team win or lose?
		if ( P.PlayerReplicationInfo.Team.TeamIndex != WinningTeam )
		{
			bPlayVictorySound = false;
		}
	}

	// If we're playing a skirmish game, don't play the winning music for the AI's team.
	// Play the winning music only if the player wins, otherwise, play a failure sound.
	if ( bPlayVictorySound )
	{
		switch (WinningTeam)
		{
			case 1:
				P.PlayAnnouncement(default.USVictorySound,0, true);
				break;

			case 2:
				P.PlayAnnouncement(default.GermanVictorySound,0, true);
				break;
		}
	}
	else
	{
		switch (WinningTeam)
		{
			case 1:	// US won
				P.PlayAnnouncement(default.GermanFailureSound,0, true);
				break;

			case 2: // Germans won
				P.PlayAnnouncement(default.USFailureSound,0, true);
				break;
		}
	}
}

defaultproperties
{
	bBeep=false
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=5

	DrawColor=(R=0,G=160,B=255,A=255)
	FontSize=4

	YPos=240

	USVictorySound=Sound'MP_MISC.US_FANFARE'
	GermanVictorySound=Sound'MP_MISC.GERMAN_FANFARE'
	USFailureSound=Sound'MP_MISC.US_DROP'
	GermanFailureSound=Sound'MP_MISC.GER_DROP'
}