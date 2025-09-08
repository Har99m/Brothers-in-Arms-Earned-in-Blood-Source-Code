class ACTION_TeleportToRoot extends LatentScriptedAction;

enum ERootTeleportMode
{
	TELEPORT_None,
	TELEPORT_AtEndRotate,
	TELEPORT_AtEndNoRotate,
	TELEPORT_AtBeginRotate,
	TELEPORT_AtBeginNoRotate,
};

var(Action) ERootTeleportMode bTeleportAtAnimEnd;

function bool InitActionFor(ScriptedController C)
{
	local AnimPawn P;

	P = AnimPawn(C.GetInstigator());
	
	if (P != None)
	{
		P.m_bTeleportAtAnimEnd = bTeleportAtAnimEnd;
	}
	
	return false;
}
