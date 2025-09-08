class gbxAmmoReceivedMessage extends LocalMessage;


var localized string	PawnRestockedMessage1;
var localized string	PawnRestockedMessage2;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

	return Default.PawnRestockedMessage1$" "$class'CharacterSetupUSA'.Static.GetCharacterName( Switch )$Default.PawnRestockedMessage2;
}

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

	msg = Static.GetString( Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );

	if ( P.myHud != None )
	P.myHUD.LocalizedMessage( Default.Class, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject, msg );

    if ( Default.bIsConsoleMessage && (P.Player != None) && (P.Player.Console != None) )
		P.Player.InteractionMaster.Process_Message( msg, 6.0, P.Player.LocalInteractions);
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
	
	PawnRestockedMessage1="You have received ammo from"
	PawnRestockedMessage2="."

    YPos=240
}
