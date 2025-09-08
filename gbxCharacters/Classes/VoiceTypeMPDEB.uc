// GEARBOX 2004-12-09 JWS created
// This defines the voices for German MP character Voice B
class VoiceTypeMPDEB extends VoiceType;

defaultproperties
{
	PackageName="MP_PAWN_GER_B";
	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");

//=============== Codebook ===============

	// Codebook Victory
	SpeechSoundInfos(1)=(GroupName=CodebookVictory,KeyName=WeGotCodebook,SoundName="M_CODEBOOKVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(2)=(GroupName=CodebookVictory,KeyName=CodebookIsSafe,SoundName="M_CODEBOOKVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Codebook Defeat
	SpeechSoundInfos(3)=(GroupName=CodebookDefeat,KeyName=TheyEscaped,SoundName="M_CODEBOOKDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(4)=(GroupName=CodebookDefeat,KeyName=CodebookIsLost,SoundName="M_CODEBOOKDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Need More Codebook
	SpeechSoundInfos(5)=(GroupName=CodebookNeeded,KeyName=CantWinWithoutCodebook,SoundName="M_NEEDCODEBOOK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(6)=(GroupName=CodebookNeeded,KeyName=NeedTheCodebook,SoundName="M_NEEDCODEBOOK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Codebook Dropped
	SpeechSoundInfos(7)=(GroupName=CodebookDropped,KeyName=CodebooksBeenDropped,SoundName="M_CODEBOOKDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(8)=(GroupName=CodebookDropped,KeyName=WeLostTheCodebook,SoundName="M_CODEBOOKDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Codebook On Ground
	SpeechSoundInfos(9)=(GroupName=CodebookOnGround,KeyName=WeHaveToGetCodebook,SoundName="M_CODEBOOKONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(10)=(GroupName=CodebookOnGround,KeyName=WeGottaFindCodebook,SoundName="M_CODEBOOKONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(11)=(GroupName=CodebookOnGround,KeyName=CodebookIsDownRecoverIt,SoundName="M_CODEBOOKONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(12)=(GroupName=CodebookOnGround,KeyName=CantStandHereCodebookLoose,SoundName="M_CODEBOOKONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Dropped The Codebook
	SpeechSoundInfos(13)=(GroupName=CodebookEnemyDropped,KeyName=EnemyCodebooksBeenDropped,SoundName="M_ENEMYDROPSCODEBOOK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(14)=(GroupName=CodebookEnemyDropped,KeyName=TheyDroppedCodebook,SoundName="M_ENEMYDROPSCODEBOOK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Picks Up the Codebook
	SpeechSoundInfos(15)=(GroupName=CodebookEnemyHas,KeyName=TheyGotCodebook,SoundName="M_ENEMYHASCODEBOOK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(16)=(GroupName=CodebookEnemyHas,KeyName=KrautsTookCodebook,SoundName="M_ENEMYHASCODEBOOK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(17)=(GroupName=CodebookEnemyHas,KeyName=WeGottaGetCodebookBack,SoundName="M_ENEMYHASCODEBOOK_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(18)=(GroupName=CodebookEnemyHas,KeyName=CodebookWeHaveToStopThem,SoundName="M_ENEMYHASCODEBOOK_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

//=============== Maps ===============

	// Maps Victory
	SpeechSoundInfos(19)=(GroupName=MapsVictory,KeyName=WeGotMaps,SoundName="M_MAPSVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(20)=(GroupName=MapsVictory,KeyName=MapsAreSafe,SoundName="M_MAPSVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Maps Defeat
	SpeechSoundInfos(21)=(GroupName=MapsDefeat,KeyName=EscapedWithMaps,SoundName="M_MAPSDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(22)=(GroupName=MapsDefeat,KeyName=MapsAreLost,SoundName="M_MAPSDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Need More Maps
	SpeechSoundInfos(23)=(GroupName=MapsNeeded,KeyName=CantWinWithoutMaps,SoundName="M_NEEDMAPS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(24)=(GroupName=MapsNeeded,KeyName=NeedTheMaps,SoundName="M_NEEDMAPS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Maps Dropped
	SpeechSoundInfos(25)=(GroupName=MapsDropped,KeyName=MapsBeenDropped,SoundName="M_MAPSDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(26)=(GroupName=MapsDropped,KeyName=WeLostTheMaps,SoundName="M_MAPSDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Maps On Ground
	SpeechSoundInfos(27)=(GroupName=MapsOnGround,KeyName=WeHaveToGetMaps,SoundName="M_MAPSONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(28)=(GroupName=MapsOnGround,KeyName=WeGottaFindMaps,SoundName="M_MAPSONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(29)=(GroupName=MapsOnGround,KeyName=MapsAresDownRecoverThem,SoundName="M_MAPSONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(30)=(GroupName=MapsOnGround,KeyName=CantStandHereMapsLoose,SoundName="M_MAPSONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Dropped The Maps
	SpeechSoundInfos(31)=(GroupName=MapsEnemyDropped,KeyName=EnemyMapsBeenDropped,SoundName="M_ENEMYDROPSMAPS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(32)=(GroupName=MapsEnemyDropped,KeyName=TheyDroppedMaps,SoundName="M_ENEMYDROPSMAPS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Picks Up the Maps
	SpeechSoundInfos(33)=(GroupName=MapsEnemyHas,KeyName=TheyGotMaps,SoundName="M_ENEMYHASMAPS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(34)=(GroupName=MapsEnemyHas,KeyName=KrautsTookMaps,SoundName="M_ENEMYHASMAPS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(35)=(GroupName=MapsEnemyHas,KeyName=WeGottaGetMapsBack,SoundName="M_ENEMYHASMAPS_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(36)=(GroupName=MapsEnemyHas,KeyName=MapsWeHaveToStopThem,SoundName="M_ENEMYHASMAPS_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

//=============== Orders ===============

	// Orders Victory
	SpeechSoundInfos(37)=(GroupName=OrdersVictory,KeyName=WeDeliveredOrders,SoundName="M_ORDERSVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(38)=(GroupName=OrdersVictory,KeyName=OrdersAreSafe,SoundName="M_ORDERSVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Orders Defeat
	SpeechSoundInfos(39)=(GroupName=OrdersDefeat,KeyName=EscapedWithOrders,SoundName="M_ORDERSDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(40)=(GroupName=OrdersDefeat,KeyName=OrdersAreLost,SoundName="M_ORDERSDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Need More Orders
	SpeechSoundInfos(41)=(GroupName=OrdersNeeded,KeyName=CantWinWithoutOrders,SoundName="M_NEEDORDERS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(42)=(GroupName=OrdersNeeded,KeyName=NeedTheOrders,SoundName="M_NEEDORDERS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Orders Dropped
	SpeechSoundInfos(43)=(GroupName=OrdersDropped,KeyName=OrdersBeenDropped,SoundName="M_ORDERSDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(44)=(GroupName=OrdersDropped,KeyName=WeLostTheOrders,SoundName="M_ORDERSDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Orders On Ground
	SpeechSoundInfos(45)=(GroupName=OrdersOnGround,KeyName=WeHaveToGetOrders,SoundName="M_ORDERSONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(46)=(GroupName=OrdersOnGround,KeyName=WeGottaFindOrders,SoundName="M_ORDERSONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(47)=(GroupName=OrdersOnGround,KeyName=OrdersAresDownRecoverThem,SoundName="M_ORDERSONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(48)=(GroupName=OrdersOnGround,KeyName=CantStandHereOrdersLoose,SoundName="M_ORDERSONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Dropped The Orders
	SpeechSoundInfos(49)=(GroupName=OrdersEnemyDropped,KeyName=EnemyOrdersBeenDropped,SoundName="M_ENEMYDROPSORDERS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(50)=(GroupName=OrdersEnemyDropped,KeyName=TheyDroppedOrders,SoundName="M_ENEMYDROPSORDERS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Picks Up the Orders
	SpeechSoundInfos(51)=(GroupName=OrdersEnemyHas,KeyName=TheyGotOrders,SoundName="M_ENEMYHASORDERS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(52)=(GroupName=OrdersEnemyHas,KeyName=KrautsTookOrders,SoundName="M_ENEMYHASORDERS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(53)=(GroupName=OrdersEnemyHas,KeyName=WeGottaGetOrdersBack,SoundName="M_ENEMYHASORDERS_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(54)=(GroupName=OrdersEnemyHas,KeyName=OrdersWeHaveToStopThem,SoundName="M_ENEMYHASORDERS_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

//=============== Supplies ===============

	// Supplies Victory
	SpeechSoundInfos(55)=(GroupName=SuppliesVictory,KeyName=WeGotSupplies,SoundName="M_SUPPLIESVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(56)=(GroupName=SuppliesVictory,KeyName=SuppliesAreSafe,SoundName="M_SUPPLIESVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Supplies Defeat
	SpeechSoundInfos(57)=(GroupName=SuppliesDefeat,KeyName=EscapedWithSupplies,SoundName="M_SUPPLIESDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(58)=(GroupName=SuppliesDefeat,KeyName=SuppliesAreLost,SoundName="M_SUPPLIESDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Need More Supplies
	SpeechSoundInfos(59)=(GroupName=SuppliesNeeded,KeyName=CantWinWithoutSupplies,SoundName="M_NEEDSUPPLIES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(60)=(GroupName=SuppliesNeeded,KeyName=NeedTheSupplies,SoundName="M_NEEDSUPPLIES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Supplies Dropped
	SpeechSoundInfos(61)=(GroupName=SuppliesDropped,KeyName=SuppliesBeenDropped,SoundName="M_SUPPLIESDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(62)=(GroupName=SuppliesDropped,KeyName=WeLostTheSupplies,SoundName="M_SUPPLIESDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Supplies On Ground
	SpeechSoundInfos(63)=(GroupName=SuppliesOnGround,KeyName=WeNeedToFindSuppliesSarge,SoundName="M_SUPPLIESONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(64)=(GroupName=SuppliesOnGround,KeyName=WeGottaFindSupplies,SoundName="M_SUPPLIESONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(65)=(GroupName=SuppliesOnGround,KeyName=WeGottaRecoverSupplies,SoundName="M_SUPPLIESONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(66)=(GroupName=SuppliesOnGround,KeyName=CantStandHereHaveToGetSupplies,SoundName="M_SUPPLIESONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Dropped The Supplies
	SpeechSoundInfos(67)=(GroupName=SuppliesEnemyDropped,KeyName=EnemySuppliesBeenDropped,SoundName="M_ENEMYDROPSSUPPLIES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(68)=(GroupName=SuppliesEnemyDropped,KeyName=TheyDroppedSupplies,SoundName="M_ENEMYDROPSSUPPLIES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Picks Up the Supplies
	SpeechSoundInfos(69)=(GroupName=SuppliesEnemyHas,KeyName=TheyGotSupplies,SoundName="M_ENEMYHASSUPPLIES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(70)=(GroupName=SuppliesEnemyHas,KeyName=KrautsTookSupplies,SoundName="M_ENEMYHASSUPPLIES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(71)=(GroupName=SuppliesEnemyHas,KeyName=WeGottaGetSuppliesBack,SoundName="M_ENEMYHASSUPPLIES_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(72)=(GroupName=SuppliesEnemyHas,KeyName=SuppliesWeHaveToStopThem,SoundName="M_ENEMYHASSUPPLIES_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

//=============== EXPLOSIVES ===============

	// Explosives Victory
	SpeechSoundInfos(73)=(GroupName=ExplosivesDefeat,KeyName=WeveGotExplosives,SoundName="M_EXPLOSIVESVICTORY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(74)=(GroupName=ExplosivesDefeat,KeyName=ExplosivesAreSaved,SoundName="M_EXPLOSIVESVICTORY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Explosives Defeat
	SpeechSoundInfos(75)=(GroupName=ExplosivesDefeat,KeyName=WeveLostExplosives,SoundName="M_EXPLOSIVESDEFEAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(76)=(GroupName=ExplosivesDefeat,KeyName=ExplosivesAreLost,SoundName="M_EXPLOSIVESDEFEAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Need More Explosives
	SpeechSoundInfos(77)=(GroupName=ExplosivesNeeded,KeyName=CantWinWithoutExplosives,SoundName="M_NEEDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(78)=(GroupName=ExplosivesNeeded,KeyName=NeedTheExplosives,SoundName="M_NEEDEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Explosives Dropped
	SpeechSoundInfos(79)=(GroupName=ExplosivesDropped,KeyName=ExplosivesBeenDropped,SoundName="M_EXPLOSIVESDROPPED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(80)=(GroupName=ExplosivesDropped,KeyName=WeLostTheExplosives,SoundName="M_EXPLOSIVESDROPPED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Explosives On Ground
	SpeechSoundInfos(81)=(GroupName=ExplosivesOnGround,KeyName=WeHaveToGetExplosives,SoundName="M_EXPLOSIVESONGROUND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(82)=(GroupName=ExplosivesOnGround,KeyName=WeGottaFindExplosives,SoundName="M_EXPLOSIVESONGROUND_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(83)=(GroupName=ExplosivesOnGround,KeyName=ExplosivesAresDownRecoverThem,SoundName="M_EXPLOSIVESONGROUND_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(84)=(GroupName=ExplosivesOnGround,KeyName=CantStandHereExplosivesLoose,SoundName="M_EXPLOSIVESONGROUND_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Dropped The Explosives
	SpeechSoundInfos(85)=(GroupName=ExplosivesEnemyDropped,KeyName=EnemyExplosivesBeenDropped,SoundName="M_ENEMYDROPSEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(86)=(GroupName=ExplosivesEnemyDropped,KeyName=TheyDroppedExplosives,SoundName="M_ENEMYDROPSEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Picks Up the Explosives
	SpeechSoundInfos(87)=(GroupName=ExplosivesEnemyHas,KeyName=TheyGotExplosives,SoundName="M_ENEMYHASEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(88)=(GroupName=ExplosivesEnemyHas,KeyName=KrautsTookExplosives,SoundName="M_ENEMYHASEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(89)=(GroupName=ExplosivesEnemyHas,KeyName=ExplosivesWeHaveToStopThem,SoundName="M_ENEMYHASEXPLOSIVES_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Player Sets The Bomb
	SpeechSoundInfos(90)=(GroupName=ExplosivesSet,KeyName=LetsBackOff,SoundName="M_EXPLOSIVESSET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(91)=(GroupName=ExplosivesSet,KeyName=WeNeedToClearOut,SoundName="M_EXPLOSIVESSET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(92)=(GroupName=ExplosivesSet,KeyName=LetsMoveBeforeItGoesOff,SoundName="M_EXPLOSIVESSET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(93)=(GroupName=ExplosivesSet,KeyName=WeGottaGetToSafeDistance,SoundName="M_EXPLOSIVESSET_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Player Defuses The Bomb
	SpeechSoundInfos(94)=(GroupName=ExplosivesDefused,KeyName=GoodJob,SoundName="M_EXPLOSIVESDIFFUSED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(95)=(GroupName=ExplosivesDefused,KeyName=WowYouDefusedBomb,SoundName="M_EXPLOSIVESDIFFUSED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(96)=(GroupName=ExplosivesDefused,KeyName=Whew,SoundName="M_EXPLOSIVESDIFFUSED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Player Needs To Defuse The Bomb
	SpeechSoundInfos(97)=(GroupName=ExplosivesNeedDefuse,KeyName=ThatLooksPrettyDangerous,SoundName="M_DIFFUSEEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(98)=(GroupName=ExplosivesNeedDefuse,KeyName=SureYouCanDefuseTheBomb,SoundName="M_DIFFUSEEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(99)=(GroupName=ExplosivesNeedDefuse,KeyName=BeCarefulSarge,SoundName="M_DIFFUSEEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Player Needs To Set The Bomb
	SpeechSoundInfos(100)=(GroupName=ExplosivesNeedSet,KeyName=PlantTheCharges,SoundName="M_SETEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(101)=(GroupName=ExplosivesNeedSet,KeyName=SetExplosivesSarge,SoundName="M_SETEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(102)=(GroupName=ExplosivesNeedSet,KeyName=HurryUp,SoundName="M_SETEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Defused The Bomb
	SpeechSoundInfos(103)=(GroupName=ExplosivesEnemyDefused,KeyName=TheyDefusedIt,SoundName="M_ENEMYDIFFUSEDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(104)=(GroupName=ExplosivesEnemyDefused,KeyName=TheyDefusedTheBomb,SoundName="M_ENEMYDIFFUSEDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(105)=(GroupName=ExplosivesEnemyDefused,KeyName=SoMuchForThatBomb,SoundName="M_ENEMYDIFFUSEDEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Defusing The Bomb
	SpeechSoundInfos(106)=(GroupName=ExplosivesEnemyDefusing,KeyName=DefusingOurBomb,SoundName="M_ENEMYDIFFUSINGEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(107)=(GroupName=ExplosivesEnemyDefusing,KeyName=GottaStopThat,SoundName="M_ENEMYDIFFUSINGDEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(108)=(GroupName=ExplosivesEnemyDefusing,KeyName=MessingWithExplosives,SoundName="M_ENEMYDIFFUSINGDEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Set The Bomb
	SpeechSoundInfos(109)=(GroupName=ExplosivesEnemySet,KeyName=TheySetABomb,SoundName="M_ENEMYSETEXPLOSIVES_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(110)=(GroupName=ExplosivesEnemySet,KeyName=KrautsPlantedABomb,SoundName="M_ENEMYSETEXPLOSIVES_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(111)=(GroupName=ExplosivesEnemySet,KeyName=GottaDefuseThatBomb,SoundName="M_ENEMYSETEXPLOSIVES_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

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
	SpeechSoundInfos(112)=(GroupName=TimeLow,KeyName=WeGottaMoveSarge,SoundName="M_TIMELOW_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(113)=(GroupName=TimeLow,KeyName=DontMoveItGoingToLose,SoundName="M_TIMELOW_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(114)=(GroupName=TimeLow,KeyName=DontHaveTimeForThis,SoundName="M_TIMELOW_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(115)=(GroupName=TimeLow,KeyName=TimeIsRunningOut,SoundName="M_TIMELOW_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(116)=(GroupName=TimeLow,KeyName=NowSargeGottaGoNow,SoundName="M_TIMELOW_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Time is Out
	SpeechSoundInfos(117)=(GroupName=TimeOut,KeyName=TooSlow,SoundName="M_TIMEOUT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(118)=(GroupName=TimeOut,KeyName=TooLate,SoundName="M_TIMEOUT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(119)=(GroupName=TimeOut,KeyName=NoMoreTime,SoundName="M_TIMEOUT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(120)=(GroupName=TimeOut,KeyName=OutOfTime,SoundName="M_TIMEOUT_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(121)=(GroupName=TimeOut,KeyName=WeFailed,SoundName="M_TIMEOUT_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

//=============== Combat ===============

	// See Enemy Maneuvering
	SpeechSoundInfos(122)=(GroupName=EnemyMoving,KeyName=TheyreMoving,SoundName="M_SEEENEMYMOVE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(123)=(GroupName=EnemyMoving,KeyName=TheyreOnTheMove,SoundName="M_SEEENEMYMOVE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(124)=(GroupName=EnemyMoving,KeyName=TheyreComingAround,SoundName="M_SEEENEMYMOVE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(125)=(GroupName=EnemyMoving,KeyName=Movement,SoundName="M_SEEENEMYMOVE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// First Enemy Sighted
	SpeechSoundInfos(126)=(GroupName=EnemySighted,KeyName=Krauts,SoundName="M_SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(127)=(GroupName=EnemySighted,KeyName=Targets,SoundName="M_SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(128)=(GroupName=EnemySighted,KeyName=WeGotKrauts,SoundName="M_SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(129)=(GroupName=EnemySighted,KeyName=ShitKrauts,SoundName="M_SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	//SpeechSoundInfos(9)=(GroupName=EnemySighted,KeyName=Targets2,SoundName="M_SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(130)=(GroupName=EnemySighted,KeyName=WatchOut,SoundName="M_SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(131)=(GroupName=EnemySighted,KeyName=Contact,SoundName="M_SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 

	// See Enemy Fire Team
	SpeechSoundInfos(132)=(GroupName=EnemyFireTeam,KeyName=MoreKrauts,SoundName="M_SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(133)=(GroupName=EnemyFireTeam,KeyName=OhShit,SoundName="M_SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(134)=(GroupName=EnemyFireTeam,KeyName=MoreOfEm,SoundName="M_SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(135)=(GroupName=EnemyFireTeam,KeyName=MoreOverThere,SoundName="M_SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// See Enemy Shifting/Moving
	SpeechSoundInfos(136)=(GroupName=EnemyMoving,KeyName=ShiftFire,SoundName="M_SEEENEMYSHIFT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(137)=(GroupName=EnemyMoving,KeyName=PourItOn,SoundName="M_SEEENEMYSHIFT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(138)=(GroupName=EnemyMoving,KeyName=GetEmNow,SoundName="M_SEEENEMYSHIFT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// Enemy Killed (not my target)	
	SpeechSoundInfos(139)=(GroupName=EnemyKilled,KeyName=AnotherDown,SoundName="M_SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(140)=(GroupName=EnemyKilled,KeyName=HesDown,SoundName="M_SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	
	// Confirmed Kill (my target)
	SpeechSoundInfos(141)=(GroupName=ConfirmedKill,KeyName=IKilledOne,SoundName="M_KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(142)=(GroupName=ConfirmedKill,KeyName=GotHim,SoundName="M_KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(143)=(GroupName=ConfirmedKill,KeyName=KrautDown,SoundName="M_KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(144)=(GroupName=ConfirmedKill,KeyName=NotGettingUp,SoundName="M_KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(145)=(GroupName=ConfirmedKill,KeyName=AnyoneElse,SoundName="M_KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Squad Killed
	SpeechSoundInfos(146)=(GroupName=SquadKilled,KeyName=TheyreAllDead,SoundName="M_UNITDEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// All Known Enemies Eliminated
	SpeechSoundInfos(147)=(GroupName=AllEnemiesDead,KeyName=IDontSeeAnyMore,SoundName="M_ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(148)=(GroupName=AllEnemiesDead,KeyName=GotTheLastOne,SoundName="M_ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(149)=(GroupName=AllEnemiesDead,KeyName=WasThatLastOne,SoundName="M_ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(150)=(GroupName=AllEnemiesDead,KeyName=IThinkThatsAll,SoundName="M_ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(151)=(GroupName=AllEnemiesDead,KeyName=NoMoreArmiesInTheArea,SoundName="M_ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Low Impact Wound
	SpeechSoundInfos(152)=(GroupName=Wounded,KeyName=PainA,SoundName="M_PAIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(153)=(GroupName=Wounded,KeyName=PainB,SoundName="M_PAIN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(154)=(GroupName=Wounded,KeyName=PainC,SoundName="M_PAIN_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(155)=(GroupName=Wounded,KeyName=PainD,SoundName="M_PAIN_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(156)=(GroupName=Wounded,KeyName=PainE,SoundName="M_PAIN_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(157)=(GroupName=Wounded,KeyName=PainF,SoundName="M_PAIN_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(158)=(GroupName=Wounded,KeyName=PainG,SoundName="M_PAIN_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Incoming Grenade
	SpeechSoundInfos(159)=(GroupName=IncomingGrenade,KeyName=Incoming,SoundName="M_INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(160)=(GroupName=IncomingGrenade,KeyName=GrenadeA,SoundName="M_INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(161)=(GroupName=IncomingGrenade,KeyName=GrenadeB,SoundName="M_INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(162)=(GroupName=IncomingGrenade,KeyName=GetDownGrenade,SoundName="M_INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(163)=(GroupName=IncomingGrenade,KeyName=OhShitGrenade,SoundName="M_INCOMINGGRENADE_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Unusually Heavy Fire	
	SpeechSoundInfos(164)=(GroupName=HeavyFire,KeyName=GettingThick,SoundName="M_HEAVYFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(165)=(GroupName=HeavyFire,KeyName=FireEverywhere,SoundName="M_HEAVYFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Suppressed
	SpeechSoundInfos(166)=(GroupName=EnemySuppressed,KeyName=GotEmPinned,SoundName="M_ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(167)=(GroupName=EnemySuppressed,KeyName=PinnedEm,SoundName="M_ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(168)=(GroupName=EnemySuppressed,KeyName=PressuresOnEm,SoundName="M_ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(169)=(GroupName=EnemySuppressed,KeyName=TheyreSuppressed,SoundName="M_ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(170)=(GroupName=EnemySuppressed,KeyName=TheyrePinned,SoundName="M_ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Unsuppressed
	SpeechSoundInfos(171)=(GroupName=EnemyUnsuppressed,KeyName=TheyreComingBack,SoundName="M_ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(172)=(GroupName=EnemyUnsuppressed,KeyName=KeepShooting,SoundName="M_ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Flank The Enemy
	SpeechSoundInfos(173)=(GroupName=FlankTheEnemy,KeyName=GottaGetAroundEm,SoundName="M_FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(174)=(GroupName=FlankTheEnemy,KeyName=FlankHimA,SoundName="M_FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(175)=(GroupName=FlankTheEnemy,KeyName=GetOnHisFlank,SoundName="M_FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(176)=(GroupName=FlankTheEnemy,KeyName=FlankHimB,SoundName="M_FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(177)=(GroupName=FlankTheEnemy,KeyName=OnTheFlank,SoundName="M_FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Flanked By The Enemy
	SpeechSoundInfos(178)=(GroupName=Flanked,KeyName=FlankingUs,SoundName="M_FLANKED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(179)=(GroupName=Flanked,KeyName=OtherSide,SoundName="M_FLANKED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(180)=(GroupName=Flanked,KeyName=WatchTheFlanks,SoundName="M_FLANKED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Near Miss
	SpeechSoundInfos(181)=(GroupName=NearMiss,KeyName=SargeGetDown,SoundName="M_SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	//SpeechSoundInfos(102)=(GroupName=NearMiss,KeyName=RedGetDown,SoundName="M_SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Sees the Player Killed
	SpeechSoundInfos(182)=(GroupName=PlayerKilled,KeyName=JesusHesDown,SoundName="M_PLAYERKILLED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(183)=(GroupName=PlayerKilled,KeyName=SomeoneGetAMedic,SoundName="M_PLAYERKILLED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(184)=(GroupName=PlayerKilled,KeyName=GonnabeOKSarge,SoundName="M_PLAYERKILLED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(185)=(GroupName=PlayerKilled,KeyName=TheyGotSarge,SoundName="M_PLAYERKILLED_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(186)=(GroupName=PlayerKilled,KeyName=WhatNow,SoundName="M_PLAYERKILLED_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(187)=(GroupName=PlayerKilled,KeyName=HesDead,SoundName="M_PLAYERKILLED_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Exposed To Fire
	SpeechSoundInfos(188)=(GroupName=ExposedToFire,KeyName=TakingFire,SoundName="M_EXPOSEDTOFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(189)=(GroupName=ExposedToFire,KeyName=ImUnderFire,SoundName="M_EXPOSEDTOFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Moving
	SpeechSoundInfos(190)=(GroupName=Moving,KeyName=Moving,SoundName="M_MOVING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Suppressing Enemy
	SpeechSoundInfos(191)=(GroupName=SuppressingEnemy,KeyName=LayItOn,SoundName="M_SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(192)=(GroupName=SuppressingEnemy,KeyName=PourOnTheFire,SoundName="M_SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(193)=(GroupName=SuppressingEnemy,KeyName=KeepUpTheFire,SoundName="M_SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(194)=(GroupName=SuppressingEnemy,KeyName=NoOneStopFiring,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(195)=(GroupName=SuppressingEnemy,KeyName=SupressiveFire,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Random Commentary (when team has the upper hand)			
	SpeechSoundInfos(196)=(GroupName=CommentaryUpperHand,KeyName=WeGotThemOnTheRun,SoundName="M_DOMINATING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(197)=(GroupName=CommentaryUpperHand,KeyName=HowToWinAWar,SoundName="M_DOMINATING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(198)=(GroupName=CommentaryUpperHand,KeyName=DoingGreat,SoundName="M_DOMINATING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(199)=(GroupName=CommentaryUpperHand,KeyName=TheyveGotNothing,SoundName="M_DOMINATING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(200)=(GroupName=CommentaryUpperHand,KeyName=TooEasy,SoundName="M_DOMINATING_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(201)=(GroupName=CommentaryUpperHand,KeyName=PickedWrongSquad,SoundName="M_DOMINATING_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(202)=(GroupName=CommentaryUpperHand,KeyName=KickingTheirAsses,SoundName="M_DOMINATING_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(203)=(GroupName=CommentaryUpperHand,KeyName=LikeNotEvenFighting,SoundName="M_DOMINATING_H",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(204)=(GroupName=CommentaryUpperHand,KeyName=LetsKeepItUp,SoundName="M_WINNING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(205)=(GroupName=CommentaryUpperHand,KeyName=PullingAhead,SoundName="M_WINNING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(206)=(GroupName=CommentaryUpperHand,KeyName=HoldTheLine,SoundName="M_WINNING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	
	// Random Commentary (when team has lower hand)
	SpeechSoundInfos(207)=(GroupName=CommentaryLowerHand,KeyName=ThisIsntGood,SoundName="M_LOSING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(208)=(GroupName=CommentaryLowerHand,KeyName=GettingPrettyRough,SoundName="M_LOSING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(209)=(GroupName=CommentaryLowerHand,KeyName=WeveGotToFight,SoundName="M_LOSING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Losing Allies Fast
	SpeechSoundInfos(210)=(GroupName=AlliesDying,KeyName=WereGettingMurderedHere,SoundName="M_EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(211)=(GroupName=AlliesDying,KeyName=EveryoneIsGoingDown,SoundName="M_EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Reloading	
	SpeechSoundInfos(212)=(GroupName=Reloading,KeyName=ReloadingA,SoundName="M_RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(213)=(GroupName=Reloading,KeyName=ReloadingB,SoundName="M_RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(214)=(GroupName=Reloading,KeyName=ImOut,SoundName="M_RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(215)=(GroupName=Reloading,KeyName=CoverMeReloading,SoundName="M_RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(216)=(GroupName=Reloading,KeyName=ImOutImOut,SoundName="M_RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(217)=(GroupName=Reloading,KeyName=ShitImOut,SoundName="M_RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// Getting Up To Fire
	SpeechSoundInfos(218)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(219)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="M_FIRING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Covering Fire (Used a while _after_ a target order has been given)
	SpeechSoundInfos(220)=(GroupName=CoveringFire,KeyName=CoveringFire_A,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(221)=(GroupName=CoveringFire,KeyName=CoveringFire_B,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(222)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="M_THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(223)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="M_THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(224)=(GroupName=ThrowingGrenade,KeyName=WatchOutImThrowingAGrenade,SoundName="M_THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(225)=(GroupName=ThrowingGrenade,KeyName=CoverFireInTheHole,SoundName="M_THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Adjusting Position
	SpeechSoundInfos(226)=(GroupName=AdjustingPosition,KeyName=GettingBetterAngle,SoundName="M_ADJUSTPOSITION_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Jumping
	SpeechSoundInfos(227)=(GroupName=Jumping,KeyName=Hmph,SoundName="M_M_JUMP_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Melee
	SpeechSoundInfos(228)=(GroupName=Melee,KeyName=MeleeA,SoundName="M_MELEE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(229)=(GroupName=Melee,KeyName=MeleeB,SoundName="M_MELEE_AZ",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(230)=(GroupName=Melee,KeyName=MeleeC,SoundName="M_MELEE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(231)=(GroupName=Melee,KeyName=MeleeD,SoundName="M_MELEE_BZ",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(232)=(GroupName=Melee,KeyName=MeleeE,SoundName="M_MELEE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(233)=(GroupName=Melee,KeyName=MeleeF,SoundName="M_MELEE_CZ",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Obey Sergeant
	SpeechSoundInfos(234)=(GroupName=OrderResponse,KeyName=RightAwaySarge,SoundName="M_OBEYSERGEANT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(235)=(GroupName=OrderResponse,KeyName=OnIt,SoundName="M_OBEYSERGEANT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Obey Fire Team Lead
	SpeechSoundInfos(236)=(GroupName=OrderResponse,KeyName=Roger,SoundName="M_OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(237)=(GroupName=OrderResponse,KeyName=GotIt,SoundName="M_OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(238)=(GroupName=OrderResponse,KeyName=RogerThat,SoundName="M_OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Move Complete
	SpeechSoundInfos(239)=(GroupName=MoveComplete,KeyName=ImInPosition,SoundName="M_DONEMOVING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Killed Target
	SpeechSoundInfos(240)=(GroupName=KilledTarget,KeyName=GotHimTarget,SoundName="M_KILLEDTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(241)=(GroupName=KilledTarget,KeyName=HesDownTarget,SoundName="M_KILLEDTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(242)=(GroupName=KilledTarget,KeyName=IGotHim,SoundName="M_KILLEDTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Fall-in Complete
	SpeechSoundInfos(243)=(GroupName=FallinComplete,KeyName=ImHereSarge,SoundName="M_COMPLETEFALLIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Cant Reach Ordered Position
	SpeechSoundInfos(244)=(GroupName=CantReachPosition,KeyName=ICantGetThere,SoundName="M_CANTREACH_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(245)=(GroupName=CantReachPosition,KeyName=NoWayImGoingThere,SoundName="M_CANTREACH_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(246)=(GroupName=CantReachPosition,KeyName=NoWay,SoundName="M_CANTREACH_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Can't Hit Assigned Target	
	SpeechSoundInfos(247)=(GroupName=CantHitTarget,KeyName=ICantHitHim,SoundName="M_CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(248)=(GroupName=CantHitTarget,KeyName=ICantShootThere,SoundName="M_CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(249)=(GroupName=CantHitTarget,KeyName=TheresNoWay,SoundName="M_CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Can't Assault Assigned Target
	SpeechSoundInfos(250)=(GroupName=CantAssaultTarget,KeyName=CantReachThat,SoundName="M_CANTASSAULTTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(251)=(GroupName=CantAssaultTarget,KeyName=NotAssaultingThat,SoundName="M_CANTASSAULTTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(252)=(GroupName=CantAssaultTarget,KeyName=Sorry,SoundName="M_CANTASSAULTTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Cant Damage Tank With Targeted Team
	SpeechSoundInfos(253)=(GroupName=CantDamageTank,KeyName=WillNotMakeDent,SoundName="M_CANTKILL_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Cant Pickup Item
	SpeechSoundInfos(254)=(GroupName=CantPickup,KeyName=LeaveThatHere,SoundName="M_CANTPICKUP_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(255)=(GroupName=CantPickup,KeyName=DoNotNeedThat,SoundName="M_CANTPICKUP_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Retreat
	SpeechSoundInfos(256)=(GroupName=EnemyRetreat,KeyName=GotEmOnTheRun,SoundName="M_ENEMYRETREAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(257)=(GroupName=EnemyRetreat,KeyName=TheyreRetreating,SoundName="M_ENEMYRETREAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(258)=(GroupName=EnemyRetreat,KeyName=TheyreRunning,SoundName="M_ENEMYRETREAT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Counter Attack
	SpeechSoundInfos(259)=(GroupName=CounterAttack,KeyName=TheyreCominIn,SoundName="M_COUNTERATTACK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(260)=(GroupName=CounterAttack,KeyName=CounterAttack,SoundName="M_COUNTERATTACK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Heard A Noise
	SpeechSoundInfos(261)=(GroupName=HeardNoise,KeyName=DidYouHearThat,SoundName="M_HEARDNOISE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(262)=(GroupName=HeardNoise,KeyName=WhatWasThat,SoundName="M_HEARDNOISE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Ally In Line Of Fire
	SpeechSoundInfos(263)=(GroupName=OuttaTheWay,KeyName=OutOfTheWay1,SoundName="M_INMYLINEOFFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(264)=(GroupName=OuttaTheWay,KeyName=InLineOfFire,SoundName="M_INMYLINEOFFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(265)=(GroupName=OuttaTheWay,KeyName=OutOfTheWay2,SoundName="M_INMYLINEOFFIRE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Horror
	SpeechSoundInfos(266)=(GroupName=Horror,KeyName=GetOutOfHere,SoundName="M_HORROR_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Death
	SpeechSoundInfos(267)=(GroupName=Death,KeyName=DeathA,SoundName="M_DEATH_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(268)=(GroupName=Death,KeyName=DeathA,SoundName="M_SUPERPAIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(269)=(GroupName=Death,KeyName=DeathB,SoundName="M_SUPERPAIN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Ally Down
	SpeechSoundInfos(270)=(GroupName=BuddyDown,KeyName=HeIsHitBuddy,SoundName="M_ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(271)=(GroupName=BuddyDown,KeyName=HeIsDownBuddy,SoundName="M_ALLYDOWN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Ally Hurt
	SpeechSoundInfos(272)=(GroupName=BuddyWounded,KeyName=WatchIt,SoundName="M_ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(273)=(GroupName=BuddyWounded,KeyName=HeIsHit,SoundName="M_ALLYHURT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Quit
	SpeechSoundInfos(274)=(GroupName=Quit,KeyName=WhatTheHell,SoundName="M_QUIT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(275)=(GroupName=Quit,KeyName=SargeLostItQuit,SoundName="M_QUIT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(276)=(GroupName=Quit,KeyName=HesLostIt,SoundName="M_QUIT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(277)=(GroupName=Quit,KeyName=HesGone,SoundName="M_QUIT_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(278)=(GroupName=Quit,KeyName=SargeHasQuit,SoundName="M_QUIT_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(279)=(GroupName=Quit,KeyName=WeGotQuitter,SoundName="M_QUIT_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(280)=(GroupName=Quit,KeyName=ThisGuysNoGood,SoundName="M_QUIT_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(281)=(GroupName=Quit,KeyName=HesALoser,SoundName="M_QUIT_H",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Start Combat
	SpeechSoundInfos(282)=(GroupName=StartCombat,KeyName=HereWeGoStart,SoundName="M_STARTCOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(283)=(GroupName=StartCombat,KeyName=LookAlive,SoundName="M_STARTCOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(284)=(GroupName=StartCombat,KeyName=LetsMoveIt,SoundName="M_STARTCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Victory
	SpeechSoundInfos(285)=(GroupName=Victory,KeyName=TakeThat,SoundName="M_VICTORY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(286)=(GroupName=Victory,KeyName=KeepEmComing,SoundName="M_VICTORY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(287)=(GroupName=Victory,KeyName=AnyMoreKrauts,SoundName="M_VICTORY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(288)=(GroupName=Victory,KeyName=DontThinkTheyreGettingBackUp,SoundName="M_VICTORY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(289)=(GroupName=Victory,KeyName=FishInBarrel,SoundName="M_VICTORY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(290)=(GroupName=Victory,KeyName=Yeah,SoundName="M_VICTORY_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(291)=(GroupName=Victory,KeyName=NiceShooting,SoundName="M_VICTORY_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(292)=(GroupName=Victory,KeyName=PilingUpBodies,SoundName="M_VICTORY_H",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(293)=(GroupName=Victory,KeyName=BetterGetMedal,SoundName="M_VICTORY_I",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(294)=(GroupName=Victory,KeyName=AnyOtherKrauts,SoundName="M_VICTORY_J",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(295)=(GroupName=Victory,KeyName=PlentyMoreAmmo,SoundName="M_VICTORY_K",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(296)=(GroupName=Victory,KeyName=ThoseBastards,SoundName="M_VICTORY_L",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(297)=(GroupName=Victory,KeyName=NeverHadChance,SoundName="M_VICTORY_M",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Reinforcments
	SpeechSoundInfos(298)=(GroupName=NeedReinforcements,KeyName=WeNeedReinforcements,SoundName="M_REINFORCEMENTS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(299)=(GroupName=NeedReinforcements,KeyName=WeNeedMoreMen,SoundName="M_REINFORCEMENTS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(300)=(GroupName=NeedReinforcements,KeyName=CallInMoreGuys,SoundName="M_REINFORCEMENTS_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	
	// Call In Reinforcements
	SpeechSoundInfos(301)=(GroupName=CallReinforcements,KeyName=PaybackTime,SoundName="M_REINFORCEMENTS_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(302)=(GroupName=CallReinforcements,KeyName=LetsGetEm,SoundName="M_REINFORCEMENTS_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(303)=(GroupName=CallReinforcements,KeyName=LetsGetSomePayback,SoundName="M_REINFORCEMENTS_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Change Squad Leaders
	SpeechSoundInfos(304)=(GroupName=ShiftLeader,KeyName=YoursToCommand,SoundName="M_SHIFTCOMMAND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(305)=(GroupName=ShiftLeader,KeyName=OrdersSir,SoundName="M_SHIFTCOMMAND_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(306)=(GroupName=ShiftLeader,KeyName=GiveUsOrders,SoundName="M_SHIFTCOMMAND_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(307)=(GroupName=ShiftLeader,KeyName=OurGuyQuit,SoundName="M_SHIFTCOMMAND_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(308)=(GroupName=ShiftLeader,KeyName=SargeLostIt,SoundName="M_SHIFTCOMMAND_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(309)=(GroupName=ShiftLeader,KeyName=WeNeedLeadership,SoundName="M_SHIFTCOMMAND_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Bomb
	SpeechSoundInfos(310)=(GroupName=Bombs,KeyName=Artillery,SoundName="M_BOMBS_AC",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Field Promotion
	SpeechSoundInfos(311)=(GroupName=FieldPromotion,KeyName=FieldPromotionA,SoundName="M_PROMOTION_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(312)=(GroupName=FieldPromotion,KeyName=FieldPromotionB,SoundName="M_PROMOTION_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(313)=(GroupName=FieldPromotion,KeyName=FieldPromotionC,SoundName="M_PROMOTION_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(314)=(GroupName=FieldPromotion,KeyName=FieldPromotionD,SoundName="M_PROMOTION_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
}
