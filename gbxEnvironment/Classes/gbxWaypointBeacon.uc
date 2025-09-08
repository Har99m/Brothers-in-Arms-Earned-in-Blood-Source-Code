// ====================================================================
//  Class:  gbxWaypointBeacon
//
//  <Enter a description here>
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class gbxWaypointBeacon extends gbxBeacons
	native;

simulated function DrawIcon(Canvas C, gbxHud H, float Scale, float X, float Y)
{
	C.SetPos(X-12,Y-12);
	C.DrawTile(Icon,24,24,0,0,32,32);
}

defaultproperties
{
//	Icon=texture'WG_HUD.HUD.radar_civi'
	bDrawDistance=true
    m_MarkerColor=(R=250,G=218,B=77,A=175)
}
