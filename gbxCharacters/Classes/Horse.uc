//=============================================================================
//	Horse - animated horse that reacts to bullets and dies
//	Created by: Ryan Conlon
//=============================================================================
class Horse extends gbxAnimal
	placeable;

var(Horse) edfindable gbxAnimal AttachedPawn;

var int CurrentIdleAnim;
var int CurrentDeathIdleAnim;

var bool bPlayingDeathIdle;
var bool bPlayingHit;
var bool bPlayingFlinch;

var BulletListener MyBulletListener;

simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_prop.horsewagon_horse", class'Mesh' ) );

	SetCollision( true, true, true );

	// Load sounds
	//if( IdleSound != "" )
	//	IdleSoundCue = LoadSound( IdleSound );

	//if( FlinchSound != "" )
	//	FlinchSoundCue = LoadSound( FlinchSound );

	//if( HitSound != "" )
	//	HitSoundCue = LoadSound( HitSound );

	//if( DeathSound != "" )
	//	DeathSoundCue = LoadSound( DeathSound );
	
	Super.PreBeginPlay();
}

simulated function PostLoadGame()
{
	PlayIdleAnim();

	Super.PostLoadGame();
}

simulated function PostNetBeginPlay()
{
	if ( Role == ROLE_Authority )
	{
		CreateBulletListener(); // Only the server needs bullet listeners now, since the client hears about whizzes from the server	
	}
}

simulated function Destroyed()
{
	NotSimulatedDestroyed();

	Super.Destroyed();
}

function NotSimulatedDestroyed()
{
	if (MyBulletListener != None)
	{
		MyBulletListener.Destroy();
		MyBulletListener = None;
	}
}

simulated function CreateBulletListener()
{
	if (MyBulletListener == None)
	{	
		MyBulletListener = Spawn( class'BulletListener' );
		MyBulletListener.SetLocation(Location);
		MyBulletListener.SetBase(self);
		MyBulletListener.SetRelativeLocation(vect(0,0,0));
		MyBulletListener.NotifyPawn = self;
	}
}

simulated event bool TargetFriendly( Vector aHitLoc, Pawn SourcePawn, bool bfiring )
{
	// anyone can shoot me
	return false;
}

function PlayIdleAnim( optional int idx )
{
	local int value;

	if( IdleAnimList.Length <= 0 )
		return;
	
	value = Rand( IdleAnimList.Length );

	//log( "Horse::PlayIdleAnim() - queueing " $ IdleAnimList[value], 'RSC' );
	FlushAnimQueueChannel( 0 );
	AddAnimToQueue( IdleAnimList[value], QUEUE_IDLE_PRIORITY, false, true, false, 1.0, 0.15 );
	
	if( AttachedPawn != None )
		AttachedPawn.PlayIdleAnim( value );
}

function PlayIdleSound()
{
	if( IdleSoundCue != None )
		PlaySoundCue( IdleSoundCue, SLOT_None );
}

function PlayFlinchAnim( optional int idx )
{
	local int value;

	if( FlinchAnimlist.Length <= 0 || bPlayingFlinch || bPlayingHit )
		return;
	
	value = Rand( FlinchAnimlist.Length );

	//log( "Horse::PlayFlinchAnim() - queueing " $ FlinchAnimList[value], 'RSC' );
	AddAnimToQueue( FlinchAnimList[value], QUEUE_FLINCH_PRIORITY, false, false, false, 1.0, 0.15 );
	bPlayingFlinch=true;
	
	if( AttachedPawn != None )
		AttachedPawn.PlayFlinchAnim( value );

	//PlayFlinchSound();
}

function PlayFlinchSound()
{
	if( FlinchSoundCue != None )
		PlaySoundCue( FlinchSoundCue, SLOT_None );
}

function PlayHitAnim( optional int idx )
{
	local int value;

	if( HitAnimlist.Length <= 0 || bPlayingHit )
		return;
	
	value = Rand( HitAnimlist.Length );

	//log( "Horse::PlayHitAnim() - queueing " $ HitAnimList[value], 'RSC' );
	AddAnimToQueue( HitAnimList[value], QUEUE_HIT_PRIORITY, false, false, false, 1.0, 0.15 );
	bPlayingHit=true;
	
	if( AttachedPawn != None )
		AttachedPawn.PlayHitAnim( value );
	
	//PlayHitSound();
}

function PlayHitSound()
{
	if( HitSoundCue != None )
		PlaySoundCue( HitSoundCue, SLOT_None );
}

function PlayDeathAnim( optional int idx )
{
	local int value;

	if( DeathAnimlist.Length <= 0 )
		return;
		
	value = Rand( DeathAnimlist.Length );

	//log( "Horse::PlayDeathAnim() - queueing " $ DeathAnimList[value], 'RSC' );
	AddAnimToQueue( DeathAnimList[value], QUEUE_DEATH_PRIORITY, false, false, false, 1.0, 0.15 );
	
	if( AttachedPawn != None )
		AttachedPawn.PlayDeathAnim( value );

	CurrentDeathIdleAnim = value;
	
	//PlayDeathSound();
}

function PlayDeathIdleAnim( optional int idx )
{
	if( DeathIdleAnimList.Length <= 0 )
		return;

	//log( "Horse::PlayDeathIdleAnim() - queueing " $ DeathIdleAnimList[CurrentDeathIdleAnim], 'RSC' );
	FlushAnimQueueChannel( 0 );
	AddAnimToQueue( DeathIdleAnimList[CurrentDeathIdleAnim], QUEUE_IDLE_PRIORITY, true, true, false, 1.0, 0.15 );
	
	if( AttachedPawn != None )
		AttachedPawn.PlayDeathIdleAnim( CurrentDeathIdleAnim );

	bPlayingDeathIdle=true;
}

function PlayDeathSound()
{	
	if( DeathSoundCue != None )
		PlaySoundCue( DeathSoundCue, SLOT_None );
}

simulated function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	if( isDead() || 
		Other == None || 
		!Other.IsA( 'InstantFire' ) && 
		!Other.IsA( 'gbxGrenade' ) && 
		!(Other.IsA( 'InstantFireWeaponAttachment' ) && 
		Other.Role < ROLE_Authority) )
	{
		return;
	}

	PlayFlinchAnim();
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, Vector momentum, class<DamageType> damageType, optional name HitBoxName )
{
	local Vector ZeroMomentum;

	if( isDead() )
		return;

	//log( "Horse::TakeDamage() - Horse Took " $ Damage $ " Damage From " $ instigatedBy $ " Using " $ damageType, 'RSC' );
	Super.TakeDamage( Damage, instigatedBy, hitlocation, ZeroMomentum, damageType, HitBoxName );

	if( Health > 0 )
	{
	    PlayHitAnim();
	}
	log( "Horse::TakeDamage() - Horse Now Has " $ Health $ " Health", 'RSC' );
}

simulated event PlayDying( class<DamageType> DamageType, vector HitLoc )
{
	FlushAnimQueueChannel( 0 );
	PlayDeathAnim();
	
	SetCollision( false, false, false );

	log( "Horse::PlayDying() - Horse Killed By " $ DamageType $ " at Location( " $ HitLoc $ " )", 'RSC' );
}

simulated event AnimEnd( int Channel )
{
	Super.AnimEnd( Channel );

	if( Health <= 0 )
	{
		//log( "Horse::PlayDying() - We Are Dead - Stop Animating!", 'RSC' );
		//StopAnimating();
		if( !bPlayingDeathIdle )
			PlayDeathIdleAnim();
	}
	else
	{
		CurrentIdleAnim++;
		PlayIdleAnim();
	}

	if( Channel == 0 )
	{
		bPlayingHit = false;
		bPlayingFlinch = false;
	}
}

function Tick( float Delta )
{
	Super.Tick( Delta );
}

defaultproperties
{
	DrawType=DT_Mesh
	EditorMeshName="k_prop.horsewagon_horse"
	Physics=PHYS_Walking

	MenuName="Horse"
	
	Health=250
	CollisionHeight=100.0
	CollisionRadius=135.0

	PawnTeam=Team_Animal

	CurrentIdleAnim=0
	bPlayingDeathIdle=false
	bPlayingHit=false
	bPlayingFlinch=false

	IdleAnimList(0)=horse_idle_1
	IdleAnimList(1)=horse_idle_2
	IdleAnimList(2)=horse_idle_3
	IdleAnimList(3)=horse_nervous_1
	IdleAnimList(4)=horse_nervous_2

	FlinchAnimList(0)=horse_startle_1
	FlinchAnimList(1)=horse_startle_2
	FlinchAnimList(2)=horse_startle_3

	//FlinchSound="D00_0230_SOUNDS.HORSE_WHINNY"

	HitAnimList(0)=horse_hit_1
	HitAnimList(1)=horse_hit_2
	HitAnimList(2)=horse_hit_3

	//HitSound="D00_0230_SOUNDS.HORSE_WHINNY"

	DeathAnimList(0)=horse_death_a
	DeathAnimList(1)=horse_death_b
	DeathAnimList(2)=horse_death_c

	//DeathSound="D00_0230_SOUNDS.HORSE_DEATH"

	DeathIdleAnimList(0)=horse_death_a_idle
	DeathIdleAnimList(1)=horse_death_b_idle
	DeathIdleAnimList(2)=horse_death_c_idle
}