class gbxDefendWaveNextMessage extends LocalMessage;



var localized string	WaveBeginningMessage;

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

	msg = Static.GetString( Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );

	if ( WargameHUD(P.myHud) != None )
	{
		myHUD = WargameHUD(P.MyHud);

		myHUD.ClearObjectiveOverlay();

		if (msg != "")
		{
			MyHud.ClearObjectiveOverlay();

			myHud.m_ObjString = msg;
			myHud.m_bObjComplete = OI_Inactive;
			myHud.m_bObjPrimary = false;
			myHud.m_bCriticalMessage = true; //DLEVY

			myHud.m_flObjStringTime = 3.0;
			myHud.m_flObjStringStartTime = P.Level.TimeSeconds;
		}
	}
}

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

	return Default.WaveBeginningMessage$" "$Switch$"...";
}

defaultproperties
{
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=3
	bBeep=True
	FontSize=1
    DrawColor=(R=128,G=128,B=255,A=255)

	bIsConsoleMessage=false
	
	WaveBeginningMessage="Beginning Wave"

    YPos=240
}
