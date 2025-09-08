//=============================================================================
// ZoneInfo, the built-in Unreal class for defining properties
// of zones.  If you place one ZoneInfo actor in a
// zone you have partioned, the ZoneInfo defines the
// properties of the zone.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class ZoneInfo extends Info
	native
	placeable;



//-----------------------------------------------------------------------------
// Zone properties.

var skyzoneinfo SkyZone; // Optional sky zone containing this zone's sky.
var() name ZoneTag;
var() localized String LocationName;

var() float KillZ;		// any actor falling below this level gets destroyed
var() eKillZType KillZType;	// passed by FellOutOfWorldEvent(), to allow different KillZ effects
var() bool bSoftKillZ;	// 2000 units of grace unless land

//-----------------------------------------------------------------------------
// Zone flags.

var() const bool   bFogZone;			// Zone is fog-filled.
var()		bool   bTerrainZone;		// There is terrain in this zone.
var()		bool   bDistanceFog;		// There is distance fog in this zone.
var()		bool   bClearToFogColor;	// Clear to fog color if distance fog is enabled.

var const array<TerrainInfo> Terrains;

var() color DistanceFogColor;
var() float DistanceFogStart;
var() float DistanceFogEnd;
var() float DistanceFogBlendTime;
var() range DistanceFade;              // GEARBOX:ZONER:add - alpha fog start/end range
var() range DistanceFadeInverse;       // GEARBOX:ZONER:add - inverse alpha fog start/end range for skybox to fade out when close
var() range DistanceClipHardware;      // GEARBOX:ZONER: changed DistanceNearClipHardware/DistanceFarClipHardware to a new variable range so all existing maps would get reset
var() range DistanceClipSpecial;       // GEARBOX:ZONER: special hardware depth clip planes for skybox models
var() float SplitScreenDistanceFadeScale;      // GEARBOX:ZONER: distance fade scale for split screen mode
var   float DistanceFadeScale;
var() color ParticleAmbientColor;       // ZONER: Added to modulate certains particles by this color to darken them in darker maps

var(ZoneSound) editinline I3DL2Listener ZoneEffect;

var(ZoneWind) float		WindDirection;			// 0-360 degrees
var(ZoneWind) float		WindIntensity;			// strength (roughly diameter of sway for grass in unreal units)
var(ZoneWind) float     WindFlutterIntensity;   // strength of tree/hedgerow high frequency flutter
var(ZoneWind) float		WindSwaySpeed;			// speed of grass waves in seconds (low frequency oscillation)
var(ZoneWind) float		WindFlutterSpeed;		// speed of grass waves in seconds (high frequency oscillation)
var(ZoneWind) vector	BlastLocationA;			// location of a blast epicenter A
var(ZoneWind) vector	BlastLocationB; 		// location of a blast epicenter B
var(ZoneWind) float		BlastRadiusA;			// radius of blast epicenter A
var(ZoneWind) float		BlastRadiusB;			// radius of blast epicenter B
var(ZoneWind) float		BlastFlutterFactorA;	// speed off blast A grass waves (high frequency flutter)
var(ZoneWind) float		BlastFlutterFactorB;	// speed off blast B grass waves (high frequency flutter)
var(ZoneWind) float		BlastKnockdownFactorA;	// strength of 'knockdown' at edge of blast radius
var(ZoneWind) float		BlastKnockdownFactorB;	// strength of 'knockdown' at edge of blast radius
var			  bool		bUseBlastB;				// For toggling between A and B. If true, use blast B parameters; otherwise, use blast A.

//------------------------------------------------------------------------------

var(ZoneVisibility) bool bLonelyZone;								// This zone is the only one to see or never seen
var(ZoneVisibility) editinline array<ZoneInfo> ManualExcludes;		// No Idea.. just sounded cool

//=============================================================================
// Iterator functions.

// Iterate through all actors in this zone.
native(308) final iterator function ZoneActors( class<actor> BaseClass, out actor Actor );

simulated function LinkToSkybox()
{
	local skyzoneinfo TempSkyZone;

	// SkyZone.
	foreach AllActors( class 'SkyZoneInfo', TempSkyZone, '' )
		SkyZone = TempSkyZone;
	if(Level.DetailMode == DM_Low)
	{
		foreach AllActors( class 'SkyZoneInfo', TempSkyZone, '' )
			if( !TempSkyZone.bHighDetail && !TempSkyZone.bSuperHighDetail )
				SkyZone = TempSkyZone;
	}
	else if(Level.DetailMode == DM_High)
	{
	foreach AllActors( class 'SkyZoneInfo', TempSkyZone, '' )
			if( !TempSkyZone.bSuperHighDetail )
				SkyZone = TempSkyZone;
	}
	else if(Level.DetailMode == DM_SuperHigh)
	{
		foreach AllActors( class 'SkyZoneInfo', TempSkyZone, '' )
			SkyZone = TempSkyZone;
	}
}

//=============================================================================
// Engine notification functions.

simulated function PreBeginPlay()
{
	Super.PreBeginPlay();

	// call overridable function to link this ZoneInfo actor to a skybox
	LinkToSkybox();
}

// When an actor enters this zone.
event ActorEntered( actor Other );

// When an actor leaves this zone.
event ActorLeaving( actor Other );

defaultproperties
{
     KillZ=-1000000.0
     bStatic=True
     bNoDelete=True
     Texture=Texture'Engine.S_ZoneInfo'
     AmbientSaturation=0
	 DistanceFogColor=(R=128,G=128,B=128,A=0)
	 DistanceFogStart=3000
	 DistanceFogEnd=8000
	 DistanceFogBlendTime=1.0

	 WindDirection=15
	 WindIntensity=5
	 WindSwaySpeed=1.5
	 WindFlutterSpeed=0.5
	 SplitScreenDistanceFadeScale=1.0
	 DistanceFadeScale=1.0
	 
	 ParticleAmbientColor=(R=255,G=255,B=255,A=255)
}
