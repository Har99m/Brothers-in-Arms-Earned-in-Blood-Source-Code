class TriggeredScriptMPNetworked extends TriggeredScriptMP
	placeable;

// properties
var() bool bReplicateTriggerEvent; // Set to true if the client needs to know when this script is triggered

// internal state
var byte ReplicatedTriggerCount, LastReplicatedTriggerCount;

replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		ReplicatedTriggerCount;
}

simulated function PostNetReceive()
{
	if (bReplicateTriggerEvent && ReplicatedTriggerCount != LastReplicatedTriggerCount )
	{
		LastReplicatedTriggerCount = ReplicatedTriggerCount;

		GotoState( 'Triggered' );
	}
}

function OnTrigger()
{
	Super.OnTrigger();

	if (bReplicateTriggerEvent)
	{
		ReplicatedTriggerCount++;
	}
}

// Copied these states from TriggeredScript so that I could make them simulated
auto simulated state Start
{
Begin:

	// Your code here!

	GotoState( 'Default' );
}

simulated state Default
{
Begin:

	// Your code here!

}

simulated state Triggered
{
Begin:

	// Your code here!

	GotoState( 'Default' );
}

defaultproperties
{
	bReplicateTriggerEvent=true

	bNoDelete=false
	RemoteRole=ROLE_AutonomousProxy
	
	bAlwaysRelevant=true
	bSkipActorPropertyReplication=true
	bOnlyDirtyReplication=true

	bNetNotify=true
}