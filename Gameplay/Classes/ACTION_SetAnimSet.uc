class ACTION_SetAnimSet extends ScriptedAction;

var(Action) string MeshAnimName;

function bool InitActionFor(ScriptedController C)
{
	Super.InitActionFor( C );

	if ((MeshAnimName != "") && (AnimPawn(C.Pawn) != None))
	{

		AnimPawn(C.Pawn).MeshAnim = MeshAnimation(DynamicLoadObject(MeshAnimName,class'MeshAnimation'));
		if (AnimPawn(C.Pawn).MeshAnim != None)
		{
			AnimPawn(C.Pawn).MeshAnimName = MeshAnimName;
			AnimPawn(C.Pawn).CurMeshAnimName = AnimPawn(C.Pawn).MeshAnimName;
			C.Pawn.LinkSkelAnim(AnimPawn(C.Pawn).MeshAnim);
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
	ActionString="set animation set"
	bValidForTrigger=false
	MeshAnimName=""
}
