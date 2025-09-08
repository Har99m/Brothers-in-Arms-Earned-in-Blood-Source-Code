class gbxGameMessage extends LocalMessage;

var localized string	      CheckpointSaveMessage;
var localized string          CheckpointDenyMessage;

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
			MyHud.ClearObjectiveOverlay();

			myHud.m_ObjString = msg;
			myHud.m_bObjComplete = OI_Inactive;
			myHud.m_bObjPrimary = false;
			myHud.m_bCriticalMessage = true; //DLEVY

			myHud.m_flObjStringTime = 3.0;
			myHud.m_flObjStringStartTime = P.Level.TimeSeconds;
		}

		if (Switch > 0)
		{
			if (Switch == 1)
			{
				// GBX:PAD: Fade to black
				P.Level.m_bFadeScreen = 1;
				P.Level.m_flStartFadeTime = P.Level.TimeSeconds;
				P.Level.m_flFadeTime = 1.0;
				myHud.m_fFadeOverride = true;
			}
			else if (Switch == 2)
			{
				P.Level.m_bFadeScreen = 2;
				P.Level.m_flStartFadeTime = P.Level.TimeSeconds;
				P.Level.m_flFadeTime = 1.0;
				myHud.m_fFadeOverride = true;
			}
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
	switch( Switch )
	{
		case 0:
			return Default.CheckpointSaveMessage;
			break;
		case 1:
			return Default.CheckpointDenyMessage;
			break;
		case 2:
			return Default.CheckpointSaveMessage;
			break;
	}

	return "";
}

defaultproperties
{
	CheckpointSaveMessage="Saving Progress..."
	CheckpointDenyMessage="Adding player to the field checkpoint..."

	bBeep=false
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=3.0

	bIsConsoleMessage=false
	
	DrawColor=(R=0,G=160,B=255,A=255)
	FontSize=1

	YPos=240
}
