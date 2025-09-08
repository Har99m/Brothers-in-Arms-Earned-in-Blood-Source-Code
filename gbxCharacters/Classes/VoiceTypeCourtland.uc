class VoiceTypeCourtland extends VoiceType;

defaultproperties
{
	PackageName="BD_COURTLAND"

	PlayerSayingMyNameString="BD_HARTSOCK.L_courtland_A"
	Player2SayingMyNameString="BD_BAKER.L_courtland_A"

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");	

	// Enemy Sighted
	SpeechSoundInfos(1)=(GroupName=EnemySighted,KeyName=ThereTheyAre,SoundName="SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=EnemySighted,KeyName=Krauts_A,SoundName="SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(3)=(GroupName=EnemySighted,KeyName=Krauts_B,SoundName="SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(4)=(GroupName=EnemySighted,KeyName=Contact,SoundName="SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=ItsAKraut,SoundName="SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(6)=(GroupName=EnemySighted,KeyName=ISeeEm,SoundName="SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(7)=(GroupName=EnemySighted,KeyName=TheresAKraut,SoundName="SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500)	
	
	// More Enemies Sighted
	SpeechSoundInfos(8)=(GroupName=MoreEnemySighted,KeyName=MoreKrauts,SoundName="SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(9)=(GroupName=MoreEnemySighted,KeyName=AnotherKraut,SoundName="SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)    
	SpeechSoundInfos(10)=(GroupName=MoreEnemySighted,KeyName=ISeeAnotherOne,SoundName="SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(11)=(GroupName=MoreEnemySighted,KeyName=TheresAnotherOne,SoundName="SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500)

	// MG Sighted  
	SpeechSoundInfos(12)=(GroupName=MGSighted,KeyName=MachineGun,SoundName="SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(13)=(GroupName=MGSighted,KeyName=MG42_,SoundName="SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(14)=(GroupName=MGSighted,KeyName=MG,SoundName="SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// AT Sighted
	SpeechSoundInfos(15)=(GroupName=ATSighted,KeyName=AT,SoundName="SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(16)=(GroupName=ATSighted,KeyName=ATGun,SoundName="SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Tank Sighted
	SpeechSoundInfos(17)=(GroupName=TankSighted,KeyName=Panzer_A,SoundName="SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(18)=(GroupName=TankSighted,KeyName=Panzer_B,SoundName="SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(19)=(GroupName=TankSighted,KeyName=Panzer_C,SoundName="SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(20)=(GroupName=TankSighted,KeyName=Tank_A,SoundName="SEEENEMYTANK_D",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(21)=(GroupName=TankSighted,KeyName=Tank_B,SoundName="SEEENEMYTANK_E",Volume=1.0,Pitch=1.0,Radius=500)  

	// Mortar Sighted
	SpeechSoundInfos(22)=(GroupName=MortarSighted,KeyName=MortarTeam,SoundName="SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(23)=(GroupName=MortarSighted,KeyName=MortarTeamSpotted,SoundName="SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Panzerfaust / Bazooka Sighted
	SpeechSoundInfos(24)=(GroupName=RocketLauncherSighted,KeyName=Panzerfaust,SoundName="SEEPANZERFAUST_A",Volume=1.0,Pitch=1.0,Radius=500)  

	// All Known Enemies Eliminated
	SpeechSoundInfos(25)=(GroupName=AllEnemiesDead,KeyName=IThinkThatsAllOfEm,SoundName="ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(26)=(GroupName=AllEnemiesDead,KeyName=LooksLikeWeGotEmAll,SoundName="ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(27)=(GroupName=AllEnemiesDead,KeyName=ThatsAllOfEm,SoundName="ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(28)=(GroupName=AllEnemiesDead,KeyName=IThinkWeGotEmAll,SoundName="ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(29)=(GroupName=AllEnemiesDead,KeyName=AnyOfEmLeft,SoundName="ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Confirmed Kill (my target)
	SpeechSoundInfos(30)=(GroupName=ConfirmedKill,KeyName=GotEm,SoundName="KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(31)=(GroupName=ConfirmedKill,KeyName=AnotherKill,SoundName="KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(32)=(GroupName=ConfirmedKill,KeyName=ThatsADeadKraut,SoundName="KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(33)=(GroupName=ConfirmedKill,KeyName=IShotHim,SoundName="KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(34)=(GroupName=ConfirmedKill,KeyName=GotHim,SoundName="KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Killed (not my target)	
	SpeechSoundInfos(35)=(GroupName=EnemyKilled,KeyName=HesDown,SoundName="SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(36)=(GroupName=EnemyKilled,KeyName=AnotherDown,SoundName="SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Tank Killed
	SpeechSoundInfos(37)=(GroupName=EnemyTankKilled,KeyName=ThatTankIsDead,SoundName="SEEENEMYTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=EnemyTankKilled,KeyName=ItsBusted,SoundName="SEEENEMYTANKKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(39)=(GroupName=EnemyTankKilled,KeyName=ThatGotIt,SoundName="SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Machine-Gunner Killed
	SpeechSoundInfos(40)=(GroupName=EnemyMGGunnerKilled,KeyName=HesDead,SoundName="SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(41)=(GroupName=EnemyMGGunnerKilled,KeyName=MGDown,SoundName="SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(42)=(GroupName=EnemyMGGunnerKilled,KeyName=ItsDown,SoundName="SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Rocket Launcher Killed
	SpeechSoundInfos(43)=(GroupName=EnemyRocketLauncherKilled,KeyName=HesDead,SoundName="SEEPANZERFAUSTKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Can't Hit Assigned Target	
	SpeechSoundInfos(44)=(GroupName=CantHitTarget,KeyName=ICantShoot,SoundName="CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(45)=(GroupName=CantHitTarget,KeyName=HellNo,SoundName="CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=CantHitTarget,KeyName=ICantShootWhereICantSee,SoundName="CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Hurt
	SpeechSoundInfos(47)=(GroupName=BuddyWounded,KeyName=YoureHit,SoundName="ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=BuddyWounded,KeyName=Hit,SoundName="ALLYHURT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Warn Player to Get Down
	SpeechSoundInfos(49)=(GroupName=WarnPlayerGetDown,KeyName=BakerGetDown,SoundName="SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=WarnPlayerGetDown,KeyName=WatchItBaker,SoundName="SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Hurt
	SpeechSoundInfos(51)=(GroupName=PlayerWounded,KeyName=BakerGetDown,SoundName="SEEPLAYERHURT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=PlayerWounded,KeyName=WatchItBaker,SoundName="SEEPLAYERHURT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Down
	SpeechSoundInfos(53)=(GroupName=BuddyDown,KeyName=Hit,SoundName="ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(54)=(GroupName=BuddyDown,KeyName=SonOfABitchManDown,SoundName="ALLYDOWN_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Losing Allies Fast
	SpeechSoundInfos(55)=(GroupName=LosingAllies,KeyName=NoThisIsntHappening,SoundName="EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(56)=(GroupName=LosingAllies,KeyName=SonOfABitch,SoundName="EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Wounded
	SpeechSoundInfos(57)=(GroupName=Wounded,KeyName=ImHit,SoundName="PAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(58)=(GroupName=Wounded,KeyName=Argh_A,SoundName="PAIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(59)=(GroupName=Wounded,KeyName=Argh_B,SoundName="PAIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(60)=(GroupName=Wounded,KeyName=ArghFuck,SoundName="PAIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(61)=(GroupName=Wounded,KeyName=ArghArgh,SoundName="PAIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(62)=(GroupName=Wounded,KeyName=TheyGotMe,SoundName="PAIN_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(63)=(GroupName=Wounded,KeyName=SonOfABitch,SoundName="PAIN_G",Volume=1.0,Pitch=1.0,Radius=500)

	// Incoming Grenade
	SpeechSoundInfos(64)=(GroupName=IncomingGrenade,KeyName=Incoming,SoundName="INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(65)=(GroupName=IncomingGrenade,KeyName=Grenade_A,SoundName="INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(66)=(GroupName=IncomingGrenade,KeyName=Grenade_B,SoundName="INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(67)=(GroupName=IncomingGrenade,KeyName=GetDownGrenade,SoundName="INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(68)=(GroupName=IncomingGrenade,KeyName=OhShitGrenade,SoundName="INCOMINGGRENADE_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(69)=(GroupName=ThrowingGrenade,KeyName=Grenade,SoundName="THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(70)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(71)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	// Skipping THROWINGGRENADE_D because it's almost identical to B.

	// Reloading
	SpeechSoundInfos(72)=(GroupName=Reloading,KeyName=ImOut,SoundName="RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(73)=(GroupName=Reloading,KeyName=Reloading,SoundName="RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(74)=(GroupName=Reloading,KeyName=SonOfABitchImOut,SoundName="RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(75)=(GroupName=Reloading,KeyName=NeedAnotherMagazine,SoundName="RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(76)=(GroupName=Reloading,KeyName=ImOutReloading,SoundName="RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(77)=(GroupName=Reloading,KeyName=ImEmpty,SoundName="RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Assault Order
	// TBD

	// Obey Generic Order (Follower)
	SpeechSoundInfos(78)=(GroupName=OrderResponse,KeyName=Okay,SoundName="OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(79)=(GroupName=OrderResponse,KeyName=YouGotIt,SoundName="OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(80)=(GroupName=OrderResponse,KeyName=IHearYa,SoundName="OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// Obey Target Order (Follower)
	SpeechSoundInfos(81)=(GroupName=TargetOrderResponse,KeyName=Okay,SoundName="FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(82)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(83)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(84)=(GroupName=TargetOrderResponse,KeyName=CoveringFire,SoundName="FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)  

	// Covering Fire
	SpeechSoundInfos(85)=(GroupName=CoveringFire,KeyName=CoveringFire_A,SoundName="SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(86)=(GroupName=CoveringFire,KeyName=CoveringFire_B,SoundName="SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(87)=(GroupName=CoveringFire,KeyName=EatItKraut,SoundName="SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(88)=(GroupName=CoveringFire,KeyName=ComeOn,SoundName="SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(89)=(GroupName=CoveringFire,KeyName=WhatsItGonnaBe,SoundName="SUPPRESSINGENEMY_E",Volume=1.0,Pitch=1.0,Radius=500) 

	// Enemy Suppressed
	SpeechSoundInfos(90)=(GroupName=EnemySuppressed,KeyName=GotEmScared,SoundName="ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(91)=(GroupName=EnemySuppressed,KeyName=SuppressedEm,SoundName="ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(92)=(GroupName=EnemySuppressed,KeyName=KrautsAreScared,SoundName="ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(93)=(GroupName=EnemySuppressed,KeyName=GotEmPinnedDown,SoundName="ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(94)=(GroupName=EnemySuppressed,KeyName=KeepEmScared,SoundName="ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(95)=(GroupName=EnemyUnsuppressed,KeyName=TheyreShootingAtUs,SoundName="ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(96)=(GroupName=EnemyUnsuppressed,KeyName=TheyreFightingBack,SoundName="ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Should Flank
	SpeechSoundInfos(97)=(GroupName=ShouldFlank,KeyName=GetTheirFlank,SoundName="FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(98)=(GroupName=ShouldFlank,KeyName=FlankEm_A,SoundName="FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(99)=(GroupName=ShouldFlank,KeyName=MoveToTheFlank,SoundName="FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(100)=(GroupName=ShouldFlank,KeyName=FlankEm_B,SoundName="FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(101)=(GroupName=ShouldFlank,KeyName=GoForTheFlank,SoundName="FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the upper hand)
	SpeechSoundInfos(102)=(GroupName=CommentaryUpperHand,KeyName=ThisIsReallySomethingAintIt,SoundName="COLORDIALOG_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(103)=(GroupName=CommentaryUpperHand,KeyName=TheyHaftaBeGettingTired,SoundName="COLORDIALOG_F",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(104)=(GroupName=CommentaryUpperHand,KeyName=FolksDontKnowWhatTheyreMissing,SoundName="COLORDIALOG_G",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(105)=(GroupName=CommentaryUpperHand,KeyName=GottaGetMeAKrautPistol,SoundName="COLORDIALOG_H",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(106)=(GroupName=CommentaryUpperHand,KeyName=YoungHandsomeCountryBoy,SoundName="COLORDIALOG_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(107)=(GroupName=CommentaryUpperHand,KeyName=DoesntSeemRight,SoundName="COLORDIALOG_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the lower hand)
	SpeechSoundInfos(108)=(GroupName=CommentaryLowerHand,KeyName=CantGoBackToFarmingAfterThis,SoundName="COLORDIALOG_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(109)=(GroupName=CommentaryLowerHand,KeyName=ICantThinkOfAnyPlaceIdRatherBe,SoundName="COLORDIALOG_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Outta the Way, Baker!
	SpeechSoundInfos(110)=(GroupName=OuttaTheWay,KeyName=BakerCanYouMoveIt,SoundName="PLAYERINTHEWAY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(111)=(GroupName=OuttaTheWay,KeyName=YouNeedToMoveBaker,SoundName="PLAYERINTHEWAY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Greetings
	SpeechSoundInfos(112)=(GroupName=NonCombatGreeting,KeyName=BakerYouReady,SoundName="greeting_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(113)=(GroupName=NonCombatGreeting,KeyName=YouThoughtAboutWhatYoureGonnaDo,SoundName="USENONCOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(114)=(GroupName=NonCombatGreeting,KeyName=YouKnowIWasThinking,SoundName="USENONCOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(115)=(GroupName=NonCombatGreeting,KeyName=DontWorryAboutItCorrionWillDoFine,SoundName="USENONCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)	
	//SpeechSoundInfos(113)=(GroupName=NonCombatGreeting,KeyName=HeyBakerHowsItGoing,SoundName="greeting_b",Volume=1.0,Pitch=1.0,Radius=500)	

	// Non-Combat Use		
	SpeechSoundInfos(116)=(GroupName=NonCombatUse,KeyName=Baker,SoundName="greeting_d",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(117)=(GroupName=NonCombatUse,KeyName=HeyBaker,SoundName="greeting_c",Volume=1.0,Pitch=1.0,Radius=500)	
	//SpeechSoundInfos(116)=(GroupName=NonCombatUse,KeyName=HiBaker,SoundName="greeting_e",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(118)=(GroupName=NonCombatUse,KeyName=WheneverYoureReady,SoundName="dismissal_c",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Dismissals
	SpeechSoundInfos(119)=(GroupName=NonCombatDismissal,KeyName=JustSayTheWord,SoundName="dismissal_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(120)=(GroupName=NonCombatDismissal,KeyName=ImReadyWhenYouAre,SoundName="dismissal_b",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(121)=(GroupName=NonCombatDismissal,KeyName=IllBeHere,SoundName="dismissal_d",Volume=1.0,Pitch=1.0,Radius=500)

	// Combat Use
	SpeechSoundInfos(122)=(GroupName=CombatUse,KeyName=NotNow,SoundName="USECOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(123)=(GroupName=CombatUse,KeyName=Later,SoundName="USECOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(124)=(GroupName=CombatUse,KeyName=LetsTalkLater,SoundName="USECOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Allies' Names
	SpeechSoundInfos(125)=(GroupName=Allen,KeyName=Allen,SoundName="ALLEN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(126)=(GroupName=Baker,KeyName=Baker,SoundName="BAKER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(127)=(GroupName=Corrion,KeyName=Corrion,SoundName="CORRION_A",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(82)=(GroupName=Courtland,KeyName=Courtland,SoundName="COURTLAND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(128)=(GroupName=Desola,KeyName=Desola,SoundName="DESOLA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(129)=(GroupName=Garnett,KeyName=Garnett,SoundName="GARNETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(130)=(GroupName=Hartsock,KeyName=Hartsock,SoundName="HARTSOCK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(131)=(GroupName=Leggett,KeyName=Leggett,SoundName="LEGGETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(132)=(GroupName=Mac,KeyName=Mac,SoundName="MAC_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(133)=(GroupName=McCreary,KeyName=McCreary,SoundName="MCCREARY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(134)=(GroupName=Muzza,KeyName=Muzza,SoundName="MUZZA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(135)=(GroupName=Obrieski,KeyName=Obrieski,SoundName="obrieski",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(136)=(GroupName=Risner,KeyName=Risner,SoundName="RISNER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(137)=(GroupName=Zanovich,KeyName=Zanovich,SoundName="ZANOVICH_A",Volume=1.0,Pitch=1.0,Radius=500)
}