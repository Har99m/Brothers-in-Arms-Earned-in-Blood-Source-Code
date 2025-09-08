//////////////////////////////////////////////////////////////////////////////////////////
// * gbxKarmaSpawner *
// This class can be used within a level to create Karma objects at runtime.
// Trigger this actor to make it spawn a Karma object.
//////////////////////////////////////////////////////////////////////////////////////////

class gbxKarmaSpawner extends Actor
	abstract
	hidecategories(Collision,Lighting,LightColor,Karma,Force)
	notplaceable;



//---------------------------------------------------------
// Properties
//---------------------------------------------------------

var() bool			bWaitForTrigger;		// If false, Pawn is spawned when level loaded. Otherwise, the Pawn is spawned when this actor is triggered.
var() bool			bDestroyAfterSpawn;		// If true, this actor self-destructs after spawning its Pawn. Otherwise, it stays around and can spawn additional pawns when triggered again.
var() name			TargetTag;				// The tag name of the target that we'll use to calculate our firing direction.  Random angles will use this as reference direction.
var() float			fPushForce;				// The force that will be applied to this Karma actor when spawned.
var() rotator		RandomRotation;			// Random +/- rotation from reference angle calculated by target object and spawner location.

//var(ActorPawn) class<KActor>		ActorClass;
//var(ActorPawn) float				ActorMass;
//var(ActorPawn) float				ActorLinearDamping;
//var(ActorPawn) float				ActorAngularDamping;
//var(ActorPawn) float				ActorGravScale;

//---------------------------------------------------------
// Variables
//---------------------------------------------------------

var array< KActor >	KarmaActorArray;
var LookTarget		TargetActor;

//*********************************************************
//	BeginPlay
//*********************************************************
function BeginPlay()
{
	// Find the target actor and save a reference to it
	ForEach AllActors( class'LookTarget', TargetActor, TargetTag )
		break;

	if ( TargetActor == None )
		Log( "WARNING: " $ name $ ".BeginPlay failed to find TargetActor " $ TargetTag );

}

//*********************************************************
//	PostBeginPlay
//*********************************************************
function PostBeginPlay()
{
	Super.PostBeginPlay();

	if( !bWaitForTrigger )
	{
		SpawnKarmaActor();
	}
}

//*********************************************************
//	Trigger
//*********************************************************
function Trigger( actor Other, Pawn EventInstigator )
{
	Super.Trigger( Other, EventInstigator );

	SpawnKarmaActor();
}

//*********************************************************
//	SpawnKarmaActor
//	Spawn the karma actor
//*********************************************************
function KActor SpawnKarmaActor();

//*********************************************************
//	SpawnKarmaActor
//	Timer function used to auto-destroy spawner
//	Note: Derived classes need to make sure they destroy
//	spawned objects
//*********************************************************
function Timer()
{
	DestroySelf();
}

//*********************************************************
//	DestroySelf
//*********************************************************
function DestroySelf()
{
	// Clean up any Karma actors we've spawned
	Reset();

	Super.Destroy();
}

//*********************************************************
//	Reset
//	Reset spawner to initial state and destroy any spawned
//	objects still alive.
//*********************************************************
function Reset()
{
	local int i;

	// Traverse KActor array looking for objects alive and destroy them and clear out array.
	for( i = 0; i < KarmaActorArray.Length; i++ )
	{
		if (KarmaActorArray[i] != None)
		{
			KarmaActorArray[i].Destroy();
			KarmaActorArray.Remove( i, 1 );
		}
	}
}

//*********************************************************
//	ConfigureActor
//	Called after SpawnKarmaActor to setup properties and
//*********************************************************
function ConfigureActor( KActor newActor )
{
	local int currentLength;
	currentLength = KarmaActorArray.Length;

	// Insert newly created actor into our KarmaActorArray
	KarmaActorArray.Insert( currentLength, 1 );
	KarmaActorArray[currentLength] = newActor;
}

//---------------------------------------------------------
// Default Properties
//---------------------------------------------------------

defaultproperties
{
	bHidden=true
	bStatic=false
	bDirectional=true
	CollisionHeight=90

	bWaitForTrigger=true
	bDestroyAfterSpawn=false
}

