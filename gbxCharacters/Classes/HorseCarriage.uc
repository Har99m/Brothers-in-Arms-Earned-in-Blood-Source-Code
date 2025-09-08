//=============================================================================
//	HorseCarriage - animated carriage that attaches to the horse
//	Created by: Ryan Conlon
//
//	this class assumes all animations correspond to the attached horse
//	and in will play the animations accordingly
//=============================================================================
class HorseCarriage extends gbxAnimal
	placeable;

var bool bIsDead;

simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_prop.horsewagon_wagon", class'Mesh' ) );

	SetCollision( true, true, true );
	
	Super.PreBeginPlay();
}

simulated function PostLoadGame()
{
	PlayIdleAnim();

	Super.PostLoadGame();
}

simulated function Destroyed()
{
	Super.Destroyed();
}

simulated event bool TargetFriendly( Vector aHitLoc, Pawn SourcePawn, bool bfiring )
{
	// anyone can shoot me
	return false;
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
}

function PlayIdleAnim( optional int idx )
{
	if( IdleAnimList.Length <= 0 || idx > IdleAnimList.Length-1 )
		return;

	//log( "HorseCarriage::PlayIdleAnim() - queueing " $ IdleAnimList[idx], 'RSC' );
	bIsAnimating = AddAnimToQueue( IdleAnimList[idx], QUEUE_IDLE_PRIORITY, false, true, false, 1.0, 0.15 );
}

function PlayFlinchAnim( optional int idx)
{
	if( FlinchAnimlist.Length <= 0 || idx > FlinchAnimlist.Length-1 )
		return;

	//log( "HorseCarriage::PlayFlinchAnim() - queueing " $ FlinchAnimList[idx], 'RSC' );
	bIsAnimating = AddAnimToQueue( FlinchAnimList[idx], QUEUE_FLINCH_PRIORITY, false, false, false, 1.0, 0.15 );
}

function PlayHitAnim( optional int idx)
{
	if( HitAnimlist.Length <= 0 || idx > HitAnimlist.Length-1 )
		return;

	//log( "HorseCarriage::PlayHitAnim() - queueing " $ HitAnimList[idx], 'RSC' );
	bIsAnimating = AddAnimToQueue( HitAnimList[idx], QUEUE_HIT_PRIORITY, false, false, false, 1.0, 0.15 );
}

function PlayDeathAnim( optional int idx )
{
	if( DeathAnimlist.Length <= 0 || idx > DeathAnimlist.Length-1 )
		return;

	//log( "HorseCarriage::PlayDeathAnim() - queueing " $ DeathAnimList[idx], 'RSC' );
	bIsAnimating = AddAnimToQueue( DeathAnimList[idx], QUEUE_DEATH_PRIORITY, false, false, false, 1.0, 0.15 );
	bIsDead=true;
}

function PlayDeathIdleAnim( optional int idx )
{
	if( DeathIdleAnimList.Length <= 0 || idx > DeathIdleAnimList.Length-1 )
		return;

	//log( "Horse::PlayDeathIdleAnim() - queueing " $ DeathIdleAnimList[idx], 'RSC' );
	FlushAnimQueueChannel( 0 );
	AddAnimToQueue( DeathIdleAnimList[idx], QUEUE_IDLE_PRIORITY, true, true, false, 1.0, 0.15 );

	bIsAnimating=true;
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, Vector momentum, class<DamageType> damageType, optional name HitBoxName )
{
	// do nothing
}

simulated event AnimEnd( int Channel )
{
	Super.AnimEnd( Channel );
	bIsAnimating = false;

	if( bIsDead )
		StopAnimating();
}

function Tick( float Delta )
{
	Super.Tick( Delta );
}

defaultproperties
{
	DrawType=DT_Mesh
	EditorMeshName="k_prop.horsewagon_wagon"
	Physics=PHYS_Walking

	MenuName="Horse Carriage"
	
	Health=0
	bIsDead=false
	CollisionHeight=0.0
	CollisionRadius=0.0

	PawnTeam=Team_None

	IdleAnimList(0)=horse_idle_1
	IdleAnimList(1)=horse_idle_2
	IdleAnimList(2)=horse_idle_3
	IdleAnimList(3)=horse_nervous_1
	IdleAnimList(4)=horse_nervous_2

	FlinchAnimList(0)=horse_startle_1
	FlinchAnimList(1)=horse_startle_2
	FlinchAnimList(2)=horse_startle_3

	HitAnimList(0)=horse_hit_1
	HitAnimList(1)=horse_hit_2
	HitAnimList(2)=horse_hit_3

	DeathAnimList(0)=horse_death_a
	DeathAnimList(1)=horse_death_b
	DeathAnimList(2)=horse_death_c

	DeathIdleAnimList(0)=horse_death_a_idle
	DeathIdleAnimList(1)=horse_death_b_idle
	DeathIdleAnimList(2)=horse_death_c_idle
}