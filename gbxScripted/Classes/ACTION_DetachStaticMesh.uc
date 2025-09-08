class ACTION_DetachStaticMesh extends ScriptedAction;



var(Action) StaticMesh	StaticMesh;
var(Action) name		BoneName;

simulated function DetachFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.DetachScriptedAttachment( StaticMesh, BoneName );
	}
}

function bool InitActionFor(ScriptedController C)
{
	if (C.Pawn.IsA('AnimPawn'))
	{
		DetachFromPawn( AnimPawn(C.Pawn) );
	}

	return false;
}

defaultproperties
{
}
