class CharacterSetupGermany extends CharacterSetup;

var int portraitCounter;
var int tank_portraitCounter;

simulated static function Name GetCharacterHead(int characterType)
{
	local Name head;

	switch (characterType)
	{
		case EDECharacterTypes.DECharMikey:
			head = 'de_infantry_mikey';
			break;
		case EDECharacterTypes.DECharPalmer:
			head = 'de_infantry_palmer';
			break;
		case EDECharacterTypes.DECharGunter:
			head = 'de_infantry_gunter';
			break;
		case EDECharacterTypes.DECharD:
			head = 'heinrick';
			break;
		case EDECharacterTypes.DECharE:
			head = 'hans';
			break;
		case EDECharacterTypes.DECharF:
			head = 'lars';
			break;
		case EDECharacterTypes.DECharTankCommander:
			head = 'palmer';
			break;
		default:
			head = 'de_infantry_gunter';
			break;
	}
	
	return head;
}

simulated static function String GetCharacterFacialPackage(int characterType)
{
//	local String face;

//	face = "a_ev_german.a_ev_german";

//	return face;
	return "";
}

simulated static function String GetCharacterVoiceType(int characterType, optional bool bIsDemoBuild )
{
//	local int RandVal;

	//log( "CharacterSetupGermany::GetCharacterVoiceType() - bIsDemoBuild=" $ bIsDemoBuild, 'RSC' );
	if( !bIsDemoBuild )
	{
		switch ( characterType )
		{
		case EDECharacterTypes.DECharPalmer:
			return "gbxCharacters.VoiceTypeSPGermanA";
		case EDECharacterTypes.DECharMikey:	
			return "gbxCharacters.VoiceTypeSPGermanB";
		case EDECharacterTypes.DECharGunter:
			return "gbxCharacters.VoiceTypeSPGermanC";
		case EDECharacterTypes.DECharD:
			return "gbxCharacters.VoiceTypeSPGermanD";
		case EDECharacterTypes.DECharE:	
			return "gbxCharacters.VoiceTypeSPGermanE";
		case EDECharacterTypes.DECharF:
			return "gbxCharacters.VoiceTypeSPGermanF";
		default:
			return "gbxCharacters.VoiceTypeSPGermanA";
		//	RandVal = Rand(6);
		//	switch( RandVal )
		//	{
		//	case 0: 
		//		return "gbxCharacters.VoiceTypeSPGermanA";
		//	case 1:
		//		return "gbxCharacters.VoiceTypeSPGermanB";
		//	case 2:
		//		return "gbxCharacters.VoiceTypeSPGermanC";
		//	case 3: 
		//		return "gbxCharacters.VoiceTypeSPGermanD";
		//	case 4:
		//		return "gbxCharacters.VoiceTypeSPGermanE";
		//	case 5:
		//		return "gbxCharacters.VoiceTypeSPGermanF";
		}
	}

	// if this is the demo, only use one voicetype
	return "gbxCharacters.VoiceTypeSPGermanA";
}

simulated static function float GetCharacterScale(int characterType)
{
	local float flScale;

	// GBX:naj - Returning 1.0 for all Germans because we don't use this feature anymore
	// and it causes a bug in APawn::Crouch() and ::UnCrouch() where it uses different
	// HeightAdjust values in either case, causing a slow ratcheting downward of the eyeheight.
	return 1.0f;
	//////////////////////

	flScale = 1.0f;	
	switch (characterType)
	{
		case EDECharacterTypes.DECharMikey:
		case EDECharacterTypes.DECharD:
			flScale = 1.0f;
			break;
		case EDECharacterTypes.DECharPalmer:
		case EDECharacterTypes.DECharE:
			flScale = 1.04f;
			break;
		case EDECharacterTypes.DECharGunter:
		case EDECharacterTypes.DECharF:
			flScale = 1.02f;
			break;
		default:
			flScale = 1.0f;
			break;
	}
	
	return flScale;
}

simulated static function float GetCharacterRank(int characterType)
{
	switch (characterType)
	{
		case EDECharacterTypes.DECharMikey:
			return 0;
		case EDECharacterTypes.DECharPalmer:
			return 0;
		case EDECharacterTypes.DECharGunter:
			return 0;
		case EDECharacterTypes.DECharD:
			return 0;
		case EDECharacterTypes.DECharE:
			return 0;
		case EDECharacterTypes.DECharF:
			return 0;
		default:
			return 0;
	}
	return 0;
}

simulated static function string GetTankPortrait( int TankType )
{
	switch( TankType )
	{
		case ETankType.German_PanzerIV:
			return "t_interface_mb.tank_panzer";
		case ETankType.German_Stug:
			return "t_interface_mb.tank_stug";
		case ETankType.German_StugLongGun:
			return "t_interface_mb.tank_stug";
		case ETankType.German_PanzerIVLongGun:
			return "t_interface_mb.tank_panzer";
	}

	return "Unknown";
}

simulated static function string GetTankName( int tankType )
{
	switch( tankType )
	{
		case ETankType.German_PanzerIV:
			return "PzKpfw IV Ausf F";
		case ETankType.German_Stug:
			return "StuG III Ausf A";
		case ETankType.German_StugLongGun:
			return "StuG III Ausf F";
		case ETankType.German_PanzerIVLongGun:
			return "PzKpfw IV Ausf G";
	}

	return "Unknown";
}

simulated static function string GetCharacterName( int BaseSkillLevel, optional bool bIsTanker )
{
	if( bIsTanker )
	{
		return "Panzertruppen";
	}

	switch (BaseSkillLevel)
	{
		case 0:		//SKILL_Novice:
			return "Osttruppen";
		case 1:		//SKILL_Intermediate:
			return "Infanterie";
		case 2:		//SKILL_Advanced:
			return "Fallschirmjäger";
		case 3:		//SKILL_Veteran:
			return "Panzergrenadier";
	}
	
	return "Unknown";
}

simulated static function string GetCharacterPortrait( int BaseSkillLevel, optional bool bIsTanker )
{
	local int iRandom;
	local string portrait;
	
	if( bIsTanker )
	{
		iRandom = default.tank_portraitCounter;

		switch (iRandom)
		{
			case 0:
				portrait = "t_interface_mb.tanker_hans";
				break;
			case 1:
				portrait = "t_interface_mb.tanker_heinrick";
				break;
			case 2:
				portrait = "t_interface_mb.tanker_lars";
				break;
			default:
				portrait = "";
		}

		default.tank_portraitCounter++;

		if( default.tank_portraitCounter > 2 )
		{
			default.tank_portraitCounter = 0;
		}

		return portrait;
	}

	// German currently has three heads
//	iRandom = rand(3) + 1;
	iRandom = default.portraitCounter;
	
	switch (BaseSkillLevel)
	{
		case 0:		//SKILL_Novice:
			portrait = "t_interface_mb.conscript_"$iRandom;
			break;
		case 1:		//SKILL_Intermediate:
			portrait = "t_interface_mb.german_infantry_"$iRandom;
			break;
		case 2:		//SKILL_Advanced:
			portrait = "t_interface_mb.german_para_"$iRandom;
			break;
		case 3:		//SKILL_Veteran:
			portrait = "t_interface_mb.panzer_"$iRandom;
			break;
		default:
			portrait = "";
	}
	
	default.portraitCounter++;

	if( default.portraitCounter > 3 )
	{
		default.portraitCounter = 1;
	}
	
	return portrait;
}

defaultproperties
{
	portraitCounter = 1
}