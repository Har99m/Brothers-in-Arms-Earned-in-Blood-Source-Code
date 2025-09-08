//*********************************************************
// ImpactManager.uc
//
// Author: Neil Johnson
// 5/13/2003
//
// Manager for the various types of impact emitters that can
// be spawned when weapons of a certain type strike materials of
// a certain type.  ImpactManager knows what type of effect
// to spawn based on the weapon type/surface type.
//
//*********************************************************
class ImpactManager extends IImpactManager
	native
	transient;

cpptext
{
	void HandleBulletImpact( AActor* HitActor, AActor* Spawner, UMaterial* HitMaterial, bool HitWater, BYTE WeaponCategory, const FVector& ImpactLoc, const FRotator& ImpactRot );
	class AMaterialImpact* GetCorrectHandler( BYTE SurfaceType );	
}

//---------------------------------------------------------
// Variables
//---------------------------------------------------------
//var ImpactManager MyInstance;	// Singleton instance.

var transient ImpactHandlerDirt				Dirt;
var transient  ImpactHandlerGrass			Grass;
var transient  ImpactHandlerMetal			Metal;
var transient  ImpactHandlerStone			Stone;
var transient  ImpactHandlerWood			Wood;
var transient  ImpactHandlerPlaster			Plaster;
var transient  ImpactHandlerHay				Hay;
var transient  ImpactHandlerShrubbery		Shrub;
var transient  ImpactHandlerAirExplosions	AirExplosions;
var transient  ImpactHandlerWater			Water;
var transient  ImpactHandlerFlesh			Flesh;
var transient  ImpactHandlerAsparagus		Asparagus;
var transient  ImpactHandlerDefault			HandlerDefault;
var transient  Class<gbxMessage>			PerceptionImpactClass;
//var transient	PlayerController			LocalPC;
var array<gbxBulletImpactDecal>				BulletDecalList;	// Dynamic array of bullet decals
var config int										MaxBulletDecals;
var int										BulletDecalListPointer;

var int										ndxLastUnusedImpactMessage;
var int										DrawDecalSquaredDist;
var int										PlayImpactSoundSquaredDist;

var bool									bCullSounds, bCullEmitters;

// statically defined materials...
var Material Material_Metal;


//*********************************************************
//	GetInstance - Singleton Accessor
//*********************************************************
static function IImpactManager GetInstance( Object InOuter, Actor Spawner )
{
	if (Spawner == None)
	{
		return None;
	}
	
	if (Spawner.Level.TheImpactManager == None && InOuter != None )
	{
		// Create the singleton instance.
		Spawner.Level.TheImpactManager = new( InOuter ) class'ImpactManager';
		Spawner.Level.TheImpactManager.Initialize( Spawner );
	}

	return Spawner.Level.TheImpactManager;
}


//*********************************************************
//	Initialize
//*********************************************************
function Initialize( Actor Spawner )
{
	Dirt			= Spawner.Spawn( class'ImpactHandlerDirt' );
	Grass			= Spawner.Spawn( class'ImpactHandlerGrass' );
	Metal			= Spawner.Spawn( class'ImpactHandlerMetal' );
	Stone			= Spawner.Spawn( class'ImpactHandlerStone' );
	Wood			= Spawner.Spawn( class'ImpactHandlerWood' );
	Plaster			= Spawner.Spawn( class'ImpactHandlerPlaster' );
	Hay				= Spawner.Spawn( class'ImpactHandlerHay' );
	Shrub			= Spawner.Spawn( class'ImpactHandlerShrubbery' );
	AirExplosions	= Spawner.Spawn( class'ImpactHandlerAirExplosions' );
	Water			= Spawner.Spawn( class'ImpactHandlerWater' );
	Flesh			= Spawner.Spawn( class'ImpactHandlerFlesh' );
	Asparagus		= Spawner.Spawn( class'ImpactHandlerAsparagus' );
	HandlerDefault	= Spawner.Spawn( class'ImpactHandlerDefault' );

	Dirt.Initialize();
	Grass.Initialize();
	Metal.Initialize();
	Stone.Initialize();
	Wood.Initialize();	
	Plaster.Initialize();
	Hay.Initialize();
	Shrub.Initialize();
	AirExplosions.Initialize();
	Water.Initialize();
	Flesh.Initialize();
	// Don't need to initialize Asparagus
	HandlerDefault.Initialize();

	if ( PerceptionImpactClass == None )
		PerceptionImpactClass = class<gbxMessage>( DynamicLoadObject( "gbxAI.PerceptionImpact", class'Class' ));	

	// allocate and initialize static materials...
	Material_Metal = Material(Spawner.Level.ObjectPool.AllocateObject(class'Material', Spawner.Level.Outer ));
	Material_Metal.SurfaceType = EST_Metal;

	BulletDecalList.Length = MaxBulletDecals;

	ndxLastUnusedImpactMessage = 0;
}

//*********************************************************
//	HandleExplosionImpact
//*********************************************************
function HandleExplosionImpact(
		Actor						Spawner,
		Material					HitMaterial,
		EWeaponCategory				WeaponCategory,
		Vector						ImpactLoc,
		Rotator						ImpactRot)
{
	local MaterialImpact ImpactHandler;
	
	if( Spawner.PhysicsVolume.bWaterVolume )	//-BB
	{
		ImpactHandler = Water;
	}
	else if( Spawner.IsA('TNTAsparagus') )
	{
		ImpactHandler = Asparagus;
	}
	else if( HitMaterial != None )
	{
		ImpactHandler = GetCorrectHandler(HitMaterial.SurfaceType);
	}
	else
	{
		ImpactHandler = AirExplosions;
	}

	if (ImpactHandler != None )
	{
		ImpactHandler.HandleExplosionImpact(Spawner, WeaponCategory, ImpactLoc, ImpactRot);
	}
}
//*********************************************************
//	HandleBulletImpact
//*********************************************************
native simulated function HandleBulletImpact(
		Actor						HitActor,
		Actor						Spawner,
		Material					HitMaterial,
		bool						HitWater,
		EWeaponCategory				WeaponCategory,
		Vector						ImpactLoc,
		Rotator						ImpactRot);

//*********************************************************
// HandleGrenadeBounce
//*********************************************************
function HandleGrenadeBounce( Material FloorMat, Actor Sponsor, bool bInWater )
{
	local MaterialImpact ImpactHandler;

	if( FloorMat != None )
	{
		ImpactHandler = GetCorrectHandler(FloorMat.SurfaceType);
	}
	else if(bInWater)
	{
		ImpactHandler = Water;
	}

	if (ImpactHandler != None )
	{
		ImpactHandler.PlayGrenadeBounceSound( Sponsor );
	}
}

//*********************************************************
// HandleMeleeImpact
//*********************************************************
function HandleMeleeImpact( Actor Sponsor, Material HitMat, bool bHitWater, Vector ImpactLoc, Rotator ImpactRot)
{
	local MaterialImpact ImpactHandler;

	if( bHitWater)
	{
		ImpactHandler = Water;
	}
	else if( HitMat != None )
	{
		ImpactHandler = GetCorrectHandler(HitMat.SurfaceType);
	}

	if (ImpactHandler != None )
	{
		ImpactHandler.HandleMeleeImpact( Sponsor, HitMat, ImpactLoc, ImpactRot );
		ImpactHandler.PlayMeleeImpactSound( Sponsor, ImpactLoc );
	}


}

//*********************************************************
//	HandleFootStep
//*********************************************************
function HandleFootStep( Material FloorMat, Actor Sponsor )
{
	local MaterialImpact ImpactHandler;

	if( FloorMat != None )
	{
		ImpactHandler = GetCorrectHandler(FloorMat.SurfaceType);
	}

	if (ImpactHandler != None )
	{
		ImpactHandler.PlayFootStepSound( Sponsor );
	}
}

//*********************************************************
//	HandleFootTurn
//*********************************************************
function HandleFootTurn( Material FloorMat, Actor Sponsor )
{
	local MaterialImpact ImpactHandler;

	if( FloorMat != None )
	{
		ImpactHandler = GetCorrectHandler(FloorMat.SurfaceType);
	}

	if (ImpactHandler != None )
	{
		ImpactHandler.PlayFootTurnSound( Sponsor );
	}
}

//*********************************************************
//	GetCorrectHandler
//*********************************************************
native function MaterialImpact GetCorrectHandler(ESurfaceTypes SurfaceType);

defaultproperties
{
	bCullSounds=true
	bCullEmitters=true
	MaxBulletDecals=64
	DrawDecalSquaredDist=360000		// 600 units
	PlayImpactSoundSquaredDist=1000000
}
