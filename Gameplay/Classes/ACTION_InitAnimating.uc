class ACTION_InitAnimating extends ScriptedAction;

enum ERootTeleportMode
{
	TELEPORT_None,
	TELEPORT_AtEndRotate,
	TELEPORT_AtEndNoRotate,
	TELEPORT_AtBeginRotate,
	TELEPORT_AtBeginNoRotate,
};

var(Action) ERootTeleportMode bTeleportAtAnimEnd;
var(Action) bool bNoTurnBody;
var(Action) bool bDispositionAnimPlaying;
var(Action) bool bUpdate;
var(Action) bool bStart;

function bool InitActionFor(ScriptedController C)
{
	local AnimPawn P;

	P = AnimPawn(C.GetInstigator());
	
	if (P != None)
	{
		P.m_bTeleportAtAnimEnd = bTeleportAtAnimEnd;
		P.bNoTurnBody = bNoTurnBody;
		P.m_fDispositionAnimPlaying = bDispositionAnimPlaying;
	}
	
	if (bUpdate)
	{
		return false;
	}
	
	if (bStart)
	{
		AnimPawn(C.Pawn).FlushAnimQueueChannel( 0,,true );
		AnimPawn(C.Pawn).m_bDisableAnimQueue = true;
	}
	else
	{
		AnimPawn(C.Pawn).m_bDisableAnimQueue = false;
		C.Pawn.PlayWaiting();
	}
	return false;
}
