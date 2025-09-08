// GEARBOX 2004-05-28 JWS created
//
// Used to do MP level testing
class ThreatDummyMPGermanSpawner extends CharacterSpawnerMP
	placeable;

defaultproperties
{
	PawnClass=class'gbxScripted.ThreatDummyMP'
	ControllerClass=class'gbxAI.DumbMind'

	UnitToJoin=ThreatDummyGermanUnit
	Team=TEAM_German
}
