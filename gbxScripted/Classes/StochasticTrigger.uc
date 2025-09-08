//=============================================================================
// StochasticTrigger.
//=============================================================================
class StochasticTrigger extends Triggers;



var() name Events[10];			// What events to call (must be at least one event)
var() float triggerProbability; // The chance of the event occuring effect playing
var() float minReCheckTime;		// Try to re-trigger the event after (min amount)
var() float maxReCheckTime;		// Try to re-trigger the event after (max amount)

var bool bIsActive;				// This trigger dispacher is activated/deactivated
var float reTriggerTime;
var int numEvents;				// The number of events available
var actor triggerInstigator;	// Who enabled this actor to dispach?

function BeginPlay()
{
	local int i;

	// Calculate how many events the user specified
	numEvents=10;
	for (i=0; i<10; i++)
	{
		if (Events[i] == '')
		{
			numEvents=i;
			break;
		}
	}

	reTriggerTime = (maxReCheckTime-minReCheckTime)*FRand() + minReCheckTime;
	SetTimer(reTriggerTime, false);
}

auto state() TriggeredActive
{
	function BeginState()
	{
		bIsActive = false; // initially the trigger dispacher is inactive
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		Log( class $ "<" $ GetStateName() $ ">.Trigger( " $ Other $ ", " $ EventInstigator $ " )" );

		// StochasticTrigger is active
		if ( triggerInstigator == None )
			triggerInstigator = EventInstigator;
		else
			triggerInstigator = Other;
		Instigator = EventInstigator;
		bIsActive = !bIsActive;
	}
}

state() AlwaysActive
{
Begin:
	bIsActive = true;
}

function Timer()
{
	local int i;
	local actor A;

	if( numEvents > 0 && FRand() <= triggerProbability && bIsActive == true)
	{
		// Trigger an event
		// Which event should be initiated?
		i = Rand(numEvents);

		// Broadcast the Trigger message to all matching actors.
		if( Events[i] != '' )
		{
			foreach AllActors( class 'Actor', A, Events[i] )
			{
				A.Trigger( triggerInstigator, Instigator );
			}
		}
	}

	reTriggerTime = (maxReCheckTime-minReCheckTime)*FRand() + minReCheckTime;
	SetTimer(reTriggerTime, false);
}


defaultproperties
{
	Texture=Texture'Engine.S_TriggerRandom'
	triggerProbability=1.0
	minReCheckTime=0.1
	maxReCheckTime=0.1
}
