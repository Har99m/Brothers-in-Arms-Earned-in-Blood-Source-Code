class PAK88Factory extends Actor
	placeable;


//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var		WeapDEPAK88_			Gun;
var()	Name					GunnerToDraft, FuseSetterToDraft, Pak88Name, LoaderToDraft, SpotterToDraft;
var(Pak88Factory)	Name		DismountEvent;
var()	Name					DeathEvent;
var()	float					EnemyTooCloseDist;
var()	bool					bAllowTNT;
var()	bool					RecruitImmediately;
var()	bool					bFuseSetterInCrew;
var()	float					LoaderNoShotProtectionDist;

//---------------------------------------------------------
//	SpawnGun
//---------------------------------------------------------
function SpawnGun()
{
	Gun = Spawn( class'WeapDEPAK88_', Self );
}

//---------------------------------------------------------
//	PostNetBeginPlay
//---------------------------------------------------------
function PostBeginPlay()
{
	local TNTTrigger aTNTTrigger;

	SpawnGun();

	Gun.GunnerToDraft = GunnerToDraft;
	if (bFuseSetterInCrew)
	{
	Gun.FuseSetterToDraft = FuseSetterToDraft;
		Gun.bNoFuseSetter = false;
	}
	else 
	{
		Gun.bNoFuseSetter = true;

	}
	Gun.LoaderToDraft = LoaderToDraft;
	Gun.SpotterToDraft = SpotterToDraft;
	Gun.DismountEvent = DismountEvent;
	Gun.EnemyTooCloseDist = EnemyTooCloseDist;
	Gun.bDontRecruit = !RecruitImmediately;
	Gun.Tag = Self.Tag;
	Gun.DeathEvent = DeathEvent;
	Gun.LoaderNoShotProtectionDist = LoaderNoShotProtectionDist;

	if ( bAllowTNT )
	{
		aTNTTrigger = Spawn( class'TNTTrigger', Gun );
		aTNTTrigger.SetCollisionSize( Self.CollisionRadius, aTNTTrigger.CollisionHeight );
		aTNTTrigger.m_aUseTarget = Gun;
		aTNTTrigger.SetBase(Self);
		aTNTTrigger.SetCollision(true, false, false);
		aTNTTrigger.SetAttachedTurret( Gun );

		Gun.MyTNTTrigger = aTNTTrigger;
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	DrawType=DT_Mesh
//	Mesh=k_prop.de_flakv
	EditorMeshName="k_prop.de_88flak";

	//DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
	bHidden=true
	EnemyTooCloseDist=1000.0
	CollisionRadius=300.0
	bAllowTNT=true
	RecruitImmediately=true

	bOpaqueForSituationalAwarenessView=true

	bAlphaFogable=True
    bAlphaFogBlend=true
	bFuseSetterInCrew = false;
}
