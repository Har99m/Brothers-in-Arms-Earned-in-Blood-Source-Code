class VoiceTypeMac extends VoiceType;



defaultproperties
{
	PackageName="BD_MAC"
	PlayerSayingMyNameString="BD_HARTSOCK.L_mac_A"
	Player2SayingMyNameString="BD_BAKER.L_mac_A"

	SpeechSoundInfos(0)=(GroupName=Dummy,KeyName=Dummy,Sound=None,Volume=1.0,Pitch=1.0,Radius=500)	

	// Enemy Sighted
	SpeechSoundInfos(1)=(GroupName=EnemySighted,KeyName=Krauts,SoundName="D_MAC.SEEENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(2)=(GroupName=EnemySighted,KeyName=WeGotKrauts,SoundName="D_MAC.SEEENEMY_C",Volume=1.0,Pitch=1.0,Radius=500) 
	SpeechSoundInfos(3)=(GroupName=EnemySighted,KeyName=ShitKrauts,SoundName="D_MAC.SEEENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(4)=(GroupName=EnemySighted,KeyName=Targets,SoundName="D_MAC.SEEENEMY_E",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(5)=(GroupName=EnemySighted,KeyName=WatchOut,SoundName="D_MAC.SEEENEMY_F",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(6)=(GroupName=EnemySighted,KeyName=Contact,SoundName="D_MAC.SEEENEMY_G",Volume=1.0,Pitch=1.0,Radius=500)	

	// MG Sighted	
	SpeechSoundInfos(7)=(GroupName=MGSighted,KeyName=MachineGun,SoundName="D_MAC.SEEMG42A_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(8)=(GroupName=MGSighted,KeyName=OhShitMG42_,SoundName="D_MAC.SEEMG42A_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(9)=(GroupName=MGSighted,KeyName=MG,SoundName="D_MAC.SEEMG42A_C",Volume=1.0,Pitch=1.0,Radius=500)	

	// AT Sighted
	SpeechSoundInfos(10)=(GroupName=ATSighted,KeyName=AT,SoundName="D_MAC.SEEENEMYATGUN_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(11)=(GroupName=ATSighted,KeyName=ATGun,SoundName="D_MAC.SEEENEMYATGUN_B",Volume=1.0,Pitch=1.0,Radius=500)	

	// Tank Sighted
	SpeechSoundInfos(12)=(GroupName=TankSighted,KeyName=Panzers,SoundName="D_MAC.SEEENEMYTANK_A",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(13)=(GroupName=TankSighted,KeyName=ThatsNotOurTank,SoundName="D_MAC.SEEENEMYTANK_B",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(14)=(GroupName=TankSighted,KeyName=Armor,SoundName="D_MAC.SEEENEMYTANK_C",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(15)=(GroupName=TankSighted,KeyName=Tank,SoundName="D_MAC.SEEENEMYTANK_E",Volume=1.0,Pitch=1.0,Radius=500)	

	// Warn Player to Get Down
	SpeechSoundInfos(16)=(GroupName=WarnPlayerGetDown,KeyName=BakerGetDown,SoundName="D_MAC.SEENEARMISS_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Incoming Grenade
	SpeechSoundInfos(17)=(GroupName=IncomingGrenade,KeyName=Incoming,SoundName="D_MAC.INCOMINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(18)=(GroupName=IncomingGrenade,KeyName=Grenade_A,SoundName="D_MAC.INCOMINGGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(19)=(GroupName=IncomingGrenade,KeyName=Grenade_B,SoundName="D_MAC.INCOMINGGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(20)=(GroupName=IncomingGrenade,KeyName=GetDownGrenade,SoundName="D_MAC.INCOMINGGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(21)=(GroupName=IncomingGrenade,KeyName=OhShitGrenade,SoundName="D_MAC.INCOMINGGRENADE_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Outgoing Grenade ("Fire in the hole!")
	SpeechSoundInfos(22)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="D_MAC.THROWINGGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Reloading	
	SpeechSoundInfos(23)=(GroupName=Reloading,KeyName=Reloading_A,SoundName="D_MAC.RELOADING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(24)=(GroupName=Reloading,KeyName=Reloading_B,SoundName="D_MAC.RELOADING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(25)=(GroupName=Reloading,KeyName=ImOut,SoundName="D_MAC.RELOADING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(26)=(GroupName=Reloading,KeyName=CoverMeReloading,SoundName="D_MAC.RELOADING_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(27)=(GroupName=Reloading,KeyName=ImOutImOut,SoundName="D_MAC.RELOADING_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(28)=(GroupName=Reloading,KeyName=ShitImOut,SoundName="D_MAC.RELOADING_F",Volume=1.0,Pitch=1.0,Radius=500)	

	// Obey Move Order (Leader)	
	// N/A

	// Obey Generic Order (Follower)
	SpeechSoundInfos(29)=(GroupName=OrderResponse,KeyName=RogerThat,SoundName="D_MAC.OBEYFIRETEAMLEAD_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(30)=(GroupName=OrderResponse,KeyName=GotIt,SoundName="D_MAC.OBEYFIRETEAMLEAD_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(31)=(GroupName=OrderResponse,KeyName=Roger,SoundName="D_MAC.OBEYFIRETEAMLEAD_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Obey Target Order (Follower)
	SpeechSoundInfos(32)=(GroupName=TargetOrderResponse,KeyName=Firing,SoundName="D_MAC.FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(33)=(GroupName=TargetOrderResponse,KeyName=HereWeGo,SoundName="D_MAC.FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(34)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_A,SoundName="D_MAC.FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(35)=(GroupName=TargetOrderResponse,KeyName=CoveringFire_B,SoundName="D_MAC.FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Covering Fire (Used a while _after_ a target order has been given)
	SpeechSoundInfos(36)=(GroupName=CoveringFire,KeyName=Firing,SoundName="D_MAC.FIRING_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(37)=(GroupName=CoveringFire,KeyName=HereWeGo,SoundName="D_MAC.FIRING_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=CoveringFire,KeyName=CoveringFire_A,SoundName="D_MAC.FIRING_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(39)=(GroupName=CoveringFire,KeyName=CoveringFire_B,SoundName="D_MAC.FIRING_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Suppressed
	SpeechSoundInfos(40)=(GroupName=EnemySuppressed,KeyName=GotEmPinned,SoundName="D_MAC.ENEMYSUPPRESSED_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(41)=(GroupName=EnemySuppressed,KeyName=PinnedEm,SoundName="D_MAC.ENEMYSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(42)=(GroupName=EnemySuppressed,KeyName=PressuresOnEm,SoundName="D_MAC.ENEMYSUPPRESSED_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(43)=(GroupName=EnemySuppressed,KeyName=TheyreSuppressed,SoundName="D_MAC.ENEMYSUPPRESSED_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Enemy Unsuppressed
	SpeechSoundInfos(44)=(GroupName=EnemyUnsuppressed,KeyName=KeepShooting,SoundName="D_MAC.ENEMYUNSUPPRESSED_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Should Flank
	SpeechSoundInfos(45)=(GroupName=ShouldFlank,KeyName=WeGottaGetAroundEm,SoundName="D_MAC.FLANKENEMY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=ShouldFlank,KeyName=FlankEm_A,SoundName="D_MAC.FLANKENEMY_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(47)=(GroupName=ShouldFlank,KeyName=GetOnTheirFlank,SoundName="D_MAC.FLANKENEMY_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(48)=(GroupName=ShouldFlank,KeyName=FlankEm_B,SoundName="D_MAC.FLANKENEMY_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Allies' Names
	SpeechSoundInfos(49)=(GroupName=Allen,KeyName=Allen,SoundName="D_MAC.ALLEN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=Baker,KeyName=Baker,SoundName="D_MAC.BAKER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(51)=(GroupName=Corrion,KeyName=Corrion,SoundName="D_MAC.CORRION_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(52)=(GroupName=Courtland,KeyName=Courtland,SoundName="D_MAC.COURTLAND_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(53)=(GroupName=Desola,KeyName=Desola,SoundName="D_MAC.DESOLA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(54)=(GroupName=Garnett,KeyName=Garnett,SoundName="D_MAC.GARNETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(55)=(GroupName=Hartsock,KeyName=Hartsock,SoundName="D_MAC.HARTSOCK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(56)=(GroupName=Leggett,KeyName=Leggett,SoundName="D_MAC.LEGGETT_A",Volume=1.0,Pitch=1.0,Radius=500)
	//SpeechSoundInfos(106)=(GroupName=Mac,KeyName=Mac,SoundName="D_MAC.MAC_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(57)=(GroupName=McCreary,KeyName=McCreary,SoundName="D_MAC.MCCREARY_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(58)=(GroupName=Muzza,KeyName=Muzza,SoundName="D_MAC.MUZZA_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(59)=(GroupName=Obrieski,KeyName=Obrieski,SoundName="D_MAC.OBREISKI_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(60)=(GroupName=Risner,KeyName=Risner,SoundName="D_MAC.RISNER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(61)=(GroupName=Zanovich,KeyName=Zanovich,SoundName="D_MAC.ZANOVICH_A",Volume=1.0,Pitch=1.0,Radius=500)
}
