class FieldPromotionFlow extends Object within gbxPlayerController
	native;
	
var protected gbxPlayerController MyPlayerController;

var private bool bInitialized;
var private bool bInitializedExecution;

native function InitExecution();

function Initialize(gbxPlayerController playerController)
{
	if ( !bInitializedExecution )
	{
		InitExecution();
		bInitializedExecution = true;
	}
	
	MyPlayerController = playerController;
	bInitialized = true;
	
	GotoState('ViewingDeadBody');
}

function Shutdown()
{
	bInitialized = false;
	MyPlayerController = None;
}

function bool IsInitialized()
{
	return bInitialized;
}

function PlayerTick( float DeltaTime )
{
}

exec function FieldPromoteSelect( optional float F )
{
}

exec function FieldPromoteChoose( optional float F )
{
}

function InstantPromote()
{
	ServerSetFieldPromoteAutochoose(true);
	bFieldPromoteAutochoose = true;

    LoadPlayers();
	ServerReStartPlayer();
}

function bool IsViewingDeadBody()
{
	return false;
}

function bool AnyAIGuysRemaining()
{
	local bool rslt;

	if (( LastPlayerUnit != None ) && ( LastPlayerUnit.NumSubUnits <= 0 ))
	{
		rslt = false;
	}
	else
	{
		rslt = true;
	}

	return rslt;
}

state FieldPromotionStep
{
}

state ViewingDeadBody extends FieldPromotionStep
{
	function BeginState()
    {
		log("ViewingDeadBody::BeginState()", 'MP');
    }
    
	function PlayerTick( float DeltaTime )
	{
		Global.PlayerTick( DeltaTime );
	}
	
	exec function FieldPromoteSelect( optional float F )
    {
		Log("ViewingDeadBody::FieldPromoteSelect()", 'MP');

		InstantPromote();
		shutdown();
    }
    
    exec function FieldPromoteChoose( optional float F )
	{
		Log("ViewingDeadBody::FieldPromoteChoose()", 'MP');
		
		if ( AnyAIGuysRemaining() == true )
		{
			ServerViewNextPlayer();
			GotoState('WaitingForNewViewTarget');
		}
	}

	function bool IsViewingDeadBody()
	{
		return true;
	}
}

state WaitingForNewViewTarget extends FieldPromotionStep
{
	function BeginState()
	{
		Log("WaitingForNewViewTarget::BeginState()", 'MP');
	}
	
	function PlayerTick( float DeltaTime )
	{
		Global.PlayerTick( DeltaTime );
		
		// Make sure we still have living AI soldiers, if not, automatically field promote which will cause the player to respawn
		if ( AnyAIGuysRemaining() == false )
		{
			Log("WaitingForNewViewTarget::PlayerTick(): All AI guys are dead -> auto respawn", 'MP');
			InstantPromote();
			shutdown();
		}
		else
		{
			// If we're noew viewing an alive AI soldier, let's go ahead and start tactical view.
			if ( Pawn(ViewTarget) != None && !ViewTarget.IsA('gbxPlayerPawn') && !Pawn(ViewTarget).IsDead() )
			{
				Log("WaitingForNewViewTarget::PlayerTick(): Found new view target", 'MP');
				GotoState('SelectingSoldier');
			}
		}
	}
	
	exec function FieldPromoteSelect( optional float F )
    {
    }
    
    exec function FieldPromoteChoose( optional float F )
	{
	}
}

state SelectingSoldier extends FieldPromotionStep
{
	function BeginState()
	{
		Log("SelectingSoldier::BeginState()", 'MP');
		
		log("SelectingSoldier::BeginState(): Activating oracle.", 'MP');
		ActivateFieldPromotionOracle();
				
		ServerSetFieldPromoteAutochoose(false);
		bFieldPromoteAutochoose = false;
	}
	
	function PlayerTick( float DeltaTime )
	{
		Global.PlayerTick( DeltaTime );
		
		// Make sure we still have living AI soldiers, if not, automatically field promote which will cause the player to respawn
		if ( AnyAIGuysRemaining() == false )
		{
			Log("SelectingSoldier::PlayerTick(): All AI guys are dead -> auto respawn", 'MP');
			GotoState('WaitingForNewPawn');
			InstantPromote();
		}
		else
		{
			// If we're viewing an AI soldier, make sure he's not dead
			if ( Pawn(ViewTarget) != None && !ViewTarget.IsA('gbxPlayerPawn') && Pawn(ViewTarget).IsDead() )
			{
				Log("SelectingSoldier::PlayerTick(): Current view target has died, selecting new one", 'MP');
				FieldPromoteChoose();
			}
			else
			{
				if (ViewTarget != None)
				{
					OracleCam.SetOwnerPlayerController(MyPlayerController);
				}
			}
		}
	}
	
	exec function FieldPromoteSelect( optional float F )
    {
		Log("SelectingSoldier::FieldPromoteSelect()", 'MP');
		
		GotoState('WaitingForNewPawn');

        LoadPlayers();
		ServerReStartPlayer();
    }
    
    exec function FieldPromoteChoose( optional float F )
	{
		Log("SelectingSoldier::FieldPromoteChoose()", 'MP');
		
		ServerViewNextPlayer();
	}
}



simulated state WaitingForNewPawn extends FieldPromotionStep
{
	function BeginState()
	{
		Log("WaitingForNewPawn::BeginState()", 'MP');
	}
	
	function EndState()
	{
		Log("WaitingForNewPawn::EndState()", 'MP');

		if (IsInOracleCamMode())
		{
			OracleCam.AddTarget(Pawn);
			OracleCam.SetOwnerPlayerController(MyPlayerController);
			ActivateFieldPromotionOracle();
		}
		
		Shutdown();
	}
	
	function PlayerTick( float DeltaTime )
	{		
		Global.PlayerTick( DeltaTime );
		
		if (Pawn != None)
		{
			Log("WaitingForNewPawn::PlayerTick(): Now viewing player pawn, shutting down oracle cam.", 'MP');
			GotoState('');
		}
	}
}

defaultproperties
{
	MyPlayerController=None
	bInitialized=false
	bInitializedExecution=false
}

