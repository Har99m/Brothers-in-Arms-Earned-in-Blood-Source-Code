// This is the bomb object that is in the world for player's to target in explosive mcguffin missions
class gbxMPGammonBomb extends gbxGammonBomb
	placeable;

#exec OBJ LOAD FILE=..\staticmesh\s_npc_item_us.usx

// properties
var() ETeamIdentifier BombingTeam;

var Material  PlaceableMaterial;
var Material  DefusableMaterial;

// internal state
var PlayerController BombingPlayer;
var Trigger TriggerToNotify;
var bool bDisarmed, bExploded;

var byte  GlowAlphaMin; // Minimum alpha value
var byte  GlowAlphaMax; // Maximum alpha value
var float GlowFreq;     // Multiply time by this before calling cosine on it to get alpha

var HUDClockIcon Clock;

// network replication
replication
{
	reliable if( bNetInitial && (Role==ROLE_Authority) )
		TriggerToNotify, Clock;
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	if( Clock == None )
	{
		//Log( self$ " gbxExplosive::PostBeginPlay() Setting up Clock", 'PSV');
		Clock = Spawn( class'gbxBase.HUDClockIcon' );

		if ( Clock == None )
			Log( self$ " gbxExplosive::PostBeginPlay() Could not spawn explosive clock!", 'PSV');
		else
		{
			// resize the explosive clock HUD icon
			Clock.IconClock.ScaleX = 0.55;
			Clock.IconClock.ScaleY = 0.55;
			Clock.IconBack.ScaleX = 0.704;
			Clock.IconBack.ScaleY = 0.704;
			// Set the number of segments
			Clock.iSegments = max(Clock.default.iSegments, int(FuseTimeMax));
		}
	}

	SetStaticMesh(StaticMesh(DynamicLoadObject("S_military_us.weapon.explosive_charge", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
    Skins.Length = 1;
	Skins[0] = PlaceableMaterial;
}

// Do nothing if exploded
simulated state Exploded
{
	simulated function Tick( float DeltaTime )
	{
	}
}

simulated function Tick( float DeltaTime )
{
    local float funcos;
    local float funalpha;
    
	Super.Tick( DeltaTime );

	//NAC: if there is less than five seconds to go, notify your squad so they get the hell out of there
	if (BombingPlayer != None)
	{
		if (self.flFuseTime < 5.0 && flFuseTime > 0.0)
		{
			gbxPawn(BombingPlayer.Pawn).MyUnit.MyUnitController.DoFleeTNT(self);  
		}
	}

	funcos = (cos(Level.TimeSeconds * GlowFreq) * 0.5) + 0.5;
	funalpha = funcos * (GlowAlphaMax - GlowAlphaMin) + GlowAlphaMin;
	AmbientAlpha = FClamp(funalpha, 0, 255);
	
	if (bActivated)
	{
	    AmbientHue = 0;
	    Skins[0] = DefusableMaterial;
	}
	else
	{
    	AmbientHue = 25;
	}
	
	//IncRenderRevision();      // Not necessary if using bUnlit and bUseAmbientForUnlit
	
	if ( bShouldExplode )
	{
		if ( Level.NetMode == NM_CLIENT )
		{
			Explosion( Location );
			GotoState('Exploded');
		}
		else
		{
			// Turn off Beacon associated with this bomb
			gbxMcGuffinExplosiveTrigger(TriggerToNotify).Beacon.bEnabled = false;
		}
		bExploded = true;	
	}
}

// Called by player controller when animations have finished...
function bool ActivateBomb( Pawn User )
{
	assert( gbxMcGuffinExplosiveTrigger(TriggerToNotify) != None );
	//Log( self$ " gbxMPGammonBomb::ActivateBomb() User: " $User$ " TriggerToNotify: " $TriggerToNotify, 'MP');

	// Notify the Explosion trigger that we're officially planted now (all checks passed and animation finished)
	gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosivePlanted = true;
	gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosiveDisarmed = false;
	bDisarmed = false;

	// Let the timer begin...
	Super.ActivateBomb( User );
	BombingPlayer = PlayerController(User.Controller);

	return true;
}

// Bomb is planted and disarmed, but bombing team has just "used" it to reactivate it
function bool ReactivateBomb( Pawn User )
{
	assert( gbxMcGuffinExplosiveTrigger(TriggerToNotify) != None );
	//Log( self$ " gbxMPGammonBomb::ReactivateBomb() User: " $User, 'PSV');
	
	gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosiveDisarmed = false;
	// Restart timer
	bActivated = true;
	bDisarmed = false;
		
	// Pause the HUD explosive clock
	Clock.RestartClock();
	BombingPlayer = PlayerController(User.Controller);

	return true;
}

// Bomb is planted and armed, but defending team has just "used" it to deactivate it
function bool DeactivateBomb( Pawn User )
{
	assert( gbxMcGuffinExplosiveTrigger(TriggerToNotify) != None );
	//Log( self$ " gbxMPGammonBomb::DeactivateBomb() User: " $User, 'PSV');

	gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosiveDisarmed = true;
	// Stop timer
	bActivated = false;
	bDisarmed = true;

	// Pause the HUD explosive clock
	Clock.PauseClock();
	BombingPlayer = None;
	
	return true;
}

function Plant( Pawn User )
{
	local gbxPlayerController	aController;
	
	//Log( self$ " gbxMPGammonBomb::Trigger() User: " $User, 'MP');

	aController = gbxPlayerController(User.Controller);
	if (aController != None)
	{
		if ( aController.Pawn != None )
		{
			// Plant the bomb
			if (gbxWeapon(User.Weapon) != None)
			{
				aController.PlantBombOnTarget( self );
			}
		}
	}
}

simulated function Explosion(vector HitLocation)
{
	Super.Explosion(HitLocation);

	gbxMcGuffinExplosiveTrigger(TriggerToNotify).BombExploded(BombingPlayer);
}

function bool DisplayContextMessage(gbxPlayerController PlayerController)
{
	local bool rslt;

	if ( PlayerController.Pawn != None )
	{
		if ( PlayerController.Pawn.PawnTeam == BombingTeam )
		{
			if ( gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosivePlanted &&
				 gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosiveDisarmed )
			{
				PlayerController.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', 13, PlayerController.PlayerReplicationInfo);
				rslt = true;
			}
			else if ( !gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosivePlanted )
			{
				PlayerController.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', 11, PlayerController.PlayerReplicationInfo);
				rslt = true;
			}
		}
		else if ( PlayerController.Pawn.PawnTeam != BombingTeam &&
				  gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosivePlanted &&
				  !gbxMcGuffinExplosiveTrigger(TriggerToNotify).bExplosiveDisarmed )
		{
			PlayerController.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', 12, PlayerController.PlayerReplicationInfo);
			rslt = true;
		}
	}

	return rslt;
}

function ClearContextMessage(gbxPlayerController PlayerController)
{
	PlayerController.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);
}

defaultproperties
{
	ExplosionDecal=class'BlastMark'
	MyDamageType=class'DamageGammonBomb'
	speed=1000.000000
	MaxSpeed=1500.000000
	Damage=500.000000
	DamageRadius=375.000000	// GBX:naj - modified 4/5/04
	MomentumTransfer=50000
	Physics=PHYS_None
//	StaticMesh=StaticMesh'S_military_us.weapon.explosive_charge'
	DrawScale=1.00000
	bBounce=True
	bFixedRotationDir=True
	DesiredRotation=(Pitch=12000,Yaw=5666,Roll=2334)
//	DrawType=DT_STATICMESH
	Style=STY_Modulated

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
	
    ShakeRadius=2000.000000
	ViewRollTime=0.200000
	RollMag=20.000000
	RollRate=100.000000
	OffsetMagVertical=20.000000
	OffsetRateVertical=800.000000
	OffsetMagHorizontal=20.000000
	OffsetRateHorizontal=800.000000
	OffsetIterations=10.000000

	bBlowingUp=false

	FuseTimeMin=5.0
	FuseTimeMax=5.0

	HeavyTraumaRadius=384.0

    CollisionRadius=+005.000000
	CollisionHeight=+020.000000
	bCollideWhenPlacing=false

	LifeSpan=+0.000000

	BombingTeam = TEAM_US
	bHideAfterExplosion=true // VERY IMPORTANT THAT THIS STAYS TRUE!!!!!!!!!!!!! 2005-01-13 JWS
	bDisarmed=false
	bExploded=false

	RemoteRole=ROLE_SimulatedProxy
	bAlwaysRelevant = true
	bNetTemporary=false

    // Use old name until t_military_us can be updated
	PlaceableMaterial=GbxShaderMaterial't_military_us.equipment.explosive_charge_placeable'
	DefusableMaterial=GbxShaderMaterial't_military_us.equipment.explosive_charge_defusable'

    GlowAlphaMin = 64
    GlowAlphaMax = 255
    GlowFreq = 5
	bIgnoreZoneAmbient=true
	AmbientGlow=0
	AmbientHue=192
	AmbientSaturation=255
	AmbientBrightness=255
	bUnlit=true
	bUseAmbientForUnlit=true
}
