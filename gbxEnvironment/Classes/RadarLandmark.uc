//=============================================================================
// RadarLandmark.
//
// A landmark to indicate the SW corner of the map to be used in figuring out how to associate the radar map with
// the world
//
//=============================================================================
class RadarLandmark extends Info
	placeable;



enum TextAlign
{
	LandmarkNE,
	LandmarkSE,
	LandmarkSW,
	LandmarkNW
};

var() float m_flRadarLandmarkX;		// Bitmap X coordinate this landmark position corresponds to on the radar map
var() float m_flRadarLandmarkY;		// Bitmap Y coordinate this landmark position corresponds to on the radar map
var() TextAlign m_eLandmarkLoc;		// What corner of the realestate does this landmark represent.

defaultproperties
{
     m_flRadarLandmarkX=0.000000
     m_flRadarLandmarkY=0.000000
     m_eLandmarkLoc = LandmarkSW
}
