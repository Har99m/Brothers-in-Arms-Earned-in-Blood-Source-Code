//----------------------------------------------------------------
// VoiceTypeSPGermanF
//----------------------------------------------------------------
class VoiceTypeSPGermanF extends VoiceType;

// TODO: replace german_battle_com with real sounds
defaultproperties
{
	PackageName="BD_SP_GER_F";

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");

	// See Enemy Maneuvering
	SpeechSoundInfos(1)=(GroupName=EnemyMoving,KeyName=EnemyMovingA,SoundName="M_SEEENEMYMOVE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(2)=(GroupName=EnemyMoving,KeyName=EnemyMovingB,SoundName="M_SEEENEMYMOVE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(3)=(GroupName=EnemyMoving,KeyName=EnemyMovingC,SoundName="M_SEEENEMYMOVE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(4)=(GroupName=EnemyMoving,KeyName=EnemyMovingD,SoundName="M_SEEENEMYMOVE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// First Enemy Sighted
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=EnemySightedA,SoundName="M_SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(6)=(GroupName=EnemySighted,KeyName=EnemySightedB,SoundName="M_SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(7)=(GroupName=EnemySighted,KeyName=EnemySightedC,SoundName="M_SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(8)=(GroupName=EnemySighted,KeyName=EnemySightedD,SoundName="M_SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(9)=(GroupName=EnemySighted,KeyName=EnemySightedE,SoundName="M_SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 
	SpeechSoundInfos(10)=(GroupName=EnemySighted,KeyName=EnemySightedF,SoundName="M_SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(11)=(GroupName=EnemySighted,KeyName=EnemySightedG,SoundName="M_SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true) 

	// See Enemy Fire Team
	SpeechSoundInfos(12)=(GroupName=EnemyFireTeam,KeyName=EnemyFireTeamA,SoundName="M_SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(13)=(GroupName=EnemyFireTeam,KeyName=EnemyFireTeamB,SoundName="M_SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// See MG42	
	SpeechSoundInfos(14)=(GroupName=SeeMG42,KeyName=SeeMG42A,SoundName="M_SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(15)=(GroupName=SeeMG42,KeyName=SeeMG42B,SoundName="M_SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(16)=(GroupName=SeeMG42,KeyName=SeeMG42C,SoundName="M_SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// See Enemy AT Gun
	SpeechSoundInfos(17)=(GroupName=SeeAT,KeyName=SeeATA,SoundName="M_SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(18)=(GroupName=SeeAT,KeyName=SeeATB,SoundName="M_SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// See Enemy Tank
	SpeechSoundInfos(19)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankA,SoundName="M_SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(20)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankB,SoundName="M_SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(21)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankC,SoundName="M_SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(22)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankD,SoundName="M_SEEENEMYTANK_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(23)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankE,SoundName="M_SEEENEMYTANK_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Mortar Sighted
	SpeechSoundInfos(24)=(GroupName=MortarTeam,KeyName=MortarTeamA,SoundName="M_SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(25)=(GroupName=MortarTeam,KeyName=MortarTeamB,SoundName="M_SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Panzerfaust / Bazooka Sighted
	SpeechSoundInfos(26)=(GroupName=RocketLauncherSighted,KeyName=RocketLauncherSightedA,SoundName="M_SEEPANZERFAUST_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// MG42 Gunner killed
	SpeechSoundInfos(27)=(GroupName=MG42Killed,KeyName=MG42KilledA,SoundName="M_SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(28)=(GroupName=MG42Killed,KeyName=MG42KilledB,SoundName="M_SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(29)=(GroupName=MG42Killed,KeyName=MG42KilledC,SoundName="M_SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Tank killed
	SpeechSoundInfos(30)=(GroupName=TankKilled,KeyName=TankKilledA,SoundName="M_SEEENEMYTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(31)=(GroupName=TankKilled,KeyName=TankKilledB,SoundName="M_SEEENEMYTANKKILLED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	
	SpeechSoundInfos(32)=(GroupName=TankKilled,KeyName=TankKilledC,SoundName="M_SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)	

	// Enemy Rocket Launcher Killed
	SpeechSoundInfos(33)=(GroupName=EnemyRocketLauncherKilled,KeyName=EnemyRocketLauncherKilledA,SoundName="M_SEEPANZERFAUSTKILLED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Killed (not my target)	
	SpeechSoundInfos(34)=(GroupName=EnemyKilled,KeyName=EnemyKilledA,SoundName="M_SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(35)=(GroupName=EnemyKilled,KeyName=EnemyKilledB,SoundName="M_SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	
	// Confirmed Kill (my target)
	SpeechSoundInfos(36)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillA,SoundName="M_KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(37)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillB,SoundName="M_KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(38)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillC,SoundName="M_KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(39)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillD,SoundName="M_KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(40)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillE,SoundName="M_KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Squad Killed
	SpeechSoundInfos(41)=(GroupName=SquadKilled,KeyName=SquadKilledA,SoundName="M_UNITDEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// All Known Enemies Eliminated
	SpeechSoundInfos(42)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadA,SoundName="M_ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(43)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadB,SoundName="M_ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(44)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadC,SoundName="M_ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(45)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadD,SoundName="M_ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(46)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadE,SoundName="M_ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Ally Down
	SpeechSoundInfos(47)=(GroupName=BuddyDown,KeyName=AllyDownA,SoundName="M_ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(48)=(GroupName=BuddyDown,KeyName=AllyDownB,SoundName="M_ALLYDOWN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Ally Hurt
	SpeechSoundInfos(49)=(GroupName=BuddyWounded,KeyName=AllyHurtA,SoundName="M_ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(50)=(GroupName=BuddyWounded,KeyName=AllyHurtB,SoundName="M_ALLYHURT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Low Impact Wound
	SpeechSoundInfos(51)=(GroupName=LowImpactWound,KeyName=LowImpactWoundA,SoundName="M_PAIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(52)=(GroupName=LowImpactWound,KeyName=LowImpactWoundB,SoundName="M_PAIN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(53)=(GroupName=LowImpactWound,KeyName=LowImpactWoundC,SoundName="M_PAIN_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(54)=(GroupName=LowImpactWound,KeyName=LowImpactWoundD,SoundName="M_PAIN_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(55)=(GroupName=LowImpactWound,KeyName=LowImpactWoundE,SoundName="M_PAIN_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(56)=(GroupName=LowImpactWound,KeyName=LowImpactWoundF,SoundName="M_PAIN_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(57)=(GroupName=LowImpactWound,KeyName=LowImpactWoundG,SoundName="M_PAIN_G",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Death
	SpeechSoundInfos(58)=(GroupName=Death,KeyName=DeathA,SoundName="M_DEATH_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(59)=(GroupName=Death,KeyName=DeathB,SoundName="M_SUPERPAIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(60)=(GroupName=Death,KeyName=DeathC,SoundName="M_SUPERPAIN_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Incoming Grenade
	SpeechSoundInfos(61)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeA,SoundName="M_INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(62)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeB,SoundName="M_INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(63)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeC,SoundName="M_INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(64)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeD,SoundName="M_INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(65)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeE,SoundName="M_INCOMINGGRENADE_e",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Unusually Heavy Fire	
	SpeechSoundInfos(66)=(GroupName=HeavyFire,KeyName=HeavyFireA,SoundName="M_HEAVYFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(67)=(GroupName=HeavyFire,KeyName=HeavyFireB,SoundName="M_HEAVYFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Suppressed
	SpeechSoundInfos(68)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedA,SoundName="M_ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(69)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedB,SoundName="M_ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(70)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedC,SoundName="M_ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(71)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedD,SoundName="M_ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(72)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedE,SoundName="M_ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Enemy Unsuppressed
	SpeechSoundInfos(73)=(GroupName=EnemyUnsuppressed,KeyName=EnemyUnsuppressedA,SoundName="M_ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(74)=(GroupName=EnemyUnsuppressed,KeyName=EnemyUnsuppressedB,SoundName="M_ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Flank The Enemy
	SpeechSoundInfos(75)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyA,SoundName="M_FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(76)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyB,SoundName="M_FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(77)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyC,SoundName="M_FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(78)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyD,SoundName="M_FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(79)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyE,SoundName="M_FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Flanked By The Enemy
	SpeechSoundInfos(80)=(GroupName=Flanked,KeyName=FlankedA,SoundName="M_FLANKED_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(81)=(GroupName=Flanked,KeyName=FlankedB,SoundName="M_FLANKED_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(82)=(GroupName=Flanked,KeyName=FlankedC,SoundName="M_FLANKED_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Near Miss
	SpeechSoundInfos(83)=(GroupName=NearMiss,KeyName=NearMissA,SoundName="M_SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(84)=(GroupName=NearMiss,KeyName=NearMissB,SoundName="M_SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Exposed To Fire
	SpeechSoundInfos(85)=(GroupName=ExposedToFire,KeyName=ExposedToFireA,SoundName="M_EXPOSEDTOFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(86)=(GroupName=ExposedToFire,KeyName=ExposedToFireB,SoundName="M_EXPOSEDTOFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Moving
	SpeechSoundInfos(87)=(GroupName=Moving,KeyName=MovingA,SoundName="M_MOVING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Suppressing Enemy
	SpeechSoundInfos(88)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyA,SoundName="M_SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(89)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyB,SoundName="M_SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(90)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyC,SoundName="M_SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(91)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyD,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(92)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyE,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Losing Allies Fast
	SpeechSoundInfos(93)=(GroupName=AlliesDying,KeyName=AlliesDyingA,SoundName="M_EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(94)=(GroupName=AlliesDying,KeyName=AlliesDyingB,SoundName="M_EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Reloading	
	SpeechSoundInfos(95)=(GroupName=Reloading,KeyName=ReloadingA,SoundName="M_RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(96)=(GroupName=Reloading,KeyName=ReloadingB,SoundName="M_RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(97)=(GroupName=Reloading,KeyName=ReloadingC,SoundName="M_RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(98)=(GroupName=Reloading,KeyName=ReloadingD,SoundName="M_RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(99)=(GroupName=Reloading,KeyName=ReloadingE,SoundName="M_RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	
	SpeechSoundInfos(100)=(GroupName=Reloading,KeyName=ReloadingF,SoundName="M_RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)	

	// Getting Up To Fire
	SpeechSoundInfos(101)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseA,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(102)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseB,SoundName="M_FIRING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(103)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseC,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(104)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseD,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Covering Fire (Used a while _after_ a target order has been given)
	SpeechSoundInfos(105)=(GroupName=CoveringFire,KeyName=CoveringFireA,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(106)=(GroupName=CoveringFire,KeyName=CoveringFireB,SoundName="M_FIRING_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(107)=(GroupName=CoveringFire,KeyName=CoveringFireC,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(108)=(GroupName=CoveringFire,KeyName=CoveringFireD,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(109)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeA,SoundName="M_THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(110)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeB,SoundName="M_THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(111)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeC,SoundName="M_THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(112)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeD,SoundName="M_THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Adjusting Position
	SpeechSoundInfos(113)=(GroupName=AdjustingPosition,KeyName=AdjustingPositionA,SoundName="M_ADJUSTPOSITION_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// MeleeA
	SpeechSoundInfos(114)=(GroupName=Melee,KeyName=MeleeA,SoundName="M_MELEE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(115)=(GroupName=Melee,KeyName=MeleeB,SoundName="M_MELEE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)
	SpeechSoundInfos(116)=(GroupName=Melee,KeyName=MeleeC,SoundName="M_MELEE_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=true)

	// Post Melee
	SpeechSoundInfos(117)=(GroupName=PostMelee,KeyName=PostMeleeA,SoundName="M_POSTMELEE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Obey Sergeant
	SpeechSoundInfos(118)=(GroupName=OrderResponse,KeyName=OrderResponseA,SoundName="M_OBEYSERGEANT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(119)=(GroupName=OrderResponse,KeyName=OrderResponseB,SoundName="M_OBEYSERGEANT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Obey Fire Team Lead
	SpeechSoundInfos(120)=(GroupName=OrderResponse,KeyName=OrderResponseD,SoundName="M_OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(121)=(GroupName=OrderResponse,KeyName=OrderResponseE,SoundName="M_OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(122)=(GroupName=OrderResponse,KeyName=OrderResponseF,SoundName="M_OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Move Complete
	SpeechSoundInfos(123)=(GroupName=MoveComplete,KeyName=MoveCompleteA,SoundName="M_DONEMOVING_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Killed Target
	SpeechSoundInfos(124)=(GroupName=KilledTarget,KeyName=KilledTargetA,SoundName="M_KILLEDTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(125)=(GroupName=KilledTarget,KeyName=KilledTargetB,SoundName="M_KILLEDTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(126)=(GroupName=KilledTarget,KeyName=KilledTargetC,SoundName="M_KILLEDTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Fall-in Complete
	SpeechSoundInfos(127)=(GroupName=FallinComplete,KeyName=FallinCompleteA,SoundName="M_COMPLETEFALLIN_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Cant Reach Ordered Position
	SpeechSoundInfos(128)=(GroupName=CantReachPosition,KeyName=CantReachPositionA,SoundName="M_CANTREACH_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(129)=(GroupName=CantReachPosition,KeyName=CantReachPositionB,SoundName="M_CANTREACH_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(130)=(GroupName=CantReachPosition,KeyName=CantReachPositionC,SoundName="M_CANTREACH_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Can't Hit Assigned Target	
	SpeechSoundInfos(131)=(GroupName=CantHitTarget,KeyName=CantHitTargetA,SoundName="M_CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(132)=(GroupName=CantHitTarget,KeyName=CantHitTargetB,SoundName="M_CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(133)=(GroupName=CantHitTarget,KeyName=CantHitTargetC,SoundName="M_CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Can't Assault Assigned Target
	SpeechSoundInfos(134)=(GroupName=CantAssaultTarget,KeyName=CantAssaultTargetA,SoundName="M_CANTASSAULTTARGET_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(135)=(GroupName=CantAssaultTarget,KeyName=CantAssaultTargetB,SoundName="M_CANTASSAULTTARGET_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(136)=(GroupName=CantAssaultTarget,KeyName=CantAssaultTargetC,SoundName="M_CANTASSAULTTARGET_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Cant Damage Tank With Targeted Team
	SpeechSoundInfos(137)=(GroupName=CantDamageTank,KeyName=CantDamageTankA,SoundName="M_CANTKILL_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Bombs
	SpeechSoundInfos(138)=(GroupName=Bombs,KeyName=BombsA,SoundName="M_BOMBS_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Retreat
	SpeechSoundInfos(139)=(GroupName=Retreat,KeyName=RetreatA,SoundName="M_RETREAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(140)=(GroupName=Retreat,KeyName=RetreatB,SoundName="M_RETREAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Enemy Retreat
	SpeechSoundInfos(141)=(GroupName=EnemyRetreat,KeyName=EnemyRetreatA,SoundName="M_ENEMYRETREAT_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(142)=(GroupName=EnemyRetreat,KeyName=EnemyRetreatB,SoundName="M_ENEMYRETREAT_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(143)=(GroupName=EnemyRetreat,KeyName=EnemyRetreatC,SoundName="M_ENEMYRETREAT_C",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Counter Attack
	SpeechSoundInfos(144)=(GroupName=CounterAttack,KeyName=CounterAttackA,SoundName="M_COUNTERATTACK_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(145)=(GroupName=CounterAttack,KeyName=CounterAttackB,SoundName="M_COUNTERATTACK_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Heard A Noise
	SpeechSoundInfos(146)=(GroupName=HeardNoise,KeyName=HeardNoiseA,SoundName="M_HEARDNOISE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(147)=(GroupName=HeardNoise,KeyName=HeardNoiseB,SoundName="M_HEARDNOISE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Ally In Line Of Fire
	SpeechSoundInfos(148)=(GroupName=OuttaTheWay,KeyName=OuttaTheWayA,SoundName="M_INMYLINEOFFIRE_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
	SpeechSoundInfos(149)=(GroupName=OuttaTheWay,KeyName=OuttaTheWayB,SoundName="M_INMYLINEOFFIRE_B",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)

	// Horror
	SpeechSoundInfos(150)=(GroupName=Horror,KeyName=Red,SoundName="M_HORROR_A",Volume=1.0,Pitch=1.0,Radius=500,bPreload=false)
}