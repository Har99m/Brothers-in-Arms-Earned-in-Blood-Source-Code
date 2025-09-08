class DumbMind extends Mind;



//
// DumbMind is an AIController with NO AI at all, it just spawns FiringController and NavigationController
//

function PostNetBeginPlay()
{
	Super(gbxAIController).PostNetBeginPlay();

	NavigationController = Spawn( NavigationControllerClass );
	NavigationController.SetMind(Self);

	FiringController = Spawn( FiringControllerClass );
	FiringController.SetMind(Self);
	FiringController.SetNavController(NavigationController);
}

function Possess(Pawn aPawn)
{
	Super(gbxAIController).Possess(aPawn);

	Pawn.SetMovementPhysics();
	if (Pawn.Physics == PHYS_Walking)
		Pawn.SetPhysics(PHYS_Falling);

	ClientSwitchToBestWeapon();

	WGPawn = WargamePawn( aPawn );

	if (FiringController != None)
	{
		FiringController.Possess(aPawn);
	}

	if (NavigationController != None)
	{
		NavigationController.Possess(WGPawn);
	}

	SetFacingPolicy(FACE_Destination);
}

function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
}

function DisplayDebugSpecial( HUD H )
{
}

function PawnDied(Pawn P)
{
	Super(gbxAIController).PawnDied( P );

	if( P != WGPawn )
	{
		Log( "WARNING: " $ Name $ "(" $ Pawn.Name $ ").PawnDied( " $ P $ " ) called for P != WGPawn.", 'Mind' );
		return;
	}

	// Pawn should leave unit.
	WGPawn.MyUnit.RemoveMember( WGPawn );

	Destroy();
}

function Destroyed()
{
	// Destroy assistants too.

	FiringController.Destroy();
	NavigationController.Destroy();

	Super(gbxAIController).Destroyed();
}

auto state Maneuvering
{
}

function ManeuverComplete()
{
}

function ManeuverFailed()
{
}

function CoverFound(ECoverType CoverTypeFound, ActorLite NavPoint, int NumThreatsCovered)
{
}

function NoCoverFound()
{
}

/// POSTURE RELATED /////////////////////////////////////////////////////

function RequestPawnToStand()
{
	// stand up (unless there's a reason not to)...
	WGPawn.StartGoingToStand();
}

function RequestPawnToCrouch()
{
	// change to crouching (unless there's a reason not to)...
	WGPawn.StartGoingToCrouch();
}

function RequestPawnToGoProne()
{
	// go prone (unless there's a reason not to)...
//DISABLED	WGPawn.StartGoingToProne();
}

defaultproperties
{
	bHidden=true

	bIsPlayer=true
	TimerInterval=0.5

	FiringControllerClass=class'FiringControllerInfantry'
	NavigationControllerClass=class'NavigationController'
}
