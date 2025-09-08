//=============================================================================
// gbxInspectorMan
// Manages the animation and display of one Inspector panel at a time.
//=============================================================================
class gbxInspectorMan extends Object
	transient
	poolable( 7, 7 );

const DEF_SHOWHIDE_TIME = 0.25;
const DEF_SHOW_DURATION = 3.0;
const MIN_DEMOTION_TIME = 0.75;		// The minimum amount of time a panel can be shown before being demoted.

enum ETransitionState
{
	TS_None,				// not doing anything (in effect, hidden)
	TS_Waiting,				// Wanting to show, but blocked because too much real-estate taken up by prior inspectors
	TS_Showing,				// becoming visible from off-screen, in ShowHideTime seconds
	TS_Show,				// fully visible for ShowDuration seconds
	TS_Hiding,				// becoming hidden to off-screen, in ShowHideTime seconds
	TS_FadingOut,			// becoming hidden through alpha-fade, in ShowHideTime seconds
};

var ETransitionState		transitionState;
var float 					TimeStart;			// the universaltimeseconds when we started the current action
var float					TimeShowStart;		// the universaltimeseconds when we started the show state, regardless of our current state.
var float					ShowHideTime;
var float					ShowDuration;
var float 					transitionFraction;	// 0.0=begin - 1.0=end
var gbxHUD					myHud;				// HUD that this inspector belongs to

var int						DemotionLevel;
var float					CurDemotionOffset;
var float					DemotionTimeStart;
const						DEMOTION_TRANSITION_TIME = 0.25;

var gbxInspectorMan			OlderInspector;
var gbxInspectorMan			NewerInspector;

var bool					bWantFade;
var bool					bNoSelfDelete;

var	class<gbxInspectorPanel>	myPanelClass;		// class of panel being displayed
var	object						myPanelObject;		// object being displayed, to pass to myPanelClass


// un-scaled offset of this manager
// for a right-edge show/hide, myX should be the right edge
var float					myX, myY;

simulated function bool IsVisible()
{
	return (myPanelClass != None) && (transitionState != TS_None) && (transitionState != TS_Waiting);
}

simulated function bool IsWaiting()			// Waiting for other panels to be demoted before being shown?
{
	return transitionState == TS_Waiting;
}

simulated function StopWaiting()			// Don't wait no more.
{
	if( !IsWaiting() )
	{
		return;
	}

	// set to showing.
	transitionState = TS_Showing;
	TimeStart = myHud.PlayerOwner.Level.UniversalTimeSeconds;

	// if immediate, go ahead and update now
	if (ShowHideTime == -1.0)
	{
		Update();
	}
}

simulated function bool IsDemotable()		// Willing to be demoted?
{
	// Can't be demoted if I was "just shown" -- that is, shown and less than MIN_DEMOTION_TIME seconds have passed.
	return !( transitionState == TS_Show && ( myHud.PlayerOwner.Level.UniversalTimeSeconds - TimeStart ) < MIN_DEMOTION_TIME );
}

simulated function bool WantsDelete()
{
	if( bNoSelfDelete )
	{
		return false;
	}
	else
	{
		return !IsVisible() && !IsWaiting();
	}
}

simulated function Reset()
{
	Hide(-1);
}

simulated function ShowPanel(object panelObject, class<gbxInspectorPanel> panelClass, optional float show_time, optional float show_duration, optional bool bFade )
{
	ShowHideTime = show_time;
	ShowDuration = show_duration;
	myPanelClass = panelClass;
	myPanelObject = panelObject;

	bWantFade = bFade;

	if (ShowHideTime == 0.0) ShowHideTime = DEF_SHOWHIDE_TIME;
	if (ShowDuration == 0.0) ShowDuration = DEF_SHOW_DURATION;

	// Prepare to wait.
	TimeStart = myHud.PlayerOwner.Level.UniversalTimeSeconds;
	transitionState = TS_Waiting;
}

simulated function ExtendLife( optional bool bFade )
{
	if( transitionState == TS_Show )
	{
		TimeStart = myHud.PlayerOwner.Level.UniversalTimeSeconds;
		TimeShowStart = TimeStart;
	}
	else if( transitionState == TS_Hiding || transitionState == TS_FadingOut )
	{
		transitionState = TS_Showing;
	}

	bWantFade = bFade;
}

simulated function Hide(optional float hide_time)
{
	if (transitionState == TS_Hiding || transitionState == TS_FadingOut)
	{
		ShowHideTime = -1;
		Update();
	}
	else
	{
		ShowHideTime = hide_time;
		if (ShowHideTime == 0.0) ShowHideTime = DEF_SHOWHIDE_TIME;

		// set to hiding.
		if( bWantFade )
		{
			transitionState = TS_FadingOut;
		}
		else
		{
			transitionState = TS_Hiding;
		}

		TimeStart = myHud.PlayerOwner.Level.UniversalTimeSeconds;
		transitionFraction = 0;

		// if immediate, go ahead and update now
		if (ShowHideTime == -1.0)
		{
			Update();
		}
	}
}

simulated function Update()
{
	local float transitionDelta;

	if (TimeStart == 0.0) return;	// bail if nothing to update

	transitionDelta = myHud.PlayerOwner.Level.UniversalTimeSeconds - TimeStart;

	switch(transitionState)
	{
	case TS_Showing:
		if (ShowHideTime == -1)
			transitionFraction = 1.0;
		else
			transitionFraction = FClamp(transitionDelta / ShowHideTime, 0.0, 1.0);

		if (transitionFraction == 1.0)
		{
			transitionState = TS_Show;
			if (ShowDuration != -1)
				TimeStart = myHud.PlayerOwner.Level.UniversalTimeSeconds;
			else
				TimeStart = 0.0;

			TimeShowStart = TimeStart;

		}
		break;

	case TS_Show:
		if (ShowDuration != -1)
		{
			transitionFraction = FClamp(transitionDelta / ShowDuration, 0.0, 1.0);
			
			if (transitionFraction == 1.0)
			{
				Hide(ShowHideTime);
			}
		}
		break;

	case TS_Hiding:
	case TS_FadingOut:
		if (ShowHideTime == -1)
			transitionFraction = 1.0;
		else
			transitionFraction = FClamp(transitionDelta / ShowHideTime, 0.0, 1.0);

		// finished hiding
		if (transitionFraction == 1.0)
		{
			transitionState = TS_None;
			TimeStart = 0.0;
			myPanelClass = None;
			myPanelObject = None;
		}
		break;

	case TS_None:
		TimeStart = 0.0;
		break;
	}
}

simulated function float GetLerpPos(float visible_pos, float hidden_pos)
{
	local float result;

	switch(transitionState)
	{
	case TS_Showing:
		result = hidden_pos + (visible_pos-hidden_pos)*transitionFraction;
		break;

	case TS_Show:
	case TS_FadingOut:
		result = visible_pos;
		break;

	case TS_Hiding:
		result = visible_pos - (visible_pos-hidden_pos)*transitionFraction;
		break;

	case TS_Waiting:
	case TS_None:
		result = hidden_pos;
	}

	return result;
}

simulated function float GetLerpAlpha()
{
	switch(transitionState)
	{
	case TS_FadingOut:
		return 1.0 - transitionFraction;
	}

	return 1.0;
}

simulated function UpdateDemotionLevel( int newDemotionLevel )
{
	if( DemotionLevel != newDemotionLevel )
	{
		if( transitionState == TS_FadingOut || transitionState == TS_Hiding )
		{
			// Only allow downward movement in these states.
			if( newDemotionLevel < DemotionLevel )
			{
				return;
			}
		}

		DemotionLevel = newDemotionLevel;

		DemotionTimeStart = myHud.PlayerOwner.Level.UniversalTimeSeconds;

		if( DemotionLevel > 3 )
		{
			// REALLY demoted. Just go away.
			Log( "Demote(): Reset.", 'jmw' );
			Reset();
		}
		else if( DemotionLevel > 2 )
		{
			Log( "Demote(): Hide.", 'jmw' );
			Hide();
		}
	}
}

simulated function DrawGBXHud( canvas Canvas, gbxHud Hud, FontInfo Fonts, int newDemotionLevel )
{
	local float offsetX, offsetY, timeSinceShow, demotionTransitionFraction, demotionAlpha, x0;
	local int iPass;

	if (myPanelClass == None) return;

	Canvas.Font = Hud.WargameFont;

	Update();

	if( transitionState==TS_None || transitionState==TS_Waiting )
	{
		return;
	}

	if( transitionState == TS_Show || transitionState == TS_Hiding || transitionState == TS_FadingOut )
	{
		timeSinceShow = myHud.PlayerOwner.Level.UniversalTimeSeconds - TimeShowStart;
	}

	UpdateDemotionLevel( newDemotionLevel );

	// ok we're only going to handle show/hide from right edge for now...

	demotionTransitionFraction = FClamp(( myHud.PlayerOwner.Level.UniversalTimeSeconds - DemotionTimeStart ) / DEMOTION_TRANSITION_TIME, 0.0, 1.0 );
	demotionAlpha = 1.0;
	if( DemotionLevel > 0 )
	{
		demotionAlpha = 0.5;
	}

	CurDemotionOffset = Lerp( demotionTransitionFraction, CurDemotionOffset, DemotionLevel * 100 );

	X0 = (Canvas.SafeOffX + Canvas.SafeSizeX) / Hud.ScaleX;
	offsetY = (Canvas.SafeOffY / Hud.ScaleY) + 60 + CurDemotionOffset;
	offsetX = GetLerpPos( x0 - myPanelClass.Default.myWidth, x0);	// leave a 20 unit border area

	if( GetLerpAlpha() * demotionAlpha > 1.0 / 255 )
	{
		for( iPass = 0; iPass < 2; iPass++ )
		{
			myPanelClass.static.DrawGBXHud( Canvas, myPanelObject, self, offsetX, offsetY, iPass, GetLerpAlpha() * demotionAlpha, timeSinceShow );
		}
	}
}

simulated function SoonToBeDeleted()
{
	if( OlderInspector != None )
	{
		OlderInspector.NewerInspector = NewerInspector;
	}

	if( NewerInspector != None )
	{
		NewerInspector.OlderInspector = OlderInspector;
	}
}

defaultproperties
{
	myX=592
	myY=64
}