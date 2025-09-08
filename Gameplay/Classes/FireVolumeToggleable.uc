class FireVolumeToggleable extends PhysicsVolume
	notplaceable;

var() bool bStartEnabled;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Decide whether to enable or disable this thing at startup.
	if ( bStartEnabled )
	{
		SetCollision( true, false, false );
	}
	else 
	{
		SetCollision( false, false, false );
	}

	SetTimer( 1.0, true );
}

function Trigger( Actor Other, Pawn EventInstigator )
{
	// Toggle between blocking and not blocking.
	SetCollision( !bCollideActors, false, false );
}

function Timer()
{
	local Pawn P;

	ForEach TouchingActors(class'Pawn', P)
		if ( P.bCanBeDamaged && !P.bStatic && !P.IsDead() )
			{
				if ( P.IsA( 'InfantryUSA' ) )
				{
					CauseRealPainTo( P );
				}
			}
}

function CauseRealPainTo(Actor Other)
{
	if ( Other.IsA( 'InfantryUSA' ) )
	{
		Super.CausePainTo( Other );
	}
}

function CausePainTo(Actor Other) {}

defaultproperties
{
	bStartEnabled=false
	bStatic=false
	bObsolete=true
	DamagePerSec=40
	DamageType=class'Burned'
	bPainCausing=True
	//bWaterVolume=True
	bDestructive=True
	bNoInventory=true
    ViewFog=(X=0.5859375,Y=0.1953125,Z=0.078125)
    FluidFriction=+00004.000000
	LocationName="on fire"
}
