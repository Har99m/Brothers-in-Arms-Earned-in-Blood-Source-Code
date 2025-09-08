//=============================================================================
// SubActionCameraShake:
//
// Shakes the camera randomly.
//=============================================================================
class SubActionCameraShake extends MatSubAction
	native;

var(Shake)	rangevector		Shake;
var(Shake)	float			RollMag;
var(Shake)	float			RollRate;
var(Shake)	float			RollTime;
var(Shake)	Vector			OffsetMag;
var(Shake)	Vector			OffsetRate;
var(Shake)	float			OffsetTime;

defaultproperties
{
	Icon=SubActionCameraShake
	Desc="Shake"
}
