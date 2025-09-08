class SeeAndSuppressCache extends ISeeAndSuppressCache
	native
	noexport
	transient;

//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var byte padding[24];	// for m_CSSCache (12 bytes), m_VantageCache (12 bytes).
var int NumVantageRecords;
var float ExpireThresh;
var float MaxImpactDistance;
var float MinSuppressionDist;
var float CornerTargetOffset;
var bool bDisableCaching;		// GBX:naj - used to debug at runtime

struct native CSSCacheRecord
{
	var float Timestamp;
	var bool CanSee, CanSuppress;
	var bool CanHeadShot;
	var Vector SeeLoc, SuppressLoc, FailLoc;
};

//---------------------------------------------------------
// Initialize
//---------------------------------------------------------
function Initialize()
{
	NativeInitialize();
}

native function NativeInitialize();
native function bool NeedNewRecord( gbxPawn Looker, gbxPawn Target, int Posture, out CSSCacheRecord HashRecord, out int bRecordExists );
native function AddToCache( gbxPawn Looker, gbxPawn Target, int Posture, CSSCacheRecord pHashRecord, bool bRecordExists );


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	MaxImpactDistance=1000.0
	MinSuppressionDist=700.0
}