class HoldSpot extends WargameScriptedSequence
	notplaceable;



function FreeScript()
{
	Destroy();
}

defaultproperties
{
	bCollideWhenPlacing=false
	bStatic=false
	bNoDelete=false
}
