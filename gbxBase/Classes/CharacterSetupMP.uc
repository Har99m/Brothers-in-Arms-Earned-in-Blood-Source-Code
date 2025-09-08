// GEARBOX 2004-10-16 JWS created
class CharacterSetupMP extends CharacterSetup;

simulated static function Name GetCharacterHead(int characterType)
{
/*
	switch (characterType)
	{
		case EMPCharacterTypes.SKHartsock:
			return 'Hartsock';

		case EMPCharacterTypes.SKBaker:
			return 'Baker';

		case EMPCharacterTypes.SKCharUSA:
		case EMPCharacterTypes.SKCharUSB:
		case EMPCharacterTypes.SKCharUSC:
			return 'Doe';
	}
*/
	// Multiplayer no longer supports different heads 2005-01-27 JWS
	return '';
}

simulated static function String GetCharacterFacialPackage(int characterType)
{
	// Multiplayer no longer supports facial animation 2005-01-27 JWS
	return "";
}

simulated static function string GetCharacterVoiceType(int characterType,optional bool bIsDemoBuild)
{
	local String voice;

	//log( "CharacterSetupMP::GetCharacterVoiceType() - bIsDemoBuild=" $ bIsDemoBuild, 'RSC' );
	switch (characterType)
	{
	case EMPCharacterTypes.MPPlayer1US:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeHartsock";
		else
			voice = "gbxCharacters.VoiceTypeBaker";
		break;
	
	case EMPCharacterTypes.MPPlayer2US:
		voice = "gbxCharacters.VoiceTypeHartsock";
		break;

	case EMPCharacterTypes.MPCharUSA:
		voice = "gbxCharacters.VoiceTypeMPUSA";
		break;

	case EMPCharacterTypes.MPCharUSB:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPUSA";
		else
			voice = "gbxCharacters.VoiceTypeMPUSB";
		break;

	case EMPCharacterTypes.MPCharUSC:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPUSA";
		else
			voice = "gbxCharacters.VoiceTypeMPUSC";
		break;

	case EMPCharacterTypes.MPPlayer1DE:		// speaks german
			voice = "gbxCharacters.VoiceTypeMPDEPA";
		break;
	
	case EMPCharacterTypes.MPPlayer2DE:		// speaks german
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPDEPA";
		else
			voice = "gbxCharacters.VoiceTypeMPDEPB";
		break;

	//case EMPCharacterTypes.MPPlayer1EG:		// speaks english with german accents
	//	voice = "gbxCharacters.VoiceTypeMPEGPA";
	//	break;
	//
	//case EMPCharacterTypes.MPPlayer2EG:		// speaks english with german accents
	//	voice = "gbxCharacters.VoiceTypeMPEGPB";
	//	break;

	case EMPCharacterTypes.MPCharDEA:		// speaks german
			voice = "gbxCharacters.VoiceTypeMPDEA";
		break;

	case EMPCharacterTypes.MPCharDEB:		// speaks german
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPDEA";
		else
			voice = "gbxCharacters.VoiceTypeMPDEB";
		break;

	case EMPCharacterTypes.MPCharDEC:		// speaks german
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPDEA";
		else
			voice = "gbxCharacters.VoiceTypeMPDEC";
		break;

	//case EMPCharacterTypes.MPCharEGA:		// speaks english with german accents
	//	voice = "gbxCharacters.VoiceTypeMPEGA";
	//	break;

	//case EMPCharacterTypes.MPCharEGB:		// speaks english with german accents
	//	voice = "gbxCharacters.VoiceTypeMPEGB";
	//	break;

	//case EMPCharacterTypes.MPCharEGC:		// speaks english with german accents
	//	voice = "gbxCharacters.VoiceTypeMPEGC";
	//	break;

	case EMPCharacterTypes.SKHartsock:
		voice = "gbxCharacters.VoiceTypeHartsock";
		break;
	
	case EMPCharacterTypes.SKBaker:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeHartsock";
		else
			voice = "gbxCharacters.VoiceTypeBaker";
		break;

	case EMPCharacterTypes.SKCharUSA:
		voice = "gbxCharacters.VoiceTypeMPUSA";
		break;

	case EMPCharacterTypes.SKCharUSB:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPUSA";
		else
			voice = "gbxCharacters.VoiceTypeMPUSB";
		break;

	case EMPCharacterTypes.SKCharUSC:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPUSA";
		else
			voice = "gbxCharacters.VoiceTypeMPUSC";
		break;

	case EMPCharacterTypes.SKCharUSD:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPUSA";
		else
			voice = "gbxCharacters.VoiceTypeMPUSC";
		break;

	case EMPCharacterTypes.SKHansDE:
		voice = "gbxCharacters.VoiceTypeMPDEPA";	// speaks German
		break;
	
	case EMPCharacterTypes.SKFransDE:
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPDEPA";	// speaks German
		else
			voice = "gbxCharacters.VoiceTypeMPDEPB";
		break;

	//case EMPCharacterTypes.SKHansEG:
	//	voice = "gbxCharacters.VoiceTypeMPEGPA";	// speaks English with German Accent
	//	break;	
	//
	//case EMPCharacterTypes.SKFransEG:
	//	voice = "gbxCharacters.VoiceTypeMPEGPB";	// speaks English with German Accent
	//	break;

	case EMPCharacterTypes.SKCharDEA:		// speaks German
		voice = "gbxCharacters.VoiceTypeMPDEA";
		break;

	case EMPCharacterTypes.SKCharDEB:		// speaks German
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPDEA";
		else
			voice = "gbxCharacters.VoiceTypeMPDEB";
		break;

	case EMPCharacterTypes.SKCharDEC:		// speaks German
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPDEA";
		else
			voice = "gbxCharacters.VoiceTypeMPDEC";
		break;

	case EMPCharacterTypes.SKCharDED:		// speaks German
		if( bIsDemoBuild )
			voice = "gbxCharacters.VoiceTypeMPDEA";
		else
			voice = "gbxCharacters.VoiceTypeMPDEC";
		break;

	//case EMPCharacterTypes.SKCharEGA:		// speaks English with German Accents
	//	voice = "gbxCharacters.VoiceTypeMPEGA";
	//	break;

	//case EMPCharacterTypes.SKCharEGB:		// speaks English with German Accents
	//	voice = "gbxCharacters.VoiceTypeMPEGB";
	//	break;

	//case EMPCharacterTypes.SKCharEGC:		// speaks English with German Accents
	//	voice = "gbxCharacters.VoiceTypeMPEGC";
	//	break;

	//case EMPCharacterTypes.SKCharEGD:		// speaks English with German Accents
	//	voice = "gbxCharacters.VoiceTypeMPEGC";
	//	break;

	default:
		voice = "gbxCharacters.VoiceTypeDefault";
		break;
	}

	log( "CharacterSetupMP::GetCharacterVoiceType() returned " $ voice, 'RSC' );
	return voice;
}

simulated static function float GetCharacterScale(int characterType)
{
	return 1.0f;
}

simulated static function float GetCharacterRank(int characterType)
{
	// MP doesn't support ranks
	local float rank;

	rank = 0.0f;

	return rank;
}

simulated static function string GetCharacterName(int characterType, bool bIsTanker)
{
	// MP doesn't support Character Names
	local string CharacterName;

	CharacterName = "";

	return CharacterName;
}

simulated static function Name GetCharacterFName(int characterType)
{
	// MP doesn't have different names characters for speech
	local Name CharacterFName;

	CharacterFName = '';
	
	return CharacterFName;
}

simulated static function string GetCharacterRankName(int characterType)
{
	// MP doesn't support Rank Names
	local string RankName;

	RankName = "";

	return RankName;
}

simulated static function string GetCharacterPortrait(int characterType, bool bIsTanker)
{
	local string PortraitName;

	switch (characterType)
	{
		case EMPCharacterTypes.MPPlayer1US:
		case EMPCharacterTypes.SKBaker:
			PortraitName = "t_interface_mb.baker_side";
			break;
		case EMPCharacterTypes.MPPlayer2US:
		case EMPCharacterTypes.SKHartsock:
			PortraitName = "t_interface_mb.hartsock_side";
			break;
		case EMPCharacterTypes.MPCharUSA:
		case EMPCharacterTypes.SKCharUSA:
			PortraitName = "t_interface_mb.hooper_side";
			break;
		case EMPCharacterTypes.MPCharUSB:
		case EMPCharacterTypes.SKCharUSB:
			PortraitName = "t_interface_mb.york_side";
			break;
		case EMPCharacterTypes.MPCharUSC:
		case EMPCharacterTypes.SKCharUSC:
			PortraitName = "t_interface_mb.wheaton_side";
			break;
		case EMPCharacterTypes.SKCharUSD:
			PortraitName = "t_interface_mb.doe_side";
			break;
		case EMPCharacterTypes.MPPlayer1DE:
		//case EMPCharacterTypes.MPPlayer1EG:
		case EMPCharacterTypes.SKHansDE:
		//case EMPCharacterTypes.SKHansEG:
			PortraitName = "t_interface_mb.infantry_heinrick";
			break;
		case EMPCharacterTypes.MPPlayer2DE:
		//case EMPCharacterTypes.MPPlayer2EG:
		case EMPCharacterTypes.SKFransDE:
		//case EMPCharacterTypes.SKFransEG:
			PortraitName = "t_interface_mb.infantry_lars";
			break;
		case EMPCharacterTypes.MPCharDEA:
		case EMPCharacterTypes.SKCharDEA:
		//case EMPCharacterTypes.MPCharEGA:
		//case EMPCharacterTypes.SKCharEGA:
			PortraitName = "t_interface_mb.german_infantry_1";
			break;
		case EMPCharacterTypes.MPCharDEB:
		case EMPCharacterTypes.SKCharDEB:
		//case EMPCharacterTypes.MPCharEGB:
		//case EMPCharacterTypes.SKCharEGB:
			PortraitName = "t_interface_mb.german_infantry_2";
			break;
		case EMPCharacterTypes.MPCharDEC:
		case EMPCharacterTypes.SKCharDEC:
		//case EMPCharacterTypes.MPCharEGC:
		//case EMPCharacterTypes.SKCharEGC:
			PortraitName = "t_interface_mb.german_infantry_3";
			break;
		case EMPCharacterTypes.SKCharDED:
		//case EMPCharacterTypes.SKCharEGD:
			PortraitName = "t_interface_mb.infantry_hans";
			break;
		default:
			PortraitName = "t_interface_mb.johnson_side";
			break;
	}

	return PortraitName;
}