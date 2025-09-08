class ACTION_TeleportToPoint extends LatentScriptedAction;



var(Action) name DestinationTag;	// tag of destination - if none, then use the ScriptedSequence
var(Action) bool bPlaySpawnEffect;
var(Action) bool bTeleportPlayer;

var ActorLite Dest;

function bool InitActionFor(ScriptedController C)
{
	local Pawn P;
	local ActorLite AL;

	Dest = C.SequenceScript.GetMoveTarget();

	if ( DestinationTag != '' )
	{
		for (AL=C.Level.NavigationPointList; AL!=None; AL=AL.nextNavigationPoint)
		{
			if (AL.bIsNavigationPoint)
			{
				if (NavigationPoint(AL).Tag == DestinationTag)
					break;
			}
			else if (AL.bIsNavigationPointLite)
			{
				if (NavigationPointLite(AL).Tag == DestinationTag)
					break;
			}
		}

		Dest = AL;
	}

	if( bTeleportPlayer )
	{
		P = C.Level.GetLocalPlayerController().Pawn;
	}
	else
	{
		P = C.GetInstigator();
	}

	if (!Dest.bIsNavigationPointLite)
	{
		P.SetLocation(Actor(Dest).Location);
		P.SetRotation(Actor(Dest).Rotation);
	}
	else
	{
		P.SetLocation(NavigationPointLite(Dest).Location);
		P.SetRotation(NavigationPointLite(Dest).Rotation);
	}

	P.OldRotYaw = P.Rotation.Yaw;
	if ( bPlaySpawnEffect )
		P.PlayTeleportEffect(false,true);
	return false;
}
