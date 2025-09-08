class gbxAmmoFromSoldierMessage extends gbxContextUseHUDMessage;


var localized string	PawnRestockMessage1;
var localized string	PawnRestockMessage2;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

	return Default.PawnRestockMessage1$" "$class'CharacterSetupUSA'.Static.GetCharacterName( Switch )$Default.PawnRestockMessage2;
}


defaultproperties
{
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=-1
	bBeep=True
	FontSize=1
    DrawColor=(R=128,G=128,B=255,A=255)

	bIsConsoleMessage=false
	
	PawnRestockMessage1="%action_use% %icon_use% to receive ammo from"
	PawnRestockMessage2="."

    YPos=240
}
