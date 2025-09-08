class ACTION_ChangeController extends ScriptedAction;

var (Action) class<Controller>  NewControllerClass;
var (Action) bool bDontTransitionToCombat;

function bool InitActionFor(ScriptedController C)
{
	local Controller NewC;
	local AnimPawn gbxP;
	
	gbxP = AnimPawn(C.Pawn);
	if( gbxP != None && !gbxP.IsDead() )
	{		
		NewC = C.Spawn( NewControllerClass );

		if( NewC == None )
		{
			log( NewC $ ".ACTION_ChangeController( '" $ NewControllerClass $ "  ): could not spawn controller of that class."  );
		}
		else
		{
			// Make the prior controller unpossess the pawn.
			if( gbxP.Controller != None )
			{
				if (gbxP.Controller.IsA('ScriptedController'))
				{
					gbxP.m_bDisableAnimQueue = false;
					gbxP.FlushAnimQueueChannel( 0, true );
					gbxP.ClearIdleQueue();
					gbxP.m_fRunNextQueueIdle = false;
					gbxP.bDoHeadTurn = true;
					gbxP.SetLookAtTarget( None );
					if (gbxPawn(gbxP) != None)
					{
						gbxPawn(gbxP).bDontLookAtPlayers = false;
					}
				}
				
				// GBX:RSC - copy the old controller's destination to the new controller
				NewC.Destination = gbxP.Controller.Destination;

				gbxP.Controller.UnPossess();
				if ( C != None )
				{
					C.Destroy();
				}
				log("gbxP.ACTION_ChangeController() - 1 - "$C);
			}

			if (gbxPawn(gbxP) != None)
			{
				gbxPawn(gbxP).bDontTransitionToCombat = bDontTransitionToCombat;
			}
			NewC.Possess( gbxP );
		}
	}
	
	return true;
}

function string GetActionString()
{
	return ActionString@NewControllerClass;
}

defaultproperties
{
	ActionString="Change to controller "
}
