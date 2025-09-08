class gbxMessageTrigger extends Trigger;



var bool bInitialized;
var() editinline array< gbxMessage > Messages;

// GBX:naj - Required to mark each message as 'not deletable,' otherwise a crash is possible if this gbxMessageTrigger gets triggered twice.
function PostBeginPlay()
{
	local int i;
	Super.PostBeginPlay();

	for( i = 0; i < Messages.Length; ++i )
	{
		Messages[ i ].bNoDelete = true;
	}

	bInitialized = true;
}

function PostMessages()
{
	local int i;

	if ( bInitialized )
	{
		// Post the specified gbxMessages.
		for( i = 0; i < Messages.Length; ++i )
		{
			PostGBXMessage( Messages[ i ] );
		}
	}
}

function Trigger( actor Other, Pawn EventInstigator )
{
	Super.Trigger( Other, EventInstigator );

	PostMessages();
}


//
// Called when something touches the trigger.
//
function Touch( actor Other )
{
	local int i;

	if( IsRelevant( Other ) )
	{
		if ( ReTriggerDelay > 0 )
		{
			if ( Level.TimeSeconds - TriggerTime < ReTriggerDelay )
				return;
			TriggerTime = Level.TimeSeconds;
		}

		// Broadcast the Trigger message to all matching actors.
		TriggerEvent(Event, self, Other.Instigator);

		// Here's the change from the Trigger superclass ////////////////////////////////////////////////

		PostMessages();

		// END the change from the Trigger superclass ////////////////////////////////////////////////

		if ( (Pawn(Other) != None) && (Pawn(Other).Controller != None) )
		{
			for ( i=0;i<4;i++ )
				if ( Pawn(Other).Controller.GoalList[i] == self )
				{
					Pawn(Other).Controller.GoalList[i] = None;
					break;
				}
		}

		if( (Message != "") && (Other.Instigator != None) )
			// Send a string message to the toucher.
			Other.Instigator.ClientMessage( Message );

		if( bTriggerOnceOnly )
			// Ignore future touches.
			SetCollision(False);
		else if ( RepeatTriggerTime > 0 )
			SetTimer(RepeatTriggerTime, false);
	}
}

function Destroyed()
{
	bInitialized = false;
	Messages.Remove( 0, Messages.Length );
	Super.Destroyed();
}

defaultproperties
{
	 Texture=Texture'Engine.S_TriggerMessage'
}

