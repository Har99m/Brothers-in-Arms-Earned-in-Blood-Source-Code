class gbxUseKeyHUDMessage extends gbxContextUseHUDMessage;


var localized string	ReloadWeaponMsg;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

	local EContextUseType UseSwitch;
	UseSwitch = EContextUseType( Switch );

	switch( UseSwitch )
	{
		case ReloadWeaponButton:
			return Default.ReloadWeaponMsg;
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

	ReloadWeaponMsg=" to reload your weapon."

    YPos=240
}
