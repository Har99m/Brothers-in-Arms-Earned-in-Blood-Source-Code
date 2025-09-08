//----------------------------------------------------------------
// VoiceTypePaddock - created 5/02/05 GBX:RSC
//----------------------------------------------------------------

class VoiceTypePaddock extends VoiceType;

defaultproperties
{
	PackageName="BD_PADDOCK"
	PlayerSayingMyNameString="BD_HARTSOCK.L_paddock_A"
	Player2SayingMyNameString="BD_BAKER.L_paddock_A"

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");

	// See Enemy Maneuvering
	SpeechSoundInfos(1)=(GroupName=EnemyMoving,KeyName=TheyreMoving,SoundName="M_SEEENEMYMOVE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(2)=(GroupName=EnemyMoving,KeyName=TakingOff,SoundName="M_SEEENEMYMOVE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(3)=(GroupName=EnemyMoving,KeyName=OtherSide,SoundName="M_SEEENEMYMOVE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(4)=(GroupName=EnemyMoving,KeyName=Movement,SoundName="M_SEEENEMYMOVE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// First Enemy Sighted
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=Krauts,SoundName="M_SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(6)=(GroupName=EnemySighted,KeyName=Jerry,SoundName="M_SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(7)=(GroupName=EnemySighted,KeyName=WeGotKrauts,SoundName="M_SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(8)=(GroupName=EnemySighted,KeyName=WeGotJerry,SoundName="M_SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(9)=(GroupName=EnemySighted,KeyName=Targets,SoundName="M_SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(10)=(GroupName=EnemySighted,KeyName=NotFriendly,SoundName="M_SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(11)=(GroupName=EnemySighted,KeyName=Contact,SoundName="M_SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 

	// See Enemy Fire Team
	SpeechSoundInfos(12)=(GroupName=EnemyFireTeam,KeyName=MoreKrauts,SoundName="M_SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(13)=(GroupName=EnemyFireTeam,KeyName=KiddingMoreKrauts,SoundName="M_SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(14)=(GroupName=EnemyFireTeam,KeyName=MoreOfEm,SoundName="M_SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(15)=(GroupName=EnemyFireTeam,KeyName=MoreOverThere,SoundName="M_SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// See Enemy Shifting/Moving
	SpeechSoundInfos(16)=(GroupName=EnemyMoving,KeyName=ShiftFire,SoundName="M_SEEENEMYSHIFT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(17)=(GroupName=EnemyMoving,KeyName=PourItOn,SoundName="M_SEEENEMYSHIFT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(18)=(GroupName=EnemyMoving,KeyName=GetEmNow,SoundName="M_SEEENEMYSHIFT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// See MG42	
	SpeechSoundInfos(19)=(GroupName=SeeMG42,KeyName=MachineGun,SoundName="M_SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(20)=(GroupName=SeeMG42,KeyName=MG42,SoundName="M_SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(21)=(GroupName=SeeMG42,KeyName=MG,SoundName="M_SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// See Pak 88
	SpeechSoundInfos(22)=(GroupName=SeePak88,KeyName=Pak88,SoundName="M_SEE88_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(23)=(GroupName=SeePak88,KeyName=HolyShitItsAn88,SoundName="M_SEE88_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(24)=(GroupName=SeePak88,KeyName=FuckMeItsAn88,SoundName="M_SEE88_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// See Enemy AT Gun
	SpeechSoundInfos(25)=(GroupName=SeeAT,KeyName=AT,SoundName="M_SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(26)=(GroupName=SeeAT,KeyName=ATGun,SoundName="M_SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// See Enemy Tank
	SpeechSoundInfos(27)=(GroupName=SeeEnemyTank,KeyName=Panzers,SoundName="M_SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(28)=(GroupName=SeeEnemyTank,KeyName=KrautArmor,SoundName="M_SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(29)=(GroupName=SeeEnemyTank,KeyName=Armor,SoundName="M_SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(30)=(GroupName=SeeEnemyTank,KeyName=ArmorGoddammit,SoundName="M_SEEENEMYTANK_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(31)=(GroupName=SeeEnemyTank,KeyName=Tank,SoundName="M_SEEENEMYTANK_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Mortar Sighted
	SpeechSoundInfos(32)=(GroupName=MortarTeam,KeyName=MortarTeam,SoundName="M_SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(33)=(GroupName=MortarTeam,KeyName=Mortars,SoundName="M_SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Panzerfaust / Bazooka Sighted
	SpeechSoundInfos(34)=(GroupName=RocketLauncherSighted,KeyName=Panzerfaust,SoundName="M_SEEPANZERFAUST_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// MG42 Gunner killed
	SpeechSoundInfos(35)=(GroupName=MG42Killed,KeyName=HesDeadMG,SoundName="M_SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(36)=(GroupName=MG42Killed,KeyName=MGDown,SoundName="M_SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(37)=(GroupName=MG42Killed,KeyName=GunnersDead,SoundName="M_SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Tank killed
	SpeechSoundInfos(38)=(GroupName=TankKilled,KeyName=ItsSmoking,SoundName="M_SEEENEMYTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(39)=(GroupName=TankKilled,KeyName=ItsToast,SoundName="M_SEEENEMYTANKKILLED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(40)=(GroupName=TankKilled,KeyName=TanksOut,SoundName="M_SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Enemy Rocket Launcher Killed
	SpeechSoundInfos(41)=(GroupName=EnemyRocketLauncherKilled,KeyName=HesDeadPanzer,SoundName="M_SEEPANZERFAUSTKILLED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Killed (not my target)	
	SpeechSoundInfos(42)=(GroupName=EnemyKilled,KeyName=HesDown,SoundName="M_SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(43)=(GroupName=EnemyKilled,KeyName=AnotherDown,SoundName="M_SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	
	// Confirmed Kill (my target)
	SpeechSoundInfos(44)=(GroupName=ConfirmedKill,KeyName=AddOneToMyTally,SoundName="M_KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(45)=(GroupName=ConfirmedKill,KeyName=PrivateAllenDropsAnother,SoundName="M_KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(46)=(GroupName=ConfirmedKill,KeyName=OneMore,SoundName="M_KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(47)=(GroupName=ConfirmedKill,KeyName=AnotherOneDead,SoundName="M_KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(48)=(GroupName=ConfirmedKill,KeyName=YesYesThankMeLater,SoundName="M_KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	//SpeechSoundInfos(165)=(GroupName=ConfirmedKill,KeyName=GotHimRed,SoundName="M_KILLEDTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(49)=(GroupName=ConfirmedKill,KeyName=HesDownRed,SoundName="M_KILLEDTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(50)=(GroupName=ConfirmedKill,KeyName=IGotHim,SoundName="M_KILLEDTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Squad Killed
	SpeechSoundInfos(51)=(GroupName=SquadKilled,KeyName=TheyreAllDead,SoundName="M_UNITDEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// All Known Enemies Eliminated
	SpeechSoundInfos(52)=(GroupName=AllEnemiesDead,KeyName=KeepYourEyesPeeled,SoundName="M_ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(53)=(GroupName=AllEnemiesDead,KeyName=WeKilledThemAll,SoundName="M_ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(54)=(GroupName=AllEnemiesDead,KeyName=WasThatTheLastOne,SoundName="M_ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(55)=(GroupName=AllEnemiesDead,KeyName=WeKilledAllTheKrauts,SoundName="M_ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(56)=(GroupName=AllEnemiesDead,KeyName=NoMoreKrautsInTheArea,SoundName="M_ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Player Hurt
	SpeechSoundInfos(57)=(GroupName=PlayerWounded,KeyName=RedGetBack,SoundName="M_SEEPLAYERHURT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(58)=(GroupName=PlayerWounded,KeyName=RedWatchOutHurt,SoundName="M_SEEPLAYERHURT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Ally Down
	SpeechSoundInfos(59)=(GroupName=BuddyDown,KeyName=AhShitHesDown,SoundName="M_ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(60)=(GroupName=BuddyDown,KeyName=HesDownBuddy,SoundName="M_ALLYDOWN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Ally Hurt
	SpeechSoundInfos(61)=(GroupName=BuddyWounded,KeyName=WatchIt,SoundName="M_ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(62)=(GroupName=BuddyWounded,KeyName=HesHit,SoundName="M_ALLYHURT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Allied Tank Spotted
	SpeechSoundInfos(63)=(GroupName=SeeAlliedTank,KeyName=WeGotArmor,SoundName="M_SEEALLIEDTANK_1",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(64)=(GroupName=SeeAlliedTank,KeyName=ItsTheCavalry,SoundName="M_SEEALLIEDTANK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	
	// Allied Tank Killed
	SpeechSoundInfos(65)=(GroupName=AlliedTankKilled,KeyName=WeLostTank,SoundName="M_SEEALLIEDTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Allied Plane Spotted
	SpeechSoundInfos(66)=(GroupName=SeeAlliedPlane,KeyName=Aircops,SoundName="M_SEEALLIEDPLANE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(67)=(GroupName=SeeAlliedPlane,KeyName=P47s,SoundName="M_SEEALLIEDPLANE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Low Impact Wound
	SpeechSoundInfos(68)=(GroupName=Wounded,KeyName=ImHit1,SoundName="M_PAIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(69)=(GroupName=Wounded,KeyName=Argh,SoundName="M_PAIN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(70)=(GroupName=Wounded,KeyName=ShitImHit,SoundName="M_PAIN_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(71)=(GroupName=Wounded,KeyName=ImHit2,SoundName="M_PAIN_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(72)=(GroupName=Wounded,KeyName=FuckImHit,SoundName="M_PAIN_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(73)=(GroupName=Wounded,KeyName=ArghGoddammit,SoundName="M_PAIN_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(74)=(GroupName=Wounded,KeyName=NotTooBad,SoundName="M_PAIN_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	
	// Super Painful
	SpeechSoundInfos(75)=(GroupName=Death,KeyName=SomethingFierce,SoundName="M_SUPERPAIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(76)=(GroupName=Death,KeyName=HitWithHammer,SoundName="M_SUPERPAIN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(77)=(GroupName=Death,KeyName=Wounded3,SoundName="M_SUPERPAIN_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(78)=(GroupName=Death,KeyName=Wounded4,SoundName="M_SUPERPAIN_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Incoming Grenade
	SpeechSoundInfos(79)=(GroupName=IncomingGrenade,KeyName=Incoming,SoundName="M_INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(80)=(GroupName=IncomingGrenade,KeyName=Grenade,SoundName="M_INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(81)=(GroupName=IncomingGrenade,KeyName=GetDownGrenade,SoundName="M_INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(82)=(GroupName=IncomingGrenade,KeyName=OhShitGrenade,SoundName="M_INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Unusually Heavy Fire	
	SpeechSoundInfos(83)=(GroupName=HeavyFire,KeyName=GettingThick,SoundName="M_HEAVYFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(84)=(GroupName=HeavyFire,KeyName=RestOfWeek,SoundName="M_HEAVYFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(85)=(GroupName=HeavyFire,KeyName=LittleTooHot,SoundName="M_HEAVYFIRE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Distant Artillery
	SpeechSoundInfos(86)=(GroupName=DistantArtillery,KeyName=HopeTheyWatch,SoundName="M_SEEDISTANTARTILLERY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(87)=(GroupName=DistantArtillery,KeyName=Arty,SoundName="M_SEEDISTANTARTILLERY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Close Artillery
	SpeechSoundInfos(88)=(GroupName=CloseArtillery,KeyName=ThatWasClose,SoundName="M_SEECLOSEARTILLERY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(89)=(GroupName=CloseArtillery,KeyName=WatchOut,SoundName="M_SEECLOSEARTILLERY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Suppressed
	SpeechSoundInfos(90)=(GroupName=EnemySuppressed,KeyName=TheyreScrewed,SoundName="M_ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(91)=(GroupName=EnemySuppressed,KeyName=NaziPricks,SoundName="M_ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(92)=(GroupName=EnemySuppressed,KeyName=PressuresOnEm,SoundName="M_ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(93)=(GroupName=EnemySuppressed,KeyName=TheyreSuppressed,SoundName="M_ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(94)=(GroupName=EnemySuppressed,KeyName=TheyrePinnedRed,SoundName="M_ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Unsuppressed
	SpeechSoundInfos(95)=(GroupName=EnemyUnsuppressed,KeyName=OhShit,SoundName="M_ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(96)=(GroupName=EnemyUnsuppressed,KeyName=KeepShooting,SoundName="M_ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Flank The Enemy
	SpeechSoundInfos(97)=(GroupName=FlankTheEnemy,KeyName=LetsGoAroundEm,SoundName="M_FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(98)=(GroupName=FlankTheEnemy,KeyName=FlankEm_A,SoundName="M_FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(99)=(GroupName=FlankTheEnemy,KeyName=GetOnTheirFlank,SoundName="M_FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(100)=(GroupName=FlankTheEnemy,KeyName=FlankEm_B,SoundName="M_FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(101)=(GroupName=FlankTheEnemy,KeyName=HitEmFromTheSide,SoundName="M_FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Flanked By The Enemy
	SpeechSoundInfos(102)=(GroupName=Flanked,KeyName=ComingAround,SoundName="M_FLANKED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(103)=(GroupName=Flanked,KeyName=OtherSideFlanked,SoundName="M_FLANKED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(104)=(GroupName=Flanked,KeyName=WatchTheFlanks,SoundName="M_FLANKED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Near Miss
	//SpeechSoundInfos(103)=(GroupName=NearMiss,KeyName=SargeGetDown,SoundName="M_SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(105)=(GroupName=NearMiss,KeyName=RedGetDown,SoundName="M_SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Exposed To Fire
	SpeechSoundInfos(106)=(GroupName=ExposedToFire,KeyName=ShootingAtMe,SoundName="M_EXPOSEDTOFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(107)=(GroupName=ExposedToFire,KeyName=PlanB,SoundName="M_EXPOSEDTOFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	//SpeechSoundInfos(227)=(GroupName=ExposedToFire,KeyName=DidYouHearThat,SoundName="M_HEARDNOISE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(108)=(GroupName=ExposedToFire,KeyName=WhatWasThat,SoundName="M_HEARDNOISE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Moving
	SpeechSoundInfos(109)=(GroupName=Moving,KeyName=Moving,SoundName="M_MOVING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Random Commentary (when pawn has the upper hand)			
	SpeechSoundInfos(110)=(GroupName=CommentaryUpperHand,KeyName=WhensBreakfast,SoundName="M_COLORDIALOG_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(111)=(GroupName=CommentaryUpperHand,KeyName=SameOldShit,SoundName="M_COLORDIALOG_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(112)=(GroupName=CommentaryUpperHand,KeyName=EverMadeItDownTheRoad,SoundName="M_COLORDIALOG_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(113)=(GroupName=CommentaryUpperHand,KeyName=HowWasYourDay,SoundName="M_COLORDIALOG_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(114)=(GroupName=CommentaryLowerHand,KeyName=TheyNeverRest,SoundName="M_COLORDIALOG_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(115)=(GroupName=CommentaryLowerHand,KeyName=WayTooClose,SoundName="M_COLORDIALOG_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(116)=(GroupName=CommentaryLowerHand,KeyName=NowImPissed,SoundName="M_COLORDIALOG_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(117)=(GroupName=CommentaryLowerHand,KeyName=RottingCows,SoundName="M_COLORDIALOG_H",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Losing Allies Fast
	SpeechSoundInfos(118)=(GroupName=AlliesDying,KeyName=WereGettingMurderedHere,SoundName="M_EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(119)=(GroupName=AlliesDying,KeyName=EveryoneIsGoingDown,SoundName="M_EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Reloading	
	SpeechSoundInfos(120)=(GroupName=Reloading,KeyName=PlentyMore,SoundName="M_RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(121)=(GroupName=Reloading,KeyName=ImOutReloading,SoundName="M_RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(122)=(GroupName=Reloading,KeyName=NeverEnoughAmmo,SoundName="M_RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(123)=(GroupName=Reloading,KeyName=CoverMeReloading,SoundName="M_RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(124)=(GroupName=Reloading,KeyName=ImOutImOut,SoundName="M_RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(125)=(GroupName=Reloading,KeyName=ShitImOut,SoundName="M_RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// Getting Up To Fire
	SpeechSoundInfos(126)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(127)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="M_FIRING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(128)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_A,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(129)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_B,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Covering Fire (Used a while _after_ a target order has been given)
	SpeechSoundInfos(130)=(GroupName=CoveringFire,KeyName=CoveringFireA,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(131)=(GroupName=CoveringFire,KeyName=CoveringFireB,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(132)=(GroupName=CoveringFire,KeyName=CoveringFireC,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(133)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="M_THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(134)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="M_THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(135)=(GroupName=ThrowingGrenade,KeyName=WatchOutImThrowingAGrenade,SoundName="M_THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(136)=(GroupName=ThrowingGrenade,KeyName=CoverFireInTheHole,SoundName="M_THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Adjusting Position
	SpeechSoundInfos(137)=(GroupName=AdjustingPosition,KeyName=OnTheMoveCoverMe,SoundName="M_ADJUSTPOSITION_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Jumping
	SpeechSoundInfos(138)=(GroupName=Jumping,KeyName=Hmph,SoundName="M_JUMP_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Melee
	SpeechSoundInfos(139)=(GroupName=Melee,KeyName=Hurph,SoundName="M_MELEE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(140)=(GroupName=Melee,KeyName=Arough,SoundName="M_MELEE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	//SpeechSoundInfos(142)=(GroupName=Melee,KeyName=Haaargh,SoundName="M_MELEE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Post Melee
	SpeechSoundInfos(141)=(GroupName=PostMelee,KeyName=AintStreetSmart,SoundName="M_POSTMELEE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Obey Sergeant
	//SpeechSoundInfos(159)=(GroupName=OrderResponse,KeyName=OnItSarge,SoundName="M_OBEYSERGEANT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(142)=(GroupName=OrderResponse,KeyName=ImOnIt,SoundName="M_OBEYSERGEANT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Obey Fire Team Lead
	SpeechSoundInfos(143)=(GroupName=OrderResponse,KeyName=Wilco,SoundName="M_OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(144)=(GroupName=OrderResponse,KeyName=GotIt,SoundName="M_OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(145)=(GroupName=OrderResponse,KeyName=Roger,SoundName="M_OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Move Complete
	SpeechSoundInfos(146)=(GroupName=MoveComplete,KeyName=ImInPosition,SoundName="M_DONEMOVING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Fall-in Complete
	SpeechSoundInfos(147)=(GroupName=FallinComplete,KeyName=ImHereRed,SoundName="M_COMPLETEFALLIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Non-Combat Greetings
	SpeechSoundInfos(148)=(GroupName=NonCombatGreeting,KeyName=YeahWhat,SoundName="S_GREETING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(149)=(GroupName=NonCombatGreeting,KeyName=SomethingDoesntFeelRight,SoundName="S_GREETING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(150)=(GroupName=NonCombatGreeting,KeyName=SneakingUpOnMe,SoundName="S_GREETING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(151)=(GroupName=NonCombatGreeting,KeyName=NeedSomething,SoundName="S_GREETING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(152)=(GroupName=NonCombatGreeting,KeyName=Yeah,SoundName="S_GREETING_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Hangaround - after greeting, players doesn't leave
	SpeechSoundInfos(153)=(GroupName=HangAround,KeyName=SomethingOnMyFace,SoundName="S_HANGAROUND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(154)=(GroupName=HangAround,KeyName=SureYouDontNeedSomething,SoundName="S_HANGAROUND_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Non-Combat Dismissals
	SpeechSoundInfos(155)=(GroupName=NonCombatDismissal,KeyName=IllBeReady,SoundName="S_DISMISSAL_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(156)=(GroupName=NonCombatDismissal,KeyName=WaitingOnYou,SoundName="S_DISMISSAL_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(157)=(GroupName=NonCombatDismissal,KeyName=Okay,SoundName="S_DISMISSAL_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(158)=(GroupName=NonCombatDismissal,KeyName=TheSuspenseIsKillingMe,SoundName="S_DISMISSAL_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	
	// Level Specific Greetings
	SpeechSoundInfos(159)=(GroupName=D00_0230,KeyName=D00_0230_A,SoundName="S_GREETING_D00_230",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(160)=(GroupName=D00_0230,KeyName=D00_0230_B,SoundName="S_GREETING_D00_0230_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(161)=(GroupName=D00_0230,KeyName=D00_0230_C,SoundName="S_GREETING_D00_0230_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(162)=(GroupName=D00_0600,KeyName=D00_0600_A,SoundName="S_GREETING_D00_0600",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(163)=(GroupName=D00_0600,KeyName=D00_0600_B,SoundName="S_GREETING_D00_0600_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(164)=(GroupName=D00_0600,KeyName=D00_0600_C,SoundName="S_GREETING_D00_0600_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(182)=(GroupName=D00_1630,KeyName=D00_1630_A,SoundName="S_GREETING_D00_1630",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(165)=(GroupName=D00_1630,KeyName=D00_1630_B,SoundName="S_GREETING_D00_1630_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(166)=(GroupName=D00_1630,KeyName=D00_1630_C,SoundName="S_GREETING_D00_1630_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(167)=(GroupName=D01_1200,KeyName=D01_1200_A,SoundName="S_GREETING_D01_1200",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(168)=(GroupName=D01_1200,KeyName=D01_1200_B,SoundName="S_GREETING_D01_1200_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(169)=(GroupName=D01_1200,KeyName=D01_1200_C,SoundName="S_GREETING_D01_1200-C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(185)=(GroupName=D08_1000,KeyName=D08_1000_A,SoundName="S_GREETING_D08_1000",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(170)=(GroupName=D08_1000,KeyName=D08_1000_B,SoundName="S_GREETING_D08_1000_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(171)=(GroupName=D08_1000,KeyName=D08_1000_C,SoundName="S_GREETING_D08_1000_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(172)=(GroupName=D08_1030,KeyName=D08_1030_A,SoundName="S_GREETING_D08_1030",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(173)=(GroupName=D08_1030,KeyName=D08_1030_B,SoundName="S_GREETING_D08_1030_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(174)=(GroupName=D08_1030,KeyName=D08_1030_C,SoundName="S_GREETING_D08_1030_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(175)=(GroupName=D09_0800,KeyName=D09_0800_A,SoundName="S_GREETING_D09_0800",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(176)=(GroupName=D09_0800,KeyName=D09_0800_B,SoundName="S_GREETING_D09_0800_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(177)=(GroupName=D09_0800,KeyName=D09_0800_C,SoundName="S_GREETING_D09_0800_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(178)=(GroupName=D09_1500,KeyName=D09_1500_A,SoundName="S_GREETING_D09_1500",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(179)=(GroupName=D09_1500,KeyName=D09_1500_B,SoundName="S_GREETING_D09_1500_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(180)=(GroupName=D09_1500,KeyName=D09_1500_C,SoundName="S_GREETING_D09_1500_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(181)=(GroupName=D10_0500,KeyName=D10_0500_A,SoundName="S_GREETING_D10_0500",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(182)=(GroupName=D10_0500,KeyName=D10_0500_B,SoundName="S_GREETING_D10_0500_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(183)=(GroupName=D10_0500,KeyName=D10_0500_C,SoundName="S_GREETING_D10_0500_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(184)=(GroupName=D10_0800,KeyName=D10_0800_A,SoundName="S_GREETING_D10_0800",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(185)=(GroupName=D10_0800,KeyName=D10_0800_B,SoundName="S_GREETING_D10_0800_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(186)=(GroupName=D10_0800,KeyName=D10_0800_C,SoundName="S_GREETING_D10_0800_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Combat Use
	SpeechSoundInfos(187)=(GroupName=CombatUse,KeyName=What,SoundName="M_USECOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(188)=(GroupName=CombatUse,KeyName=NotRightNowRed,SoundName="M_USECOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Combat Use - Annoyed
	//SpeechSoundInfos(199)=(GroupName=Annoyed,KeyName=WereBeingShotAt,SoundName="M_ANNOYED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(200)=(GroupName=Annoyed,KeyName=StopIt,SoundName="M_ANNOYED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Need/Take Ammo
	SpeechSoundInfos(189)=(GroupName=NeedAmmo,KeyName=LookLowOnAmmo,SoundName="M_NEEDAMMO_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(190)=(GroupName=NeedAmmo,KeyName=IAlwaysRunOutToo,SoundName="M_NEEDAMMO_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(191)=(GroupName=NeedAmmo,KeyName=UhOhSomebodysLow,SoundName="M_NEEDAMMO_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Take Ammo
	SpeechSoundInfos(192)=(GroupName=TakeAmmo,KeyName=HereYouGo,SoundName="M_TAKEAMMO_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(193)=(GroupName=TakeAmmo,KeyName=ThatsAllIGot,SoundName="M_TAKEAMMO_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(194)=(GroupName=TakeAmmo,KeyName=GotThisOffBuddy,SoundName="M_TAKEAMMO_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Cant Reach Ordered Position
	SpeechSoundInfos(195)=(GroupName=CantReachPosition,KeyName=ICantGetThere,SoundName="M_CANTREACH_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(196)=(GroupName=CantReachPosition,KeyName=NoWayImGoingThere,SoundName="M_CANTREACH_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(195)=(GroupName=CantReachPosition,KeyName=NoWayRed,SoundName="M_CANTREACH_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Can't Hit Assigned Target	
	SpeechSoundInfos(197)=(GroupName=CantHitTarget,KeyName=ICantHitHim,SoundName="M_CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(197)=(GroupName=CantHitTarget,KeyName=ICantShootThereRed,SoundName="M_CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(198)=(GroupName=CantHitTarget,KeyName=TheresNoWayRed,SoundName="M_CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Can't Assault Assigned Target
	SpeechSoundInfos(198)=(GroupName=CantAssaultTarget,KeyName=CantReachThat,SoundName="M_CANTASSAULTTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(199)=(GroupName=CantAssaultTarget,KeyName=NotAssaultingThat,SoundName="M_CANTASSAULTTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(201)=(GroupName=CantAssaultTarget,KeyName=SorryRed,SoundName="M_CANTASSAULTTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Cant Damage Tank With Targeted Team
	SpeechSoundInfos(200)=(GroupName=CantDamageTank,KeyName=NotAttackingThat,SoundName="M_CANTKILL_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Bombs
	SpeechSoundInfos(201)=(GroupName=Bombs,KeyName=BakerGetOuttaTheWay,SoundName="M_BOMBS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Retreat
	SpeechSoundInfos(202)=(GroupName=Retreat,KeyName=LetsGetOutOfHere,SoundName="M_RETREAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(203)=(GroupName=Retreat,KeyName=ThisIsntGood,SoundName="M_RETREAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Retreat
	SpeechSoundInfos(204)=(GroupName=EnemyRetreat,KeyName=GotEmOnTheRun,SoundName="M_ENEMYRETREAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(205)=(GroupName=EnemyRetreat,KeyName=TheyreRetreating,SoundName="M_ENEMYRETREAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(206)=(GroupName=EnemyRetreat,KeyName=ShootemInTheBack,SoundName="M_ENEMYRETREAT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Counter Attack
	SpeechSoundInfos(207)=(GroupName=CounterAttack,KeyName=TheyreCominIn,SoundName="M_COUNTERATTACK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(208)=(GroupName=CounterAttack,KeyName=CounterAttack,SoundName="M_COUNTERATTACK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Ally In Line Of Fire
	SpeechSoundInfos(209)=(GroupName=OuttaTheWay,KeyName=OutOfTheFuckingWay,SoundName="M_INMYLINEOFFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(210)=(GroupName=OuttaTheWay,KeyName=InLineOfFire,SoundName="M_INMYLINEOFFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(211)=(GroupName=OuttaTheWay,KeyName=OutOfTheWay,SoundName="M_INMYLINEOFFIRE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Player In The Way
	SpeechSoundInfos(212)=(GroupName=OuttaTheWay,KeyName=RedGetOuttaTheWay,SoundName="M_PLAYERINTHEWAY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(213)=(GroupName=OuttaTheWay,KeyName=RedWatchOut,SoundName="M_PLAYERINTHEWAY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Horror
	SpeechSoundInfos(214)=(GroupName=Horror,KeyName=RedHorror,SoundName="M_HORROR_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Move
	SpeechSoundInfos(215)=(GroupName=OrderMove,KeyName=LetsMove,SoundName="M_MOVE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(216)=(GroupName=OrderMove,KeyName=DoubleTime,SoundName="M_MOVE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(227)=(GroupName=OrderMove,KeyName=YouHeardHim,SoundName="M_MOVE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(228)=(GroupName=OrderMove,KeyName=LetsGo,SoundName="M_MOVE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(217)=(GroupName=OrderMove,KeyName=GoFellas,SoundName="M_MOVE_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(218)=(GroupName=OrderMove,KeyName=GetMoving,SoundName="M_MOVE_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Attack
	SpeechSoundInfos(219)=(GroupName=OrderAttack,KeyName=Fire,SoundName="M_ATTACK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(220)=(GroupName=OrderAttack,KeyName=FireOnThat,SoundName="M_ATTACK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(221)=(GroupName=OrderAttack,KeyName=PourItOnThere,SoundName="M_ATTACK_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(222)=(GroupName=OrderAttack,KeyName=TakeDownKrauts,SoundName="M_ATTACK_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(223)=(GroupName=OrderAttack,KeyName=FireNow,SoundName="M_ATTACK_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Attack Artillery
	SpeechSoundInfos(224)=(GroupName=OrderAttackArtillery,KeyName=TakeOutGun,SoundName="M_ATTACKGUN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Attack MG42
	SpeechSoundInfos(225)=(GroupName=OrderAttackMG42,KeyName=FireOnMG,SoundName="M_ATTACKMG_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Attack Tank
	SpeechSoundInfos(226)=(GroupName=OrderAttackTank,KeyName=FireOnTank,SoundName="M_ATTACKTANK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Assault
	SpeechSoundInfos(227)=(GroupName=OrderAssault,KeyName=MoveOnPosition,SoundName="M_ASSAULT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(228)=(GroupName=OrderAssault,KeyName=LetsTakeItOut,SoundName="M_ASSAULT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(229)=(GroupName=OrderAssault,KeyName=OrderAssault,SoundName="M_ASSAULT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Assault Artillery
	SpeechSoundInfos(230)=(GroupName=OrderAssaultArtillery,KeyName=TakeOutThatGun,SoundName="M_ASSAULTGUN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Assault MG42
	SpeechSoundInfos(231)=(GroupName=OrderAssaultMG42,KeyName=AssaultMG,SoundName="M_ASSAULTMG_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - Assault Tank
	SpeechSoundInfos(232)=(GroupName=OrderAssaultTank,KeyName=PushOnTank,SoundName="M_ASSAULTTANK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Order Response - FallIn
	SpeechSoundInfos(233)=(GroupName=OrderFallIn,KeyName=YouHeardHimFallIn,SoundName="M_MOVE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(234)=(GroupName=OrderFallIn,KeyName=LetsGoFallIn,SoundName="M_MOVE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Allies' Names
	SpeechSoundInfos(235)=(GroupName=Red,KeyName=Red,SoundName="M_RED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(236)=(GroupName=Mac,KeyName=Mac,SoundName="M_MAC_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(237)=(GroupName=Leggett,KeyName=Leggett,SoundName="M_LEGGETT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(238)=(GroupName=Hartsock,KeyName=Hartsock,SoundName="M_HARTSOCK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(239)=(GroupName=Corrion,KeyName=Corrion,SoundName="M_CORRION_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(240)=(GroupName=Allen,KeyName=Allen,SoundName="M_ALLEN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(241)=(GroupName=Garnett,KeyName=Garnett,SoundName="M_GARNETT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(242)=(GroupName=Courtland,KeyName=Courtland,SoundName="M_COURTLAND_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(243)=(GroupName=Obrieski,KeyName=Obrieski,SoundName="M_OBRIESKI_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(244)=(GroupName=Desola,KeyName=Desola,SoundName="M_DESOLA_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(245)=(GroupName=McCreary,KeyName=McCreary,SoundName="M_MCCREARY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(246)=(GroupName=Zanovich,KeyName=Zanovich,SoundName="M_ZANOVICH_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(247)=(GroupName=Muzza,KeyName=Muzza,SoundName="M_MUZZA_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	//SpeechSoundInfos(238)=(GroupName=Paddock,KeyName=Paddock,SoundName="M_PADDOCK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(248)=(GroupName=Friar,KeyName=Friar,SoundName="M_FRIAR_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(249)=(GroupName=Marsh,KeyName=Marsh,SoundName="M_MARSH_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(250)=(GroupName=Campbell,KeyName=Campbell,SoundName="M_CAMPBELL_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(251)=(GroupName=Paige,KeyName=Paige,SoundName="M_PAIGE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(252)=(GroupName=McConnel,KeyName=McConnel,SoundName="M_MCCONNEL_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
}

