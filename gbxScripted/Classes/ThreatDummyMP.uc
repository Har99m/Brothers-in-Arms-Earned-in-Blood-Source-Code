// GEARBOX 2004-05-28 JWS created
//
// Used to do MP level testing
class ThreatDummyMP extends InfantryUSA
	placeable;

function bool InGodMode()
{
	return true;
}

defaultproperties
{
	ControllerClass=class'gbxAI.DumbMind'
}
