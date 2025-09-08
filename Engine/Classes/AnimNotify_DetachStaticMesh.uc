class AnimNotify_DetachStaticMesh extends AnimNotify_Scripted;



var() StaticMesh	StaticMesh;
var() name			BoneName;

simulated function DetachFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.DetachScriptedAttachment( StaticMesh, BoneName );
	}
}

event Notify( Actor Owner )
{
	if (Owner.IsA('AnimPawn'))
	{
		DetachFromPawn( AnimPawn(Owner) );
	}
}
