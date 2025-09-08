class PlayerGrenadeTargetVolume extends Volume;

var() float MinimumPlayerRange;

defaultproperties
{
	MinimumPlayerRange=512.0
	bBlockZeroExtentTraces=true
	bProjTarget=true
}