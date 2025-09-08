class VoiceTypeObrieski extends VoiceType;

defaultproperties
{
	PackageName="BD_OBRIESKI"

	PlayerSayingMyNameString="BD_HARTSOCK.L_OBRIESKI_A"
	Player2SayingMyNameString="BD_BAKER.L_OBRIESKI_A"

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");	

	// Enemy Sighted	
	SpeechSoundInfos(1)=(GroupName=EnemySighted,KeyName=Germans_A,SoundName="D_OBRIESKI.SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=EnemySighted,KeyName=Germans_B,SoundName="D_OBRIESKI.SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(3)=(GroupName=EnemySighted,KeyName=Krauts,SoundName="D_OBRIESKI.SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(4)=(GroupName=EnemySighted,KeyName=ISeeOne,SoundName="D_OBRIESKI.SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=TheyAreHere,SoundName="D_OBRIESKI.SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(6)=(GroupName=EnemySighted,KeyName=Fire_A,SoundName="D_OBRIESKI.SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(7)=(GroupName=EnemySighted,KeyName=TheyreHere,SoundName="D_OBRIESKI.SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500)

	// More Enemies Sighted
	SpeechSoundInfos(8)=(GroupName=MoreEnemySighted,KeyName=MoreOfEm,SoundName="D_OBRIESKI.SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(9)=(GroupName=MoreEnemySighted,KeyName=AnotherOne,SoundName="D_OBRIESKI.SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)    
	SpeechSoundInfos(10)=(GroupName=MoreEnemySighted,KeyName=MoreComing,SoundName="D_OBRIESKI.SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(11)=(GroupName=MoreEnemySighted,KeyName=ISeeAnotherOne,SoundName="D_OBRIESKI.SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500)

	// MG Sighted  
	SpeechSoundInfos(12)=(GroupName=MGSighted,KeyName=MachineGun_A,SoundName="D_OBRIESKI.SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(13)=(GroupName=MGSighted,KeyName=MachineGun_B,SoundName="D_OBRIESKI.SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(14)=(GroupName=MGSighted,KeyName=MG,SoundName="D_OBRIESKI.SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// AT Sighted
	SpeechSoundInfos(15)=(GroupName=ATSighted,KeyName=BigGun,SoundName="D_OBRIESKI.SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(16)=(GroupName=ATSighted,KeyName=AntiTankWeapon,SoundName="D_OBRIESKI.SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Tank Sighted
	SpeechSoundInfos(17)=(GroupName=TankSighted,KeyName=Panzers_A,SoundName="D_OBRIESKI.SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(18)=(GroupName=TankSighted,KeyName=Panzers_B,SoundName="D_OBRIESKI.SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(19)=(GroupName=TankSighted,KeyName=Panzers_C,SoundName="D_OBRIESKI.SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(20)=(GroupName=TankSighted,KeyName=Tank_A,SoundName="D_OBRIESKI.SEEENEMYTANK_D",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(21)=(GroupName=TankSighted,KeyName=Tank_B,SoundName="D_OBRIESKI.SEEENEMYTANK_E",Volume=1.0,Pitch=1.0,Radius=500)  

	// Mortar Sighted
	SpeechSoundInfos(22)=(GroupName=MortarSighted,KeyName=MortarTeam,SoundName="D_OBRIESKI.SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(23)=(GroupName=MortarSighted,KeyName=MortarTeamSpotted,SoundName="D_OBRIESKI.SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Panzerfaust / Bazooka Sighted
	SpeechSoundInfos(24)=(GroupName=RocketLauncherSighted,KeyName=Panzerfaust,SoundName="D_OBRIESKI.SEEPANZERFAUST_A",Volume=1.0,Pitch=1.0,Radius=500)  

	// All Known Enemies Eliminated
	SpeechSoundInfos(25)=(GroupName=AllEnemiesDead,KeyName=TheyreAllDead,SoundName="D_OBRIESKI.ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(26)=(GroupName=AllEnemiesDead,KeyName=WeveKilledThemAll_A,SoundName="D_OBRIESKI.ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(27)=(GroupName=AllEnemiesDead,KeyName=TheKrautsAreAllDead,SoundName="D_OBRIESKI.ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(28)=(GroupName=AllEnemiesDead,KeyName=WeveKilledThemAll_B,SoundName="D_OBRIESKI.ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(29)=(GroupName=AllEnemiesDead,KeyName=TheyreAllDead,SoundName="D_OBRIESKI.ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Confirmed Kill (my target)	
	SpeechSoundInfos(30)=(GroupName=ConfirmedKill,KeyName=IKilledHim,SoundName="D_OBRIESKI.KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(31)=(GroupName=ConfirmedKill,KeyName=IKilledOne,SoundName="D_OBRIESKI.KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(32)=(GroupName=ConfirmedKill,KeyName=IShotHim,SoundName="D_OBRIESKI.KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(33)=(GroupName=ConfirmedKill,KeyName=IShotHimDead,SoundName="D_OBRIESKI.KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Killed (not my target)	
	SpeechSoundInfos(34)=(GroupName=EnemyKilled,KeyName=NiceShot,SoundName="D_OBRIESKI.SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(35)=(GroupName=EnemyKilled,KeyName=GoodShooting,SoundName="D_OBRIESKI.SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Tank Killed
	SpeechSoundInfos(36)=(GroupName=EnemyTankKilled,KeyName=KilledIt,SoundName="D_OBRIESKI.SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Machine-Gunner Killed
	SpeechSoundInfos(37)=(GroupName=EnemyMGGunnerKilled,KeyName=TheGunIsDead,SoundName="D_OBRIESKI.SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=EnemyMGGunnerKilled,KeyName=MachineGunnerIsDead,SoundName="D_OBRIESKI.SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(39)=(GroupName=EnemyMGGunnerKilled,KeyName=TheGunsDown,SoundName="D_OBRIESKI.SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Rocket Launcher Killed
	SpeechSoundInfos(40)=(GroupName=EnemyRocketLauncherKilled,KeyName=HesDead,SoundName="D_OBRIESKI.SEEPANZERFAUSTKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Can't Hit Assigned Target
	SpeechSoundInfos(41)=(GroupName=CantHitTarget,KeyName=ICantSeeTheTarget,SoundName="D_OBRIESKI.CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(42)=(GroupName=CantHitTarget,KeyName=ICantShootThere,SoundName="D_OBRIESKI.CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(43)=(GroupName=CantHitTarget,KeyName=ICantShootWhereICantSee,SoundName="D_OBRIESKI.CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Hurt
	SpeechSoundInfos(44)=(GroupName=BuddyWounded,KeyName=WatchIt,SoundName="D_OBRIESKI.ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Losing Allies Fast
	SpeechSoundInfos(45)=(GroupName=LosingAllies,KeyName=TheyAreMurderingUs,SoundName="D_OBRIESKI.EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=LosingAllies,KeyName=WereGettingKilled,SoundName="D_OBRIESKI.EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Warn Player to Get Down
	SpeechSoundInfos(47)=(GroupName=WarnPlayerGetDown,KeyName=BakerGetDown,SoundName="D_OBRIESKI.SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=WarnPlayerGetDown,KeyName=WatchItBaker,SoundName="D_OBRIESKI.SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Hurt
	SpeechSoundInfos(49)=(GroupName=PlayerWounded,KeyName=BakerGetDown,SoundName="D_OBRIESKI.SEEPLAYERHURT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=PlayerWounded,KeyName=BakerWatchOut,SoundName="D_OBRIESKI.SEEPLAYERHURT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Wounded
	SpeechSoundInfos(51)=(GroupName=Wounded,KeyName=ImHit,SoundName="D_OBRIESKI.PAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=Wounded,KeyName=Argh_A,SoundName="D_OBRIESKI.PAIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(53)=(GroupName=Wounded,KeyName=Argh_B,SoundName="D_OBRIESKI.PAIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(54)=(GroupName=Wounded,KeyName=ArghImHit,SoundName="D_OBRIESKI.PAIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(55)=(GroupName=Wounded,KeyName=ArghShit,SoundName="D_OBRIESKI.PAIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(56)=(GroupName=Wounded,KeyName=ArghKrautsGotMe,SoundName="D_OBRIESKI.PAIN_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(57)=(GroupName=Wounded,KeyName=ArghIveBeenShot,SoundName="D_OBRIESKI.PAIN_G",Volume=1.0,Pitch=1.0,Radius=500)

	// Incoming Grenade
	SpeechSoundInfos(58)=(GroupName=IncomingGrenade,KeyName=Grenade_A,SoundName="D_OBRIESKI.INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(59)=(GroupName=IncomingGrenade,KeyName=Grenade_B,SoundName="D_OBRIESKI.INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(60)=(GroupName=IncomingGrenade,KeyName=Grenade_C,SoundName="D_OBRIESKI.INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(61)=(GroupName=IncomingGrenade,KeyName=GetDown_A,SoundName="D_OBRIESKI.INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(62)=(GroupName=IncomingGrenade,KeyName=GetDown_B,SoundName="D_OBRIESKI.INCOMINGGRENADE_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(63)=(GroupName=ThrowingGrenade,KeyName=Grenade_D,SoundName="D_OBRIESKI.THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(64)=(GroupName=ThrowingGrenade,KeyName=Grenade_E,SoundName="D_OBRIESKI.THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(65)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="D_OBRIESKI.THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(66)=(GroupName=ThrowingGrenade,KeyName=Grenade_F,SoundName="D_OBRIESKI.THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Reloading
	SpeechSoundInfos(67)=(GroupName=Reloading,KeyName=ImEmpty,SoundName="D_OBRIESKI.RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(68)=(GroupName=Reloading,KeyName=Reloading,SoundName="D_OBRIESKI.RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(69)=(GroupName=Reloading,KeyName=CoverMeReloading,SoundName="D_OBRIESKI.RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(70)=(GroupName=Reloading,KeyName=INeedMoreAmmunition,SoundName="D_OBRIESKI.RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(71)=(GroupName=Reloading,KeyName=ImOutReloading,SoundName="D_OBRIESKI.RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(72)=(GroupName=Reloading,KeyName=Empty,SoundName="D_OBRIESKI.RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Assault Order
	// TBD

	// Obey Generic Order (Follower)
	SpeechSoundInfos(73)=(GroupName=OrderResponse,KeyName=Understood,SoundName="D_OBRIESKI.OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(74)=(GroupName=OrderResponse,KeyName=IllDoIt,SoundName="D_OBRIESKI.OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(75)=(GroupName=OrderResponse,KeyName=Yes,SoundName="D_OBRIESKI.OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// Obey Target Order (Follower)
	SpeechSoundInfos(76)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="D_OBRIESKI.FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(77)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="D_OBRIESKI.FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(78)=(GroupName=TargetOrderResponse,KeyName=CoverFire,SoundName="D_OBRIESKI.FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)  

	// Covering Fire
	SpeechSoundInfos(79)=(GroupName=CoveringFire,KeyName=Shooting,SoundName="D_OBRIESKI.SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(80)=(GroupName=CoveringFire,KeyName=CoveringFire,SoundName="D_OBRIESKI.SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(81)=(GroupName=CoveringFire,KeyName=TasteThis,SoundName="D_OBRIESKI.SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(82)=(GroupName=CoveringFire,KeyName=CoveringFire,SoundName="D_OBRIESKI.SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(83)=(GroupName=CoveringFire,KeyName=Suppressing,SoundName="D_OBRIESKI.SUPPRESSINGENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Suppressed
	SpeechSoundInfos(84)=(GroupName=EnemySuppressed,KeyName=TheKrautsArePinned,SoundName="D_OBRIESKI.ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(85)=(GroupName=EnemySuppressed,KeyName=WeHaveEm,SoundName="D_OBRIESKI.ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(86)=(GroupName=EnemySuppressed,KeyName=TheyreAfraid,SoundName="D_OBRIESKI.ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(87)=(GroupName=EnemySuppressed,KeyName=WeHaveEmCovered,SoundName="D_OBRIESKI.ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(88)=(GroupName=EnemySuppressed,KeyName=WereCovering,SoundName="D_OBRIESKI.ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(89)=(GroupName=EnemyUnsuppressed,KeyName=IncomingFire,SoundName="D_OBRIESKI.ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(90)=(GroupName=EnemyUnsuppressed,KeyName=TheyAttack,SoundName="D_OBRIESKI.ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Should Flank
	SpeechSoundInfos(91)=(GroupName=ShouldFlank,KeyName=GetTheirFlank,SoundName="D_OBRIESKI.FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(92)=(GroupName=ShouldFlank,KeyName=MoveToTheFlank,SoundName="D_OBRIESKI.FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(93)=(GroupName=ShouldFlank,KeyName=FlankEm_B,SoundName="D_OBRIESKI.FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(94)=(GroupName=ShouldFlank,KeyName=GoToTheFlank,SoundName="D_OBRIESKI.FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the upper hand)
	SpeechSoundInfos(95)=(GroupName=CommentaryUpperHand,KeyName=DontMessWithMe,SoundName="D_OBRIESKI.COLORDIALOG_E",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(96)=(GroupName=CommentaryUpperHand,KeyName=ThisIsWhatWereHereFor,SoundName="D_OBRIESKI.COLORDIALOG_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the lower hand)
	SpeechSoundInfos(97)=(GroupName=CommentaryLowerHand,KeyName=TheyCantKillMe,SoundName="D_OBRIESKI.COLORDIALOG_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(98)=(GroupName=CommentaryLowerHand,KeyName=IAintDyingHere,SoundName="D_OBRIESKI.COLORDIALOG_D",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(99)=(GroupName=CommentaryLowerHand,KeyName=IDontScareThatEasy,SoundName="D_OBRIESKI.COLORDIALOG_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(100)=(GroupName=CommentaryLowerHand,KeyName=HereWeGoAgain,SoundName="D_OBRIESKI.COLORDIALOG_H",Volume=1.0,Pitch=1.0,Radius=500)	

	// Outta the Way, Baker!
	SpeechSoundInfos(101)=(GroupName=OuttaTheWay,KeyName=BakerCanYouMoveOuttaTheWay,SoundName="D_OBRIESKI.PLAYERINTHEWAY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(102)=(GroupName=OuttaTheWay,KeyName=BakerINeedYouToMove,SoundName="D_OBRIESKI.PLAYERINTHEWAY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Greetings
	SpeechSoundInfos(103)=(GroupName=NonCombatGreeting,KeyName=StockedUpOnAmmo,SoundName="D_OBRIESKI.USENONCOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(104)=(GroupName=NonCombatGreeting,KeyName=ImReadyToKillSomeKrauts,SoundName="D_OBRIESKI.USENONCOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(105)=(GroupName=NonCombatGreeting,KeyName=SomethingDoesntFeelRight,SoundName="D_OBRIESKI.greeting_b",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(106)=(GroupName=NonCombatGreeting,KeyName=YouHaveAThingForSneaking,SoundName="D_OBRIESKI.greeting_c",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(107)=(GroupName=NonCombatGreeting,KeyName=WereWastingLightHere,SoundName="D_OBRIESKI.USENONCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)
	
	

	// Non-Combat Use
	SpeechSoundInfos(108)=(GroupName=NonCombatUse,KeyName=Yeah,SoundName="D_OBRIESKI.greeting_e",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(109)=(GroupName=NonCombatUse,KeyName=NeedSomething,SoundName="D_OBRIESKI.greeting_d",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(110)=(GroupName=NonCombatUse,KeyName=YeahWhat,SoundName="D_OBRIESKI.greeting_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(111)=(GroupName=NonCombatUse,KeyName=WereWastingLightHere,SoundName="D_OBRIESKI.USENONCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)	

	// Non-Combat Dismissals	
	SpeechSoundInfos(112)=(GroupName=NonCombatDismissal,KeyName=Okay,SoundName="D_OBRIESKI.dismissal_c",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(113)=(GroupName=NonCombatDismissal,KeyName=WaitingOnYou,SoundName="D_OBRIESKI.dismissal_b",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(114)=(GroupName=NonCombatDismissal,KeyName=IllBeReady,SoundName="D_OBRIESKI.dismissal_a",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(115)=(GroupName=NonCombatDismissal,KeyName=TheSuspenseIsKillingMe,SoundName="D_OBRIESKI.dismissal_d",Volume=1.0,Pitch=1.0,Radius=500)

	// Combat Use
	SpeechSoundInfos(116)=(GroupName=CombatUse,KeyName=What,SoundName="D_OBRIESKI.USECOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(117)=(GroupName=CombatUse,KeyName=BakerPointYourGunThatWay,SoundName="D_OBRIESKI.USECOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(118)=(GroupName=CombatUse,KeyName=JesusWhat,SoundName="D_OBRIESKI.USECOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Allies' Names
	SpeechSoundInfos(119)=(GroupName=Allen,KeyName=Allen,SoundName="D_OBRIESKI.ALLEN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(120)=(GroupName=Baker,KeyName=Baker,SoundName="D_OBRIESKI.BAKER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(121)=(GroupName=Corrion,KeyName=Corrion,SoundName="D_OBRIESKI.CORRION_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(122)=(GroupName=Courtland,KeyName=Courtland,SoundName="D_OBRIESKI.COURTLAND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(123)=(GroupName=Desola,KeyName=Desola,SoundName="D_OBRIESKI.DESOLA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(124)=(GroupName=Garnett,KeyName=Garnett,SoundName="D_OBRIESKI.GARNETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(125)=(GroupName=Hartsock,KeyName=Hartsock,SoundName="D_OBRIESKI.RED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(126)=(GroupName=Leggett,KeyName=Leggett,SoundName="D_OBRIESKI.LEGGETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(127)=(GroupName=Mac,KeyName=Mac,SoundName="D_OBRIESKI.MAC_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(128)=(GroupName=McCreary,KeyName=McCreary,SoundName="D_OBRIESKI.MCCREARY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(129)=(GroupName=Muzza,KeyName=Muzza,SoundName="D_OBRIESKI.MUZZA_A",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(72)=(GroupName=Obrieski,KeyName=Obrieski,SoundName="D_OBRIESKI.obrieski",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(130)=(GroupName=Risner,KeyName=Risner,SoundName="D_OBRIESKI.RISNER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(131)=(GroupName=Zanovich,KeyName=Zanovich,SoundName="D_OBRIESKI.ZANOVICH_A",Volume=1.0,Pitch=1.0,Radius=500)
}