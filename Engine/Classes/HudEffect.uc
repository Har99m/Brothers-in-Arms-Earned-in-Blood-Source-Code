//=============================================================================
// Hud Effect: things attached to APlayerController and rendered as part of
//   the hud, either before or after the viewmodel
class HudEffect extends Object
	native;

struct native HudParticle
{
    var float   WakeupTime; // when was it created (might be in the future!)
    var float   ImpactTime; // how long until particle 'hits the wall' and stops translating
    var float   ZoomInTime; // how long until particle is at 100% size
    var float   PreImpactDistance;  // how far the object moves between wakeuptime and impacttime
    var float   PostImpactDistance; // how far the object moves between impacttime and global 'duraction'
    var float   FadeInTime; // linear interp from wakeup to fadein time, alpha
    var float   FadeOutTime;// linear interp from fadeout to global 'duration'
    var float   DripTime;   
    var float   DripScale;  // 0.0 = no drip, 1.0 = 100% drip
    var float   Size;       // size of particle
    var float   Alpha;
    var float   Brightness;
    var float   Angle;
    var float   StreakScale;
    var vector  Position;   // starting position
    var float   UVs[4];     // texture coordinates since its a subimage (UV upper left, UV upper right)
};

struct native HudParticleParameters
{
    var float    AlphaMax;
    var float    AlphaMin;
    var float    BrightnessMax;
    var float    BrightnessMin;
    var float    DripScale;
    var float    DripTime;
    var float    FadeInTime;     // How long after wakeup until the particle is full alpha
    var float    FadeInVariance;  // random scale for fade-in time
    var float    FadeOutTime;    // How long after SPAWN (NOT WAKEUP) time should alpha start fading out
    var float    FadeOutVariance; // random offset for fade-out time
    var float    ImpactTime;     // How long after WakeUp time should it 'hit the screen'
    var float    ImpactVariance;
    var float    SizeMax;        // Largest particle ize
    var float    SizeMin;        // Smallest particle size
    var float    PostImpactDistance; // How fast does the blood slide down after impact
    var float    PreImpactDistance;  // How fast does the blood move before impact
    var float    WakeUpDistanceFactor;  // Scale wakeup time by distance from spawn point
    var float    WakeUpVariance;      // random scale for wake-up time
    var float    ZoomInTime;          // How long after wake up until particle hits 100% size
    var float    ZoomInVariance;
    var float    OrientationFactor;   // How strongly oriented are they from the damage vector/position
    var float    StreakScale;         // How stretched are they
    var float    StreakScaleVariance; // How much can the streak length vary
    var float    PostImpactVariance;
    var float    PostImpactVarianceScaledBySize;
    var float    DistanceScaleA;
    var float    DistanceScaleB;
    var float    DistanceScaleC;
    var float    DistanceScaleMax;
    var float    DistanceScaleMin;
};
	
enum ERenderTime
{
	ERT_BeforeHUD,
	ERT_AfterHUD,
};

var int						MaxParticles;	// Maximum number of particles visible at any time
var vector                  DamageVector;   // The vector the damage is coming from
var vector                  LookAtVector;   // The vector the player was looking at when the damage was received
var int                     RandomSeed;     // For making things deterministic (for testing primarily)
var float                   Duration;       // How long the effect takes to execute

var material                Texture;        // Our beautiful texture
var int                     TextureTilesX;  // number subimage slots in X axis of texture
var int                     TextureTilesY;  // number subimage slots in Y axis of texture

var (HudEffect) ERenderTime WhenToRender;
var PlayerController Owner;

// NOTE: Run-time variables follow, should not be set directly except in the effect creating/rendering
var vector                  ScreenDamageVector;     // Vector in screen space the damage is coming from
var vector                  ScreenDamageTangent;    // Tangent vector to screen damage
var array<HudParticle> Particles;
var array<HudParticle> ActiveParticles;

native final function Initialize();
native final function CreateParticles( int Amount );
native final function ClearParticles();
native final function DrawHudEffect( Canvas Canvas );
native final function bool IsActive();

defaultproperties
{
	WhenToRender = ERT_BeforeHUD;
}
