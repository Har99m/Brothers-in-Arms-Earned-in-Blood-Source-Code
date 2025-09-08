//=============================================================================
// ParallaxSkyZoneInfo.
//=============================================================================
class ParallaxSkyZoneInfo extends SkyZoneInfo
	native;



var() edfindable Actor WorldCenterActor;	// An actor representing the center of your level.
											// When the player is at the location of this actor,
											// the sky zone is rendered from the position of SkyCenterActor.

var() edfindable Actor SkyCenterActor;

var() float ParallaxScale;					// Scales the movement of the SkyZoneInfo object
											// relative to the movement of the player.
											// Should be in the range [0,1].
											// If 0, kills parallax.
											// Generally, small values (e.g. 0.01) are best,
											// But it depends on the size of both your map
											// and your skybox.
											// Experiment! You won't hurt it.

var vector OriginalLoc;

defaultProperties
{
	Texture=Texture'Engine.S_ZoneParallax'
	bStatic=true
	ParallaxScale=0.05
}
