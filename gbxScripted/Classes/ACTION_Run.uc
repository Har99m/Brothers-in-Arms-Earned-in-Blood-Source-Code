class ACTION_Run extends ScriptedAction;



function bool InitActionFor(ScriptedController C)
{
	C.Pawn.ShouldCrouch(false);
//	if (WargamePawn(C.Pawn) != None)
//		WargamePawn(C.Pawn).SetCreeping(false);
	C.Pawn.SetWalking(false);
	return false;
}

defaultproperties
{
	ActionString="Run"
	bValidForTrigger=false
}
