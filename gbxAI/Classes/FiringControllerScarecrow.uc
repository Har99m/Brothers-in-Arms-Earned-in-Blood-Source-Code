class FiringControllerScarecrow extends FiringControllerInfantry;

function StartFiringFromCover( Pawn NewTarget )
{
	GotoState( 'FiringFromCover' );
}

function EnsureWeaponIsCurrent()
{
	if ( MyMind == None )
		return;

	if ( Pawn != None && Pawn.Weapon != None && TheWeapon != Pawn.Weapon )
	{
		TheWeapon = gbxWeapon( Pawn.Weapon );
	}
}

state Exposed
{
}

state FiringFromCover
{
	function bool DoMountAction()
	{
		WGPawn.StartGoingToCrouch( true );
		bMountSuccessful = true;
		return true;
	}
}

state HunkeredDown
{
	function BeginState()
	{
		Super.BeginState();
		WGPawn.StartGoingToCrouch( true );
	}

	function bool IsNearCoverPoint() 
	{ 
		return true; 
	}

	function bool ShouldPeekThisRound()
	{
		return false;
	}
}

state ConsiderFiringOptions
{
	function bool HasShotAroundCorner()
	{
		return false;
	}
}

state FireOverWall
{
	function PositionSelf()
	{
		WGPawn.StartGoingToStand( true );
		MyMind.RequestFacingPolicy( FACE_Enemy );
	}

	function bool CanThrowGrenade( float DistToTarget )
	{
		return false;
	}

	function bool CanShootAtTarget() 
	{
		return true;
	}
}

state GoBackToCover
{
	function bool ReturnToCover() 
	{
		return true;
	}

	function bool ReturningToCover() 
	{
		return false;
	}
}


simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	Canvas.DrawColor.R = 0;
	Canvas.DrawColor.G = 255;
	Canvas.DrawColor.B = 255;
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("FIRINGCONTROLLER: "$Self.name$"  PAWN: "$Pawn.Name, false);	

	Canvas.DrawColor.R = 255;
	Canvas.DrawColor.G = 255;
	Canvas.DrawColor.B = 255;

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("STATE: "$GetStateName(), false, 0.9, 0.9);

	if ( !NoShow )
	{		
		Canvas.DrawColor.R = 0;
		Canvas.DrawColor.G = 255;
		Canvas.DrawColor.B = 255;

		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("TARGET: "$Target, false, 0.9, 0.9);

		YPos += YL;
		Canvas.SetPos(4,YPos);
			if ( MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED )
			Canvas.DrawText("SUPPRESSION LEVEL: NOT suppressed", false, 0.9, 0.9);
			else if ( MyMind.GetSuppressionLevel() == SL_SUPPRESSED )
			Canvas.DrawText("SUPPRESSION LEVEL: SUPPRESSED", false, 0.9, 0.9);

		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("COVER POINT: "$Pawn.MyClaimedNavPoint, false, 0.9, 0.9);

		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("STATE LABEL: "$StateInfoLabel, false, 0.9, 0.9 );

		YPos += YL;
		Canvas.SetPos(4,YPos);
	}
}


defaultproperties
{
	MyLogSelectName="FCSCARECROW"
}