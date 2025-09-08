class gbxPickupMessage extends LocalMessage;



var localized string	PickupWeaponMessage;
var localized string	PickupTrophyMessage;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

	switch( Switch )
	{
		case 0:
			return Default.PickupWeaponMessage;
			break;
		case 1:
			return Default.PickupTrophyMessage;
			break;
	}
}

defaultproperties
{
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=2
	bBeep=True
	FontSize=1
    DrawColor=(R=128,G=128,B=255,A=255)

	bIsConsoleMessage=false
	
	PickupWeaponMessage="%+action_use% %icon_use% to pick up|"
	PickupTrophyMessage="%action_use% %use% to pick up trophy."

    YPos=240
}
