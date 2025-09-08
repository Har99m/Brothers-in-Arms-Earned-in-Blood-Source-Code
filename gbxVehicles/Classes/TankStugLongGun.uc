class TankStugLongGun extends TankStug;


simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_de.de_tank_stug_long_gun", class'Mesh' ) );

	super(Tank).PreBeginPlay();
}

simulated function SetupTracks()
{
	Skins.Length = 6;
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_gbx", class'GbxShaderMaterial' ) );
	Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_track_left_gbx", class'GbxShaderMaterial' ) );
	Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_track_right_gbx", class'GbxShaderMaterial' ) );
	Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_alpha_gbx", class'GbxShaderMaterial' ) );
	Skins[4] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_gun_misc_gbx", class'GbxShaderMaterial' ) );
	Skins[5] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_gun_gbx", class'GbxShaderMaterial' ) );

	LeftTrackTextureIndex = 1;
	RightTrackTextureIndex = 2;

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
		Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_track_left", class'GbxShaderMaterial' ) );
		Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_track_right", class'GbxShaderMaterial' ) );
		Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_alpha_gbx", class'GbxShaderMaterial' ) );
	}
	else if (float(Health) <= (float(default.Health) * 0.5f))  // tank more than 50% dead
	{
		if (!bForceHatchOpen && !bDisablePlayerUseableTriggers)
		{
			MyTankGrenadeTrigger.bDisabled = false;  // enable the tank grenaded trigger

			bForceHatchOpen = true;

			StopAnimating(true);  // clear all the animation channels (since the firing animation can mess up the blending of the hatch)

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
	EditorMeshName="k_vehicle_de.de_tank_stug_long_gun"
    Physics=PHYS_None

	CharacterSetupClass=class'CharacterSetupGermany'
}
