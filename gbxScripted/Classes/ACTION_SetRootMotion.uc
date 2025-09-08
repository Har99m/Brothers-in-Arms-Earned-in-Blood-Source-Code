class ACTION_SetRootMotion extends ScriptedAction;



var(Action)	bool	fRootMotion;	// Root motion on or off?

function bool InitActionFor(ScriptedController C)
{
	if( C.Pawn == None )
	{
		Log( "WARNING: " $ class $ ".InitActionFor( " $ C $ " ) no pawn set, or pawn lacks controller." );
		return false;
	}

	if (fRootMotion)
	{
		C.Pawn.SetPhysics(PHYS_RootMotion);
		C.Pawn.LockRootMotion(1);
	}
	else
	{
		C.Pawn.LockRootMotion(1);
        C.Pawn.SetPhysics( PHYS_Walking );
		C.Pawn.LockRootMotion(0);
	}

	return false;
}

defaultproperties
{
	fRootMotion=false
}
