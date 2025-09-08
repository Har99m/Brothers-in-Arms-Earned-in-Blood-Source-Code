class gbxWeaponPickupMessage extends gbxContextUseHUDMessage;

var localized string WeaponPickupMessage;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject ) {

		
	local EWeaponName NameSwitch;

	NameSwitch = EWeaponName( Switch );

	switch( NameSwitch )
	{
		case WN_USM1:
			return default.WeaponPickupMessage$class'gbxInventory.WeapUSM1_'.Default.ItemName;
			break;

		case WN_USM1Carbine:
			return default.WeaponPickupMessage$class'WeapUSM1Carbine'.Default.ItemName;
			break;
	
		case WN_USBAR:
			return default.WeaponPickupMessage$class'WeapUSBAR'.Default.ItemName;
			break;
		
		case WN_USThompson:
			return default.WeaponPickupMessage$class'WeapUSThompson'.Default.ItemName;
			break;

		case WN_USColt1911:
			return default.WeaponPickupMessage$class'WeapUSColt1911_'.Default.ItemName;
			break;

		case WN_USBazooka:
			return default.WeaponPickupMessage$class'WeapUSBazooka'.Default.ItemName;
			break;

		case WN_USSpringfield:
			return default.WeaponPickupMessage$class'WeapUSSpringfield'.Default.ItemName;
			break;
	
		case WN_DEK98:
			return default.WeaponPickupMessage$class'WeapDEK98_'.Default.ItemName;
			break;
	
		case WN_DEK98Sniper:
			return default.WeaponPickupMessage$class'WeapDEK98Sniper'.Default.ItemName;
			break;

		case WN_DEMP40:
			return default.WeaponPickupMessage$class'WeapDEMP40_'.Default.ItemName;
			break;

		case WN_DEMG42:
			return default.WeaponPickupMessage$class'WeapDEMG42_'.Default.ItemName;
			break;

		case WN_DEP38:
			return default.WeaponPickupMessage$class'WeapDEP38_'.Default.ItemName;
			break;

		case WN_DESTG44:
			return default.WeaponPickupMessage$class'WeapDESTG44_'.Default.ItemName;
			break;

		case WN_DEFG42:
			return default.WeaponPickupMessage$class'WeapDEFG42_'.Default.ItemName;
			break;

		case WN_DEFG42SNIPER:
			return default.WeaponPickupMessage$class'WeapDEFG42SNIPER'.Default.ItemName;
			break;

		case WN_DEPanzerfaust:
			return default.WeaponPickupMessage$class'WeapDEPanzerfaust'.Default.ItemName;
			break;
	}
}

defaultproperties
{
	WeaponPickupMessage="%action_use% %icon_use% to pick up "
}

