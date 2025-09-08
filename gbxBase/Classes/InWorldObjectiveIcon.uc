class InWorldObjectiveIcon extends InWorldIcon;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

var gbxBeacons MyBeacon;

replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		MyBeacon;
}

simulated function SetBeacon( gbxBeacons beacon )
{
	MyBeacon = beacon;
}

simulated function Actor GetAssociatedActor() 
{ 
	return MyBeacon; 
}

simulated function bool ShouldDrawForPlayer(PlayerController player)
{
	local bool result;

	//Log(self $ " InWorldObjectiveIcon::ShouldDrawForPlayer(" $ player $ " begin", 'BeaconsIcons');

	result = MyBeacon.VisibleToPlayer(player);

	if (result)
	{
		if (gbxPlayerController(player) != None)
		{
			result = gbxPlayerController(player).IsInOracleCamMode();
			
			//Log(self $ " InWorldObjectiveIcon::ShouldDrawForPlayer() IsInOracleCam returned" $ result, 'BeaconsIcons');
		}
		else
		{
			result = false;
			
			//Log(self $ " InWorldObjectiveIcon::ShouldDrawForPlayer() not a gbxPlayerController, therefore result = false", 'BeaconsIcons');
		}
	}
	else
	{
		//Log(self $ " InWorldObjectiveIcon::ShouldDrawForPlayer() beacon said visible for player is false", 'BeaconsIcons');
	}

	return result;
}

simulated function DoRenderCalculations( Canvas aCanvas )
{
	if ( ShouldDrawForPlayer( aCanvas.Viewport.Actor ) )
	{
		//Log(self $ " InWorldObjectiveIcon::DoRenderCalculations() showing icon since it should draw for player " $ aCanvas.Viewport.Actor, 'BeaconsIcons');

		Show();
	}
	else if ( !IsSplitScreen() )
	{
		//Log(self $ " InWorldObjectiveIcon::DoRenderCalculations() hiding icon since it should not draw for player " $ aCanvas.Viewport.Actor, 'BeaconsIcons');

		Hide();
	}

	Super.DoRenderCalculations( aCanvas );
}

simulated state Appearing
{
	simulated function BeginState()
	{
		if ( !IsSplitScreen() )
		{
			Super.BeginState();
		}
		else
		{
			GotoState('Shown');
		}
	}
}

simulated state Disappearing
{
	simulated function BeginState()
	{
		if ( !IsSplitScreen() )
		{
			Super.BeginState();
		}
		else
		{
			GotoState('Hidden');
		}
	}
}

defaultproperties
{
	bAlwaysTick=true
	bStatic=false
	bHidden=true
	bNoDelete=false
	CollisionRadius=+00024.000000
	CollisionHeight=+00024.000000

	MyIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=94,V=100,UL=40,VL=29,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.45,ScaleY=0.45)	// icon_obj_primary
	MyIconBack=(Icon=Texture't_interface_mb.hud.interface_comp',U=238,V=131,UL=46,VL=46,DrawColor=(R=217,G=173,B=46,A=255),ScaleX=0.45,ScaleY=0.45)	// bg_objective

	ScreenScaleX=0.45
	ScreenScaleY=0.45

// GBX:PAD: We can't set a value in DefaultProperties to an enum, so setting this up as such is a problem.  For now,
// I just going to let it use the render style that is set before trying to draw it.
//	RenderStyle=ERenderStyle.STY_Alpha
	CurrentDrawColor=(R=255,B=255,G=255,A=255)
	MaxAlpha=196
	DurationAppear=0.5
	DurationDisappear=0.5
	AppearScaleMultiplier=4
	DisappearScaleMultiplier=0.1

	MinDistShow=0
	MaxDistShow=-1

	MaxDistClip=0
	MinSizeScalar=1.5
	MaxSizeScalar=1.5
	DistAtMaxSize=2000
	DistAtMinSize=3000

	FalsePerspectiveScale=1.0

	OcclusionUpdateInterval=0.5

	LocationOffset=(Z=0.001)
	bDisabled=false

	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	bSkipActorPropertyReplication=true
	bOnlyDirtyReplication=true
}
