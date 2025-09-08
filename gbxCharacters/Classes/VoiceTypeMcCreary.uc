class VoiceTypeMcCreary extends VoiceType;

defaultproperties
{
	PackageName="BD_MCREARY"

	PlayerSayingMyNameString="BD_HARTSOCK.L_mccreary_A"
	Player2SayingMyNameString="BD_BAKER.L_mccreary_A"

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");	

	// Enemy Sighted
	SpeechSoundInfos(1)=(GroupName=EnemySighted,KeyName=ThereTheyAre_A,SoundName="D_MCCREARY.SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=EnemySighted,KeyName=Germans,SoundName="D_MCCREARY.SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(3)=(GroupName=EnemySighted,KeyName=ThereTheyAre_B,SoundName="D_MCCREARY.SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(4)=(GroupName=EnemySighted,KeyName=AhShootGermansMoving,SoundName="D_MCCREARY.SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=ISeeEm,SoundName="D_MCCREARY.SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500)

	// More Enemies Sighted	
	SpeechSoundInfos(6)=(GroupName=MoreEnemySighted,KeyName=MoreGermans,SoundName="D_MCCREARY.SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)    
	SpeechSoundInfos(7)=(GroupName=MoreEnemySighted,KeyName=ISeeMoreOfEm,SoundName="D_MCCREARY.SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(8)=(GroupName=MoreEnemySighted,KeyName=TheresAnotherOne,SoundName="D_MCCREARY.SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500)

	// MG Sighted  
	SpeechSoundInfos(9)=(GroupName=MGSighted,KeyName=MachineGun,SoundName="D_MCCREARY.SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(10)=(GroupName=MGSighted,KeyName=DangMG42_,SoundName="D_MCCREARY.SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(11)=(GroupName=MGSighted,KeyName=MG,SoundName="D_MCCREARY.SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// AT Sighted
	SpeechSoundInfos(12)=(GroupName=ATSighted,KeyName=AT,SoundName="D_MCCREARY.SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(13)=(GroupName=ATSighted,KeyName=ATGun,SoundName="D_MCCREARY.SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Tank Sighted
	SpeechSoundInfos(14)=(GroupName=TankSighted,KeyName=Panzers,SoundName="D_MCCREARY.SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(15)=(GroupName=TankSighted,KeyName=TheresSomeArmor,SoundName="D_MCCREARY.SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(16)=(GroupName=TankSighted,KeyName=Armor,SoundName="D_MCCREARY.SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(17)=(GroupName=TankSighted,KeyName=TheyGotATank,SoundName="D_MCCREARY.SEEENEMYTANK_D",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(18)=(GroupName=TankSighted,KeyName=Tank,SoundName="D_MCCREARY.SEEENEMYTANK_E",Volume=1.0,Pitch=1.0,Radius=500)  

	// Mortar Sighted
	SpeechSoundInfos(19)=(GroupName=MortarSighted,KeyName=MortarTeam,SoundName="D_MCCREARY.SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(20)=(GroupName=MortarSighted,KeyName=MortarTeamSpotted,SoundName="D_MCCREARY.SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500)  

	// Panzerfaust / Bazooka Sighted
	SpeechSoundInfos(21)=(GroupName=RocketLauncherSighted,KeyName=HesGotAnATGun,SoundName="D_MCCREARY.SEEPANZERFAUST_A",Volume=1.0,Pitch=1.0,Radius=500)  

	// All Known Enemies Eliminated
	SpeechSoundInfos(22)=(GroupName=AllEnemiesDead,KeyName=WasThatTheLastOne,SoundName="D_MCCREARY.ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(23)=(GroupName=AllEnemiesDead,KeyName=IThinkThatsAllOfEm,SoundName="D_MCCREARY.ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(24)=(GroupName=AllEnemiesDead,KeyName=NoMoreGermanForcesInTheArea,SoundName="D_MCCREARY.ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Confirmed Kill (my target)	
	SpeechSoundInfos(25)=(GroupName=ConfirmedKill,KeyName=IKilledOne,SoundName="D_MCCREARY.KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(26)=(GroupName=ConfirmedKill,KeyName=GotEm,SoundName="D_MCCREARY.KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(27)=(GroupName=ConfirmedKill,KeyName=GotAGerman,SoundName="D_MCCREARY.KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(28)=(GroupName=ConfirmedKill,KeyName=IGotAKill,SoundName="D_MCCREARY.KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(29)=(GroupName=ConfirmedKill,KeyName=GotEm,SoundName="D_MCCREARY.KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Killed (not my target)	
	SpeechSoundInfos(30)=(GroupName=EnemyKilled,KeyName=HesDown,SoundName="D_MCCREARY.SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(31)=(GroupName=EnemyKilled,KeyName=AnotherDown,SoundName="D_MCCREARY.SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Tank Killed
	SpeechSoundInfos(32)=(GroupName=EnemyTankKilled,KeyName=IThinkItsDead,SoundName="D_MCCREARY.SEEENEMYTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(33)=(GroupName=EnemyTankKilled,KeyName=NiceKill,SoundName="D_MCCREARY.SEEENEMYTANKKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(34)=(GroupName=EnemyTankKilled,KeyName=ThatGotIt,SoundName="D_MCCREARY.SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Machine-Gunner Killed
	SpeechSoundInfos(35)=(GroupName=EnemyMGGunnerKilled,KeyName=HesDead,SoundName="D_MCCREARY.SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(36)=(GroupName=EnemyMGGunnerKilled,KeyName=MGDown,SoundName="D_MCCREARY.SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(37)=(GroupName=EnemyMGGunnerKilled,KeyName=TheGunnersDead,SoundName="D_MCCREARY.SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Rocket Launcher Killed
	SpeechSoundInfos(38)=(GroupName=EnemyRocketLauncherKilled,KeyName=HesDead,SoundName="D_MCCREARY.SEEPANZERFAUSTKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Can't Hit Assigned Target
	SpeechSoundInfos(39)=(GroupName=CantHitTarget,KeyName=ICantHitHim,SoundName="D_MCCREARY.CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(40)=(GroupName=CantHitTarget,KeyName=ICantShootThereSarge,SoundName="D_MCCREARY.CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(41)=(GroupName=CantHitTarget,KeyName=ICantGetAtThatTargetSarge,SoundName="D_MCCREARY.CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Hurt
	SpeechSoundInfos(42)=(GroupName=BuddyWounded,KeyName=WatchIt,SoundName="D_MCCREARY.ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Losing Allies Fast
	SpeechSoundInfos(43)=(GroupName=LosingAllies,KeyName=EveryonesGoingDown,SoundName="D_MCCREARY.EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(44)=(GroupName=LosingAllies,KeyName=ItsNotGoodHere,SoundName="D_MCCREARY.EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Warn Player to Get Down
	SpeechSoundInfos(45)=(GroupName=WarnPlayerGetDown,KeyName=SargeGetDown,SoundName="D_MCCREARY.SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=WarnPlayerGetDown,KeyName=YoureTakingFire,SoundName="D_MCCREARY.SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Player Hurt
	SpeechSoundInfos(47)=(GroupName=PlayerWounded,KeyName=BakerGetBack,SoundName="D_MCCREARY.SEEPLAYERHURT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=PlayerWounded,KeyName=BakerWatchOut,SoundName="D_MCCREARY.SEEPLAYERHURT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Down
	SpeechSoundInfos(49)=(GroupName=BuddyDown,KeyName=HesHitHesDown,SoundName="D_MCCREARY.ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Wounded
	SpeechSoundInfos(50)=(GroupName=Wounded,KeyName=ImHit,SoundName="D_MCCREARY.PAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(51)=(GroupName=Wounded,KeyName=Argh,SoundName="D_MCCREARY.PAIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=Wounded,KeyName=DangitImHit,SoundName="D_MCCREARY.PAIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(53)=(GroupName=Wounded,KeyName=ArghImHit,SoundName="D_MCCREARY.PAIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(54)=(GroupName=Wounded,KeyName=ArghOuch,SoundName="D_MCCREARY.PAIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(55)=(GroupName=Wounded,KeyName=ArghDangit,SoundName="D_MCCREARY.PAIN_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(56)=(GroupName=Wounded,KeyName=DangitIGotNicked,SoundName="D_MCCREARY.PAIN_G",Volume=1.0,Pitch=1.0,Radius=500)

	// Incoming Grenade
	SpeechSoundInfos(57)=(GroupName=IncomingGrenade,KeyName=FireInTheHole_A,SoundName="D_MCCREARY.INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(58)=(GroupName=IncomingGrenade,KeyName=Grenade_A,SoundName="D_MCCREARY.INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(59)=(GroupName=IncomingGrenade,KeyName=Grenade_B,SoundName="D_MCCREARY.INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(60)=(GroupName=IncomingGrenade,KeyName=GetDownGrenade,SoundName="D_MCCREARY.INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(61)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole_B,SoundName="D_MCCREARY.THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(62)=(GroupName=ThrowingGrenade,KeyName=ThrowingAnEgg,SoundName="D_MCCREARY.THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(32)=(GroupName=ThrowingGrenade,KeyName=WatchOutEgg,SoundName="D_MCCREARY.THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(63)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole_C,SoundName="D_MCCREARY.THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Reloading
	SpeechSoundInfos(64)=(GroupName=Reloading,KeyName=ThatsItNeedAnotherMagazine,SoundName="D_MCCREARY.RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(65)=(GroupName=Reloading,KeyName=GottaReload,SoundName="D_MCCREARY.RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(66)=(GroupName=Reloading,KeyName=ImEmptyGottaReload,SoundName="D_MCCREARY.RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(67)=(GroupName=Reloading,KeyName=SwitchingMagazines,SoundName="D_MCCREARY.RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(68)=(GroupName=Reloading,KeyName=ImEmpty,SoundName="D_MCCREARY.RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(69)=(GroupName=Reloading,KeyName=DangitEmpty,SoundName="D_MCCREARY.RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Assault Order
	// TBD

	// Obey Generic Order (Follower)
	SpeechSoundInfos(70)=(GroupName=OrderResponse,KeyName=ImOnIt,SoundName="D_MCCREARY.OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(71)=(GroupName=OrderResponse,KeyName=IHearYa,SoundName="D_MCCREARY.OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(72)=(GroupName=OrderResponse,KeyName=IGotIt,SoundName="D_MCCREARY.OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500)  

	// Obey Target Order (Follower)
	SpeechSoundInfos(73)=(GroupName=TargetOrderResponse,KeyName=Firing_A,SoundName="D_MCCREARY.FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(74)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="D_MCCREARY.FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(75)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_A,SoundName="D_MCCREARY.FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)  
	SpeechSoundInfos(76)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_B,SoundName="D_MCCREARY.FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)  

	// Covering Fire
	SpeechSoundInfos(77)=(GroupName=CoveringFire,KeyName=ComeOnGetDown,SoundName="D_MCCREARY.SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(78)=(GroupName=CoveringFire,KeyName=Firing_B,SoundName="D_MCCREARY.SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(79)=(GroupName=CoveringFire,KeyName=AlmostGotEm,SoundName="D_MCCREARY.SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(80)=(GroupName=CoveringFire,KeyName=FireFire,SoundName="D_MCCREARY.SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(81)=(GroupName=CoveringFire,KeyName=HowMuchCanTheseGuysTake,SoundName="D_MCCREARY.SUPPRESSINGENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Suppressed
	SpeechSoundInfos(82)=(GroupName=EnemySuppressed,KeyName=PinnedEmDown,SoundName="D_MCCREARY.ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(83)=(GroupName=EnemySuppressed,KeyName=GotEmFixed,SoundName="D_MCCREARY.ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(84)=(GroupName=EnemySuppressed,KeyName=GermansSuppressed,SoundName="D_MCCREARY.ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(85)=(GroupName=EnemySuppressed,KeyName=TheyreAllPinnedDown,SoundName="D_MCCREARY.ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(86)=(GroupName=EnemySuppressed,KeyName=IfYoureGonnaDoSomethingDoItNow,SoundName="D_MCCREARY.ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(87)=(GroupName=EnemyUnsuppressed,KeyName=TheyreHittingUsBack,SoundName="D_MCCREARY.ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(88)=(GroupName=EnemyUnsuppressed,KeyName=ReturnFire,SoundName="D_MCCREARY.ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Should Flank
	SpeechSoundInfos(89)=(GroupName=ShouldFlank,KeyName=MakeAMove,SoundName="D_MCCREARY.FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(90)=(GroupName=ShouldFlank,KeyName=TakeEmFromTheSide,SoundName="D_MCCREARY.FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(91)=(GroupName=ShouldFlank,KeyName=GetMovingGottaGetTheseGuys,SoundName="D_MCCREARY.FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(92)=(GroupName=ShouldFlank,KeyName=GetAroundEm,SoundName="D_MCCREARY.FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(93)=(GroupName=ShouldFlank,KeyName=GetSomeoneOnTheFlank,SoundName="D_MCCREARY.FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the upper hand)
	SpeechSoundInfos(94)=(GroupName=CommentaryUpperHand,KeyName=MyLittleBrothersNeverGonnaBelieveThis,SoundName="D_MCCREARY.COLORDIALOG_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(95)=(GroupName=CommentaryUpperHand,KeyName=AnyoneGotAnyGrenades,SoundName="D_MCCREARY.COLORDIALOG_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Random Commentary (when pawn has the lower hand)
	SpeechSoundInfos(96)=(GroupName=CommentaryLowerHand,KeyName=WellThisIsADangFineMessToBeIn,SoundName="D_MCCREARY.COLORDIALOG_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(97)=(GroupName=CommentaryLowerHand,KeyName=MyUniformIsFeelingPrettyThin,SoundName="D_MCCREARY.COLORDIALOG_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(98)=(GroupName=CommentaryLowerHand,KeyName=ICantBelieveIGotMyselfIntoThis,SoundName="D_MCCREARY.COLORDIALOG_E",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(99)=(GroupName=CommentaryLowerHand,KeyName=ImGonnaHaveToForgetThis,SoundName="D_MCCREARY.COLORDIALOG_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(100)=(GroupName=CommentaryLowerHand,KeyName=ThisAintGonnaBeGoodForMyHealth,SoundName="D_MCCREARY.COLORDIALOG_G",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(101)=(GroupName=CommentaryLowerHand,KeyName=ThisIsntWhatIThoughtItWouldBe,SoundName="D_MCCREARY.COLORDIALOG_G",Volume=1.0,Pitch=1.0,Radius=500)

	// Outta the Way, Baker!
	SpeechSoundInfos(102)=(GroupName=OuttaTheWay,KeyName=BakerGetOuttaTheWay,SoundName="D_MCCREARY.PLAYERINTHEWAY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(103)=(GroupName=OuttaTheWay,KeyName=BakerWatchOut,SoundName="D_MCCREARY.PLAYERINTHEWAY_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Greetings	
	SpeechSoundInfos(104)=(GroupName=NonCombatGreeting,KeyName=StockedUpOnAmmo,SoundName="D_MCCREARY.USENONCOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(105)=(GroupName=NonCombatGreeting,KeyName=YouHaveAThingForSneaking,SoundName="D_MCCREARY.greeting_c",Volume=1.0,Pitch=1.0,Radius=500)		
	SpeechSoundInfos(106)=(GroupName=NonCombatGreeting,KeyName=ImReadyToKillSomeKrauts,SoundName="D_MCCREARY.USENONCOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(107)=(GroupName=NonCombatGreeting,KeyName=SomethingDoesntFeelRight,SoundName="D_MCCREARY.greeting_b",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(108)=(GroupName=NonCombatGreeting,KeyName=WereWastingLightHere,SoundName="D_MCCREARY.USENONCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)
	

	// Non-Combat Use
	SpeechSoundInfos(109)=(GroupName=NonCombatUse,KeyName=Yeah,SoundName="D_MCCREARY.greeting_e",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(110)=(GroupName=NonCombatUse,KeyName=NeedSomething,SoundName="D_MCCREARY.greeting_d",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(111)=(GroupName=NonCombatUse,KeyName=YeahWhat,SoundName="D_MCCREARY.greeting_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(112)=(GroupName=NonCombatUse,KeyName=WereWastingLightHere,SoundName="D_MCCREARY.USENONCOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Non-Combat Dismissals
	SpeechSoundInfos(113)=(GroupName=NonCombatDismissal,KeyName=WaitingOnYou,SoundName="D_MCCREARY.dismissal_b",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(114)=(GroupName=NonCombatDismissal,KeyName=TheSuspenseIsKillingMe,SoundName="D_MCCREARY.dismissal_d",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(115)=(GroupName=NonCombatDismissal,KeyName=IllBeReady,SoundName="D_MCCREARY.dismissal_a",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(116)=(GroupName=NonCombatDismissal,KeyName=Okay,SoundName="D_MCCREARY.dismissal_c",Volume=1.0,Pitch=1.0,Radius=500)	

	// Combat Use
	SpeechSoundInfos(117)=(GroupName=CombatUse,KeyName=What,SoundName="D_MCCREARY.USECOMBAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(118)=(GroupName=CombatUse,KeyName=BakerPointYourGunThatWay,SoundName="D_MCCREARY.USECOMBAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(119)=(GroupName=CombatUse,KeyName=JesusWhat,SoundName="D_MCCREARY.USECOMBAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Allies' Names
	SpeechSoundInfos(120)=(GroupName=Allen,KeyName=Allen,SoundName="D_MCCREARY.ALLEN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(121)=(GroupName=Baker,KeyName=Baker,SoundName="D_MCCREARY.BAKER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(122)=(GroupName=Corrion,KeyName=Corrion,SoundName="D_MCCREARY.CORRION_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(123)=(GroupName=Courtland,KeyName=Courtland,SoundName="D_MCCREARY.COURTLAND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(124)=(GroupName=Desola,KeyName=Desola,SoundName="D_MCCREARY.DESOLA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(125)=(GroupName=Garnett,KeyName=Garnett,SoundName="D_MCCREARY.GARNETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(126)=(GroupName=Hartsock,KeyName=Hartsock,SoundName="D_MCCREARY.HARTSOCK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(127)=(GroupName=Leggett,KeyName=Leggett,SoundName="D_MCCREARY.LEGGETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(128)=(GroupName=Mac,KeyName=Mac,SoundName="D_MCCREARY.MAC_A",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(70)=(GroupName=McCreary,KeyName=McCreary,SoundName="D_MCCREARY.MCCREARY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(129)=(GroupName=Muzza,KeyName=Muzza,SoundName="D_MCCREARY.MUZZA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(130)=(GroupName=Obrieski,KeyName=Obrieski,SoundName="D_MCCREARY.obrieski",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(131)=(GroupName=Risner,KeyName=Risner,SoundName="D_MCCREARY.RISNER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(132)=(GroupName=Zanovich,KeyName=Zanovich,SoundName="D_MCCREARY.ZANOVICH_A",Volume=1.0,Pitch=1.0,Radius=500)
}