class MindPanzerfaust extends Mind
	native;

var float	SwitchToRifleDist;
var float	SwitchToRifleDistVehiclePriority;
var gbxPawn	MyAttacker;

cpptext
{
	virtual float CalculateTargetPriority( FTargetInfo& targetInfo, int ndx, float closestDistance );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

function Timer()
{
	local int ndx;
	local Vector TossVel;

	if ( WGPawn.Weapon.IsA( 'WeapDEPanzerfaust' ) )
	{
		for( ndx = 0; ndx < TargetQueue.Length; ++ndx )
		{
			if ( TargetQueue[ ndx ].bIgnored == 0 && 
				!TargetQueue[ ndx ].Target.IsA( 'gbxSVehicle' ) )
			{
				if( TargetQueue[ ndx ].TargetDistance < CombatRadius_NoFFC || 
					(WGPawn.bPrioritizeVehicles && TargetQueue[ ndx ].TargetDistance < SwitchToRifleDistVehiclePriority) ||
					(!WGPawn.bPrioritizeVehicles && TargetQueue[ ndx ].TargetDistance < SwitchToRifleDist) )
				{
					MyAttacker = TargetQueue[ ndx ].Target;
					
					TossVel = Vector(GetViewRotation());
					TossVel = TossVel * ((Pawn.Velocity Dot TossVel) + 500) + Vect(0,0,200);
					Pawn.TossWeapon(TossVel);
					ClientSwitchToBestWeapon();

					break;
				}
			}
		}
	}

	Super.Timer();
}

//---------------------------------------------------------
// Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	local float ThinkStart;

	Super.Possess( aPawn );

	WGPawn.m_bUsingCrouchedCover = false;
	WGPawn.m_bCornerFiring = false;
	WGPawn.m_bCornerHunkered = false;
	WGPawn.m_bCornerPeeking = false;
	WGPawn.m_bStandingOverCorner = false;
	WGPawn.m_bStandPeeking = false;

	FiringControllerPanzerfaust( FiringController ).StartUsingPanzerfaust();

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	GotoState( 'InCombat' );
}

//---------------------------------------------------------
//	PostMindChangeTasks
//---------------------------------------------------------
function PostMindChangeTasks( Mind NewMind ) 
{
	Super.PostMindChangeTasks( NewMind );
	//NewMind.MindSwitched( MyAttacker );		
	MyAttacker = None;
}


//=========================================================
// Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerPanzerfaust'
	MyLogSelectName="MINDPANZERFAUST"
	bHidden=true
	//bAntsyGermans=false
	SwitchToRifleDist=2250.0
	SwitchToRifleDistVehiclePriority=500.0
	MaxTargetRange=4500.0
}