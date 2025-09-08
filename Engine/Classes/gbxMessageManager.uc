class gbxMessageManager extends Actor
	native;

var array< Actor >		Listeners;
var array< gbxMessage > MessageQueue;

var() float DistributionInterval;		// Seconds that pass between distribution of messages.


function int FindListener( Actor listener )
{
	local int i;
	for( i = 0; i < Listeners.Length; ++i )
	{
		if( Listeners[ i ] == listener )
		{
			return i;
		}
	}
	return -1;
}

function AddListener( Actor listener )
{
	// Make sure the listener hasn't already been added.

	if( listener == None || listener.bDeleteMe )
	{
		Log( class $ ".AddListener( " $ listener $ " ): attempted to add illegal listener." );
		return;
	}

	if( FindListener( listener ) < 0 )
	{
		Listeners.Length = Listeners.Length + 1;
		Listeners[ Listeners.Length - 1 ] = listener;

		listener.bMessageListener = true;
	}
}

function RemoveListener( Actor listener )
{
	local int ndx;

	ndx = FindListener( listener );

	if( ndx >= 0 )
	{
		listener.bMessageListener = false;

		Listeners.Remove( ndx, 1 );
	}
}

function PostMessage( gbxMessage msg )
{
	local int i;

	if (msg == None)
	{
		Log(name $ ".PostMessage() - Trying to post a NULL message!!!");
		return;
	}

	if( msg.bDupable )
	{
		// Look for dupes.

		for( i = 0; i < MessageQueue.Length; ++i )
		{
			if( MessageQueue[i] != None && MessageQueue[ i ].IsDupe( msg ))
			{
				// It's a dupe. Record it and discard.
				MessageQueue[ i ].NumDupes++;

				if ( msg != MessageQueue[ i ] && !msg.bNoDelete )
					delete( msg );

				return;
			}
		}
	}

	MessageQueue.Length = MessageQueue.Length + 1;
	MessageQueue[ MessageQueue.Length - 1 ] = msg;
}

function SendMessage( gbxMessage msg )
{
	local int i;

	for( i = 0; i < Listeners.Length; ++i )
	{
		if (Listeners[ i ] == None)
			Log(name $ ".SendMessage() - Trying to send a message to NULL Listener (at index = "$i$")");
		else if( msg.ShouldBeDeliveredTo( Listeners[ i ] ))
		{
			Listeners[ i ].ReceiveGBXMessage( msg );
		}
	}

	if ( !msg.bNoDelete )
		delete( msg );
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	SetTimer( DistributionInterval, true );
}

event Timer()
{
	DistributeMessages();
}

function DistributeMessages()
{
	local int i, j;

	// TODO: this function will need optimization as the numbers of messages and recipients grow larger
	// and shift relative to each other.

	// Distribute messages.
	for( i = 0; i < MessageQueue.Length; ++i )
	{
		// Consider each actor in the listeners array as potential recipients.

		if ( MessageQueue[ i ] != None )
		{
			for( j = 0; j < Listeners.Length; ++j )
			{
				if (Listeners[ j ] == None || Listeners[ j ].bDeleteMe )
				{
					Log(name $ ".DistributeMessages() - Trying to send a message to NULL or deleted Listener (at index = "$j$")");
				}
				else if( MessageQueue[ i ].ShouldBeDeliveredTo( Listeners[ j ] ))
				{
					Listeners[ j ].ReceiveGBXMessage( MessageQueue[ i ] );
				}
			}

			if ( !MessageQueue[ i ].bNoDelete )
			{
				delete( MessageQueue[ i ] );
				MessageQueue[i] = None;
			}
		}
	}

	// Messages delivered (and in some cases, deleted). Clear the message queue.
	MessageQueue.Remove( 0, MessageQueue.Length );
}

function Destroyed()
{
	MessageQueue.Remove( 0, MessageQueue.Length );
	Super.Destroyed();
}

// GBX:PAD: This is dumb, but since Dorian has created subclasses of gbxMessageSI in maps themselves, I can't reliably
// run this code unless the mappers go through and recompile script in every map.  So, by putting in this check, I
// can work around the situation (and the gbxMessageSI didn't actually have any custom code for cleanup anyway).
event bool ShouldCleanupMessage( gbxMessage aMessage )
{
	if (aMessage.IsA('gbxMessageSI'))
	{
		return false;
	}
	return true;
}

defaultproperties
{
	bHidden=true
	bHiddenEd=true
	bStatic=false

	DistributionInterval=0.1
}
