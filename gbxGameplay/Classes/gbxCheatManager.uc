class gbxCheatManager extends Engine.CheatManager within WargamePlayerController;



exec function GiveGrenade( optional int amt )
{
	local int i;

	amt = Max( 1, amt );

	for( i = 0; i < amt; i++ )
		gbxPawn(Pawn).CreateInventory("gbxInventory.UsableUSHandGrenade");
}

// Overridden from parent class.
exec function KillAll(class<actor> aClass)
{
	local Actor A;

	if ( ClassIsChildOf(aClass, class'Pawn') )
	{
		KillAllPawns(class<Pawn>(aClass));
		return;
	}
	ForEach DynamicActors(class 'Actor', A)
		if ( ClassIsChildOf(A.class, aClass) )
			A.Destroy();
}

// Overridden from parent class.
// Kill non-player pawns and their controllers
function KillAllPawns(class<Pawn> aClass)
{
	local Pawn P;

	ForEach DynamicActors(class'Pawn', P)
		if ( ClassIsChildOf(P.Class, aClass)
			&& !P.IsHumanControlled() )
		{
			if ( P.Controller != None )
				P.Controller.Destroy();
			P.Destroy();
		}
}

exec function NoClip()
{
	if( bCheatFlying && ( !Pawn.bCollideActors || !Pawn.bCollideWorld || !Pawn.bBlockActors || !Pawn.bBlockPlayers ))
	{
		Walk();
	}
	else
	{
		Ghost();
	}
}

exec function PrintLoc()
{
	ClientMessage("Your location is "$Pawn.Location.X$" "$Pawn.Location.Y$" "$Pawn.Location.Z);
}

exec function WhoAreYou()
{
	local vector TraceStart, TraceEnd, HitLocation, HitNormal;
	local Actor HitActor;
	local Pawn ViewPawn;

	ViewPawn = Pawn(ViewTarget);

	if (ViewPawn != None)
	{
		TraceStart = ViewPawn.Location + ViewPawn.EyePosition();
		// USE THE CONTROLLER'S ROTATION, NOT THE PAWN'S ROTATION, THE PAWN'S ROTATION.PITCH IS ALWAYS 0 WHEN NOT IN GHOST MODE!!!
		TraceEnd = TraceStart + ( vect( 1,0,0 ) >> ViewPawn.Controller.Rotation ) * 1000000;

		HitActor = Trace(HitLocation, HitNormal, TraceEnd, TraceStart, true);

		if ((HitActor != None) && (!HitActor.IsA('LevelInfo')))
		{
			if (HitActor.DrawType == DT_Sprite)
				ClientMessage("You are looking at " $ HitActor.name $ "  Asset Name = " $ HitActor.Texture.name);
			else if (HitActor.DrawType == DT_Mesh)
				ClientMessage("You are looking at " $ HitActor.name $ "  Asset Name = " $ HitActor.Mesh.name);
			else if (HitActor.DrawType == DT_StaticMesh)
				ClientMessage("You are looking at " $ HitActor.name $ "  Asset Name = " $ HitActor.StaticMesh.name);
			else
				ClientMessage("You are looking at " $ HitActor.name);
		}
		else
			ClientMessage("You are not looking at anything");
	}
}

exec function Ver()
{
	Level.bShowBuildLabel = !Level.bShowBuildLabel;
}

