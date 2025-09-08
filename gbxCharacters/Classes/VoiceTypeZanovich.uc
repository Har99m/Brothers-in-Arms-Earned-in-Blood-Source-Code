class VoiceTypeZanovich extends VoiceType;

defaultproperties
{
	PackageName="BD_ZANOVICH"

	PlayerSayingMyNameString="BD_HARTSOCK.M_zanovich_A"
	Player2SayingMyNameString="BD_BAKER.M_zanovich_A"

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");	

	// Enemy Sighted
	SpeechSoundInfos(1)=(GroupName=EnemySighted,KeyName=Contact_A,SoundName="D_ZANOVICH.SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=EnemySighted,KeyName=Targets_A,SoundName="D_ZANOVICH.SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(3)=(GroupName=EnemySighted,KeyName=Contact_B,SoundName="D_ZANOVICH.SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(4)=(GroupName=EnemySighted,KeyName=Targets_B,SoundName="D_ZANOVICH.SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=ShootEmUp,SoundName="D_ZANOVICH.SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(6)=(GroupName=EnemySighted,KeyName=Engage,SoundName="D_ZANOVICH.SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500)

	// More Enemies Sighted
	SpeechSoundInfos(7)=(GroupName=MoreEnemySighted,KeyName=MoreTargets,SoundName="D_ZANOVICH.SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(8)=(GroupName=MoreEnemySighted,KeyName=NewContact_A,SoundName="D_ZANOVICH.SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)    
	SpeechSoundInfos(9)=(GroupName=MoreEnemySighted,KeyName=AnotherOne,SoundName="D_ZANOVICH.SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(10)=(GroupName=MoreEnemySighted,KeyName=NewContact_B,SoundName="D_ZANOVICH.SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500)

	// MG Sighted  
	SpeechSoundInfos(11)=(GroupName=MGSighted,KeyName=MachineGun,SoundName="D_ZANOVICH.SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(12)=(GroupName=MGSighted,KeyName=MG42_,SoundName="D_ZANOVICH.SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(13)=(GroupName=MGSighted,KeyName=MG,SoundName="D_ZANOVICH.SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// AT Sighted
	SpeechSoundInfos(14)=(GroupName=ATSighted,KeyName=AT,SoundName="D_ZANOVICH.SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(15)=(GroupName=ATSighted,KeyName=ATGun,SoundName="D_ZANOVICH.SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Tank Sighted
	SpeechSoundInfos(16)=(GroupName=TankSighted,KeyName=Panzers_A,SoundName="D_ZANOVICH.SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(17)=(GroupName=TankSighted,KeyName=Panzers_B,SoundName="D_ZANOVICH.SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(18)=(GroupName=TankSighted,KeyName=Armor_A,SoundName="D_ZANOVICH.SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(19)=(GroupName=TankSighted,KeyName=Armor_B,SoundName="D_ZANOVICH.SEEENEMYTANK_D",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(20)=(GroupName=TankSighted,KeyName=Tank,SoundName="D_ZANOVICH.SEEENEMYTANK_E",Volume=1.0,Pitch=1.0,Radius=500)  

	// Mortar Sighted
	SpeechSoundInfos(21)=(GroupName=MortarSighted,KeyName=MortarTeam,SoundName="D_ZANOVICH.SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(22)=(GroupName=MortarSighted,KeyName=Mortars,SoundName="D_ZANOVICH.SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500)	

	// Panzerfaust / Bazooka Sighted
	SpeechSoundInfos(23)=(GroupName=RocketLauncherSighted,KeyName=Panzerfaust,SoundName="D_ZANOVICH.SEEPANZERFAUST_A",Volume=1.0,Pitch=1.0,Radius=500)  

	// All Known Enemies Eliminated
	SpeechSoundInfos(24)=(GroupName=AllEnemiesDead,KeyName=NoMoreTargets,SoundName="D_ZANOVICH.ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(25)=(GroupName=AllEnemiesDead,KeyName=ContactsEliminated,SoundName="D_ZANOVICH.ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(26)=(GroupName=AllEnemiesDead,KeyName=TargetsEliminated,SoundName="D_ZANOVICH.ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(27)=(GroupName=AllEnemiesDead,KeyName=IThinkWeGotEmAll,SoundName="D_ZANOVICH.ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(28)=(GroupName=AllEnemiesDead,KeyName=ThatsAllOfEm,SoundName="D_ZANOVICH.ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Confirmed Kill (my target)	
	SpeechSoundInfos(29)=(GroupName=ConfirmedKill,KeyName=ScratchOne,SoundName="D_ZANOVICH.KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(30)=(GroupName=ConfirmedKill,KeyName=AnotherKill,SoundName="D_ZANOVICH.KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(31)=(GroupName=ConfirmedKill,KeyName=Bam,SoundName="D_ZANOVICH.KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(32)=(GroupName=ConfirmedKill,KeyName=GotHim_A,SoundName="D_ZANOVICH.KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(33)=(GroupName=ConfirmedKill,KeyName=GotHim_B,SoundName="D_ZANOVICH.KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Killed (not my target)	
	SpeechSoundInfos(34)=(GroupName=EnemyKilled,KeyName=HesDown,SoundName="D_ZANOVICH.SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(35)=(GroupName=EnemyKilled,KeyName=AnotherDown,SoundName="D_ZANOVICH.SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Tank Killed
	SpeechSoundInfos(36)=(GroupName=EnemyTankKilled,KeyName=DeadPanzer,SoundName="D_ZANOVICH.SEEENEMYTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(37)=(GroupName=EnemyTankKilled,KeyName=NiceKill,SoundName="D_ZANOVICH.SEEENEMYTANKKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=EnemyTankKilled,KeyName=ThatGotIt,SoundName="D_ZANOVICH.SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Machine-Gunner Killed
	SpeechSoundInfos(39)=(GroupName=EnemyMGGunnerKilled,KeyName=HesDead,SoundName="D_ZANOVICH.SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(40)=(GroupName=EnemyMGGunnerKilled,KeyName=MGDown,SoundName="D_ZANOVICH.SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(41)=(GroupName=EnemyMGGunnerKilled,KeyName=KilledPosition,SoundName="D_ZANOVICH.SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Rocket Launcher Killed
	SpeechSoundInfos(42)=(GroupName=EnemyRocketLauncherKilled,KeyName=HesDead,SoundName="D_ZANOVICH.SEEPANZERFAUSTKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Can't Hit Assigned Target
	SpeechSoundInfos(43)=(GroupName=CantHitTarget,KeyName=ICantEvenSeeIt,SoundName="D_ZANOVICH.CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(44)=(GroupName=CantHitTarget,KeyName=ICantShootIt,SoundName="D_ZANOVICH.CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(45)=(GroupName=CantHitTarget,KeyName=ICantShootWhatICantSee,SoundName="D_ZANOVICH.CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Hurt
	SpeechSoundInfos(46)=(GroupName=BuddyWounded,KeyName=WatchIt,SoundName="D_ZANOVICH.ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Losing Allies Fast
	SpeechSoundInfos(47)=(GroupName=LosingAllies,KeyName=EveryonesHit,SoundName="D_ZANOVICH.EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=LosingAllies,KeyName=WereLosingMen,SoundName="D_ZANOVICH.EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Warn Player to Get Down
	SpeechSoundInfos(49)=(GroupName=WarnPlayerGetDown,KeyName=SargeGetDown,SoundName="D_ZANOVICH.SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=WarnPlayerGetDown,KeyName=WatchItSarge,SoundName="D_ZANOVICH.SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Hurt
	SpeechSoundInfos(51)=(GroupName=PlayerWounded,KeyName=BakerGetDown,SoundName="D_ZANOVICH.SEEPLAYERHURT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=PlayerWounded,KeyName=BakerWatchOut,SoundName="D_ZANOVICH.SEEPLAYERHURT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Down
	SpeechSoundInfos(53)=(GroupName=BuddyDown,KeyName=HesHitHesDown,SoundName="D_ZANOVICH.ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Wounded
	SpeechSoundInfos(54)=(GroupName=Wounded,KeyName=ArghImHit,SoundName="D_ZANOVICH.PAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(55)=(GroupName=Wounded,KeyName=Argh_A,SoundName="D_ZANOVICH.PAIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(56)=(GroupName=Wounded,KeyName=Argh_B,SoundName="D_ZANOVICH.PAIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(57)=(GroupName=Wounded,KeyName=ImHit_B,SoundName="D_ZANOVICH.PAIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(58)=(GroupName=Wounded,KeyName=ArghFuck,SoundName="D_ZANOVICH.PAIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(59)=(GroupName=Wounded,KeyName=TheyGotMe,SoundName="D_ZANOVICH.PAIN_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(60)=(GroupName=Wounded,KeyName=SomethingHitMe,SoundName="D_ZANOVICH.PAIN_G",Volume=1.0,Pitch=1.0,Radius=500)

	// Incoming Grenade
	SpeechSoundInfos(61)=(GroupName=IncomingGrenade,KeyName=FireInTheHole,SoundName="D_ZANOVICH.INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(62)=(GroupName=IncomingGrenade,KeyName=Grenade_A,SoundName="D_ZANOVICH.INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(63)=(GroupName=IncomingGrenade,KeyName=Grenade_B,SoundName="D_ZANOVICH.INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(64)=(GroupName=IncomingGrenade,KeyName=GetDownGrenade,SoundName="D_ZANOVICH.INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(65)=(GroupName=IncomingGrenade,KeyName=GetDown,SoundName="D_ZANOVICH.INCOMINGGRENADE_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(66)=(GroupName=ThrowingGrenade,KeyName=Grenade_C,SoundName="D_ZANOVICH.THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(67)=(GroupName=ThrowingGrenade,KeyName=Grenade_D,SoundName="D_ZANOVICH.THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(68)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="D_ZANOVICH.THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(69)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="D_ZANOVICH.THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Reloading
	SpeechSoundInfos(70)=(GroupName=Reloading,KeyName=ImOut,SoundName="D_ZANOVICH.RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(71)=(GroupName=Reloading,KeyName=Reloading,SoundName="D_ZANOVICH.RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(72)=(GroupName=Reloading,KeyName=CoverMeReloading,SoundName="D_ZANOVICH.RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(73)=(GroupName=Reloading,KeyName=NeedAnotherClip,SoundName="D_ZANOVICH.RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(74)=(GroupName=Reloading,KeyName=ImOutReloading,SoundName="D_ZANOVICH.RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(75)=(GroupName=Reloading,KeyName=DangitEmpty,SoundName="D_ZANOVICH.RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Assault Order
	// TBD

	// Obey Generic Order (Follower)
	SpeechSoundInfos(76)=(GroupName=OrderResponse,KeyName=Understood,SoundName="D_ZANOVICH.OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(77)=(GroupName=OrderResponse,KeyName=ImOnIt,SoundName="D_ZANOVICH.OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(78)=(GroupName=OrderResponse,KeyName=GotIt,SoundName="D_ZANOVICH.OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// Obey Target Order (Follower)
	SpeechSoundInfos(79)=(GroupName=TargetOrderResponse,KeyName=Okay,SoundName="D_ZANOVICH.FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(80)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="D_ZANOVICH.FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(81)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="D_ZANOVICH.FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(82)=(GroupName=TargetOrderResponse,KeyName=CoveringFire,SoundName="D_ZANOVICH.FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)  

	// Covering Fire
	SpeechSoundInfos(83)=(GroupName=CoveringFire,KeyName=ComeOnShowMeThoseEyes,SoundName="D_ZANOVICH.SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(84)=(GroupName=CoveringFire,KeyName=Firing,SoundName="D_ZANOVICH.SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(85)=(GroupName=CoveringFire,KeyName=LetsSeeThatSmile,SoundName="D_ZANOVICH.SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(86)=(GroupName=CoveringFire,KeyName=KeepItUp,SoundName="D_ZANOVICH.SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(87)=(GroupName=CoveringFire,KeyName=SuppressEm,SoundName="D_ZANOVICH.SUPPRESSINGENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Suppressed
	SpeechSoundInfos(88)=(GroupName=EnemySuppressed,KeyName=TargetSuppressed,SoundName="D_ZANOVICH.ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(89)=(GroupName=EnemySuppressed,KeyName=WeGotEmSnowed,SoundName="D_ZANOVICH.ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(90)=(GroupName=EnemySuppressed,KeyName=TheyreSuppressed,SoundName="D_ZANOVICH.ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(91)=(GroupName=EnemySuppressed,KeyName=GotEmPinnedDown,SoundName="D_ZANOVICH.ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(92)=(GroupName=EnemySuppressed,KeyName=KeepEmPinnedDown,SoundName="D_ZANOVICH.ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(93)=(GroupName=EnemyUnsuppressed,KeyName=IncomingFire,SoundName="D_ZANOVICH.ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(94)=(GroupName=EnemyUnsuppressed,KeyName=TargetsActive,SoundName="D_ZANOVICH.ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Should Flank
	SpeechSoundInfos(95)=(GroupName=ShouldFlank,KeyName=GetTheirFlank,SoundName="D_ZANOVICH.FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(96)=(GroupName=ShouldFlank,KeyName=FlankEm_A,SoundName="D_ZANOVICH.FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(97)=(GroupName=ShouldFlank,KeyName=MoveToTheFlank,SoundName="D_ZANOVICH.FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(98)=(GroupName=ShouldFlank,KeyName=FlankEm_B,SoundName="D_ZANOVICH.FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(99)=(GroupName=ShouldFlank,KeyName=GoForTheFlank,SoundName="D_ZANOVICH.FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the upper hand)
	SpeechSoundInfos(100)=(GroupName=CommentaryUpperHand,KeyName=WellWinTodayKeepItUp,SoundName="D_ZANOVICH.COLORDIALOG_A",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(101)=(GroupName=CommentaryUpperHand,KeyName=KeepCalmPickYourTargets,SoundName="D_ZANOVICH.COLORDIALOG_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(102)=(GroupName=CommentaryUpperHand,KeyName=WhenThisIsOverTheyProbablyAintDone,SoundName="D_ZANOVICH.COLORDIALOG_E",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(103)=(GroupName=CommentaryUpperHand,KeyName=TheNazisWillBeTheNextGreatExtinction,SoundName="D_ZANOVICH.COLORDIALOG_G",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(61)=(GroupName=Commentary,KeyName=RememberThatTheyDontDeserveMercy,SoundName="D_ZANOVICH.COLORDIALOG_H",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(56)=(GroupName=Commentary,KeyName=DontForgetThatWereBetterThanThem,SoundName="D_ZANOVICH.COLORDIALOG_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the lower hand)
	SpeechSoundInfos(104)=(GroupName=CommentaryLowerHand,KeyName=NobodyQuits,SoundName="D_ZANOVICH.COLORDIALOG_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(105)=(GroupName=CommentaryLowerHand,KeyName=ThisIsNothingStayCool,SoundName="D_ZANOVICH.COLORDIALOG_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Outta the Way, Baker!
	SpeechSoundInfos(106)=(GroupName=OuttaTheWay,KeyName=SargeCanYouMoveOuttaTheWay,SoundName="D_ZANOVICH.PLAYERINTHEWAY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(107)=(GroupName=OuttaTheWay,KeyName=SargeINeedYouToMove,SoundName="D_ZANOVICH.PLAYERINTHEWAY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Greetings
	SpeechSoundInfos(108)=(GroupName=NonCombatGreeting,KeyName=IveBeenHereBeforeYouKnow,SoundName="D_ZANOVICH.USENONCOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(109)=(GroupName=NonCombatGreeting,KeyName=ItsABeautifulCountry,SoundName="D_ZANOVICH.USENONCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(110)=(GroupName=NonCombatGreeting,KeyName=YouKnowYouAndIAreNotSoDifferent,SoundName="D_ZANOVICH.USENONCOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)	

	// Non-Combat Use	
	SpeechSoundInfos(111)=(GroupName=NonCombatUse,KeyName=Hi,SoundName="D_ZANOVICH.greeting_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(112)=(GroupName=NonCombatUse,KeyName=HeySarge,SoundName="D_ZANOVICH.greeting_b",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(113)=(GroupName=NonCombatUse,KeyName=Hello,SoundName="D_ZANOVICH.greeting_d",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Dismissals
	SpeechSoundInfos(114)=(GroupName=NonCombatDismissal,KeyName=LemmeKnowWhenWereReady,SoundName="D_ZANOVICH.dismissal_c",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(115)=(GroupName=NonCombatDismissal,KeyName=ReadyWhenYouAre,SoundName="D_ZANOVICH.dismissal_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(116)=(GroupName=NonCombatDismissal,KeyName=IllBeReady,SoundName="D_ZANOVICH.dismissal_b",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(117)=(GroupName=NonCombatDismissal,KeyName=IllBeWaiting,SoundName="D_ZANOVICH.dismissal_d",Volume=1.0,Pitch=1.0,Radius=500)

	// Combat Use
	SpeechSoundInfos(118)=(GroupName=CombatUse,KeyName=What,SoundName="D_ZANOVICH.USECOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(119)=(GroupName=CombatUse,KeyName=Later,SoundName="D_ZANOVICH.USECOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(120)=(GroupName=CombatUse,KeyName=PleaseNotNow,SoundName="D_ZANOVICH.USECOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Allies' Names
	SpeechSoundInfos(121)=(GroupName=Allen,KeyName=Allen,SoundName="D_ZANOVICH.ALLEN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(122)=(GroupName=Baker,KeyName=Baker,SoundName="D_ZANOVICH.BAKER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(123)=(GroupName=Corrion,KeyName=Corrion,SoundName="D_ZANOVICH.CORRION_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(124)=(GroupName=Courtland,KeyName=Courtland,SoundName="D_ZANOVICH.COURTLAND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(125)=(GroupName=Desola,KeyName=Desola,SoundName="D_ZANOVICH.DESOLA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(126)=(GroupName=Garnett,KeyName=Garnett,SoundName="D_ZANOVICH.GARNETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(127)=(GroupName=Hartsock,KeyName=Hartsock,SoundName="D_ZANOVICH.HARTSOCK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(128)=(GroupName=Leggett,KeyName=Leggett,SoundName="D_ZANOVICH.LEGGETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(129)=(GroupName=Mac,KeyName=Mac,SoundName="D_ZANOVICH.MAC_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(130)=(GroupName=McCreary,KeyName=McCreary,SoundName="D_ZANOVICH.MCCREARY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(131)=(GroupName=Muzza,KeyName=Muzza,SoundName="D_ZANOVICH.MUZZA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(132)=(GroupName=Obrieski,KeyName=Obrieski,SoundName="D_ZANOVICH.obrieski",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(133)=(GroupName=Risner,KeyName=Risner,SoundName="D_ZANOVICH.RISNER_A",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(74)=(GroupName=Zanovich,KeyName=Zanovich,SoundName="D_ZANOVICH.ZANOVICH_A",Volume=1.0,Pitch=1.0,Radius=500)
}