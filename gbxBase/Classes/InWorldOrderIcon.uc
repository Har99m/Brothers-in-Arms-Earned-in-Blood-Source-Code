class InWorldOrderIcon extends InWorldOrderIconBase
	transient;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx
#exec OBJ LOAD FILE=..\staticmesh\s_interface_mb.usx


var StaticMesh RingMesh;

var ColorModifier RingColorFront;
var ColorModifier RingColorBack;
var ColorModifier RingColorModFront;
var ColorModifier RingColorModFrontHi;
var ColorModifier RingColorModBack;
var ColorModifier RingColorModBackHi;

var GbxShaderMaterial RingTex;
var GbxShaderMaterial RingTexHi;
var transient StaticMeshActorDynamic Ring;


simulated function UpdateIcons( vector AimLocation )
{
	if( LastUniversalTimeSeconds == 0 )
	{
		LastUniversalTimeSeconds = Level.UniversalTimeSeconds;
	}

	// Update commanded unit number.
	MyIcon = UnitIcons[ iOrderedUnit ];

	ShowRing( false );

	// RSC: don't show the assault icon on friendlies
	if( (TargetPawn != None) && (TargetPawn.MyUnit != None) && (TargetPawn.PawnTeam != TEAM_None) && !TargetPawn.SameTeamAs(PlayerOwner.Pawn) )
	{
		// Targetting Pawn
		SetLocation( AimLocation );

		DeltaUniversalTime = Level.UniversalTimeSeconds - LastUniversalTimeSeconds;

		// Update icon rotation.
		IconRotation.Yaw += DeltaUniversalTime * 12000;

		MyIconBack = TargetPawnIcon;

		MyIcon.PivotV = 0.5;
		MyIcon.DrawColor = UnitBackgroundColors[2];
	}
	else 
	{
		IconRotation.Yaw = 0;

		MyIconBack = default.MyIconBack;

		if( TargetIcon == None )
		{
			// Move Order
			ShowRing( true );

			SetLocation( AimLocation );

			MyIconBack.DrawColor = UnitBackgroundColors[0];
		}
		else
		{
			// Target Order

			// Location is updated when the icon is drawn.

			MyIconBack.DrawColor = UnitBackgroundColors[1];

			SetLocation( TargetIcon.Location );
			MyIconBack.PivotV += AttachToEdgeVOffset;
		}
	}

	LastUniversalTimeSeconds = Level.UniversalTimeSeconds;
}

/////////////////////////////////////////////////////////////////////////////////
// Implementation functions
/////////////////////////////////////////////////////////////////////////////////

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	Ring = Spawn( class'StaticMeshActorDynamic', Owner );
	Ring.bHidden = true;
	Log( name $ "<" $ GetStateName() $ ">.ShowRing(): Ring.bHidden=" $ Ring.bHidden, 'jmw' );
	Ring.RemoteRole = ROLE_None; //SDJ 03/17/2004: The order icon should not be replicated.
	Ring.SetDrawScale( RingMaxScale );

	Ring.bWorldGeometry = false;
	Ring.SetCollision( false, false, false );
	Ring.KSetBlockKarma( false );

	Ring.SetLocation( Location - vect(0,0,32) );

	Ring.bHardAttach = true;
	Ring.SetBase( self );
	Ring.SetStaticMesh( RingMesh );
	Ring.SetRotation( rotator( vect(1,0,0) ));
	Ring.bOnlyOwnerSee = true;	// PSV: 8/3/2004: Only the player controlling this should see it in the world.
	Ring.SetOwner( Owner );
	Ring.Skins[0] = RingTex;

	GotoState( 'Hidden' );
}

simulated function Destroyed()
{
	Ring.Destroy();

	Super.Destroyed();
}

simulated function DrawGBXHud(canvas aCanvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	local float RingScale;
	local float ScaleProportion;		// How far along in the tween are we, range (0,1) where 0=start of tween and 1=end of tween.
	local vector scaleVec;

	if( aCanvas.Viewport.Actor != PlayerOwner )
	{
		return;
	}		

	if (nPass == 0)
	{
		Super.DrawGBXHud( aCanvas, Hud, Fonts, nPass );

		// If targetting (and rendering), keep position on the unit.
		if( bRenderIcon )
		{
			RingColorFront.Color.A = CurrentAlpha;
			RingColorBack.Color.A = CurrentAlpha / 2;

			if( bTweening )
			{
				ScaleProportion = ( CurrentScaleX - TweenScaleXEnd ) / ( TweenScaleXStart - TweenScaleXEnd );
			}
			else
			{
				ScaleProportion = 0;
			}

			RingScale = RingMinScale + ScaleProportion * ( RingMaxScale - RingMinScale );

			scaleVec.X = RingScale;
			scaleVec.Y = RingScale;
			scaleVec.Z = RingMinScale;
			Ring.SetDrawScale3D( scaleVec );

			if( TargetIcon != None )
			{
				SetLocation( TargetIcon.Location );
				MyIconBack.PivotV = default.MyIconBack.PivotV + AttachToEdgeVOffset;
			}
		}
	}
}

simulated function ShowRing( bool bShow )
{
	Ring.bHidden = !bShow;
	Log( name $ "<" $ GetStateName() $ ">.ShowRing(): Ring.bHidden=" $ Ring.bHidden, 'jmw' );
}


/////////////////////////////////////////////////////////////////////////////////
// States
/////////////////////////////////////////////////////////////////////////////////

simulated state Appearing
{
	simulated function BeginState()
	{
		Super.BeginState();

		TweenSpinStart = 0;
		TweenSpinEnd = 0x3fff;

		ShowRing( TargetPawn == None && TargetIcon == None );		// Move order only.
	}

	simulated function StartTween()
	{
		Super.StartTween();
		RingColorFront = RingColorModFront;
		RingColorBack = RingColorModBack;
		RingColorFront.Color.A = 0;
		RingColorBack.Color.A = 0;
	}
}

simulated state Executing
{
	simulated function BeginState()
	{
		local vector scaleVec;
		// Fully show the icon and ring, as with the shown state.

		Super.BeginState();
		scaleVec.X = RingMinScale;
		scaleVec.Y = RingMinScale;
		scaleVec.Z = RingMinScale;
		Ring.SetDrawScale3D( scaleVec );

		ShowRing( TargetPawn == None && TargetIcon == None );		// Move order only.
	}

	simulated function Highlight()
	{
		Super.Highlight();
		RingColorFront = RingColorModFrontHi;
		RingColorBack = RingColorModBackHi;
		Ring.Skins[0] = RingTex;
	}

	simulated function DeHighlight()
	{
		Super.DeHighlight();
		RingColorFront = RingColorModFront;
		RingColorBack = RingColorModBack;
		Ring.Skins[0] = RingTexHi;
	}
}

simulated state Targetting
{
	simulated function Highlight()
	{
		Super.Highlight();
		RingColorFront = RingColorModFrontHi;
		RingColorBack = RingColorModBackHi;
		Ring.Skins[0] = RingTex;
	}

	simulated function DeHighlight()
	{
		Super.DeHighlight();
		RingColorFront = RingColorModFront;
		RingColorBack = RingColorModBack;
		Ring.Skins[0] = RingTexHi;
	}
}

defaultproperties
{
	MyIconBack=(Icon=Texture't_interface_mb.hud.interface_comp',U=480,V=186,UL=32,VL=50,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.9,ScaleY=0.9,PivotU=0.5,PivotV=1.0)	// command_tab

	LocationOffset=(Z=0.008)
	RingMinScale=0.3
	RingMaxScale=2

	AttachToEdgeVOffset=0.5

	RingColorModFront=ColorModifier't_interface_mb.hud.ring_mod_b_front'
	RingColorModFrontHi=ColorModifier't_interface_mb.hud.ring_mod_y_front'
	
	RingColorModBack=ColorModifier't_interface_mb.hud.ring_mod_b_back'
	RingColorModBackHi=ColorModifier't_interface_mb.hud.ring_mod_y_back'

	RingTex=GbxShaderMaterial't_interface_mb.hud.ring_b_gs'
	RingTexHi=GbxShaderMaterial't_interface_mb.hud.ring_y_gs'

	RingMesh=StaticMesh's_interface_mb.command.command_move'
}