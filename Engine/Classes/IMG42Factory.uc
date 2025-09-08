//=============================================================================
// Abstract base class for gbxInventory.MG42Factory.  This abstract class is
// necessary so that UnrealEd can display kill-zone radii in the editor.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class IMG42Factory extends Actor
	native
	abstract
	notplaceable;



var (MG42Factory)	float	Zone1OuterRadius,			// Distances defining three 'kill zones' for the MG42.
							Zone2OuterRadius,			// (Zone 1 == closest to turret; Zone 3 == farthest).
							Zone3OuterRadius;
var (MG42Factory)	float	NoShotProtectionDist;
