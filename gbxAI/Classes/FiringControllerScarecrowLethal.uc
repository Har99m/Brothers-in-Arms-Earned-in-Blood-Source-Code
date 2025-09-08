class FiringControllerScarecrowLethal extends FiringControllerScarecrow;

var array<gbxPawn> HitList;

//---------------------------------------------------------
//	AdjustAimNew
//---------------------------------------------------------
function Rotator AdjustAimNew( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, optional out int bSkipDoTrace )
{
	if ( TargetIsOnHitList() )
		return AimRotator;
	else
		return Super.AdjustAimNew( Ammo, ProjStart, AimRotator, bSkipDoTrace );
}

//---------------------------------------------------------
//	TargetIsOnHitList
//---------------------------------------------------------
function bool TargetIsOnHitList()
{
	local int x;

	if ( Target == None )
		return false;

	for( x=0; x < HitList.Length; ++x )
		if ( HitList[x] == Target )
			return true;

	return false;
}

//---------------------------------------------------------
//	NotifyEnteredVolume
//---------------------------------------------------------
function NotifyEnteredVolume( gbxPawn Other )
{
	local int x;

	for( x=0; x < HitList.Length; ++x )
		if ( HitList[x] == Other )
			return;

	HitList.Length = HitList.Length + 1;
	HitList[ HitList.Length - 1 ] = Other;
}

//---------------------------------------------------------
//	NotifyExitedVolume
//---------------------------------------------------------
function NotifyExitedVolume( gbxPawn Other )
{
	local int x;

	for( x=0; x < HitList.Length; ++x )
		if ( HitList[x] == Other )
		{
			HitList.Remove( x, 1 );
		}
}

//---------------------------------------------------------
//	Destroyed
//---------------------------------------------------------
function Destroyed()
{
	Super.Destroyed();
	HitList.Remove( 0, HitList.Length );
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	MyLogSelectName="FCSCARECROWLETHAL"
}