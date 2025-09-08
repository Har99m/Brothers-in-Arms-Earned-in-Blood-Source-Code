class ACTION_WaitForAnimEnd extends LatentScriptedAction;



var(Action) int Channel;

function bool CompleteOnAnim(ScriptedController C, int Num)
{
	return (Channel == Num);
}

defaultproperties
{
	ActionString="Wait for animend"
	bValidForTrigger=false
}
