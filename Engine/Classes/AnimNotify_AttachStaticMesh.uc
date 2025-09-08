class AnimNotify_AttachStaticMesh extends AnimNotify_Scripted;



var() StaticMesh	StaticMesh;
var() name			BoneName;

simulated function AttachToPawn(AnimPawn P)
{
	if (P != None)
	{
		P.AttachScriptedAttachment( StaticMesh, BoneName );
	}
}

event Notify( Actor Owner )
{
	if (Owner.IsA('AnimPawn'))
	{
		AttachToPawn( AnimPawn(Owner) );
	}
}
