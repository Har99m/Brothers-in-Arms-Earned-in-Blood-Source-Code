//=============================================================================
// BlockedPath.
//
//=============================================================================
class BlockedPath extends NavigationPoint
	placeable;



function Trigger( actor Other, pawn EventInstigator )
{
	bCodeBlocked = !bCodeBlocked;
}

defaultproperties
{
	bCodeBlocked=true
}
