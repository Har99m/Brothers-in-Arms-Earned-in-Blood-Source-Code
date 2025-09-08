//=============================================================================
// SceneManager
//
// Manages a matinee scene.  Contains a list of action items that will
// be played out in order.
//=============================================================================
class SceneManager extends Info
	placeable
	native;



// Graphics for UI
struct Orientation
{
	var() ECamOrientation	CamOrientation;
	var() actor LookAt;
	var() float EaseIntime;
	var() int bReversePitch;
	var() int bReverseYaw;
	var() int bReverseRoll;

	var int MA;
	var float PctInStart, PctInEnd, PctInDuration;
	var rotator StartingRotation;
};

struct Interpolator
{
	var() int bDone;
	var() float _value;
	var() float _remainingTime;
	var() float _totalTime;
	var() float _speed;
	var() float _acceleration;
};

// Exposed vars
var()	export	editinline	array<MatAction>	Actions;
var()	config	enum EAffect
{
	AFFECT_ViewportCamera,
	AFFECT_Actor,
} Affect;
var()	Actor	AffectedActor;			// The name of the actor which will follow the matinee path (if Affect==AFFECT_Actor)
var()	bool	bLooping;				// If this is TRUE, the path will looping endlessly
var()	bool	bCinematicView;			// Should the screen go into letterbox mode when playing this scene?
var()	bool	bDisable;				// Disable this after it's triggered
var()	bool	bExclusive;				// This should be the only matinee scene running while active
var()   name	PlayerScriptTag;		// Tag of sequence that player's Pawn should use during sequence
var()	name	NextSceneTag;			// The tag of the next scenemanager to execute when this one finishes

// These vars are set by the SceneManager in it's Tick function.  Don't mess with them directly.
var		transient float PctSceneComplete;			// How much of the scene has finished running
var		transient mataction	CurrentAction;			// The currently executing action
var		transient float SceneSpeed;
var		transient float	TotalSceneTime;				// The total time the scene will take to run (in seconds)
var		transient Actor	Viewer;						// The actor viewing this scene (the one being affected by the actions)
var		transient Pawn OldPawn;						// The Pawn we need to repossess when scene is over
var		transient bool bIsRunning;					// If TRUE, this scene is executing.
var		transient bool bIsSceneStarted;				// If TRUE, the scene has been initialized and is running
var		transient bool bCameraInPlayerHead;			// The camera is currently locked in the head of the player pawn
var		transient bool bNewShake;					// GBX:PAD: We're using the new camera shake logic
var		transient float CurrentTime;				// Keeps track of the current time using the DeltaTime passed to Tick
var		transient float TickDeltaTime;				// Stash off the delta time from the tick for use in other functions
var		transient array<vector> SampleLocations;	// Sampled locations for camera movement
var		transient array<MatSubAction> SubActions;	// The list of sub actions which will execute during this scene
var		transient Orientation CamOrientation;		// The current camera orientation
var		transient Orientation PrevOrientation;		// The previous orientation that was set
var		transient Interpolator RotInterpolator;		// Interpolation helper for rotations
var		transient Rotator CameraRotate;				// The SubActionCameraShake effect fills this var in each frame
var		transient vector CameraShake;				// The SubActionCameraShake effect fills this var in each frame
var		transient vector DollyOffset;				// How far away we are from the actor we are locked to
var		transient Pawn   PlayerBody;				// Body of the player the camera should occupy
var		transient name	PlayerAttachBone;			// Bone on the player "body" to which to attach the camera.
var		transient PlayerController	PlayerInput;	// Controller for this view pawn.
var		transient Rotator ScriptViewOffset;			// An offset from the bone position of the pawn at which to orient the camera

// Native functions
native function float GetTotalSceneTime();
native function MatineeCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation );

simulated function BeginPlay()
{
	Super.BeginPlay();

	if( Affect == AFFECT_Actor && AffectedActor == None )
		log( "SceneManager : Affected actor is NULL!" );

	//
	// Misc set up
	//

	TotalSceneTime = GetTotalSceneTime();
	bIsRunning = false;
	bIsSceneStarted = false;
}

function Trigger( actor Other, Pawn EventInstigator )
{
	local SceneManager	aScene;

	if (bExclusive)
	{
		ForEach AllActors(class'SceneManager', aScene)
		{
			if (aScene == self)
			{
				continue;
			}
			if (aScene.bIsRunning)
			{
//				aScene.CurrentTime = aScene.TotalSceneTime;
//				aScene.bLooping = false;
				aScene.bIsRunning = false;
//				aScene.SceneEnded();
			}
		}
	}
		
	if (bIsRunning || bIsSceneStarted)
	{
		PctSceneComplete = 0.0;
		if (CurrentAction != None)
		{
			CurrentAction.SampleLocations.Remove( 0, CurrentAction.SampleLocations.Length );
		}
		CurrentAction = None;
		SceneSpeed = 1;
		SampleLocations.Remove( 0, SampleLocations.Length );
		SubActions.Remove( 0, SubActions.Length );
		log(self$".Trigger( "$Other$", "$EventInstigator$" ) - "$Tag$" - "$SampleLocations.Length);
	}
	bIsRunning = true;
	bIsSceneStarted = false;
	// GBX:PAD: Make this something the mapper can turn off for complex camera shots that might retrigger the same
	// camera more than once.
	if (bDisable)
	{
		Disable( 'Trigger' );
	}
}

// Events
event SceneStarted()	// Called from C++ when the scene starts.
{
	local PlayerController P;
	local AIScript S;

	// Figure out who our viewer is.
	Viewer = None;
	if( Affect==AFFECT_Actor )
		Viewer = AffectedActor;
	else
	{
		for( P = Level.PlayerControllerList ; P != None ; P = P.nextPlayerController )
			if( P.IsA('PlayerController') ) // && (P.Pawn != None) )
			{
				Viewer = P;
				if (PlayerController(Viewer).Pawn != None)
				{
					OldPawn = PlayerController(Viewer).Pawn;
					if ( OldPawn != None )
					{
						OldPawn.Velocity = vect(0,0,0);
						OldPawn.Acceleration = vect(0,0,0);
						PlayerController(Viewer).UnPossess();
						if ( PlayerScriptTag != 'None' )
						{
							ForEach DynamicActors( class'AIScript', S, PlayerScriptTag )
								break;
							if ( S != None )
								S.TakeOver(OldPawn);
						}
					}
				}
				PlayerController(Viewer).StartInterpolation();
				PlayerController(Viewer).MyHud.bHideHUD = true;
				break;
			}
	}
	Viewer.StartInterpolation();
}

event SceneEnded()		// Called from C++ when the scene ends.
{
	bIsSceneStarted = false;

	if( Affect==AFFECT_ViewportCamera )
	{
		if ( PlayerController(Viewer) != None )
		{
			if ( OldPawn != None )
			{
				PlayerController(Viewer).Possess( OldPawn );
			}
			else	// GBX:PAD: This is a bit dumb, but if one matinee scene interrupts another, the pawn wasn't
					// reset before the new script started, so the new script will have no player pawn.
			{
				ForEach DynamicActors( class'Pawn', OldPawn )
				{
					if (OldPawn.IsA('gbxPlayerPawn'))
					{
						break;
					}
				}
				if ( OldPawn != None )
				{
					PlayerController(Viewer).Possess( OldPawn );
				}
			}
			PlayerController(Viewer).MyHud.bHideHUD = false;
		}
	}
	Viewer.FinishedInterpolation();
	Enable( 'Trigger' );
}

defaultproperties
{
	Style=STY_Sprite
	Texture=Texture'Engine.S_SceneManager'
	Affect=AFFECT_ViewportCamera
	SceneSpeed=1
	bLooping=False
	bDisable=True
}
