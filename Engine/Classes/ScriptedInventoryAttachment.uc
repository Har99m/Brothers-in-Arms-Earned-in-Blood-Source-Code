class ScriptedInventoryAttachment extends InventoryAttachment;

function InitDroppedItem()
{
	SetPhysics(PHYS_Falling);
	bAlwaysRelevant = false;
	bUpdateSimulatedPosition = true;
    LifeSpan = 16;
	bIgnoreEncroachers=false; // handles case of dropping stuff on lifts etc
	SetCollision( true, false, false );
	bCollideWorld=true;
    bFixedRotationDir=True;
    RotationRate.Yaw=5000;
    DesiredRotation.Yaw=30000;
	bOrientOnSlope=true;
	bUseCylinderCollision=true;
	bShouldBaseAtStartup=true;
}

//
// Toss this item out.
//
function DropFrom(vector StartLocation)
{
	SetDefaultDisplayProperties();
	StopAnimating();
	GotoState('');

	bOnlyDrawIfAttached = false;
	SetOwner(None);
	
	InitDroppedItem();
}

defaultproperties
{
	bOnlyDrawIfAttached=true
	NetUpdateFrequency=10
	DrawType=DT_StaticMesh
	RemoteRole=ROLE_SimulatedProxy
	bAcceptsProjectors=True
	bUseLightingFromBase=True
    bOnlyDirtyReplication=true
	bCollideWorld=true

	CollisionRadius=+00016.000000
	CollisionHeight=+0003.000000
}
