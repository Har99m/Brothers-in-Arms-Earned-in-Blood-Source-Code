class ACTION_DestroyActor extends ScriptedAction;



var(Action)		name			DestroyTag;

function bool InitActionFor(ScriptedController C)
{
	local Actor a;

	if(DestroyTag != 'None')
	{
		ForEach C.AllActors(class'Actor', a, DestroyTag)
		{
			if (a.IsA('TerrainInfo'))
			{
				TerrainInfo(a).m_fTerrainDisabled=true;
			}
			else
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
	ActionString="Destroy actor"
}
