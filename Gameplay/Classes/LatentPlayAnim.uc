class LatentPlayAnim extends LatentScriptedAction;



function SetCurrentAnimationFor(ScriptedController C)
{
	if ( C.Pawn.IsAnimating(0) )
		C.CurrentAnimationWait = self;
	else
		C.CurrentAnimationWait = None;
}
