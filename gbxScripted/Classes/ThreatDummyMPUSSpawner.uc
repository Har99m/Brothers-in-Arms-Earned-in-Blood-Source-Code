// GEARBOX 2004-05-28 JWS created
//
// Used to do MP level testing
class ThreatDummyMPUSSpawner extends CharacterSpawnerMP
	placeable;

defaultproperties
{
	PawnClass=class'gbxScripted.ThreatDummyMP'
	ControllerClass=class'gbxAI.DumbMind'

	UnitToJoin=ThreatDummyUSUnit
	Team=TEAM_US
}
