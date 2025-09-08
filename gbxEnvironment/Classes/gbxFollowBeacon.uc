// ====================================================================
//  Class:  gbxFollowBeacon
//
//  <Enter a description here>
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class gbxFollowBeacon extends gbxWaypointBeacon;



var () Actor m_anOwner;

simulated function Tick(float Delta)
{
	if (m_anOwner == None)
		return;

	if (bEnabled)
		SetLocation( m_anOwner.Location );
}

defaultproperties
{
}
