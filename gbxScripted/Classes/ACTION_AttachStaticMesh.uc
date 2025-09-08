class ACTION_AttachStaticMesh extends ScriptedAction;



var(Action) StaticMesh	StaticMesh;
var(Action) name		BoneName;

simulated function AttachToPawn(AnimPawn P)
{
	if (P != None)
	{
		P.AttachScriptedAttachment( StaticMesh, BoneName );
	}
}

function bool InitActionFor(ScriptedController C)
{
	if( C.Pawn == None )
	{
		Log( "WARNING: " $ class $ ".InitActionFor( " $ C $ " ) no pawn set, or pawn lacks controller." );
		return false;
	}

	if (C.Pawn.IsA('AnimPawn'))
	{
		AttachToPawn( AnimPawn(C.Pawn) );
	}

	return false;
}

defaultproperties
{
}
