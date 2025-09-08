//
//	ShadowProjector
//

class ShadowProjector extends Projector;



var() Actor					ShadowActor;
var() vector				LightDirection;
var() float					LightDistance;
var() bool					RootMotion;
var() bool					bBlobShadow;
var() bool                  bOrientedShadow;
var() bool					bShadowActive;
var ShadowBitmapMaterial	ShadowTexture;
var   float					m_flNextShadowCheck;
var   int                   OrientationOffset;

const SHADOW_CHECK_INTERVAL = 0.1;
const SHADOW_BLOB_DISTANCE = 1000;
const SHADOW_HIDDEN_DISTANCE = 2000;

//
//	PostBeginPlay
//

event PostBeginPlay()
{
	Super(Actor).PostBeginPlay();
}

//
//	Destroyed
//

event Destroyed()
{
	if(ShadowTexture != None)
	{
		DetachProjector( true );
		ShadowTexture.ShadowActor = None;

//		if(!ShadowTexture.Invalid)
//			Level.ObjectPool.FreeObject(ShadowTexture);
		delete( ShadowTexture );

		ShadowTexture = None;
		ProjTexture = None;
	}

	Super.Destroyed();
}

//
//	InitShadow
//

function InitShadow(BitmapMaterial UserBlobShadow, bool bActive)
{
	local Plane		BoundingSphere;

	if(ShadowActor != None)
	{
		BoundingSphere = ShadowActor.GetRenderBoundingSphere();
		FOV = Atan(BoundingSphere.W * 2 + 160, LightDistance) * 180 / PI;

//		ShadowTexture = ShadowBitmapMaterial(Level.ObjectPool.AllocateObject(class'ShadowBitmapMaterial', Level.Outer )); // GBX:naj - modified 3/11/04
		ShadowTexture = new( Level.Outer ) class'ShadowBitmapMaterial';
		ProjTexture = ShadowTexture;

		if(ShadowTexture != None)
		{
			SetDrawScale(LightDistance * tan(0.5 * FOV * PI / 180) / (0.5 * ShadowTexture.USize));

			ShadowTexture.Invalid = False;
			ShadowTexture.bBlobShadow = bBlobShadow;
			ShadowTexture.ShadowActor = ShadowActor;
			ShadowTexture.LightDirection = Normal(LightDirection);
			ShadowTexture.LightDistance = LightDistance;
			ShadowTexture.LightFOV = FOV;
            ShadowTexture.CullDistance = CullDistance;
            if (UserBlobShadow != None)
            {
                ShadowTexture.BlobShadow = UserBlobShadow;
            }

			Enable('Tick');
			UpdateShadow();
		}
		else
			Log(Name$".InitShadow: Failed to allocate texture");
	}
	else
		Log(Name$".InitShadow: No actor");
}

//
//	UpdateShadow
//

function UpdateShadow()
{
	local coords	C;
//	local float		flDist;
    local rotator   ShadowRotation;

	if (Level.bNoAppFocus)
	{
		return;
	}
	
	DetachProjector(true);

	if(ShadowActor != None && !ShadowActor.bHidden && ShadowTexture != None && bShadowActive)
	{
/*
		if (!Level.Game.IsA('WargameMultiplayer'))
		{
			if (Level.TimeSeconds > m_flNextShadowCheck)
			{
				flDist = VSize(ShadowActor.Location - Level.GetLocalPlayerController().Pawn.Location);
				if (flDist > SHADOW_HIDDEN_DISTANCE)
				{
					ShadowTexture.bBlobShadow=true;
				}
				else
				{
					if (Level.Game.bBlobShadowsOnly || (flDist > SHADOW_BLOB_DISTANCE))
					{
						ShadowTexture.bBlobShadow=true;
					}
					else
					{
						ShadowTexture.bBlobShadow=false;
					}
				}
				m_flNextShadowCheck = Level.TimeSeconds + SHADOW_CHECK_INTERVAL;
			}
		}
*/
		if(ShadowTexture.Invalid)
		{
			Destroy();
		}
		else
		{
			if(!bBlobShadow && RootMotion && ShadowActor.DrawType == DT_Mesh && ShadowActor.Mesh != None)
			{
				C = ShadowActor.GetBoneCoords('');
				SetLocation(C.Origin);
			}
			else
			{
				SetLocation(ShadowActor.Location + vect(0,0,5));
			}
			
			if (bOrientedShadow)
			{
    			ShadowRotation = Rotator(Normal(-LightDirection));
    			ShadowRotation.Roll = ShadowActor.Rotation.Yaw + OrientationOffset;
    			SetRotation(ShadowRotation);
			}
			else
			{
			    SetRotation(Rotator(Normal(-LightDirection)));
			}

			ShadowTexture.Dirty = true;
            ShadowTexture.CullDistance = CullDistance;

            AttachProjector();
		}
	}
}

//
//	Tick
//

function Tick(float DeltaTime)
{
	super.Tick(DeltaTime);
	UpdateShadow();
}

function SetProjectorActor( Actor ProjectorActor )
{
	if (ProjectorActor == None)
		DetachProjector( true );
	else
		AttachProjector();
	ShadowActor = ProjectorActor;
	if (ShadowTexture != None)
	{
		ShadowTexture.ShadowActor = ProjectorActor;
	}
	// Force an update since, when going into SA view, we pause the game which prevents update from repositioning these
	// previous sleeping projectors to the location of their owner.
	UpdateShadow();
}

defaultproperties
{
    ProjectorArchetype=PRJA_Shadow
	BlendEquation=blendequation_Add
	BlendSrcFunction=blend_DstColor
	BlendDstFunction=blend_SrcColor
	bDoNotColorFog=false
	bDoNotAlphaFog=false
	bOverrideFogColor=true
	TransparentFactor=(R=0,G=0,B=0,A=255)
	TransparentColor=(R=128,G=128,B=128,A=255)
	OverriddenFogColor=(R=128,G=128,B=128,A=255)
    
    bProjectOnBackfaces=True
	bShadowActive=True
	bProjectActor=False
	bProjectOnAlpha=False
	bClipBSP=True
	bClipStaticMesh=True
	bClipStaticMeshTris=True
	bGradient=True
	bStatic=False
	bOwnerNoSee=True
	bBlobShadow=False
	bOrientedShadow=False
	RemoteRole=ROLE_None
    CullDistance=1200.0
    bDynamicAttach=True
    OrientationOffset=24576
    
	bProjFlag_Shadow=True
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=False
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=False
}
