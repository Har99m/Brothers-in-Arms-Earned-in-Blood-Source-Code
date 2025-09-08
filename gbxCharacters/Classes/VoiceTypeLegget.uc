class VoiceTypeLegget extends VoiceType;

defaultproperties
{
	PackageName="BD_LEGGETT"

	PlayerSayingMyNameString="BD_HARTSOCK.L_leggett_A"
	Player2SayingMyNameString="BD_BAKER.L_leggett_A"

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");	

	// Enemy Sighted	
	SpeechSoundInfos(1)=(GroupName=EnemySighted,KeyName=Targets,SoundName="D_LEGGETT.SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=EnemySighted,KeyName=Krauts,SoundName="D_LEGGETT.SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)

	// More Enemies Sighted
	SpeechSoundInfos(3)=(GroupName=MoreEnemySighted,KeyName=MoreKrauts,SoundName="D_LEGGETT.SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(4)=(GroupName=MoreEnemySighted,KeyName=OhShitTheresMore,SoundName="D_LEGGETT.SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)    
	SpeechSoundInfos(5)=(GroupName=MoreEnemySighted,KeyName=TheresMoreOfEm,SoundName="D_LEGGETT.SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(6)=(GroupName=MoreEnemySighted,KeyName=MoreKrautsOverThere,SoundName="D_LEGGETT.SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500)

	// MG Sighted  
	SpeechSoundInfos(7)=(GroupName=MGSighted,KeyName=MachineGun,SoundName="D_LEGGETT.SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500)  
	
	// AT Sighted
	SpeechSoundInfos(8)=(GroupName=ATSighted,KeyName=AT,SoundName="D_LEGGETT.SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(9)=(GroupName=ATSighted,KeyName=ATGun,SoundName="D_LEGGETT.SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Tank Sighted
	SpeechSoundInfos(10)=(GroupName=TankSighted,KeyName=Panzers,SoundName="D_LEGGETT.SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(11)=(GroupName=TankSighted,KeyName=ThatsNotOurTank,SoundName="D_LEGGETT.SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(12)=(GroupName=TankSighted,KeyName=Armor,SoundName="D_LEGGETT.SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// Mortar Sighted
	SpeechSoundInfos(13)=(GroupName=MortarSighted,KeyName=MortarTeam,SoundName="D_LEGGETT.SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(14)=(GroupName=MortarSighted,KeyName=Mortars,SoundName="D_LEGGETT.SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Panzerfaust / Bazooka Sighted
	SpeechSoundInfos(15)=(GroupName=RocketLauncherSighted,KeyName=Panzerfaust,SoundName="D_LEGGETT.SEEPANZERFAUST_A",Volume=1.0,Pitch=1.0,Radius=500)  

	// All Known Enemies Eliminated
	SpeechSoundInfos(16)=(GroupName=AllEnemiesDead,KeyName=IDontSeeAnyMore,SoundName="D_LEGGETT.ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(17)=(GroupName=AllEnemiesDead,KeyName=IThinkWeGotEmAll,SoundName="D_LEGGETT.ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(18)=(GroupName=AllEnemiesDead,KeyName=WasThatTheLastOne,SoundName="D_LEGGETT.ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(19)=(GroupName=AllEnemiesDead,KeyName=IThinkThatsAllOfEm,SoundName="D_LEGGETT.ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(20)=(GroupName=AllEnemiesDead,KeyName=NoMoreKrautsInTheArea,SoundName="D_LEGGETT.ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Confirmed Kill (my target)
	SpeechSoundInfos(21)=(GroupName=ConfirmedKill,KeyName=IKilledOne,SoundName="D_LEGGETT.KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(22)=(GroupName=ConfirmedKill,KeyName=GotEm,SoundName="D_LEGGETT.KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(23)=(GroupName=ConfirmedKill,KeyName=KrautDown,SoundName="D_LEGGETT.KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(24)=(GroupName=ConfirmedKill,KeyName=HesNotGettingBackUp,SoundName="D_LEGGETT.KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(25)=(GroupName=ConfirmedKill,KeyName=AnyoneElse,SoundName="D_LEGGETT.KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Killed (not my target)	
	SpeechSoundInfos(26)=(GroupName=EnemyKilled,KeyName=HesDown,SoundName="D_LEGGETT.SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(27)=(GroupName=EnemyKilled,KeyName=AnotherDown,SoundName="D_LEGGETT.SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Tank Killed
	SpeechSoundInfos(28)=(GroupName=EnemyTankKilled,KeyName=ThatTankIsDead,SoundName="D_LEGGETT.SEEENEMYTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(29)=(GroupName=EnemyTankKilled,KeyName=ItsBusted,SoundName="D_LEGGETT.SEEENEMYTANKKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(30)=(GroupName=EnemyTankKilled,KeyName=ThatGotIt,SoundName="D_LEGGETT.SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Machine-Gunner Killed
	SpeechSoundInfos(31)=(GroupName=EnemyMGGunnerKilled,KeyName=HesDead,SoundName="D_LEGGETT.SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(32)=(GroupName=EnemyMGGunnerKilled,KeyName=MGDown,SoundName="D_LEGGETT.SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(33)=(GroupName=EnemyMGGunnerKilled,KeyName=TheGunnersDead,SoundName="D_LEGGETT.SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Rocket Launcher Killed
	SpeechSoundInfos(34)=(GroupName=EnemyRocketLauncherKilled,KeyName=HesDead,SoundName="D_LEGGETT.SEEPANZERFAUSTKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Warn Player to Get Down
	SpeechSoundInfos(35)=(GroupName=WarnPlayerGetDown,KeyName=SargeGetDown,SoundName="D_LEGGETT.SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(36)=(GroupName=WarnPlayerGetDown,KeyName=BakerGetDown,SoundName="D_LEGGETT.SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// WARNING: LEGGETT HAS NO 'ALLY HURT' DIALOGUE
	// WARNING: LEGGETT HAS NO 'ALLY DOWN' DIALOGUE
	// WARNING: LEGGETT HAS NO 'WOUNDED' DIALOGUE

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(37)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="D_LEGGETT.THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="D_LEGGETT.THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(39)=(GroupName=ThrowingGrenade,KeyName=WatchOutImThrowingAGrenade,SoundName="D_LEGGETT.THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(40)=(GroupName=ThrowingGrenade,KeyName=CoverFireInTheHole,SoundName="D_LEGGETT.THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Reloading
	SpeechSoundInfos(41)=(GroupName=Reloading,KeyName=Reloading_A,SoundName="D_LEGGETT.RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(42)=(GroupName=Reloading,KeyName=Reloading_B,SoundName="D_LEGGETT.RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(43)=(GroupName=Reloading,KeyName=ImOut,SoundName="D_LEGGETT.RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(44)=(GroupName=Reloading,KeyName=CoverMeReloading,SoundName="D_LEGGETT.RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(45)=(GroupName=Reloading,KeyName=ImOutImOut,SoundName="D_LEGGETT.RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=Reloading,KeyName=ShitImOut,SoundName="D_LEGGETT.RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Assault Order
	// No cues available

	// Obey Generic Order (Follower)
	// No cues available

	// Obey Target Order (Follower)
	SpeechSoundInfos(47)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="D_LEGGETT.FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="D_LEGGETT.FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(49)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_A,SoundName="D_LEGGETT.FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_B,SoundName="D_LEGGETT.FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Covering Fire
	SpeechSoundInfos(51)=(GroupName=CoveringFire,KeyName=Firing,SoundName="D_LEGGETT.FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=CoveringFire,KeyName=HereWeGo,SoundName="D_LEGGETT.FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(53)=(GroupName=CoveringFire,KeyName=CoveringFire_A,SoundName="D_LEGGETT.FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(54)=(GroupName=CoveringFire,KeyName=CoveringFire_B,SoundName="D_LEGGETT.FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Suppressed (note the *correct* spelling of the word.  Sigh...)
	SpeechSoundInfos(55)=(GroupName=EnemySuppressed,KeyName=GotEmPinned,SoundName="D_LEGGETT.ENEMYSUPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(56)=(GroupName=EnemySuppressed,KeyName=PinnedEm,SoundName="D_LEGGETT.ENEMYSUPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(57)=(GroupName=EnemySuppressed,KeyName=PressuresOnEm,SoundName="D_LEGGETT.ENEMYSUPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(58)=(GroupName=EnemySuppressed,KeyName=TheyreSuppressed,SoundName="D_LEGGETT.ENEMYSUPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(59)=(GroupName=EnemySuppressed,KeyName=TheyrePinnedSarge,SoundName="D_LEGGETT.ENEMYSUPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(60)=(GroupName=EnemyUnsuppressed,KeyName=TheyreComingBack,SoundName="D_LEGGETT.ENEMYUNSUPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(61)=(GroupName=EnemyUnsuppressed,KeyName=KeepShooting,SoundName="D_LEGGETT.ENEMYUNSUPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Should Flank
	SpeechSoundInfos(62)=(GroupName=ShouldFlank,KeyName=WeGottaGetAroundEm,SoundName="D_LEGGETT.FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(63)=(GroupName=ShouldFlank,KeyName=FlankEm_A,SoundName="D_LEGGETT.FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(64)=(GroupName=ShouldFlank,KeyName=GetOnTheirFlank,SoundName="D_LEGGETT.FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(65)=(GroupName=ShouldFlank,KeyName=FlankEm_B,SoundName="D_LEGGETT.FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(66)=(GroupName=ShouldFlank,KeyName=GetSomeoneOnTheFlank,SoundName="D_LEGGETT.FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Greetings	
	SpeechSoundInfos(67)=(GroupName=NonCombatGreeting,KeyName=RoughDayToday,SoundName="D_LEGGETT.greeting_b",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(68)=(GroupName=NonCombatGreeting,KeyName=IHaventShavedInDays,SoundName="D_LEGGETT.greeting_c",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(69)=(GroupName=NonCombatGreeting,KeyName=ImGettingTiredOfCleaningBlood,SoundName="D_LEGGETT.greeting_d",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(70)=(GroupName=NonCombatGreeting,KeyName=IThinkMyEyeIsStartingToTwitch,SoundName="D_LEGGETT.USENONCOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(71)=(GroupName=NonCombatGreeting,KeyName=SometimesIFeelLike,SoundName="D_LEGGETT.USENONCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Use
	SpeechSoundInfos(72)=(GroupName=NonCombatUse,KeyName=OhHeyDidYouNeedSomethingBaker,SoundName="D_LEGGETT.greeting_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(73)=(GroupName=NonCombatUse,KeyName=NeedSomethingRelayed,SoundName="D_LEGGETT.USENONCOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(74)=(GroupName=NonCombatUse,KeyName=OhWhat,SoundName="D_LEGGETT.greeting_e",Volume=1.0,Pitch=1.0,Radius=500)	

	// Non-Combat Dismissals
	SpeechSoundInfos(75)=(GroupName=NonCombatDismissal,KeyName=GoAirborneEh,SoundName="D_LEGGETT.dismissal_c",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(76)=(GroupName=NonCombatDismissal,KeyName=SeeYaBaker,SoundName="D_LEGGETT.dismissal_b",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(77)=(GroupName=NonCombatDismissal,KeyName=JustDontLeaveMeHere,SoundName="D_LEGGETT.dismissal_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(78)=(GroupName=NonCombatDismissal,KeyName=ICanFightYouKnowJustPoint,SoundName="D_LEGGETT.dismissal_d",Volume=1.0,Pitch=1.0,Radius=500)

	// Allies' Names
	SpeechSoundInfos(79)=(GroupName=Allen,KeyName=Allen,SoundName="D_LEGGETT.ALLEN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(80)=(GroupName=Baker,KeyName=Baker,SoundName="D_LEGGETT.BAKER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(81)=(GroupName=Corrion,KeyName=Corrion,SoundName="D_LEGGETT.CORRION_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(82)=(GroupName=Courtland,KeyName=Courtland,SoundName="D_LEGGETT.COURTLAND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(83)=(GroupName=Desola,KeyName=Desola,SoundName="D_LEGGETT.DESOLA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(84)=(GroupName=Garnett,KeyName=Garnett,SoundName="D_LEGGETT.GARNETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(85)=(GroupName=Hartsock,KeyName=Hartsock,SoundName="D_LEGGETT.HARTSOCK_A",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(85)=(GroupName=Leggett,KeyName=Leggett,SoundName="D_LEGGETT.LEGGETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(86)=(GroupName=Mac,KeyName=Mac,SoundName="D_LEGGETT.MAC_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(87)=(GroupName=McCreary,KeyName=McCreary,SoundName="D_LEGGETT.MCCREARY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(88)=(GroupName=Muzza,KeyName=Muzza,SoundName="D_LEGGETT.MUZZA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(89)=(GroupName=Obrieski,KeyName=Obrieski,SoundName="D_LEGGETT.OBRIESKI",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(90)=(GroupName=Risner,KeyName=Risner,SoundName="D_LEGGETT.RISNER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(91)=(GroupName=Zanovich,KeyName=Zanovich,SoundName="D_LEGGETT.ZANOVICH_A",Volume=1.0,Pitch=1.0,Radius=500)
}