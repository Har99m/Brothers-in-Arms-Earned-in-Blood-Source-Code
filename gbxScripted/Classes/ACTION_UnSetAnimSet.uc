class ACTION_UnSetAnimSet extends ScriptedAction;



var(Action) name MeshAnimName;

function bool InitActionFor(ScriptedController C)
{
	local MeshAnimation	aMeshAnim;
	local Pawn			thePawn, aPawn;

	thePawn = C.Pawn;	
	if( thePawn != None )
	{
		aMeshAnim = MeshAnimation(thePawn.UnlinkSkelAnimByName( ""$MeshAnimName, false ));
		if (aMeshAnim != None)
		{
			foreach C.AllActors( class'Pawn', aPawn )
			{
				if (MeshAnimation(aPawn.GetSkelAnimByName( ""$MeshAnimName )) == aMeshAnim)
				{
					Log("ACTION_UnsetAnimSet( "$thePawn$", "$MeshAnimName$" ) - "$aMeshAnim$" - Not Deleted");
					return false;
				}
			}
			
			Log("ACTION_UnsetAnimSet( "$thePawn$", "$MeshAnimName$" ) - "$aMeshAnim$" - Deleted");
//			delete(aMeshAnim);
		}
	}
	return false;
}

function string GetActionString()
{
	return ActionString@MeshAnimName;
}

defaultproperties
{
	ActionString="UnSetAnimSet"
}
