class gbxContextUseHUDMessage extends LocalMessage;


var localized string	DoorUseMessage;
var localized string	TalkToCharacterMessage;
var localized string	GammonBombMessage;
var localized string	TNTMessage;
var localized string	ReadSignMessage;
var localized string	UseMG42Message;
var localized string	UseBrowningMessage;
var	localized string	UseColt45Message;
var	localized string	UsePak36Message;
var localized string	PickupItemMessage;
var localized string	UseTankMachineGunMessage;
var localized string	RestockWeapons;
var localized string	RestockUsable;
var localized string	PlantExplosive;
var localized string    DisarmExplosive;
var localized string    RearmExplosive;
var localized string	TankGrenadeMessage;
var localized string	PlungerMessage;
var localized string	UseFlareCrateMessage;
var localized string	UseReinforcementMessage;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

	local EContextUseType UseSwitch;
	local gbxMessageStrings	aMsg;
	
	UseSwitch = EContextUseType( Switch );
	aMsg = gbxMessageStrings( OptionalObject );

	switch( UseSwitch )
	{
		case DoorUse:
			return Default.DoorUseMessage;
			break;
		case TalkToCharacterUse:
			return Default.TalkToCharacterMessage;
			break;
		case GammonBomb:
			return Default.GammonBombMessage;
			break;
		case TNT:
			return Default.TNTMessage;
			break;
		case ReadSign:
			return Default.ReadSignMessage;
			break;
		case UseMG42:
			return Default.UseMG42Message;
			break;
		case UseBrowning:
			return Default.UseBrowningMessage;
			break;
		case UseColt45:
			return Default.UseColt45Message;
			break;
		case PickupItem:
			return Default.PickupItemMessage;
			break;
		case UseTankMachineGun:
			return Default.UseTankMachineGunMessage;
			break;
		case UsePak36:
			return Default.UsePak36Message;
			break;
		case RestockWeapons:
			return Default.RestockWeapons;
			break;
		case PlantExplosive:
			return Default.PlantExplosive;
			break;
		case DisarmExplosive:
			return Default.DisarmExplosive;
			break;
		case RearmExplosive:
			return Default.RearmExplosive;
			break;
		case UseTankGrenade:
			return Default.TankGrenadeMessage;
			break;
		case RestockUsable:
			return Default.RestockUsable;
			break;
		case UsePlunger:
			return Default.PlungerMessage;
			break;
		case UseFlareCrate:
			return Default.UseFlareCrateMessage;
			break;
		case UseReinforcement:
			return Default.UseReinforcementMessage;
			break;
	}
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
	
	DoorUseMessage="%action_use% %icon_use% to Open door."
	TalkToCharacterMessage="%action_use% %icon_use% to Talk."
	GammonBombMessage="%action_use% %icon_use% to plant a Gammon bomb."
	TNTMessage="%action_use% %icon_use% to plant a satchel charge."
	ReadSignMessage="%action_use% %icon_use% to Read the sign."
	UseMG42Message="%action_use% %icon_use% to Use the MG42."
	UseBrowningMessage="%action_use% %icon_use% to Use the Browning MG."
	UseColt45Message="%action_use% %icon_use% to Use the the .45."
	UsePak36Message="%action_use% %icon_use% to Use the the Pak 36."
	PickupItemMessage="%action_use% %icon_use% to pickup item."
	UseTankMachineGunMessage="%action_use% %icon_use% to Use the Tank Machine Gun."
	RestockWeapons="%action_use% %icon_use% to Restock Your Weapons."
	PlantExplosive="%action_use% %icon_use% to plant the explosive."
	DisarmExplosive="%action_use% %icon_use% to disarm the explosive."
	RearmExplosive="%action_use% %icon_use% to rearm the explosive."
	TankGrenadeMessage="%action_use% %icon_use% to drop explosive inside tank."
	RestockUsable="%action_use% %icon_use% to Restock Your Items."
	PlungerMessage="%action_use% %icon_use% to detonate the charge."
	UseFlareCrateMessage="%action_use% %icon_use% to mark the supply drop."
	UseReinforcementMessage="%action_use% %icon_use% to signal in reinforcements."

    YPos=240
}
