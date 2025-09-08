class ThreatDummySpawner extends CharacterSpawner
	placeable;



defaultproperties
{
	Texture=Texture'Engine.S_CharacterSpawnerGerman'
	PawnClass=class'gbxScripted.ThreatDummy'
	ControllerClass=class'gbxAI.DumbMind'

	UnitToJoin=None

	//Job=Job_None

	RequiredEquipment[0]="gbxInventory.WeapDEK98_"
}
