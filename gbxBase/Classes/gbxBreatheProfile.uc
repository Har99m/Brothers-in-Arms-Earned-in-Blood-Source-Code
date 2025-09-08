// This class was factored out of gbxWeapon to make the clients work in MP 2004-09-07 JWS
class gbxBreatheProfile extends Actor
	abstract;

var Range BreathePitchAdjustRate;		// fatigue speeds up  breathing motion (Min @ 0 fatigue)
var Range BreatheYawAdjustRate;			// fatigue speeds up horizontal motion (Min @ 0 fatigue)
var Range BreatheAttenAccel;			// fatigue accelerates inhale/exhale start motion (Max @ 0 fatigue)
var Range BreatheAttenDecel;			// fatigue decelerates inhale/exhale more abruptly (Max @ 0 fatigue)
var Range BreatheYawLimit;				// fatigue increases horizontal motion range (Min @ 0 fatigue)

defaultproperties
{
	BreathePitchAdjustRate=(Min=0,Max=0)
	BreatheYawAdjustRate=(Min=0,Max=0)
	BreatheYawLimit=(Min=0,Max=0)
	BreatheAttenAccel=(Min=0,Max=0)
	BreatheAttenDecel=(Min=0,Max=0)
}