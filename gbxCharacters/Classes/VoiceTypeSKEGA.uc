//----------------------------------------------------------------
// VoiceTypeSKEGA
//
// German Pawn for Skirmish games - in German Accent
//----------------------------------------------------------------
class VoiceTypeSKEGA extends VoiceType;

defaultproperties
{
	PackageName="SK_PAWN_EGA_A";
	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");

	// See Enemy Maneuvering
	SpeechSoundInfos(1)=(GroupName=EnemyMoving,KeyName=EnemyMovingA,SoundName="M_SEEENEMYMOVE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=EnemyMoving,KeyName=EnemyMovingB,SoundName="M_SEEENEMYMOVE_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(3)=(GroupName=EnemyMoving,KeyName=EnemyMovingC,SoundName="M_SEEENEMYMOVE_C",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(4)=(GroupName=EnemyMoving,KeyName=EnemyMovingD,SoundName="M_SEEENEMYMOVE_D",Volume=1.0,Pitch=1.0,Radius=500)	

	// First Enemy Sighted
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=EnemySightedA,SoundName="M_SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(6)=(GroupName=EnemySighted,KeyName=EnemySightedB,SoundName="M_SEEENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(7)=(GroupName=EnemySighted,KeyName=EnemySightedC,SoundName="M_SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(8)=(GroupName=EnemySighted,KeyName=EnemySightedD,SoundName="M_SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(9)=(GroupName=EnemySighted,KeyName=EnemySightedE,SoundName="M_SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(10)=(GroupName=EnemySighted,KeyName=EnemySightedF,SoundName="M_SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(11)=(GroupName=EnemySighted,KeyName=EnemySightedG,SoundName="M_SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500) 

	// See Enemy Fire Team
	SpeechSoundInfos(12)=(GroupName=EnemyFireTeam,KeyName=EnemyFireTeamA,SoundName="M_SEEENEMYFIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(13)=(GroupName=EnemyFireTeam,KeyName=EnemyFireTeamB,SoundName="M_SEEENEMYFIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(14)=(GroupName=EnemyFireTeam,KeyName=EnemyFireTeamC,SoundName="M_SEEENEMYFIRETEAM_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(15)=(GroupName=EnemyFireTeam,KeyName=EnemyFireTeamD,SoundName="M_SEEENEMYFIRETEAM_D",Volume=1.0,Pitch=1.0,Radius=500)

	// See MG42	
	SpeechSoundInfos(16)=(GroupName=SeeMG42,KeyName=SeeMG42A,SoundName="M_SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(17)=(GroupName=SeeMG42,KeyName=SeeMG42B,SoundName="M_SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(18)=(GroupName=SeeMG42,KeyName=SeeMG42C,SoundName="M_SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500)

	// See Enemy Tank
	SpeechSoundInfos(19)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankA,SoundName="M_SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(20)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankB,SoundName="M_SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(21)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankC,SoundName="M_SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(22)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankD,SoundName="M_SEEENEMYTANK_D",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(23)=(GroupName=SeeEnemyTank,KeyName=SeeEnemyTankE,SoundName="M_SEEENEMYTANK_F",Volume=1.0,Pitch=1.0,Radius=500)	

	// Mortar Sighted
	SpeechSoundInfos(24)=(GroupName=MortarTeam,KeyName=MortarTeamA,SoundName="M_SEEENEMYMORTARTEAM_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(25)=(GroupName=MortarTeam,KeyName=MortarTeamB,SoundName="M_SEEENEMYMORTARTEAM_B",Volume=1.0,Pitch=1.0,Radius=500)

	// MG42 Gunner killed
	SpeechSoundInfos(26)=(GroupName=MG42Killed,KeyName=MG42KilledA,SoundName="M_SEEMG42AKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(27)=(GroupName=MG42Killed,KeyName=MG42KilledB,SoundName="M_SEEMG42AKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(28)=(GroupName=MG42Killed,KeyName=MG42KilledC,SoundName="M_SEEMG42AKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)	

	// Tank killed
	SpeechSoundInfos(29)=(GroupName=TankKilled,KeyName=TankKilledA,SoundName="M_SEEENEMYTANKKILLED_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(30)=(GroupName=TankKilled,KeyName=TankKilledB,SoundName="M_SEEENEMYTANKKILLED_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(31)=(GroupName=TankKilled,KeyName=TankKilledC,SoundName="M_SEEENEMYTANKKILLED_C",Volume=1.0,Pitch=1.0,Radius=500)	

	// Enemy Killed (not my target)	
	SpeechSoundInfos(32)=(GroupName=EnemyKilled,KeyName=EnemyKilledA,SoundName="M_SEEENEMYDIE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(33)=(GroupName=EnemyKilled,KeyName=EnemyKilledB,SoundName="M_SEEENEMYDIE_A",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Confirmed Kill (my target)
	SpeechSoundInfos(34)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillA,SoundName="M_KILLENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(35)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillB,SoundName="M_KILLENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(36)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillC,SoundName="M_KILLENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(37)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillD,SoundName="M_KILLENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=ConfirmedKill,KeyName=ConfirmedKillE,SoundName="M_KILLENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Squad Killed
	SpeechSoundInfos(39)=(GroupName=SquadKilled,KeyName=SquadKilledA,SoundName="M_UNITDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)

	// All Known Enemies Eliminated
	SpeechSoundInfos(40)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadA,SoundName="M_ALLENEMIESDEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(41)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadB,SoundName="M_ALLENEMIESDEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(42)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadC,SoundName="M_ALLENEMIESDEAD_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(43)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadD,SoundName="M_ALLENEMIESDEAD_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(44)=(GroupName=AllEnemiesDead,KeyName=AllEnemiesDeadE,SoundName="M_ALLENEMIESDEAD_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Down
	SpeechSoundInfos(45)=(GroupName=BuddyDown,KeyName=AllyDownA,SoundName="M_ALLYDOWN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=BuddyDown,KeyName=AllyDownB,SoundName="M_ALLYDOWN_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally Hurt
	SpeechSoundInfos(47)=(GroupName=BuddyWounded,KeyName=AllyHurtA,SoundName="M_ALLYHURT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=BuddyWounded,KeyName=AllyHurtB,SoundName="M_ALLYHURT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Low Impact Wound
	SpeechSoundInfos(49)=(GroupName=LowImpactWound,KeyName=LowImpactWoundA,SoundName="M_PAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=LowImpactWound,KeyName=LowImpactWoundB,SoundName="M_PAIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(51)=(GroupName=LowImpactWound,KeyName=LowImpactWoundC,SoundName="M_PAIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=LowImpactWound,KeyName=LowImpactWoundD,SoundName="M_PAIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(53)=(GroupName=LowImpactWound,KeyName=LowImpactWoundE,SoundName="M_PAIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(54)=(GroupName=LowImpactWound,KeyName=LowImpactWoundF,SoundName="M_PAIN_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(55)=(GroupName=LowImpactWound,KeyName=LowImpactWoundG,SoundName="M_PAIN_G",Volume=1.0,Pitch=1.0,Radius=500)
	
	// Super Painful
	SpeechSoundInfos(56)=(GroupName=Wounded,KeyName=WoundedA,SoundName="M_SUPERPAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(57)=(GroupName=Wounded,KeyName=WoundedB,SoundName="M_SUPERPAIN_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Death
	SpeechSoundInfos(58)=(GroupName=Death,KeyName=DeathA,SoundName="M_DEATH_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Incoming Grenade
	SpeechSoundInfos(59)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeA,SoundName="M_INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(60)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeB,SoundName="M_INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(61)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeC,SoundName="M_INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(62)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeD,SoundName="M_INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(63)=(GroupName=IncomingGrenade,KeyName=IncomingGrenadeE,SoundName="M_INCOMINGGRENADE_e",Volume=1.0,Pitch=1.0,Radius=500)

	// Unusually Heavy Fire	
	SpeechSoundInfos(64)=(GroupName=HeavyFire,KeyName=HeavyFireA,SoundName="M_HEAVYFIRE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(65)=(GroupName=HeavyFire,KeyName=HeavyFireB,SoundName="M_HEAVYFIRE_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Suppressed
	SpeechSoundInfos(66)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedA,SoundName="M_ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(67)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedB,SoundName="M_ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(68)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedC,SoundName="M_ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(69)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedD,SoundName="M_ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(70)=(GroupName=EnemySuppressed,KeyName=EnemySuppressedE,SoundName="M_ENEMYSUPPRESSED_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(71)=(GroupName=EnemyUnsuppressed,KeyName=EnemyUnsuppressedA,SoundName="M_ENEMYUNSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(72)=(GroupName=EnemyUnsuppressed,KeyName=EnemyUnsuppressedB,SoundName="M_ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Flank The Enemy
	SpeechSoundInfos(73)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyA,SoundName="M_FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(74)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyB,SoundName="M_FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(75)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyC,SoundName="M_FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(76)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyD,SoundName="M_FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(77)=(GroupName=FlankTheEnemy,KeyName=FlankTheEnemyE,SoundName="M_FLANKENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Flanked By The Enemy
	SpeechSoundInfos(78)=(GroupName=Flanked,KeyName=FlankedA,SoundName="M_FLANKED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(79)=(GroupName=Flanked,KeyName=FlankedB,SoundName="M_FLANKED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(80)=(GroupName=Flanked,KeyName=FlankedC,SoundName="M_FLANKED_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Near Miss
	SpeechSoundInfos(81)=(GroupName=NearMiss,KeyName=NearMissA,SoundName="M_SEENEARMISS_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(82)=(GroupName=NearMiss,KeyName=NearMissB,SoundName="M_SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Exposed To Fire
	SpeechSoundInfos(83)=(GroupName=ExposedToFire,KeyName=ExposedToFireA,SoundName="M_EXPOSEDTOFIRE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(84)=(GroupName=ExposedToFire,KeyName=ExposedToFireB,SoundName="M_EXPOSEDTOFIRE_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Moving
	SpeechSoundInfos(85)=(GroupName=Moving,KeyName=MovingA,SoundName="M_MOVING_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Suppressing Enemy
	SpeechSoundInfos(86)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyA,SoundName="M_SUPPRESSINGENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(87)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyB,SoundName="M_SUPPRESSINGENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(88)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyC,SoundName="M_SUPPRESSINGENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(89)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyD,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(90)=(GroupName=SuppressingEnemy,KeyName=SuppressingEnemyE,SoundName="M_SUPPRESSINGENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Losing Allies Fast
	SpeechSoundInfos(91)=(GroupName=AlliesDying,KeyName=AlliesDyingA,SoundName="M_EVERYONEDYING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(92)=(GroupName=AlliesDying,KeyName=AlliesDyingB,SoundName="M_EVERYONEDYING_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Reloading	
	SpeechSoundInfos(93)=(GroupName=Reloading,KeyName=ReloadingA,SoundName="M_RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(94)=(GroupName=Reloading,KeyName=ReloadingB,SoundName="M_RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(95)=(GroupName=Reloading,KeyName=ReloadingC,SoundName="M_RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(96)=(GroupName=Reloading,KeyName=ReloadingD,SoundName="M_RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(97)=(GroupName=Reloading,KeyName=ReloadingE,SoundName="M_RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(98)=(GroupName=Reloading,KeyName=ReloadingF,SoundName="M_RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)	

	// Getting Up To Fire
	SpeechSoundInfos(99)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseA,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(100)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseB,SoundName="M_FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(101)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseC,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(102)=(GroupName=TargetOrderResponse,KeyName=TargetOrderResponseD,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Covering Fire (Used a while _after_ a target order has been given)
	SpeechSoundInfos(103)=(GroupName=CoveringFire,KeyName=CoveringFireA,SoundName="M_FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(104)=(GroupName=CoveringFire,KeyName=CoveringFireB,SoundName="M_FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(105)=(GroupName=CoveringFire,KeyName=CoveringFireC,SoundName="M_FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(106)=(GroupName=CoveringFire,KeyName=CoveringFireD,SoundName="M_FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(107)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeA,SoundName="M_THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(108)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeB,SoundName="M_THROWINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(109)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeC,SoundName="M_THROWINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(110)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenadeD,SoundName="M_THROWINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Adjusting Position
	SpeechSoundInfos(111)=(GroupName=AdjustingPosition,KeyName=AdjustingPositionA,SoundName="M_ADJUSTPOSITION_A",Volume=1.0,Pitch=1.0,Radius=500)

	// MeleeA
	SpeechSoundInfos(112)=(GroupName=Melee,KeyName=MeleeA,SoundName="M_MELEE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(113)=(GroupName=Melee,KeyName=MeleeB,SoundName="M_MELEE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(114)=(GroupName=Melee,KeyName=MeleeC,SoundName="M_MELEE_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Post Melee
	SpeechSoundInfos(115)=(GroupName=PostMelee,KeyName=PostMeleeA,SoundName="M_POSTMELEE_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Obey Sergeant
	SpeechSoundInfos(116)=(GroupName=OrderResponse,KeyName=OrderResponseA,SoundName="M_OBEYSERGEANT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(117)=(GroupName=OrderResponse,KeyName=OrderResponseB,SoundName="M_OBEYSERGEANT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Obey Fire Team Lead
	SpeechSoundInfos(118)=(GroupName=OrderResponse,KeyName=OrderResponseD,SoundName="M_OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(119)=(GroupName=OrderResponse,KeyName=OrderResponseE,SoundName="M_OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(120)=(GroupName=OrderResponse,KeyName=OrderResponseF,SoundName="M_OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Move Complete
	SpeechSoundInfos(121)=(GroupName=MoveComplete,KeyName=MoveCompleteA,SoundName="M_DONEMOVING_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Killed Target
	SpeechSoundInfos(122)=(GroupName=KilledTarget,KeyName=KilledTargetA,SoundName="M_KILLEDTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(123)=(GroupName=KilledTarget,KeyName=KilledTargetB,SoundName="M_KILLEDTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(124)=(GroupName=KilledTarget,KeyName=KilledTargetC,SoundName="M_KILLEDTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Fall-in Complete
	SpeechSoundInfos(125)=(GroupName=FallinComplete,KeyName=FallinCompleteA,SoundName="M_COMPLETEFALLIN_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Cant Reach Ordered Position
	SpeechSoundInfos(126)=(GroupName=CantReachPosition,KeyName=CantReachPositionA,SoundName="M_CANTREACH_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(127)=(GroupName=CantReachPosition,KeyName=CantReachPositionB,SoundName="M_CANTREACH_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(128)=(GroupName=CantReachPosition,KeyName=CantReachPositionC,SoundName="M_CANTREACH_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Can't Hit Assigned Target	
	SpeechSoundInfos(129)=(GroupName=CantHitTarget,KeyName=CantHitTargetA,SoundName="M_CANTFIREONTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(130)=(GroupName=CantHitTarget,KeyName=CantHitTargetB,SoundName="M_CANTFIREONTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(131)=(GroupName=CantHitTarget,KeyName=CantHitTargetC,SoundName="M_CANTFIREONTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Can't Assault Assigned Target
	SpeechSoundInfos(132)=(GroupName=CantAssaultTarget,KeyName=CantAssaultTargetA,SoundName="M_CANTASSAULTTARGET_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(133)=(GroupName=CantAssaultTarget,KeyName=CantAssaultTargetB,SoundName="M_CANTASSAULTTARGET_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(134)=(GroupName=CantAssaultTarget,KeyName=CantAssaultTargetC,SoundName="M_CANTASSAULTTARGET_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Cant Damage Tank With Targeted Team
	SpeechSoundInfos(135)=(GroupName=CantDamageTank,KeyName=CantDamageTankA,SoundName="M_CANTKILL_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Bombs
	SpeechSoundInfos(136)=(GroupName=Bombs,KeyName=BombsA,SoundName="M_BOMBS_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Retreat
	SpeechSoundInfos(137)=(GroupName=Retreat,KeyName=RetreatA,SoundName="M_RETREAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(138)=(GroupName=Retreat,KeyName=RetreatB,SoundName="M_RETREAT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Retreat
	SpeechSoundInfos(139)=(GroupName=EnemyRetreat,KeyName=EnemyRetreatA,SoundName="M_ENEMYRETREAT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(140)=(GroupName=EnemyRetreat,KeyName=EnemyRetreatB,SoundName="M_ENEMYRETREAT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(141)=(GroupName=EnemyRetreat,KeyName=EnemyRetreatC,SoundName="M_ENEMYRETREAT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Counter Attack
	SpeechSoundInfos(142)=(GroupName=CounterAttack,KeyName=CounterAttackA,SoundName="M_COUNTERATTACK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(143)=(GroupName=CounterAttack,KeyName=CounterAttackB,SoundName="M_COUNTERATTACK_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Heard A Noise
	SpeechSoundInfos(144)=(GroupName=HeardNoise,KeyName=HeardNoiseA,SoundName="M_HEARDNOISE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(145)=(GroupName=HeardNoise,KeyName=HeardNoiseB,SoundName="M_HEARDNOISE_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Ally In Line Of Fire
	SpeechSoundInfos(146)=(GroupName=OuttaTheWay,KeyName=OuttaTheWayA,SoundName="M_INMYLINEOFFIRE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(147)=(GroupName=OuttaTheWay,KeyName=OuttaTheWayB,SoundName="M_INMYLINEOFFIRE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(148)=(GroupName=OuttaTheWay,KeyName=OuttaTheWayC,SoundName="M_INMYLINEOFFIRE_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Horror
	SpeechSoundInfos(149)=(GroupName=Horror,KeyName=Red,SoundName="M_HORROR_A",Volume=1.0,Pitch=1.0,Radius=500)
}
