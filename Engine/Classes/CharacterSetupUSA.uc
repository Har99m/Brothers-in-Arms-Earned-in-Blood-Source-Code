class CharacterSetupUSA extends CharacterSetup;

simulated static function Name GetCharacterHead(int characterType)
{
	//log(self$".GetCharacterHead() - "$m_nCharType);
	switch (characterType)
	{
		case EUSCharacterTypes.USCharAllen:
			return 'allen';
		case EUSCharacterTypes.USCharLocke:
			return 'locke';		// FIXME: Replace this eventually with someone elses head.  For now I don't want to do that since it will mess up the order of things.
		case EUSCharacterTypes.USCharHartsockCpl:
		case EUSCharacterTypes.USCharHartsockSgt:
			return 'hartsock';
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			return 'hartsock_wounded';
		case EUSCharacterTypes.USCharJameson:
			return 'jameson';
		case EUSCharacterTypes.USCharGarnett:
			return 'garnett';
		case EUSCharacterTypes.USCharCorrion:
			return 'corrion';
		case EUSCharacterTypes.USCharLeggett:
			return 'leggett';
		case EUSCharacterTypes.USCharBaker:
			return 'baker';
		case EUSCharacterTypes.USCharMuzza:
			return 'yeats';
		case EUSCharacterTypes.USCharCole:
			return 'cole';
		case EUSCharacterTypes.USCharYork:
			return 'york';
		case EUSCharacterTypes.USCharWheaton:
			return 'wheaton';
		case EUSCharacterTypes.USCharHooper:
			return 'hooper';
		case EUSCharacterTypes.USCharDoe:
			return 'doe';
		case EUSCharacterTypes.USCharMcCreary:
			return 'mccreary';
		case EUSCharacterTypes.USCharRivas:
			return 'rivas';
		case EUSCharacterTypes.USCharDesola:
			return 'desola';
		case EUSCharacterTypes.USCharZanovich:
			return 'zanovich';
		case EUSCharacterTypes.USCharObrieski:
			return 'obrieski';
		case EUSCharacterTypes.USCharCourtland:
			return 'courtland';
		case EUSCharacterTypes.USCharMac:
			return 'mac';
		case EUSCharacterTypes.USCharCombs:
			return 'combs';
		case EUSCharacterTypes.USCharRisner:
			return 'risner';
		case EUSCharacterTypes.USCharTankCommanderRisner:
			return 'risner_helmet';
		case EUSCharacterTypes.USCharTankCommanderA:
			return 'random';
		case EUSCharacterTypes.USCharTankCommanderB:
			return 'random2';
		case EUSCharacterTypes.USCharTankCommanderC:
			return 'random3';
		case EUSCharacterTypes.USCharTankCommanderD:
			return 'random4';
		case EUSCharacterTypes.USCharLewis:
			return 'lewis';
		case EUSCharacterTypes.USCharScott:
			return 'Doe';
		case EUSCharacterTypes.USCharBoyd:
			return 'York';
		case EUSCharacterTypes.USCharDoyle:
		case EUSCharacterTypes.USCharDoyleSgt:
			return 'Doyle';
		case EUSCharacterTypes.USCharPaddock:
			return 'Paddock';
		case EUSCharacterTypes.USCharCassidy:
			return 'Cassidy';
		case EUSCharacterTypes.USCharFriar:
			return 'Friar';
		case EUSCharacterTypes.USCharCampbell:
			return 'Campbell';
		case EUSCharacterTypes.USCharMcConnel:
			return 'McConnel';
		case EUSCharacterTypes.USCharPaige:
			return 'Paige';
		case EUSCharacterTypes.USCharMarsh:
			return 'Marsh';
		case EUSCharacterTypes.USCharJohnson:
			return 'Johnson';
		case EUSCharacterTypes.USCharHersh:
			return 'Hersh';
		case EUSCharacterTypes.USCharMarshall:
			return 'slaMarshall';
	}
	
//	if (Level.NetMode == NM_StandAlone)
//	{
//		return '';
//	}
//	else
//	{
		return 'allen';
//	}
}

simulated static function String GetCharacterFacialPackage(int characterType)
{
	//log(self$".GetCharacterFacialPackage() - "$m_nCharType);
	return "a_ev_all.a_ev_corrion";
}

simulated static function string GetCharacterVoiceType(int characterType,optional bool bIsDemoBuild)
{
	switch (characterType)
	{
		case EUSCharacterTypes.USCharHartsockCpl:
		case EUSCharacterTypes.USCharHartsockSgt:
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			return "gbxCharacters.VoiceTypeHartsock";
		case EUSCharacterTypes.USCharBaker:
			if( bIsDemoBuild )
				return "gbxCharacters.VoiceTypeHartsock";
			else
				return "gbxCharacters.VoiceTypeBaker";
			break;
		case EUSCharacterTypes.USCharAllen:
			return "gbxCharacters.VoiceTypeAllen";
		case EUSCharacterTypes.USCharCampbell:
			return "gbxCharacters.VoiceTypeCampbell";
		case EUSCharacterTypes.USCharCorrion:
			return "gbxCharacters.VoiceTypeCorrion";
		case EUSCharacterTypes.USCharDesola:
			return "gbxCharacters.VoiceTypeDesola";
		case EUSCharacterTypes.USCharDoyle:
		case EUSCharacterTypes.USCharDoyleSgt:
			return "gbxCharacters.VoiceTypeDoyle";
		case EUSCharacterTypes.USCharFriar:
			return "gbxCharacters.VoiceTypeFriar";
		case EUSCharacterTypes.USCharGarnett:
			return "gbxCharacters.VoiceTypeGarnett";
		case EUSCharacterTypes.USCharMarsh:
			return "gbxCharacters.VoiceTypeMarsh";
		case EUSCharacterTypes.USCharMcConnel:
			return "gbxCharacters.VoiceTypeMcConnel";
		case EUSCharacterTypes.USCharPaddock:
			return "gbxCharacters.VoiceTypePaddock";
		case EUSCharacterTypes.USCharPaige:
			return "gbxCharacters.VoiceTypePaige";
		case EUSCharacterTypes.USCharLocke:
		case EUSCharacterTypes.USCharJameson:
		case EUSCharacterTypes.USCharLeggett:
		case EUSCharacterTypes.USCharMuzza:
		case EUSCharacterTypes.USCharCole:
		case EUSCharacterTypes.USCharYork:
		case EUSCharacterTypes.USCharWheaton:
		case EUSCharacterTypes.USCharHooper:
		case EUSCharacterTypes.USCharDoe:
		case EUSCharacterTypes.USCharMcCreary:
		case EUSCharacterTypes.USCharRivas:
		case EUSCharacterTypes.USCharZanovich:
		case EUSCharacterTypes.USCharObrieski:
		case EUSCharacterTypes.USCharCourtland:
		case EUSCharacterTypes.USCharMac:
		case EUSCharacterTypes.USCharCombs:
		case EUSCharacterTypes.USCharRisner:
		case EUSCharacterTypes.USCharTankCommanderA:
		case EUSCharacterTypes.USCharTankCommanderB:
		case EUSCharacterTypes.USCharTankCommanderC:
		case EUSCharacterTypes.USCharTankCommanderD:
		case EUSCharacterTypes.USCharLewis:
		case EUSCharacterTypes.USCharScott:
		case EUSCharacterTypes.USCharBoyd:
		case EUSCharacterTypes.USCharCassidy:
		case EUSCharacterTypes.USCharJohnson:
		case EUSCharacterTypes.USCharHersh:
		case EUSCharacterTypes.USCharMarshall:
		default:
			return "gbxCharacters.VoiceTypeDefault";
	}
	
	return "gbxCharacters.VoiceTypeDefault";
}

simulated static function float GetCharacterScale(int characterType)
{
	local float flScale;
	
	// GBX:naj - Returning 1.0 for all U.S. pawns because we don't use this feature anymore
	// and it causes a bug in APawn::Crouch() and ::UnCrouch() where it uses different
	// HeightAdjust values in either case, causing a slow ratcheting downward of the eyeheight.
	return 1.0f;
	//////////////////////

	flScale = 1.0f;
	switch (characterType)
	{
		case EUSCharacterTypes.USCharAllen:
			flScale = 1.02f;
			break;
		case EUSCharacterTypes.USCharLocke:
			flScale = 1.0f;
			break;
		case EUSCharacterTypes.USCharHartsockCpl:
		case EUSCharacterTypes.USCharHartsockSgt:
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			flScale = 1.01f;
			break;
		case EUSCharacterTypes.USCharJameson:
			flScale = 1.0f;
			break;
		case EUSCharacterTypes.USCharGarnett:
			flScale = 1.03f;
			break;
		case EUSCharacterTypes.USCharCorrion:
			flScale = 1.01f;
			break;
		case EUSCharacterTypes.USCharLeggett:
			flScale = 1.04f;
			break;
		case EUSCharacterTypes.USCharBaker:
			flScale = 1.0f;
			break;
		case EUSCharacterTypes.USCharMuzza:
			flScale = 1.02f;
			break;
		case EUSCharacterTypes.USCharCole:
			flScale = 1.01f;
			break;
	}
	
	return flScale;
}

simulated static function float GetCharacterRank(int characterType)
{
	switch (characterType)
	{
		case EUSCharacterTypes.USCharAllen:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharLocke:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharHartsockCpl:
			return CHAR_RANK_CORPORAL;
		case EUSCharacterTypes.USCharHartsockSgt:
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharJameson:
			return CHAR_RANK_OFFICER;
		case EUSCharacterTypes.USCharGarnett:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharCorrion:
			return CHAR_RANK_CORPORAL;
		case EUSCharacterTypes.USCharLeggett:
			return CHAR_RANK_PRIVATEFC;
		case EUSCharacterTypes.USCharBaker:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharMuzza:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharCole:
			return CHAR_RANK_OFFICER;
		case EUSCharacterTypes.USCharYork:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharWheaton:
			return CHAR_RANK_PRIVATEFC;
		case EUSCharacterTypes.USCharHooper:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharDoe:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharMcCreary:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharRivas:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharDesola:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharZanovich:
			return CHAR_RANK_PRIVATEFC;
		case EUSCharacterTypes.USCharObrieski:
			return CHAR_RANK_PRIVATEFC;
		case EUSCharacterTypes.USCharCourtland:
			return CHAR_RANK_PRIVATEFC;
		case EUSCharacterTypes.USCharMac:
			return CHAR_RANK_MASTERSEARGENT;
		case EUSCharacterTypes.USCharCombs:
			return CHAR_RANK_OFFICER;
		case EUSCharacterTypes.USCharLewis:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharScott:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharBoyd:
			return CHAR_RANK_OFFICER;
		case EUSCharacterTypes.USCharTankCommanderRisner:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharTankCommanderA:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharTankCommanderB:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharTankCommanderC:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharTankCommanderD:
			return CHAR_RANK_SEARGENT;
		case EUSCharacterTypes.USCharDoyle:
			return CHAR_RANK_CORPORAL;
		case EUSCharacterTypes.USCharPaddock:
			return CHAR_RANK_CORPORAL;
		case EUSCharacterTypes.USCharCassidy:
			return CHAR_RANK_OFFICER;
		case EUSCharacterTypes.USCharFriar:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharCampbell:
			return CHAR_RANK_CORPORAL;
		case EUSCharacterTypes.USCharMcConnel:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharPaige:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharMarsh:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharJohnson:
			return CHAR_RANK_OFFICER;
		case EUSCharacterTypes.USCharHersh:
			return CHAR_RANK_PRIVATE;
		case EUSCharacterTypes.USCharMarshall:
			return CHAR_RANK_OFFICER;
		case EUSCharacterTypes.USCharDoyleSgt:
			return CHAR_RANK_SEARGENT;
		default:
			return 1.0f;
	}
	return 1.0f;
}

simulated static function string GetCharacterName(int characterType, optional bool bIsTanker)
{
	switch (characterType)
	{
		case EUSCharacterTypes.USCharAllen:
			return "Allen";
		case EUSCharacterTypes.USCharLocke:
			return "Locke";		
		case EUSCharacterTypes.USCharHartsockCpl:
		case EUSCharacterTypes.USCharHartsockSgt:
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			return "Hartsock";
		case EUSCharacterTypes.USCharJameson:
			return "Jameson";
		case EUSCharacterTypes.USCharGarnett:
			return "Garnett";
		case EUSCharacterTypes.USCharCorrion:
			return "Corrion";
		case EUSCharacterTypes.USCharLeggett:
			return "Leggett";
		case EUSCharacterTypes.USCharBaker:
			return "Baker";
		case EUSCharacterTypes.USCharMuzza:
			return "Muzza";
		case EUSCharacterTypes.USCharCole:
			return "Cole";
		case EUSCharacterTypes.USCharYork:
			return "York";
		case EUSCharacterTypes.USCharWheaton:
			return "Wheaton";
		case EUSCharacterTypes.USCharHooper:
			return "Hooper";
		case EUSCharacterTypes.USCharDoe:
			return "Doe";
		case EUSCharacterTypes.USCharMcCreary:
			return "McCreary";
		case EUSCharacterTypes.USCharRivas:
			return "Rivas";
		case EUSCharacterTypes.USCharDesola:
			return "Desola";
		case EUSCharacterTypes.USCharZanovich:
			return "Zanovich";
		case EUSCharacterTypes.USCharObrieski:
			return "Obrieski";
		case EUSCharacterTypes.USCharCourtland:
			return "Courtland";
		case EUSCharacterTypes.USCharMac:
			return "Hassay";
		case EUSCharacterTypes.USCharCombs:
			return "Combs";
		case EUSCharacterTypes.USCharLewis:
			return "Lewis";
		case EUSCharacterTypes.USCharScott:
			return "Scott";
		case EUSCharacterTypes.USCharBoyd:
			return "Boyd";
		case EUSCharacterTypes.USCharTankCommanderRisner:
			return "Risner";
		case EUSCharacterTypes.USCharTankCommanderA:
			return "Andrews";
		case EUSCharacterTypes.USCharTankCommanderB:
			return "Tucker";
		case EUSCharacterTypes.USCharTankCommanderC:
			return "Bradley";
		case EUSCharacterTypes.USCharTankCommanderD:
			return "Kelly";
		case EUSCharacterTypes.USCharDoyle:
		case EUSCharacterTypes.USCharDoyleSgt:
			return "Doyle";
		case EUSCharacterTypes.USCharPaddock:
			return "Paddock";
		case EUSCharacterTypes.USCharCassidy:
			return "Cassidy";
		case EUSCharacterTypes.USCharFriar:
			return "Friar";
		case EUSCharacterTypes.USCharCampbell:
			return "Campbell";
		case EUSCharacterTypes.USCharMcConnel:
			return "McConnel";
		case EUSCharacterTypes.USCharPaige:
			return "Paige";
		case EUSCharacterTypes.USCharMarsh:
			return "Marsh";
		case EUSCharacterTypes.USCharJohnson:
			return "Johnson";
		case EUSCharacterTypes.USCharHersh:
			return "Hersh";
		case EUSCharacterTypes.USCharMarshall:
			return "Marshall";
	}

	return "Soldier";
}

simulated static function name GetCharacterFName(int characterType)
{
	switch (characterType)
	{
		case EUSCharacterTypes.USCharAllen:
			return 'Allen';
		case EUSCharacterTypes.USCharLocke:
			return 'Locke';		
		case EUSCharacterTypes.USCharHartsockCpl:
		case EUSCharacterTypes.USCharHartsockSgt:
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			return 'Hartsock';
		case EUSCharacterTypes.USCharJameson:
			return 'Jameson';
		case EUSCharacterTypes.USCharGarnett:
			return 'Garnett';
		case EUSCharacterTypes.USCharCorrion:
			return 'Corrion';
		case EUSCharacterTypes.USCharLeggett:
			return 'Leggett';
		case EUSCharacterTypes.USCharBaker:
			return 'Baker';
		case EUSCharacterTypes.USCharMuzza:
			return 'Muzza';
		case EUSCharacterTypes.USCharCole:
			return 'Cole';
		case EUSCharacterTypes.USCharYork:
			return 'York';
		case EUSCharacterTypes.USCharWheaton:
			return 'Wheaton';
		case EUSCharacterTypes.USCharHooper:
			return 'Hooper';
		case EUSCharacterTypes.USCharDoe:
			return 'Doe';
		case EUSCharacterTypes.USCharMcCreary:
			return 'Mccreary';
		case EUSCharacterTypes.USCharRivas:
			return 'Rivas';
		case EUSCharacterTypes.USCharDesola:
			return 'Desola';
		case EUSCharacterTypes.USCharZanovich:
			return 'Zanovich';
		case EUSCharacterTypes.USCharObrieski:
			return 'Obrieski';
		case EUSCharacterTypes.USCharCourtland:
			return 'Courtland';
		case EUSCharacterTypes.USCharMac:
			return 'Hassay';
		case EUSCharacterTypes.USCharCombs:
			return 'Combs';
		case EUSCharacterTypes.USCharLewis:
			return 'Lewis';
		case EUSCharacterTypes.USCharScott:
			return 'Scott';
		case EUSCharacterTypes.USCharBoyd:
			return 'Boyd';
		case EUSCharacterTypes.USCharTankCommanderRisner:
			return 'Risner';
		case EUSCharacterTypes.USCharTankCommanderA:
			return 'Andrews';
		case EUSCharacterTypes.USCharTankCommanderB:
			return 'Tucker';
		case EUSCharacterTypes.USCharTankCommanderC:
			return 'Bradley';
		case EUSCharacterTypes.USCharTankCommanderD:
			return 'Kelly';
		case EUSCharacterTypes.USCharDoyle:
		case EUSCharacterTypes.USCharDoyleSgt:
			return 'Doyle';
		case EUSCharacterTypes.USCharPaddock:
			return 'Paddock';
		case EUSCharacterTypes.USCharCassidy:
			return 'Cassidy';
		case EUSCharacterTypes.USCharFriar:
			return 'Friar';
		case EUSCharacterTypes.USCharCampbell:
			return 'Campbell';
		case EUSCharacterTypes.USCharMcConnel:
			return 'McConnel';
		case EUSCharacterTypes.USCharPaige:
			return 'Paige';
		case EUSCharacterTypes.USCharMarsh:
			return 'Marsh';
		case EUSCharacterTypes.USCharJohnson:
			return 'Johnson';
		case EUSCharacterTypes.USCharHersh:
			return 'Hersh';
		case EUSCharacterTypes.USCharMarshall:
			return 'Marshall';
	}

	return 'Soldier';
}

simulated static function string GetCharacterRankName(int characterType)
{
	switch (characterType)
	{
		case EUSCharacterTypes.USCharAllen:
			return "Pvt. Allen";
		case EUSCharacterTypes.USCharLocke:
			return "Pvt. Locke";		
		case EUSCharacterTypes.USCharHartsockCpl:
			return "Cpl. Joe Hartsock";
		case EUSCharacterTypes.USCharHartsockSgt:
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			return "Sgt. Joe Hartsock";
		case EUSCharacterTypes.USCharJameson:
			return "Pvt. Jameson";
		case EUSCharacterTypes.USCharGarnett:
			return "Pvt. Garnett";
		case EUSCharacterTypes.USCharCorrion:
			return "Cpl. Corrion";
		case EUSCharacterTypes.USCharLeggett:
			return "Pfc. Leggett";
		case EUSCharacterTypes.USCharBaker:
			return "Sgt. Baker";
		case EUSCharacterTypes.USCharMuzza:
			return "Pvt. Muzza";
		case EUSCharacterTypes.USCharCole:
			return "Lt. Col. Cole";
		case EUSCharacterTypes.USCharYork:
			return "Pvt. York";
		case EUSCharacterTypes.USCharWheaton:
			return "Pfc. Wheaton";
		case EUSCharacterTypes.USCharHooper:
			return "Pvt. Hooper";
		case EUSCharacterTypes.USCharDoe:
			return "Pvt. Doe";
		case EUSCharacterTypes.USCharMcCreary:
			return "Pvt. McCreary";
		case EUSCharacterTypes.USCharRivas:
			return "Pvt. Rivas";
		case EUSCharacterTypes.USCharDesola:
			return "Pvt. Desola";
		case EUSCharacterTypes.USCharZanovich:
			return "Pfc. Zanovich";
		case EUSCharacterTypes.USCharObrieski:
			return "Pfc. Obrieski";
		case EUSCharacterTypes.USCharCourtland:
			return "Pfc. Courtland";
		case EUSCharacterTypes.USCharMac:
			return "Plt. Sgt. Hassay";
		case EUSCharacterTypes.USCharCombs:
			return "Lt. Combs";
		case EUSCharacterTypes.USCharLewis:
			return "Sgt. Lewis";
		case EUSCharacterTypes.USCharScott:
			return "Sgt. Scott";
		case EUSCharacterTypes.USCharBoyd:
			return "Pvt. Boyd";
		case EUSCharacterTypes.USCharTankCommanderRisner:
			return "Sgt. Risner";
		case EUSCharacterTypes.USCharTankCommanderA:
			return "Sgt. Andrews";
		case EUSCharacterTypes.USCharTankCommanderB:
			return "Sgt. Tucker";
		case EUSCharacterTypes.USCharTankCommanderC:
			return "Sgt. Bradley";
		case EUSCharacterTypes.USCharTankCommanderD:
			return "Sgt. Kelly";
		case EUSCharacterTypes.USCharDoyle:
			return "Cpl. Doyle";
		case EUSCharacterTypes.USCharPaddock:
			return "Cpl. Paddock";
		case EUSCharacterTypes.USCharCassidy:
			return "Lt. Col. Cassidy";
		case EUSCharacterTypes.USCharFriar:
			return "Pvt. Friar";
		case EUSCharacterTypes.USCharCampbell:
			return "Cpl. Campbell";
		case EUSCharacterTypes.USCharMcConnel:
			return "Pvt. McConnel";
		case EUSCharacterTypes.USCharPaige:
			return "Pvt. Paige";
		case EUSCharacterTypes.USCharMarsh:
			return "Pvt. Marsh";
		case EUSCharacterTypes.USCharJohnson:
			return "Col. Johnson";
		case EUSCharacterTypes.USCharHersh:
			return "Pvt. Hersh";
		case EUSCharacterTypes.USCharMarshall:
			return "Col. Marshall";
		case EUSCharacterTypes.USCharDoyleSgt:
			return "Sgt. Doyle";
	}

	return "Pvt. Soldier";
}

simulated static function string GetCharacterPortrait(int characterType, optional bool bIsTanker)
{
	switch (characterType)
	{
		case EUSCharacterTypes.USCharAllen:
			return "t_interface_mb.allen_side";
		case EUSCharacterTypes.USCharLocke:
			return "t_interface_mb.locke_side";		
		case EUSCharacterTypes.USCharHartsockCpl:
		case EUSCharacterTypes.USCharHartsockSgt:
		case EUSCharacterTypes.USCharHartsockSgtFinger:
			return "t_interface_mb.hartsock_side";
		case EUSCharacterTypes.USCharJameson:
			return "t_interface_mb.jameson_side";
		case EUSCharacterTypes.USCharGarnett:
			return "t_interface_mb.garnett_side";
		case EUSCharacterTypes.USCharCorrion:
			return "t_interface_mb.corrion_side";
		case EUSCharacterTypes.USCharLeggett:
			return "t_interface_mb.leggett_side";
		case EUSCharacterTypes.USCharBaker:
			return "t_interface_mb.baker_side";
		case EUSCharacterTypes.USCharMuzza:
			return "t_interface_mb.muzza_side";
		case EUSCharacterTypes.USCharCole:
			return "t_interface_mb.cole_side";
		case EUSCharacterTypes.USCharYork:
			return "t_interface_mb.york_side";
		case EUSCharacterTypes.USCharWheaton:
			return "t_interface_mb.wheaton_side";
		case EUSCharacterTypes.USCharHooper:
			return "t_interface_mb.hooper_side";
		case EUSCharacterTypes.USCharDoe:
			return "t_interface_mb.doe_side";
		case EUSCharacterTypes.USCharMcCreary:
			return "t_interface_mb.mccreary_side";
		case EUSCharacterTypes.USCharRivas:
			return "t_interface_mb.rivas_side";
		case EUSCharacterTypes.USCharDesola:
			return "t_interface_mb.desola_side";
		case EUSCharacterTypes.USCharZanovich:
			return "t_interface_mb.zanovich_side";
		case EUSCharacterTypes.USCharObrieski:
			return "t_interface_mb.obrieski_side";
		case EUSCharacterTypes.USCharCourtland:
			return "t_interface_mb.courtland_side";
		case EUSCharacterTypes.USCharMac:
			return "t_interface_mb.mac_side";
		case EUSCharacterTypes.USCharCombs:
			return "t_interface_mb.combs_side";
		case EUSCharacterTypes.USCharTankCommanderRisner:
			return "t_interface_mb.risner_side";
		case EUSCharacterTypes.USCharTankCommanderA:
			return "t_interface_mb.tanker_1_side";
		case EUSCharacterTypes.USCharTankCommanderB:
			return "t_interface_mb.tanker_2_side";
		case EUSCharacterTypes.USCharTankCommanderC:
			return "t_interface_mb.us_tanker_random3";
		case EUSCharacterTypes.USCharTankCommanderD:
			return "t_interface_mb.us_tanker_random4";
		case EUSCharacterTypes.USCharDoyle:
		case EUSCharacterTypes.USCharDoyleSgt:
			return "t_interface_mb.doyle_side";
		case EUSCharacterTypes.USCharPaddock:
			return "t_interface_mb.paddock_side";
		case EUSCharacterTypes.USCharCassidy:
			return "t_interface_mb.cassidy_side";
		case EUSCharacterTypes.USCharFriar:
			return "t_interface_mb.friar_side";
		case EUSCharacterTypes.USCharCampbell:
			return "t_interface_mb.campbell_side";
		case EUSCharacterTypes.USCharMcConnel:
			return "t_interface_mb.mcconnel_side";
		case EUSCharacterTypes.USCharPaige:
			return "t_interface_mb.paige_side";
		case EUSCharacterTypes.USCharMarsh:
			return "t_interface_mb.marsh_side";
		case EUSCharacterTypes.USCharJohnson:
			return "t_interface_mb.johnson_side";
		case EUSCharacterTypes.USCharHersh:
			return "t_interface_mb.mac_side";
		case EUSCharacterTypes.USCharMarshall:
			return "t_interface_mb.mac_side";
		case EUSCharacterTypes.USCharBoyd:
			return "t_interface_mb.york_side";
	}

	return "";
}

simulated static function string GetTankPortrait( int TankType )
{
	switch( TankType )
	{
		case ETankType.US_ShermanTank:
			return "t_interface_mb.tank_sherman";
		case ETankType.US_StuartTank:
			return "t_interface_mb.tank_stuart";
		case ETankType.US_M10:
			return "t_interface_mb.tank_m10";
	}

	return "Unknown";
}

simulated static function string GetTankName( int TankType )
{
	switch( TankType )
	{
		case ETankType.US_ShermanTank:
			return "M4 Sherman";
		case ETankType.US_StuartTank:
			return "M5A1 Stuart";
		case ETankType.US_M10:
			return "M10";
	}

	return "Unknown";
}
