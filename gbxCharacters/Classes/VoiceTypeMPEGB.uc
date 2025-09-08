// GEARBOX 2004-12-09 JWS created
// This defines the voices for German MP character Voice B
class VoiceTypeMPEGB extends VoiceType;

defaultproperties
{
	PackageName="MP_PAWN_EGA_B";
	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");

//=============== Codebook ===============

	// Codebook Victory
	SpeechSoundInfos(1)=(GroupName=CodebookVictory,KeyName=WeGotCodebook,SoundName="M_CODEBOOKVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=CodebookVictory,KeyName=CodebookIsSafe,SoundName="M_CODEBOOKVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Codebook Defeat
	SpeechSoundInfos(3)=(GroupName=CodebookDefeat,KeyName=TheyEscaped,SoundName="M_CODEBOOKDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(4)=(GroupName=CodebookDefeat,KeyName=CodebookIsLost,SoundName="M_CODEBOOKDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Need More Codebook
	SpeechSoundInfos(5)=(GroupName=CodebookNeeded,KeyName=CantWinWithoutCodebook,SoundName="M_NEEDCODEBOOK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(6)=(GroupName=CodebookNeeded,KeyName=NeedTheCodebook,SoundName="M_NEEDCODEBOOK_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Codebook Dropped
	SpeechSoundInfos(7)=(GroupName=CodebookDropped,KeyName=CodebooksBeenDropped,SoundName="M_CODEBOOKDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(8)=(GroupName=CodebookDropped,KeyName=WeLostTheCodebook,SoundName="M_CODEBOOKDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Codebook On Ground
	SpeechSoundInfos(9)=(GroupName=CodebookOnGround,KeyName=WeHaveToGetCodebook,SoundName="M_CODEBOOKONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(10)=(GroupName=CodebookOnGround,KeyName=WeGottaFindCodebook,SoundName="M_CODEBOOKONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(11)=(GroupName=CodebookOnGround,KeyName=CodebookIsDownRecoverIt,SoundName="M_CODEBOOKONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(12)=(GroupName=CodebookOnGround,KeyName=CantStandHereCodebookLoose,SoundName="M_CODEBOOKONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Dropped The Codebook
	SpeechSoundInfos(13)=(GroupName=CodebookEnemyDropped,KeyName=EnemyCodebooksBeenDropped,SoundName="M_ENEMYDROPSCODEBOOK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(14)=(GroupName=CodebookEnemyDropped,KeyName=TheyDroppedCodebook,SoundName="M_ENEMYDROPSCODEBOOK_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Picks Up the Codebook
	SpeechSoundInfos(15)=(GroupName=CodebookEnemyHas,KeyName=TheyGotCodebook,SoundName="M_ENEMYHASCODEBOOK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(16)=(GroupName=CodebookEnemyHas,KeyName=KrautsTookCodebook,SoundName="M_ENEMYHASCODEBOOK_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(17)=(GroupName=CodebookEnemyHas,KeyName=WeGottaGetCodebookBack,SoundName="M_ENEMYHASCODEBOOK_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(18)=(GroupName=CodebookEnemyHas,KeyName=WeHaveToStopThem,SoundName="M_ENEMYHASCODEBOOK_D",Volume=1.0,Pitch=1.0,Radius=500)

//=============== Maps ===============

	// Maps Victory
	SpeechSoundInfos(19)=(GroupName=MapsVictory,KeyName=WeGotMaps,SoundName="M_MAPSVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(20)=(GroupName=MapsVictory,KeyName=MapsAreSafe,SoundName="M_MAPSVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Maps Defeat
	SpeechSoundInfos(21)=(GroupName=MapsDefeat,KeyName=EscapedWithMaps,SoundName="M_MAPSDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(22)=(GroupName=MapsDefeat,KeyName=MapsAreLost,SoundName="M_MAPSDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Need More Maps
	SpeechSoundInfos(23)=(GroupName=MapsNeeded,KeyName=CantWinWithoutMaps,SoundName="M_NEEDMAPS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(24)=(GroupName=MapsNeeded,KeyName=NeedTheMaps,SoundName="M_NEEDMAPS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Maps Dropped
	SpeechSoundInfos(25)=(GroupName=MapsDropped,KeyName=MapsBeenDropped,SoundName="M_MAPSDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(26)=(GroupName=MapsDropped,KeyName=WeLostTheMaps,SoundName="M_MAPSDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Maps On Ground
	SpeechSoundInfos(27)=(GroupName=MapsOnGround,KeyName=WeHaveToGetMaps,SoundName="M_MAPSONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(28)=(GroupName=MapsOnGround,KeyName=WeGottaFindMaps,SoundName="M_MAPSONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(29)=(GroupName=MapsOnGround,KeyName=MapsAresDownRecoverThem,SoundName="M_MAPSONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(30)=(GroupName=MapsOnGround,KeyName=CantStandHereMapsLoose,SoundName="M_MAPSONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Dropped The Maps
	SpeechSoundInfos(31)=(GroupName=MapsEnemyDropped,KeyName=EnemyMapsBeenDropped,SoundName="M_ENEMYDROPSMAPS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(32)=(GroupName=MapsEnemyDropped,KeyName=TheyDroppedMaps,SoundName="M_ENEMYDROPSMAPS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Picks Up the Maps
	SpeechSoundInfos(33)=(GroupName=MapsEnemyHas,KeyName=TheyGotMaps,SoundName="M_ENEMYHASMAPS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(34)=(GroupName=MapsEnemyHas,KeyName=KrautsTookMaps,SoundName="M_ENEMYHASMAPS_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(35)=(GroupName=MapsEnemyHas,KeyName=WeGottaGetMapsBack,SoundName="M_ENEMYHASMAPS_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(36)=(GroupName=MapsEnemyHas,KeyName=WeHaveToStopThem,SoundName="M_ENEMYHASMAPS_D",Volume=1.0,Pitch=1.0,Radius=500)

//=============== Orders ===============

	// Orders Victory
	SpeechSoundInfos(37)=(GroupName=OrdersVictory,KeyName=WeDeliveredOrders,SoundName="M_ORDERSVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=OrdersVictory,KeyName=OrdersAreSafe,SoundName="M_ORDERSVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Orders Defeat
	SpeechSoundInfos(39)=(GroupName=OrdersDefeat,KeyName=EscapedWithOrders,SoundName="M_ORDERSDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(40)=(GroupName=OrdersDefeat,KeyName=OrdersAreLost,SoundName="M_ORDERSDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Need More Orders
	SpeechSoundInfos(41)=(GroupName=OrdersNeeded,KeyName=CantWinWithoutOrders,SoundName="M_NEEDORDERS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(42)=(GroupName=OrdersNeeded,KeyName=NeedTheOrders,SoundName="M_NEEDORDERS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Orders Dropped
	SpeechSoundInfos(43)=(GroupName=OrdersDropped,KeyName=OrdersBeenDropped,SoundName="M_ORDERSDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(44)=(GroupName=OrdersDropped,KeyName=WeLostTheOrders,SoundName="M_ORDERSDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Orders On Ground
	SpeechSoundInfos(45)=(GroupName=OrdersOnGround,KeyName=WeHaveToGetOrders,SoundName="M_ORDERSONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=OrdersOnGround,KeyName=WeGottaFindOrders,SoundName="M_ORDERSONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(47)=(GroupName=OrdersOnGround,KeyName=OrdersAresDownRecoverThem,SoundName="M_ORDERSONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=OrdersOnGround,KeyName=CantStandHereOrdersLoose,SoundName="M_ORDERSONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Dropped The Orders
	SpeechSoundInfos(49)=(GroupName=OrdersEnemyDropped,KeyName=EnemyOrdersBeenDropped,SoundName="M_ENEMYDROPSORDERS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=OrdersEnemyDropped,KeyName=TheyDroppedOrders,SoundName="M_ENEMYDROPSORDERS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Picks Up the Orders
	SpeechSoundInfos(51)=(GroupName=OrdersEnemyHas,KeyName=TheyGotOrders,SoundName="M_ENEMYHASORDERS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=OrdersEnemyHas,KeyName=KrautsTookOrders,SoundName="M_ENEMYHASORDERS_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(53)=(GroupName=OrdersEnemyHas,KeyName=WeGottaGetOrdersBack,SoundName="M_ENEMYHASORDERS_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(54)=(GroupName=OrdersEnemyHas,KeyName=WeHaveToStopThem,SoundName="M_ENEMYHASORDERS_D",Volume=1.0,Pitch=1.0,Radius=500)

//=============== Supplies ===============

	// Supplies Victory
	SpeechSoundInfos(55)=(GroupName=SuppliesVictory,KeyName=WeGotSupplies,SoundName="M_SUPPLIESVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(56)=(GroupName=SuppliesVictory,KeyName=SuppliesAreSafe,SoundName="M_SUPPLIESVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Supplies Defeat
	SpeechSoundInfos(57)=(GroupName=SuppliesDefeat,KeyName=EscapedWithSupplies,SoundName="M_SUPPLIESDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(58)=(GroupName=SuppliesDefeat,KeyName=SuppliesAreLost,SoundName="M_SUPPLIESDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Need More Supplies
	SpeechSoundInfos(59)=(GroupName=SuppliesNeeded,KeyName=CantWinWithoutSupplies,SoundName="M_NEEDSUPPLIES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(60)=(GroupName=SuppliesNeeded,KeyName=NeedTheSupplies,SoundName="M_NEEDSUPPLIES_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Supplies Dropped
	SpeechSoundInfos(61)=(GroupName=SuppliesDropped,KeyName=SuppliesBeenDropped,SoundName="M_SUPPLIESDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(62)=(GroupName=SuppliesDropped,KeyName=WeLostTheSupplies,SoundName="M_SUPPLIESDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Supplies On Ground
	SpeechSoundInfos(63)=(GroupName=SuppliesOnGround,KeyName=WeNeedToFindSuppliesSarge,SoundName="M_SUPPLIESONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(64)=(GroupName=SuppliesOnGround,KeyName=WeGottaFindSupplies,SoundName="M_SUPPLIESONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(65)=(GroupName=SuppliesOnGround,KeyName=WeGottaRecoverSupplies,SoundName="M_SUPPLIESONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(66)=(GroupName=SuppliesOnGround,KeyName=CantStandHereHaveToGetSupplies,SoundName="M_SUPPLIESONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Dropped The Supplies
	SpeechSoundInfos(67)=(GroupName=SuppliesEnemyDropped,KeyName=EnemySuppliesBeenDropped,SoundName="M_ENEMYDROPSSUPPLIES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(68)=(GroupName=SuppliesEnemyDropped,KeyName=TheyDroppedSupplies,SoundName="M_ENEMYDROPSSUPPLIES_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Picks Up the Supplies
	SpeechSoundInfos(69)=(GroupName=SuppliesEnemyHas,KeyName=TheyGotSupplies,SoundName="M_ENEMYHASSUPPLIES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(70)=(GroupName=SuppliesEnemyHas,KeyName=KrautsTookSupplies,SoundName="M_ENEMYHASSUPPLIES_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(71)=(GroupName=SuppliesEnemyHas,KeyName=WeGottaGetSuppliesBack,SoundName="M_ENEMYHASSUPPLIES_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(72)=(GroupName=SuppliesEnemyHas,KeyName=WeHaveToStopThem,SoundName="M_ENEMYHASSUPPLIES_D",Volume=1.0,Pitch=1.0,Radius=500)

//=============== EXPLOSIVES ===============

	// Explosives Victory
	SpeechSoundInfos(73)=(GroupName=ExplosivesDefeat,KeyName=WeveGotExplosives,SoundName="M_EXPLOSIVESVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(74)=(GroupName=ExplosivesDefeat,KeyName=ExplosivesAreSaved,SoundName="M_EXPLOSIVESVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Explosives Defeat
	SpeechSoundInfos(75)=(GroupName=ExplosivesDefeat,KeyName=WeveLostExplosives,SoundName="M_EXPLOSIVESDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(76)=(GroupName=ExplosivesDefeat,KeyName=ExplosivesAreLost,SoundName="M_EXPLOSIVESDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Need More Explosives
	SpeechSoundInfos(77)=(GroupName=ExplosivesNeeded,KeyName=CantWinWithoutExplosives,SoundName="M_NEEDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(78)=(GroupName=ExplosivesNeeded,KeyName=NeedTheExplosives,SoundName="M_NEEDEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Explosives Dropped
	SpeechSoundInfos(79)=(GroupName=ExplosivesDropped,KeyName=ExplosivesBeenDropped,SoundName="M_EXPLOSIVESDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(80)=(GroupName=ExplosivesDropped,KeyName=WeLostTheExplosives,SoundName="M_EXPLOSIVESDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Explosives On Ground
	SpeechSoundInfos(81)=(GroupName=ExplosivesOnGround,KeyName=WeHaveToGetExplosives,SoundName="M_EXPLOSIVESONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(82)=(GroupName=ExplosivesOnGround,KeyName=WeGottaFindExplosives,SoundName="M_EXPLOSIVESONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(83)=(GroupName=ExplosivesOnGround,KeyName=ExplosivesAresDownRecoverThem,SoundName="M_EXPLOSIVESONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(84)=(GroupName=ExplosivesOnGround,KeyName=CantStandHereExplosivesLoose,SoundName="M_EXPLOSIVESONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Dropped The Explosives
	SpeechSoundInfos(85)=(GroupName=ExplosivesEnemyDropped,KeyName=EnemyExplosivesBeenDropped,SoundName="M_ENEMYDROPSEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(86)=(GroupName=ExplosivesEnemyDropped,KeyName=TheyDroppedExplosives,SoundName="M_ENEMYDROPSEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Picks Up the Explosives
	SpeechSoundInfos(87)=(GroupName=ExplosivesEnemyHas,KeyName=TheyGotExplosives,SoundName="M_ENEMYHASEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(88)=(GroupName=ExplosivesEnemyHas,KeyName=KrautsTookExplosives,SoundName="M_ENEMYHASEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(89)=(GroupName=ExplosivesEnemyHas,KeyName=WeHaveToStopThem,SoundName="M_ENEMYHASEXPLOSIVES_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Sets The Bomb
	SpeechSoundInfos(90)=(GroupName=ExplosivesSet,KeyName=LetsBackOff,SoundName="M_EXPLOSIVESSET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(91)=(GroupName=ExplosivesSet,KeyName=WeNeedToClearOut,SoundName="M_EXPLOSIVESSET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(92)=(GroupName=ExplosivesSet,KeyName=LetsMoveBeforeItGoesOff,SoundName="M_EXPLOSIVESSET_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(93)=(GroupName=ExplosivesSet,KeyName=WeGottaGetToSafeDistance,SoundName="M_EXPLOSIVESSET_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Defuses The Bomb
	SpeechSoundInfos(94)=(GroupName=ExplosivesDefused,KeyName=GoodJob,SoundName="M_EXPLOSIVESDIFFUSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(95)=(GroupName=ExplosivesDefused,KeyName=WowYouDefusedBomb,SoundName="M_EXPLOSIVESDIFFUSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(96)=(GroupName=ExplosivesDefused,KeyName=Whew,SoundName="M_EXPLOSIVESDIFFUSED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Needs To Defuse The Bomb
	SpeechSoundInfos(97)=(GroupName=ExplosivesNeedDefuse,KeyName=ThatLooksPrettyDangerous,SoundName="M_DIFFUSEEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(98)=(GroupName=ExplosivesNeedDefuse,KeyName=SureYouCanDefuseTheBomb,SoundName="M_DIFFUSEEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(99)=(GroupName=ExplosivesNeedDefuse,KeyName=BeCarefulSarge,SoundName="M_DIFFUSEEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Needs To Set The Bomb
	SpeechSoundInfos(100)=(GroupName=ExplosivesNeedSet,KeyName=PlantTheCharges,SoundName="M_SETEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(101)=(GroupName=ExplosivesNeedSet,KeyName=SetExplosivesSarge,SoundName="M_SETEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(102)=(GroupName=ExplosivesNeedSet,KeyName=HurryUp,SoundName="M_SETEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Defused The Bomb
	SpeechSoundInfos(103)=(GroupName=ExplosivesEnemyDefused,KeyName=TheyDefusedIt,SoundName="M_ENEMYDIFFUSEDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(104)=(GroupName=ExplosivesEnemyDefused,KeyName=TheyDefusedTheBomb,SoundName="M_ENEMYDIFFUSEDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(105)=(GroupName=ExplosivesEnemyDefused,KeyName=SoMuchForThatBomb,SoundName="M_ENEMYDIFFUSEDEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Defusing The Bomb
	SpeechSoundInfos(106)=(GroupName=ExplosivesEnemyDefusing,KeyName=DefusingOurBomb,SoundName="M_ENEMYDIFFUSINGEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(107)=(GroupName=ExplosivesEnemyDefusing,KeyName=GottaStopThat,SoundName="M_ENEMYDIFFUSINGDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(108)=(GroupName=ExplosivesEnemyDefusing,KeyName=MessingWithExplosives,SoundName="M_ENEMYDIFFUSINGDEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Set The Bomb
	SpeechSoundInfos(109)=(GroupName=ExplosivesEnemySet,KeyName=TheySetABomb,SoundName="M_ENEMYSETEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(110)=(GroupName=ExplosivesEnemySet,KeyName=KrautsPlantedABomb,SoundName="M_ENEMYSETEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(111)=(GroupName=ExplosivesEnemySet,KeyName=GottaDefuseThatBomb,SoundName="M_ENEMYSETEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500)

	// TODO: implement Player Exploded One Objective
	//	ExplodedOneGroupName=ExplodedOne

	// TODO: implement Player Exploded All Objectives
	//	ExplodedAllGroupName=ExplodedAll

	// TODO: implement Enemy Exploded One Objective
	//	EnemyExplodedOneGroupName=EnemyExplodedOne

	// TODO: implement Enemy Exploded All Objectives
	//	EnemyExplodedAllGroupName=EnemyExplodedAll

//=============== Timer ===============

	// Time is Low
	SpeechSoundInfos(112)=(GroupName=TimeLow,KeyName=WeGottaMoveSarge,SoundName="M_TIMELOW_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(113)=(GroupName=TimeLow,KeyName=DontMoveItGoingToLose,SoundName="M_TIMELOW_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(114)=(GroupName=TimeLow,KeyName=DontHaveTimeForThis,SoundName="M_TIMELOW_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(115)=(GroupName=TimeLow,KeyName=TimeIsRunningOut,SoundName="M_TIMELOW_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(116)=(GroupName=TimeLow,KeyName=NowSargeGottaGoNow,SoundName="M_TIMELOW_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Time is Out
	SpeechSoundInfos(117)=(GroupName=TimeOut,KeyName=TooSlow,SoundName="M_TIMEOUT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(118)=(GroupName=TimeOut,KeyName=TooLate,SoundName="M_TIMEOUT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(119)=(GroupName=TimeOut,KeyName=NoMoreTime,SoundName="M_TIMEOUT_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(120)=(GroupName=TimeOut,KeyName=OutOfTime,SoundName="M_TIMEOUT_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(121)=(GroupName=TimeOut,KeyName=WeFailed,SoundName="M_TIMEOUT_E",Volume=1.0,Pitch=1.0,Radius=500)

//=============== Combat ===============

	// See Enemy Maneuvering
	SpeechSoundInfos(122)=(GroupName=EnemyMoving,KeyName=TheyreMoving,SoundName="M_SEEENEMYMOVE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(123)=(GroupName=EnemyMoving,KeyName=TheyreOnTheMove,SoundName="M_SEEENEMYMOVE_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(124)=(GroupName=EnemyMoving,KeyName=TheyreComingAround,SoundName="M_SEEENEMYMOVE_C",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(125)=(GroupName=EnemyMoving,KeyName=Movement,SoundName="M_SEEENEMYMOVE_D",Volume=1.0,Pitch=1.0,Radius=500)	

	// First Enemy Sighted
	SpeechSoundInfos(126)=(GroupName=EnemySighted,KeyName=Krauts,SoundName="M_SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(127)=(GroupName=EnemySighted,KeyName=Targets,SoundName="M_SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(128)=(GroupName=EnemySighted,KeyName=WeGotKrauts,SoundName="M_SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(129)=(GroupName=EnemySighted,KeyName=ShitKrauts,SoundName="M_SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)	
	//SpeechSoundInfos(9)=(GroupName=EnemySighted,KeyName=Targets2,SoundName="M_SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(130)=(GroupName=EnemySighted,KeyName=WatchOut,SoundName="M_SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(131)=(GroupName=EnemySighted,KeyName=Contact,SoundName="M_SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500) 

	// See Enemy Fire Team
	SpeechSoundInfos(132)=(GroupName=EnemyFireTeam,KeyName=MoreKrauts,SoundName="M_SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(133)=(GroupName=EnemyFireTeam,KeyName=OhShit,SoundName="M_SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(134)=(GroupName=EnemyFireTeam,KeyName=MoreOfEm,SoundName="M_SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(135)=(GroupName=EnemyFireTeam,KeyName=MoreOverThere,SoundName="M_SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500)	

	// See Enemy Shifting/Moving
	SpeechSoundInfos(136)=(GroupName=EnemyMoving,KeyName=ShiftFire,SoundName="M_SEEENEMYSHIFT_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(137)=(GroupName=EnemyMoving,KeyName=PourItOn,SoundName="M_SEEENEMYSHIFT_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(138)=(GroupName=EnemyMoving,KeyName=GetEmNow,SoundName="M_SEEENEMYSHIFT_C",Volume=1.0,Pitch=1.0,Radius=500)	

	// Enemy Killed (not my target)	
	SpeechSoundInfos(139)=(GroupName=EnemyKilled,KeyName=AnotherDown,SoundName="M_SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(140)=(GroupName=EnemyKilled,KeyName=HesDown,SoundName="M_SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Confirmed Kill (my target)
	SpeechSoundInfos(141)=(GroupName=ConfirmedKill,KeyName=IKilledOne,SoundName="M_KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(142)=(GroupName=ConfirmedKill,KeyName=GotHim,SoundName="M_KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(143)=(GroupName=ConfirmedKill,KeyName=KrautDown,SoundName="M_KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(144)=(GroupName=ConfirmedKill,KeyName=NotGettingUp,SoundName="M_KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(145)=(GroupName=ConfirmedKill,KeyName=AnyoneElse,SoundName="M_KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Squad Killed
	SpeechSoundInfos(146)=(GroupName=SquadKilled,KeyName=TheyreAllDead,SoundName="M_UNITDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)

	// All Known Enemies Eliminated
	SpeechSoundInfos(147)=(GroupName=AllEnemiesDead,KeyName=IDontSeeAnyMore,SoundName="M_ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(148)=(GroupName=AllEnemiesDead,KeyName=GotTheLastOne,SoundName="M_ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(149)=(GroupName=AllEnemiesDead,KeyName=WasThatLastOne,SoundName="M_ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(150)=(GroupName=AllEnemiesDead,KeyName=IThinkThatsAll,SoundName="M_ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(151)=(GroupName=AllEnemiesDead,KeyName=NoMoreArmiesInTheArea,SoundName="M_ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Low Impact Wound
	SpeechSoundInfos(152)=(GroupName=LowImpactWound,KeyName=PainA,SoundName="M_PAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(153)=(GroupName=LowImpactWound,KeyName=PainAz,SoundName="M_PAIN_Az",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(154)=(GroupName=LowImpactWound,KeyName=PainB,SoundName="M_PAIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(155)=(GroupName=LowImpactWound,KeyName=PainBz,SoundName="M_PAIN_Bz",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(156)=(GroupName=LowImpactWound,KeyName=PainC,SoundName="M_PAIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(157)=(GroupName=LowImpactWound,KeyName=PainCz,SoundName="M_PAIN_Cz",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(158)=(GroupName=LowImpactWound,KeyName=PainD,SoundName="M_PAIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(159)=(GroupName=LowImpactWound,KeyName=PainDz,SoundName="M_PAIN_Dz",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(160)=(GroupName=LowImpactWound,KeyName=PainE,SoundName="M_PAIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(161)=(GroupName=LowImpactWound,KeyName=PainEz,SoundName="M_PAIN_Ez",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(162)=(GroupName=LowImpactWound,KeyName=PainF,SoundName="M_PAIN_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(163)=(GroupName=LowImpactWound,KeyName=PainFz,SoundName="M_PAIN_Fz",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(164)=(GroupName=LowImpactWound,KeyName=PainG,SoundName="M_PAIN_G",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(165)=(GroupName=LowImpactWound,KeyName=PainGz,SoundName="M_PAIN_Gz",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Super Painful
	SpeechSoundInfos(166)=(GroupName=Wounded,KeyName=SuperPainA,SoundName="M_SUPERPAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(167)=(GroupName=Wounded,KeyName=SuperPainB,SoundName="M_SUPERPAIN_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Incoming Grenade
	SpeechSoundInfos(168)=(GroupName=IncomingGrenade,KeyName=Incoming,SoundName="M_INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(169)=(GroupName=IncomingGrenade,KeyName=GrenadeA,SoundName="M_INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(170)=(GroupName=IncomingGrenade,KeyName=GrenadeB,SoundName="M_INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(171)=(GroupName=IncomingGrenade,KeyName=GetDownGrenade,SoundName="M_INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(172)=(GroupName=IncomingGrenade,KeyName=OhShitGrenade,SoundName="M_INCOMINGGRENADE_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Unusually Heavy Fire	
	SpeechSoundInfos(173)=(GroupName=HeavyFire,KeyName=GettingThick,SoundName="M_HEAVYFIRE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(174)=(GroupName=HeavyFire,KeyName=FireEverywhere,SoundName="M_HEAVYFIRE_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Suppressed
	SpeechSoundInfos(175)=(GroupName=EnemySuppressed,KeyName=GotEmPinned,SoundName="M_ENEMYSUPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(176)=(GroupName=EnemySuppressed,KeyName=PinnedEm,SoundName="M_ENEMYSUPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(177)=(GroupName=EnemySuppressed,KeyName=PressuresOnEm,SoundName="M_ENEMYSUPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(178)=(GroupName=EnemySuppressed,KeyName=TheyreSuppressed,SoundName="M_ENEMYSUPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(179)=(GroupName=EnemySuppressed,KeyName=TheyrePinned,SoundName="M_ENEMYSUPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(180)=(GroupName=EnemyUnsuppressed,KeyName=TheyreComingBack,SoundName="M_ENEMYUNSUPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(181)=(GroupName=EnemyUnsuppressed,KeyName=KeepShooting,SoundName="M_ENEMYUNSUPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Flank The Enemy
	SpeechSoundInfos(182)=(GroupName=FlankTheEnemy,KeyName=GottaGetAroundEm,SoundName="M_FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(183)=(GroupName=FlankTheEnemy,KeyName=FlankHimA,SoundName="M_FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(184)=(GroupName=FlankTheEnemy,KeyName=GetOnHisFlank,SoundName="M_FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(185)=(GroupName=FlankTheEnemy,KeyName=FlankHimB,SoundName="M_FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(186)=(GroupName=FlankTheEnemy,KeyName=OnTheFlank,SoundName="M_FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Flanked By The Enemy
	SpeechSoundInfos(187)=(GroupName=Flanked,KeyName=FlankingUs,SoundName="M_FLANKED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(188)=(GroupName=Flanked,KeyName=OtherSide,SoundName="M_FLANKED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(189)=(GroupName=Flanked,KeyName=WatchTheFlanks,SoundName="M_FLANKED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Near Miss
	SpeechSoundInfos(190)=(GroupName=NearMiss,KeyName=SargeGetDown,SoundName="M_SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(102)=(GroupName=NearMiss,KeyName=RedGetDown,SoundName="M_SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Sees the Player Killed
	SpeechSoundInfos(191)=(GroupName=PlayerKilled,KeyName=JesusHesDown,SoundName="M_PLAYERKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(192)=(GroupName=PlayerKilled,KeyName=SomeoneGetAMedic,SoundName="M_PLAYERKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(193)=(GroupName=PlayerKilled,KeyName=GonnabeOKSarge,SoundName="M_PLAYERKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(194)=(GroupName=PlayerKilled,KeyName=TheyGotSarge,SoundName="M_PLAYERKILLED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(195)=(GroupName=PlayerKilled,KeyName=WhatNow,SoundName="M_PLAYERKILLED_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(196)=(GroupName=PlayerKilled,KeyName=HesDead,SoundName="M_PLAYERKILLED_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Exposed To Fire
	SpeechSoundInfos(197)=(GroupName=ExposedToFire,KeyName=TakingFire,SoundName="M_EXPOSEDTOFIRE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(198)=(GroupName=ExposedToFire,KeyName=ImUnderFire,SoundName="M_EXPOSEDTOFIRE_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Moving
	SpeechSoundInfos(199)=(GroupName=Moving,KeyName=Moving,SoundName="M_MOVING_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Suppressing Enemy
	SpeechSoundInfos(200)=(GroupName=SuppressingEnemy,KeyName=LayItOn,SoundName="M_SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(201)=(GroupName=SuppressingEnemy,KeyName=PourOnTheFire,SoundName="M_SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(202)=(GroupName=SuppressingEnemy,KeyName=KeepUpTheFire,SoundName="M_SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(203)=(GroupName=SuppressingEnemy,KeyName=NoOneStopFiring,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(204)=(GroupName=SuppressingEnemy,KeyName=SupressiveFire,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when team has the upper hand)			
	SpeechSoundInfos(205)=(GroupName=CommentaryUpperHand,KeyName=WeGotThemOnTheRun,SoundName="M_DOMINATING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(206)=(GroupName=CommentaryUpperHand,KeyName=HowToWinAWar,SoundName="M_DOMINATING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(207)=(GroupName=CommentaryUpperHand,KeyName=DoingGreat,SoundName="M_DOMINATING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(208)=(GroupName=CommentaryUpperHand,KeyName=TheyveGotNothing,SoundName="M_DOMINATING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(209)=(GroupName=CommentaryUpperHand,KeyName=TooEasy,SoundName="M_DOMINATING_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(210)=(GroupName=CommentaryUpperHand,KeyName=PickedWrongSquad,SoundName="M_DOMINATING_F",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(211)=(GroupName=CommentaryUpperHand,KeyName=KickingTheirAsses,SoundName="M_DOMINATING_G",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(212)=(GroupName=CommentaryUpperHand,KeyName=LikeNotEvenFighting,SoundName="M_DOMINATING_H",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(213)=(GroupName=CommentaryUpperHand,KeyName=LetsKeepItUp,SoundName="M_WINNING_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(214)=(GroupName=CommentaryUpperHand,KeyName=PullingAhead,SoundName="M_WINNING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(215)=(GroupName=CommentaryUpperHand,KeyName=HoldTheLine,SoundName="M_WINNING_A",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Random Commentary (when team has lower hand)
	SpeechSoundInfos(216)=(GroupName=CommentaryLowerHand,KeyName=ThisIsntGood,SoundName="M_LOSING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(217)=(GroupName=CommentaryLowerHand,KeyName=GettingPrettyRough,SoundName="M_LOSING_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(218)=(GroupName=CommentaryLowerHand,KeyName=WeveGotToFight,SoundName="M_LOSING_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Losing Allies Fast
	SpeechSoundInfos(219)=(GroupName=AlliesDying,KeyName=WereGettingMurderedHere,SoundName="M_EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(220)=(GroupName=AlliesDying,KeyName=EveryoneIsGoingDown,SoundName="M_EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Reloading	
	SpeechSoundInfos(221)=(GroupName=Reloading,KeyName=ReloadingA,SoundName="M_RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(222)=(GroupName=Reloading,KeyName=ReloadingB,SoundName="M_RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(223)=(GroupName=Reloading,KeyName=ImOut,SoundName="M_RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(224)=(GroupName=Reloading,KeyName=CoverMeReloading,SoundName="M_RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(225)=(GroupName=Reloading,KeyName=ImOutImOut,SoundName="M_RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(226)=(GroupName=Reloading,KeyName=ShitImOut,SoundName="M_RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)	

	// Getting Up To Fire
	SpeechSoundInfos(227)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(228)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="M_FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Covering Fire (Used a while _after_ a target order has been given)
	SpeechSoundInfos(229)=(GroupName=CoveringFire,KeyName=CoveringFire_A,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(230)=(GroupName=CoveringFire,KeyName=CoveringFire_B,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(231)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="M_THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(232)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="M_THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(233)=(GroupName=ThrowingGrenade,KeyName=WatchOutImThrowingAGrenade,SoundName="M_THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(234)=(GroupName=ThrowingGrenade,KeyName=CoverFireInTheHole,SoundName="M_THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Adjusting Position
	SpeechSoundInfos(235)=(GroupName=AdjustingPosition,KeyName=GettingBetterAngle,SoundName="M_ADJUSTPOSITION_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Jumping
	SpeechSoundInfos(236)=(GroupName=Jumping,KeyName=Hmph,SoundName="M_M_JUMP_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Melee
	SpeechSoundInfos(237)=(GroupName=Melee,KeyName=MeleeA,SoundName="M_MELEE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(238)=(GroupName=Melee,KeyName=MeleeB,SoundName="M_MELEE_AZ",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(239)=(GroupName=Melee,KeyName=MeleeC,SoundName="M_MELEE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(240)=(GroupName=Melee,KeyName=MeleeD,SoundName="M_MELEE_BZ",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(241)=(GroupName=Melee,KeyName=MeleeE,SoundName="M_MELEE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(242)=(GroupName=Melee,KeyName=MeleeF,SoundName="M_MELEE_CZ",Volume=1.0,Pitch=1.0,Radius=500)

	// Obey Sergeant
	SpeechSoundInfos(243)=(GroupName=OrderResponse,KeyName=RightAwaySarge,SoundName="M_OBEYSERGEANT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(244)=(GroupName=OrderResponse,KeyName=OnIt,SoundName="M_OBEYSERGEANT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Obey Fire Team Lead
	SpeechSoundInfos(245)=(GroupName=OrderResponse,KeyName=Roger,SoundName="M_OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(246)=(GroupName=OrderResponse,KeyName=GotIt,SoundName="M_OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(247)=(GroupName=OrderResponse,KeyName=RogerThat,SoundName="M_OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Move Complete
	SpeechSoundInfos(248)=(GroupName=MoveComplete,KeyName=ImInPosition,SoundName="M_DONEMOVING_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Killed Target
	SpeechSoundInfos(249)=(GroupName=KilledTarget,KeyName=GotHim,SoundName="M_KILLEDTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(250)=(GroupName=KilledTarget,KeyName=HesDown,SoundName="M_KILLEDTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(251)=(GroupName=KilledTarget,KeyName=IGotHim,SoundName="M_KILLEDTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Fall-in Complete
	SpeechSoundInfos(252)=(GroupName=FallinComplete,KeyName=ImHereSarge,SoundName="M_COMPLETEFALLIN_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Cant Reach Ordered Position
	SpeechSoundInfos(253)=(GroupName=CantReachPosition,KeyName=ICantGetThere,SoundName="M_CANTREACH_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(254)=(GroupName=CantReachPosition,KeyName=NoWayImGoingThere,SoundName="M_CANTREACH_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(255)=(GroupName=CantReachPosition,KeyName=NoWay,SoundName="M_CANTREACH_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Can't Hit Assigned Target	
	SpeechSoundInfos(256)=(GroupName=CantHitTarget,KeyName=ICantHitHim,SoundName="M_CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(257)=(GroupName=CantHitTarget,KeyName=ICantShootThere,SoundName="M_CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(258)=(GroupName=CantHitTarget,KeyName=TheresNoWay,SoundName="M_CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Can't Assault Assigned Target
	SpeechSoundInfos(259)=(GroupName=CantAssaultTarget,KeyName=CantReachThat,SoundName="M_CANTASSAULTTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(260)=(GroupName=CantAssaultTarget,KeyName=NotAssaultingThat,SoundName="M_CANTASSAULTTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(261)=(GroupName=CantAssaultTarget,KeyName=Sorry,SoundName="M_CANTASSAULTTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Cant Damage Tank With Targeted Team
	SpeechSoundInfos(262)=(GroupName=CantDamageTank,KeyName=WillNotMakeDent,SoundName="M_L_CANTKILL_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Cant Pickup Item
	SpeechSoundInfos(263)=(GroupName=CantPickup,KeyName=LeaveThatHere,SoundName="M_L_CANTPICKUP_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(264)=(GroupName=CantPickup,KeyName=DoNotNeedThat,SoundName="M_L_CANTPICKUP_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Retreat
	SpeechSoundInfos(265)=(GroupName=EnemyRetreat,KeyName=GotEmOnTheRun,SoundName="M_ENEMYRETREAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(266)=(GroupName=EnemyRetreat,KeyName=TheyreRetreating,SoundName="M_ENEMYRETREAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(267)=(GroupName=EnemyRetreat,KeyName=TheyreRunning,SoundName="M_ENEMYRETREAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Counter Attack
	SpeechSoundInfos(268)=(GroupName=CounterAttack,KeyName=TheyreCominIn,SoundName="M_COUNTERATTACK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(269)=(GroupName=CounterAttack,KeyName=CounterAttack,SoundName="M_COUNTERATTACK_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Heard A Noise
	SpeechSoundInfos(270)=(GroupName=HeardNoise,KeyName=DidYouHearThat,SoundName="M_HEARDNOISE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(271)=(GroupName=HeardNoise,KeyName=WhatWasThat,SoundName="M_HEARDNOISE_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally In Line Of Fire
	SpeechSoundInfos(272)=(GroupName=OuttaTheWay,KeyName=OutOfTheWay1,SoundName="M_INMYLINEOFFIRE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(273)=(GroupName=OuttaTheWay,KeyName=InLineOfFire,SoundName="M_INMYLINEOFFIRE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(274)=(GroupName=OuttaTheWay,KeyName=OutOfTheWay2,SoundName="M_INMYLINEOFFIRE_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Horror
	SpeechSoundInfos(275)=(GroupName=Horror,KeyName=GetOutOfHere,SoundName="M_HORROR_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Death
	SpeechSoundInfos(276)=(GroupName=Death,KeyName=DeathA,SoundName="M_DEATH_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(277)=(GroupName=Death,KeyName=DeathB,SoundName="M_DEATH_AZ",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(278)=(GroupName=Death,KeyName=DeathC,SoundName="M_DEATH_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(279)=(GroupName=Death,KeyName=DeathD,SoundName="M_DEATH_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(280)=(GroupName=Death,KeyName=DeathE,SoundName="M_DEATH_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Down
	SpeechSoundInfos(281)=(GroupName=BuddyDown,KeyName=HeIsHit,SoundName="M_ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(282)=(GroupName=BuddyDown,KeyName=HeIsDown,SoundName="M_ALLYDOWN_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Hurt
	SpeechSoundInfos(283)=(GroupName=BuddyWounded,KeyName=WatchIt,SoundName="M_ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(284)=(GroupName=BuddyWounded,KeyName=HeIsHit,SoundName="M_ALLYHURT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Quit
	SpeechSoundInfos(285)=(GroupName=Quit,KeyName=WhatTheHell,SoundName="M_QUIT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(286)=(GroupName=Quit,KeyName=SargeLostIt,SoundName="M_QUIT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(287)=(GroupName=Quit,KeyName=HesLostIt,SoundName="M_QUIT_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(288)=(GroupName=Quit,KeyName=HesGone,SoundName="M_QUIT_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(289)=(GroupName=Quit,KeyName=SargeHasQuit,SoundName="M_QUIT_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(290)=(GroupName=Quit,KeyName=WeGotQuitter,SoundName="M_QUIT_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(291)=(GroupName=Quit,KeyName=ThisGuysNoGood,SoundName="M_QUIT_G",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(292)=(GroupName=Quit,KeyName=HesALoser,SoundName="M_QUIT_H",Volume=1.0,Pitch=1.0,Radius=500)

	// Start Combat
	SpeechSoundInfos(293)=(GroupName=StartCombat,KeyName=HereWeGo,SoundName="M_STARTCOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(294)=(GroupName=StartCombat,KeyName=LookAlive,SoundName="M_STARTCOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(295)=(GroupName=StartCombat,KeyName=LetsMoveIt,SoundName="M_STARTCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Victory
	SpeechSoundInfos(296)=(GroupName=Victory,KeyName=TakeThat,SoundName="M_VICTORY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(297)=(GroupName=Victory,KeyName=KeepEmComing,SoundName="M_VICTORY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(298)=(GroupName=Victory,KeyName=AnyMoreKrauts,SoundName="M_VICTORY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(299)=(GroupName=Victory,KeyName=DontThinkTheyreGettingBackUp,SoundName="M_VICTORY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(300)=(GroupName=Victory,KeyName=FishInBarrel,SoundName="M_VICTORY_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(301)=(GroupName=Victory,KeyName=Yeah,SoundName="M_VICTORY_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(302)=(GroupName=Victory,KeyName=NiceShooting,SoundName="M_VICTORY_G",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(303)=(GroupName=Victory,KeyName=PilingUpBodies,SoundName="M_VICTORY_H",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(304)=(GroupName=Victory,KeyName=BetterGetMedal,SoundName="M_VICTORY_I",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(305)=(GroupName=Victory,KeyName=AnyOtherKrauts,SoundName="M_VICTORY_J",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(306)=(GroupName=Victory,KeyName=PlentyMoreAmmo,SoundName="M_VICTORY_K",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(307)=(GroupName=Victory,KeyName=ThoseBastards,SoundName="M_VICTORY_L",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(308)=(GroupName=Victory,KeyName=NeverHadChance,SoundName="M_VICTORY_M",Volume=1.0,Pitch=1.0,Radius=500)

	// Reinforcments
	SpeechSoundInfos(309)=(GroupName=NeedReinforcements,KeyName=WeNeedReinforcements,SoundName="M_REINFORCEMENTS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(310)=(GroupName=NeedReinforcements,KeyName=WeNeedMoreMen,SoundName="M_REINFORCEMENTS_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(311)=(GroupName=NeedReinforcements,KeyName=CallInMoreGuys,SoundName="M_REINFORCEMENTS_C",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Call In Reinforcements
	SpeechSoundInfos(312)=(GroupName=CallReinforcements,KeyName=PaybackTime,SoundName="M_REINFORCEMENTS_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(313)=(GroupName=CallReinforcements,KeyName=LetsGetEm,SoundName="M_REINFORCEMENTS_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(314)=(GroupName=CallReinforcements,KeyName=LetsGetSomePayback,SoundName="M_REINFORCEMENTS_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Change Squad Leaders
	SpeechSoundInfos(315)=(GroupName=ShiftLeader,KeyName=YoursToCommand,SoundName="M_SHIFTCOMMAND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(316)=(GroupName=ShiftLeader,KeyName=OrdersSir,SoundName="M_SHIFTCOMMAND_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(317)=(GroupName=ShiftLeader,KeyName=GiveUsOrders,SoundName="M_SHIFTCOMMAND_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(318)=(GroupName=ShiftLeader,KeyName=OurGuyQuit,SoundName="M_SHIFTCOMMAND_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(319)=(GroupName=ShiftLeader,KeyName=SargeLostIt,SoundName="M_SHIFTCOMMAND_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(320)=(GroupName=ShiftLeader,KeyName=WeNeedLeadership,SoundName="M_SHIFTCOMMAND_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Bomb
	SpeechSoundInfos(321)=(GroupName=Bombs,KeyName=Artillery,SoundName="M_BOMBS_AC",Volume=1.0,Pitch=1.0,Radius=500)

	// Field Promotion
	SpeechSoundInfos(322)=(GroupName=FieldPromotion,KeyName=FieldPromotionA,SoundName="M_PROMOTION_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(323)=(GroupName=FieldPromotion,KeyName=FieldPromotionAZ,SoundName="M_PROMOTION_AZ",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(324)=(GroupName=FieldPromotion,KeyName=FieldPromotionB,SoundName="M_PROMOTION_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(325)=(GroupName=FieldPromotion,KeyName=FieldPromotionBZ,SoundName="M_PROMOTION_BZ",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(326)=(GroupName=FieldPromotion,KeyName=FieldPromotionC,SoundName="M_PROMOTION_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(327)=(GroupName=FieldPromotion,KeyName=FieldPromotionCZ,SoundName="M_PROMOTION_CZ",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(328)=(GroupName=FieldPromotion,KeyName=FieldPromotionD,SoundName="M_PROMOTION_D",Volume=1.0,Pitch=1.0,Radius=500)
}
