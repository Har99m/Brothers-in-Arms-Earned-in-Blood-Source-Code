//=============================================================================
// Editor-placeable actor denotes the locations of 'corners,'
// around which soldiers can peek.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class CornerPoint extends NavigationPoint
	native
	placeable;

cpptext
{
	virtual bool ProvidesCoverFrom( const FVector& ThreatLocation, int Posture, APawn* pThreat=NULL );
	virtual bool ProvidesDoubleCoverFrom( const FVector& ThreatLocation, int Posture, APawn* pThreat=NULL );
	void PostEditChange();
}

var (CornerPoint) bool IsLeftCorner;
var Vector VantageVector;		// The location next to this corner from which shots may be taken.

var const float VantageVectHorizOffset;


function PostBeginPlay()
{
	local Rotator TempRot;
	local Vector TempVect;
	
	Super.PostBeginPlay();

	TempRot = Rotation;
	TempRot.Pitch = 0;
	TempRot.Roll = 0;
	
	if ( IsLeftCorner )
	{
		TempRot.Yaw = ( TempRot.Yaw + 16384 ) & 65535;
	}
	else
	{
		TempRot.Yaw = ( TempRot.Yaw - 16384 ) & 65535;
	}
	
	TempVect = Vector( TempRot );
	VantageVector = Location + VantageVectHorizOffset * TempVect;
}

function Vector GetVantageVector()
{
	return VantageVector;
}

// Corner points: in addition to the parent's functionality here,
// consider a direction covered if it is only one cover bit away from 
// the bit that faces the wall (the forward diagonal, in other words)
// and the wall-facing bit provides cover.
//
native function bool ProvidesCoverFrom( Vector ThreatLocation, int Posture );

defaultproperties
{
	Texture=Texture't_interface_mb.debug.S_CornerNode'	
	bCollideWhenPlacing=false

	IsLeftCorner=true
	bDirectional=true
	VantageVectHorizOffset=100.0
}
