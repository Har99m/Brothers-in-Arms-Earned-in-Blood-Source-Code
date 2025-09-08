//=============================================================================
//	gbxAnimal - base class for animated animals
//	Created by: Ryan Conlon
//=============================================================================
class gbxAnimal extends AnimPawn;

const QUEUE_DEATH_PRIORITY	= 9999;
const QUEUE_HIT_PRIORITY = 100;
const QUEUE_FLINCH_PRIORITY = 95;
const QUEUE_IDLE_PRIORITY	= 90;

var array<name>		IdleAnimList;
var string			IdleSound;
var Cue				IdleSoundCue;
var array<name>		FlinchAnimList;
var string			FlinchSound;
var Cue				FlinchSoundCue;
var array<name>		HitAnimList;
var string			HitSound;
var Cue				HitSoundCue;
var array<name>		DeathAnimList;
var array<name>		DeathIdleAnimList;
var string			DeathSound;
var Cue				DeathSoundCue;

var bool bIsAnimating;

simulated function PreBeginPlay()
{	
	Super.PreBeginPlay();
}

simulated function BeginPlay()
{
	Super.BeginPlay();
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
}

function PlayIdleSound()
{
}

function PlayFlinchAnim( optional int idx )
{
}

function PlayFlinchSound()
{
}

function PlayHitAnim( optional int idx )
{
}

function PlayHitSound()
{
}

function PlayDeathAnim( optional int idx )
{
}

function PlayDeathIdleAnim( optional int idx )
{
}

function PlayDeathSound()
{
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
							Vector momentum, class<DamageType> damageType, optional name HitBoxName )
{
	Super.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType, HitBoxName );
}

function Tick( float Delta )
{
	Super.Tick( Delta );
}

defaultproperties
{
	DrawType=DT_Mesh
	Physics=PHYS_None

	MenuName="gbxAnimal"
	
	Health=100
	CollisionHeight=100.0
	CollisionRadius=100.0

	PawnTeam=Team_None

	IdleAnimList[0]=''
	FlinchAnimList[0]=''
	HitAnimList[0]=''
	DeathAnimList[0]=''
	DeathIdleAnimList[0]=''

	IdleSound=""
	FlinchSound=""
	HitSound=""
	DeathSound=""

	bIsAnimating=false
}