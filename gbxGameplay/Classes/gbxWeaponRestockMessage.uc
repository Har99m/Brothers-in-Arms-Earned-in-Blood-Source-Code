class gbxWeaponRestockMessage extends gbxContextUseHUDMessage;

var localized string WeaponRestockMessage;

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
			return default.WeaponRestockMessage$class'gbxInventory.WeapUSM1_'.Default.ItemName;
			break;

		case WN_USM1Carbine:
			return default.WeaponRestockMessage$class'WeapUSM1Carbine'.Default.ItemName;
			break;
	
		case WN_USBAR:
			return default.WeaponRestockMessage$class'WeapUSBAR'.Default.ItemName;
			break;
		
		case WN_USThompson:
			return default.WeaponRestockMessage$class'WeapUSThompson'.Default.ItemName;
			break;

		case WN_USColt1911:
			return default.WeaponRestockMessage$class'WeapUSColt1911_'.Default.ItemName;
			break;

		case WN_USBazooka:
			return default.WeaponRestockMessage$class'WeapUSBazooka'.Default.ItemName;
			break;

		case WN_USSpringfield:
			return default.WeaponRestockMessage$class'WeapUSSpringfield'.Default.ItemName;
			break;
	
		case WN_DEK98:
			return default.WeaponRestockMessage$class'WeapDEK98_'.Default.ItemName;
			break;
	
		case WN_DEK98Sniper:
			return default.WeaponRestockMessage$class'WeapDEK98Sniper'.Default.ItemName;
			break;

		case WN_DEMP40:
			return default.WeaponRestockMessage$class'WeapDEMP40_'.Default.ItemName;
			break;

		case WN_DEMG42:
			return default.WeaponRestockMessage$class'WeapDEMG42_'.Default.ItemName;
			break;

		case WN_DEP38:
			return default.WeaponRestockMessage$class'WeapDEP38_'.Default.ItemName;
			break;

		case WN_DESTG44:
			return default.WeaponRestockMessage$class'WeapDESTG44_'.Default.ItemName;

		case WN_DEPanzerfaust:
			return default.WeaponRestockMessage$class'WeapDEPanzerfaust'.Default.ItemName;
			break;
	}
}

defaultproperties
{
	WeaponRestockMessage="%action_use% %icon_use% to restock your "
}

