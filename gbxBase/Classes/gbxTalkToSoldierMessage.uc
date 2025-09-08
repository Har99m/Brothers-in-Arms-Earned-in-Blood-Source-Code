class gbxTalkToSoldierMessage extends gbxContextUseHUDMessage;


var localized string	TalkToPawnMessage1;
var localized string	TalkToPawnMessage2;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

	return Default.TalkToPawnMessage1$" "$class'CharacterSetupUSA'.Static.GetCharacterName( Switch )$Default.TalkToPawnMessage2;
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
	
	TalkToPawnMessage1="%action_use% %icon_use% to talk to"
	TalkToPawnMessage2="."

    YPos=240
}
