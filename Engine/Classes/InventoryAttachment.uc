class InventoryAttachment extends Actor
	native
	nativereplication;

cpptext
{
	INT* GetOptimizedRepList( BYTE* Recent, FPropertyRetirement* Retire, INT* Ptr, UPackageMap* Map, UActorChannel* Channel );
}

var bool bFastAttachmentReplication; // only replicates the subset of actor properties needed by basic attachments whose 
									 // common properties don't vary from their defaults

// ====================================================================
// GetFOVLocation - Returns a 3D world space coordinate for the given
// Location in the current FOV if the instigators view were a different FOV
// ====================================================================
simulated native function vector GetFOVLocation( vector Location, float NewFOV );

function InitFor(Inventory I)
{
	Instigator = I.Instigator;
}

defaultproperties
{
	bOnlyDrawIfAttached=true
	NetUpdateFrequency=10
	DrawType=DT_Mesh
	RemoteRole=ROLE_SimulatedProxy
	bAcceptsProjectors=True
	bUseLightingFromBase=True
    bOnlyDirtyReplication=true
    bDisableSorting=true
	bFastAttachmentReplication=true
}
