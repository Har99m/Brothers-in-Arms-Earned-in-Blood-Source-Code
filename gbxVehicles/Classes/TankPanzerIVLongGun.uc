class TankPanzerIVLongGun extends TankPanzerIV;


simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_de.de_tank_panzer_IV_long_gun", class'Mesh' ) );

	super(Tank).PreBeginPlay();
}

simulated function SetupTracks()
{
	Skins.Length = 4;
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_IV_gbx", class'GbxShaderMaterial' ) );
	Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_IV_alpha_gbx", class'GbxShaderMaterial' ) );
	Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_track_left", class'GbxShaderMaterial' ) );
	Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_track_right", class'GbxShaderMaterial' ) );

	LeftTrackTextureIndex = 2;
	RightTrackTextureIndex = 3;

	super(Tank).SetupTracks();
}

simulated function BeginPlay()
{
	SetPhysics(PHYS_Karma);
}

function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	local int InitialHealth;

	InitialHealth = Health;

	Super.TakeDamage(Damage, instigatedBy, Hitlocation, Momentum, DamageType, HitBoxName);

	if ((InitialHealth > 0) && (Health <= 0))  // did we just now die?
	{
		// swap the skins out for the damaged versions...
		Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_dmg_alpha_gbx", class'GbxShaderMaterial' ) );
		Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_dmg_track_left", class'GbxShaderMaterial' ) );
		Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_dmg_track_right", class'GbxShaderMaterial' ) );
	}
	else if (float(Health) <= (float(default.Health) * 0.5f))  // tank more than 50% dead
	{
		if (!bForceHatchOpen && !bDisablePlayerUseableTriggers)
		{
			MyTankGrenadeTrigger.bDisabled = false;  // enable the tank grenaded trigger

			bForceHatchOpen = true;

			StopAnimating(true);  // clear all the animation channels (since the firing animation can mess up the blending of the hatch)

			bWaitingHatchOpenAnimEnd = true;

			if (CommanderPawn != None)
			{
				if (CommanderPawn.Health > 0)  // still alive?
					CommanderPawn.KillCommander(instigatedBy, DamageType);
				else
					PlayAnim(TankHatchOpenIdleAnim, 10.0f);  // open the hatch
			}
			else
			{
				PlayAnim(TankHatchOpenIdleAnim, 10.0f);  // open the hatch
			}
		}
	}
}


defaultproperties
{
	DrawType=DT_Mesh
	Mesh=None  // use DymamicLoadObject instead
	EditorMeshName="k_vehicle_de.de_tank_panzer_IV_long_gun"
    Physics=PHYS_None

	Health=5

	CharacterSetupClass=class'CharacterSetupGermany'

	MainGunEmitterOffset=(X=10,Y=0,Z=0)
}
