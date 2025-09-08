// GEARBOX 2004-10-06 JWS created
//
// base class of the primary victory conditions for MP missions.
// These victory conditions can take priority over the secondary victory conditions at
// key moments.
class gbxPrimaryVictoryCondition extends gbxVictoryCondition
	abstract
	native;

function PauseSecondaryVictoryConditions()
{
	local gbxSecondaryVictoryCondition vc;
	local bool pauseResult;

	foreach DynamicActors(class'gbxSecondaryVictoryCondition', vc)
	{
		pauseResult = vc.Pause(self);

		if (pauseResult)
		{
			Log(self $ " gbxPrimaryVictoryCondition::PauseSecondaryVictoryConditions() paused " $ vc, 'JWS');
		}
		else
		{
			Log(self $ " WARNING! gbxPrimaryVictoryCondition::PauseSecondaryVictoryConditions() failed to pause " $ vc, 'JWS');
		}
	}
}

function UnPauseSecondaryVictoryConditions()
{
	local gbxSecondaryVictoryCondition vc;
	local bool unpauseResult;

	foreach DynamicActors(class'gbxSecondaryVictoryCondition', vc)
	{
		unpauseResult = vc.UnPause(self);

		if (unpauseResult)
		{
			Log(self $ " gbxPrimaryVictoryCondition::UnPauseSecondaryVictoryConditions() unpaused " $ vc, 'JWS');
		}
		else
		{
			Log(self $ " WARNING! gbxPrimaryVictoryCondition::UnPauseSecondaryVictoryConditions() failed to unpause " $ vc, 'JWS');
		}
	}
}

