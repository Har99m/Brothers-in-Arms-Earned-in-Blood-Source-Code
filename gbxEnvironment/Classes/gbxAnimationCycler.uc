class gbxAnimationCycler extends Actor
	placeable;



var() bool UseFixedAnimationRate;
var() float AnimationRate;
var() float AnimationRateMinimum;
var() float AnimationRateStepSize;
var() bool DisplaySequenceName;
var float CurrentAnimationRate;
var() name AnimationName;
var name NextAnimationName;

function PostBeginPlay()
{
	Super.PostBeginPlay();
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	GotoState('Initialize');
}

auto state Initialize
{
Begin:
	if (DrawType != DT_Mesh)
	{
		Log(class $ "." $ name $ ".state Initialize - ERROR!  DrawType not set to DT_Mesh!" );
	}
	else
	{
		if (Mesh == None)
		{
			Log(class $ "." $ name $ ".state Initialize - ERROR!  Couldn't load animation (skeletal mesh): " $ Mesh);
		}
		else
		{
			// all is well, let's start animating it...
//			AnimationName = '';
			GetNextAnimName(AnimationName, AnimationName);

			if (AnimationName != '')
				GotoState('Animate');
			else
				Log(class $ "." $ name $ ".state Initialize - ERROR!  Can't find first animation sequence!" );
		}
	}
}

state Animate
{
	function AnimEnd(int Channel)
	{
		if (!UseFixedAnimationRate)
		{
			if (CurrentAnimationRate > AnimationRateMinimum)
				CurrentAnimationRate -= AnimationRateStepSize;
			else
				CurrentAnimationRate = AnimationRate;
		}

		PlayAnim(AnimationName, CurrentAnimationRate);
	}

	event bool UsedBy(Pawn User)
	{
		StopAnimating();

		GetNextAnimName(AnimationName, NextAnimationName);

		if (NextAnimationName != '')
			AnimationName = NextAnimationName;
		else
			GetNextAnimName('', AnimationName);  // get the first one again

		if (DisplaySequenceName)
		{
			User.ClientMessage(AnimationName);
		}

		CurrentAnimationRate = AnimationRate;

		PlayAnim(AnimationName, CurrentAnimationRate);

		return true;
	}

Begin:
	CurrentAnimationRate = AnimationRate;
	PlayAnim(AnimationName, CurrentAnimationRate);
}

defaultproperties
{
	bBlockPlayers=false
	bCollideActors=true
	bCollideWorld=true
	bUseCylinderCollision=true
	CollisionRadius=+0120.000000
	CollisionHeight=+0040.000000
	UseFixedAnimationRate=false
	AnimationRate=1.0
	AnimationRateMinimum=0.4
	AnimationRateStepSize=0.2
	DisplaySequenceName=false
}
