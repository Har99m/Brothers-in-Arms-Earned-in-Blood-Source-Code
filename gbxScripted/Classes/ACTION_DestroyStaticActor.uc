class ACTION_DestroyStaticActor extends ScriptedAction;



var(Action)		name			DestroyTag;

function bool InitActionFor(ScriptedController C)
{
	local Actor a;

	if(DestroyTag != 'None')
	{
		ForEach C.AllActors(class'Actor', a, DestroyTag)
		{
			if (a.bStatic)
				a.bStatic = false;
			a.Destroy();
		}
	}

	return false;
}

function string GetActionString()
{
	return ActionString;
}

defaultproperties
{
	ActionString="Destroy static actor"
}
