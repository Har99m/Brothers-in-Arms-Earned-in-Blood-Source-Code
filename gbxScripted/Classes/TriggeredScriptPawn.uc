class TriggeredScriptPawn extends TriggeredScript
	placeable;

var Pawn		LatentTargetPawn;
var ActorLite	LatentTarget;	// Needed by move commands to track what a pawn was headed for.
var Vector		LatentTargetLoc;
var	Rotator		LatentTargetRot;
var Vector		LatentMoveToLoc;

var float		distance;
var int			angle_diff;
var Name		CompleteState;

function ACTION_PawnMoveToActor( Pawn MyPawn, name TargetName, optional float flOffsetFromActor )
{
	// Your code here!
	SLog("We're running the 'Triggered' state code now...");

	LatentPawn = MyPawn;
	LatentTargetPawn = GetPawn(TargetName);  // get the pawn we want to move to

	if ((MyPawn == None) || (LatentTargetPawn == None))
	{
		SLog("ERROR!!! - Couldn't find a Pawn with that Tag!!!");

		GotoState(CompleteState);
		SetSucceeded( false );
	}
	else
	{
		LatentTargetLoc = LatentTargetPawn.Location;  // save this so we know if it changes
		LatentTargetRot = LatentTargetPawn.Rotation;  // save this so we know if it changes

		if (flOffsetFromActor == 0.0f)
			flOffsetFromActor = 200.0f;
			
		// calculate a location that's 200 units directly in front of the actor/pawn/player...
		LatentMoveToLoc = LatentTargetPawn.Location + vector(LatentTargetPawn.Rotation) * flOffsetFromActor;

		LatentPawn.Controller.MoveTarget = None;  // haven't found a path to destination yet

		LatentPawn.SetMovementPhysics();  // make sure Pawn can walk/run

		LatentPawn.Controller.bRotateToDesired = true;  // we want to automatically rotate

		SLog("Moving to Location = " $ LatentMoveToLoc);

		GotoState('MovingTowardPawn');

		SetSucceeded( true );
	}
}

function ACTION_PawnRotateToActor( Pawn MyPawn, name TargetName )
{
	LatentPawn = MyPawn;
	LatentTargetPawn = GetPawn(TargetName);

	if ((MyPawn == None) || (LatentTargetPawn == None))
	{
		SLog("ERROR!!! - Couldn't find a Pawn with that Tag!!!");

		GotoState(CompleteState);
		SetSucceeded( false );
	}
	else
	{
		LatentPawn.Controller.Focus = LatentTargetPawn;  // get Pawn to rotate toward actor/pawn/player
		LatentPawn.Controller.bRotateToDesired = true;  // we want to automatically rotate
		GotoState('RotatingToward');

		SetSucceeded( true );
	}
}

function ACTION_PawnRotateToPoint( Pawn MyPawn, Vector TargetVec )
{
	LatentPawn = MyPawn;
	
	if (MyPawn == None)
	{
		SLog("ERROR!!! - Couldn't find a Pawn with that Tag!!!");

		GotoState(CompleteState);
		SetSucceeded( false );
	}
	else
	{
		LatentPawn.Controller.Focus = None;
		LatentPawn.Controller.FocalPoint = TargetVec;
		LatentPawn.Controller.bRotateToDesired = true;  // we want to automatically rotate
		GotoState('RotatingToward');

		SetSucceeded( true );
	}
}

function ACTION_PawnRotateToAngle( Pawn MyPawn, int nAngleOffset )
{
	LatentPawn = MyPawn;

	if (MyPawn == None)
	{
		SLog("ERROR!!! - Couldn't find a Pawn with that Tag!!!");

		GotoState(CompleteState);
		SetSucceeded( false );
	}
	else
	{
		LatentTargetRot = LatentPawn.Rotation;
		LatentTargetRot.Yaw += nAngleOffset;
		if (LatentTargetRot.Yaw > 65536)
			LatentTargetRot.Yaw = LatentTargetRot.Yaw - 65536;
			
		LatentMoveToLoc = (LatentPawn.Location + LatentPawn.EyePosition()) + vector(LatentTargetRot) * 200.0f;
		
		SLog("ACTION_PawnRotateToAngle( "$MyPawn$", "$nAngleOffset$" ) - "$LatentPawn.Rotation.Yaw$" - "$LatentTargetRot.Yaw$" - "$LatentMoveToLoc);
		ACTION_PawnRotateToPoint( MyPawn, LatentMoveToLoc );

		SetSucceeded( true );
	}
}

function ACTION_PawnLookAt( Pawn MyPawn, name TargetName, optional bool bFreeze )
{
	local gbxPawn	MygbxPawn;
	local Pawn		LookAt;
	
	MygbxPawn = gbxPawn( MyPawn );
	LookAt = GetPawn(TargetName);
	
	if( (MygbxPawn != None) && (LookAt != None) )
	{
		SLog("Looking At Target = " $LookAt);
		MygbxPawn.bPawnLooksAtTargets = true;
		MygbxPawn.SetLookingAtTarget( LookAt );

		if( bFreeze )
			gbxPawn(MyPawn).bDontLookAtPlayers = true;

		SetSucceeded( true );
	}
	else
	{
		SLog( name $ ".ACTION_SetLookAtTarget( '" $ MygbxPawn.Name $ "', " $ LookAt.Name $ " ): actor tag not found." );
		SetSucceeded( false );
	}
}

////////////////////////////////////////////////////////////////////////////
// Helper States //////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////

state MovingTowardPawn
{
Begin:

	// see if we can move directly to the destination location (without pathfinding)...
	if (LatentPawn.Controller.PointReachable(LatentMoveToLoc))
	{
		LatentPawn.SetWalking(false);  // do we want the pawn to walk/run to the pathnode

		SLog("Calling MoveTo...");

		// move toward destination location...
		ACTION_WaitForPawnMoveTo(LatentPawn, LatentMoveToLoc);
	}
	else
	{
		// find the next pathnode along the path...
		LatentPawn.Controller.MoveTarget = LatentPawn.Controller.FindPathTo(LatentMoveToLoc);

		if (LatentPawn.Controller.MoveTarget == None)  // no path?
		{
			SLog("FindPathTo Failed!!! - Pawn can't get to destination!!!");

			LatentPawn.Acceleration = vect(0,0,0);  // stop pawn from moving

			GotoState(CompleteState);
		}
		else
		{
			SLog("Found a path to MoveToLocation, pathnode = " $ LatentPawn.Controller.MoveTarget.name);

			LatentPawn.SetWalking(false);  // do we want the pawn to walk/run to the pathnode

			SLog("Calling MoveToward...");

			if (LatentPawn.Controller.MoveTarget.IsA('Actor'))
			{
				// move toward pathnode location...
				ACTION_WaitForPawnMoveTo(LatentPawn, Actor(LatentPawn.Controller.MoveTarget).Location);
			}
			else if (LatentPawn.Controller.MoveTarget.IsA('NavigationPointLite'))
			{
				// move toward pathnode location...
				ACTION_WaitForPawnMoveTo(LatentPawn, NavigationPointLite(LatentPawn.Controller.MoveTarget).Location);
			}
		}
	}

	// check to see if actor/pawn/player has changed locations since we started moving...

	distance = VSize(LatentTargetPawn.Location - LatentTargetLoc);

	if (distance > LatentTargetPawn.CollisionRadius * 2.0f)  // have they moved?
	{
		SLog("Actor/Pawn/Player has changed locations, calculating new location to move to...");

		LatentTargetLoc = LatentTargetPawn.Location;  // save this so we know if it changes
		LatentTargetRot = LatentTargetPawn.Rotation;  // save this so we know if it changes

		// calculate a location that's 200 units directly in front of the actor/pawn/player...
		LatentMoveToLoc = LatentTargetPawn.Location + vector(LatentTargetPawn.Rotation) * 200.0f;

		Goto('Begin');
	}

	angle_diff = (LatentTargetPawn.Rotation.Yaw - LatentTargetRot.Yaw) & 65535;
	angle_diff = abs(angle_diff);
	if (angle_diff > 32767)
		angle_diff = (65536 - angle_diff) & 32767;

	if (angle_diff > 2000)  // about 10 degrees
	{
		SLog("Actor/Pawn/Player has rotated, calculating new location to move to...");

		LatentTargetLoc = LatentTargetPawn.Location;  // save this so we know if it changes
		LatentTargetRot = LatentTargetPawn.Rotation;  // save this so we know if it changes

		// calculate a location that's 200 units directly in front of the actor/pawn/player...
		LatentMoveToLoc = LatentTargetPawn.Location + vector(LatentTargetPawn.Rotation) * 200.0f;

		Goto('Begin');
	}

	// how far away are we from the destination?
	distance = VSize(LatentPawn.Location - LatentMoveToLoc);

	// touching the destination point is based on the size of the controlled pawn...
	if (distance < LatentPawn.CollisionRadius)
	{
		// Yes!  We've reached the destination location...

		LatentPawn.Acceleration = vect(0,0,0);  // stop the pawn at his current location

		LatentPawn.Controller.Focus = LatentTargetPawn;  // get Pawn to rotate toward actor/pawn/player

		LatentPawn.Controller.bRotateToDesired = true;  // we want to automatically rotate towards Focus

		ACTION_WaitForPawnRotateToward(LatentPawn);

		SLog("Pawn has reached destination location and is facing target!!!");

		// Do Something Here (say some dialog, play an animation, etc.)

		//
		// YOUR "I've reached the player" CODE HERE!!!
		//

		// now that we've finished playing our animation or saying our dialog...
		// stop looking at the actor/pawn/player

		LatentPawn.Controller.Focus = None;
		LatentPawn.Controller.bRotateToDesired = false;

		if (CompleteState != '')
			GotoState(CompleteState);  // nothing more to do, so go back to default
		else
			GotoState('Default');
	}

	Goto('Begin');
}

state RotatingToward
{
Begin:
	SLog("Pawn is turning to face target!!! - "$LatentPawn$" - "$LatentPawn.Controller.Focus$" - "$LatentPawn.Controller.bRotateToDesired$" - "$LatentPawn.Controller.bRotateToDesired);
	
	ACTION_WaitForPawnRotateToward(LatentPawn);

	SLog("Pawn has reached destination location and is facing target!!!");

	// Do Something Here (say some dialog, play an animation, etc.)

	//
	// YOUR "I've reached the player" CODE HERE!!!
	//

	// now that we've finished playing our animation or saying our dialog...
	// stop looking at the actor/pawn/player

	LatentPawn.Controller.Focus = None;
	LatentPawn.Controller.bRotateToDesired = false;

	if (CompleteState != '')
		GotoState(CompleteState);  // nothing more to do, so go back to default
	else
		GotoState('Default');
}

defaultproperties
{
	CompleteState="Default"
}
