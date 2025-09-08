class gbxMessage extends Object
	hidecategories(Object)
	editinlinenew
	native
	poolable(20,0);



var(MessageData) int UserData;			// Arbitrary value set by the LD, possibly to identify the message uniquely without needing to subclass.

// SENDER INFO ///////////////////////////////////////////////////////////////////////////////////////////////

var Actor	Sender;
var float	TimeSent;
var Pawn	Instigator;    // Pawn that caused this message to be created (not used in all cases of gbxMessage)

// LOCATION INFO /////////////////////////////////////////////////////////////////////////////////////////////

var(MessageLocation) bool bUseSenderLocation;	// If true, all following location vars are ignored.
var(MessageLocation) Actor aLocation;
var(MessageLocation) Vector vLocation;		// Used if aLocation==None
var(MessageLocation) bool bHasLocation;
var(MessageLocation) bool bNoDelete;			// Do not delete this message as its owner wants to reuse it.

// BROADCAST DIRECTIVES //////////////////////////////////////////////////////////////////////////////////////

var(MessageBroadcast) bool bBroadcastAll;				// If true, broadcasts to all actors that are message listeners.
														// Overrides following broadcast directives.

var(MessageBroadcast) bool bBroadcastRecipientsOnly;	// Overrides following broadcast directives.

// If a listener actor isn't specified as a recipient and bBroadcastAll and bBroadcastRecipientsOnly == false, send this message
// to the actor based on these spatial considerations (but only if this message is localized).
var(MessageBroadcast) bool bBroadcastLOSBlocked;
var(MessageBroadcast) bool bBroadcastRadially;
var(MessageBroadcast) float BroadcastRadius;

// RECIPIENTS ////////////////////////////////////////////////////////////////////////////////////////////////

// You can specify particular recipients that the message should definitely go to. Spatial considerations
// will be ignored for these recipients: unless they aren't listening for messages at all (Actor.bMessageListener == false)
// they will definitely get the message.

// IMPORTANT: Only actors in the gbxMessageManager's Listeners array will receive messages at all.

var(MessageBroadcast) name RecipientTag;				// Broadcast to actors with this tag.
var(MessageBroadcast) editinline array< Actor > Recipients;		// Broadcast to these specific actors.

// DUPE CONTROL //////////////////////////////////////////////////////////////////////////////////////////////

var(MessageDuplication) bool bDupable;
var(MessageDuplication) float DupeRadius;					// Set this to -1 to ignore radius.
var(MessageDuplication) float DupeTime;					// Set this to -1 to ignore time.

var int NumDupes;						// The number of duplications of this message that this message represents.



// FUNKTIONS /////////////////////////////////////////////////////////////////////////////////////////////////

function bool HasLocation()
{
	return bHasLocation || ( bUseSenderLocation && Sender != None );
}

function Vector GetLocation()
{
	if( !HasLocation() )
	{
		Log( class $ ".GetLocation() called with non-located message" );
	}

	if( bUseSenderLocation )
	{
		return Sender.Location;
	}

	if( aLocation != None )
	{
		return aLocation.Location;
	}
	else
	{
		return vLocation;
	}
}

function bool IsDupe( gbxMessage msg )
{
	// Returns true if msg is a dupe of this message.

	local bool found;
	local int i, j;
	local float dist, timeDelta;

	if( msg == Self )
	{
		return true;
	}

	// Check dupability.
	if( !bDupable || !msg.bDupable )
	{
		return false;
	}

	// Make sure the messages are similar. They should at least be a similar class.
	if( !IsA( msg.Class.Name ))
	{
		return false;
	}

	//
	// Ensure that desired recipients are generally the same (not a precise check).
	//

	if( bBroadcastAll != msg.bBroadcastAll )
	{
		return false;
	}

	if( !bBroadcastAll )
	{

		// Check tagged recipients.
		if( RecipientTag != msg.RecipientTag )
		{
			return false;
		}

		// Check specified recipients.
		if( Recipients.Length != msg.Recipients.Length )
		{
			return false;
		}

		for( i = 0; i < Recipients.Length; ++i )
		{
			found = false;

			for( j = 0; j < msg.Recipients.Length; ++j )
			{
				if( Recipients[ i ] == msg.Recipients[ j ] )
				{
					found = true;
					break;
				}
			}

			if( !found )
			{
				// Didn't share recipient.
				return false;
			}
		}

		if( bBroadcastRecipientsOnly != msg.bBroadcastRecipientsOnly )
		{
			return false;
		}

		if( !bBroadcastRecipientsOnly )
		{
			if( bBroadcastLOSBlocked != msg.bBroadcastLOSBlocked )
			{
				return false;
			}

			if( bBroadcastRadially != msg.bBroadcastRadially )
			{
				return false;
			}

			if( bBroadcastRadially && Abs( BroadcastRadius - msg.BroadcastRadius ) > 10 )	// TODO arbitrary
			{
				return false;
			}
		}
	}

	// Check proximity.
	if( DupeRadius >= 0 && HasLocation() && msg.HasLocation() )
	{
		dist = VSize( GetLocation() - msg.GetLocation() );

		if( dist > DupeRadius )
		{
			// New message is outside of DupeRadius.
			return false;
		}
	}

	// Check times.
	if( DupeTime >= 0 )
	{
		timeDelta = Abs( TimeSent - msg.TimeSent );

		if( timeDelta > DupeTime )
		{
			return false;
		}
	}

	return true;
}

function bool ShouldBeDeliveredTo( Actor actor )
{
	local Pawn P;
	local Controller C;
	local int i;
	local vector loc;

	if( !actor.bMessageListener )
	{
		return false;
	}

	if( bBroadcastAll )
	{
		return true;
	}

	// Is this listener one of my tagged recipients?
	if( actor.Tag == RecipientTag )
	{
		return true;
	}

	// Is this listener one of my specified recipients?
	for( i = 0; i < Recipients.Length; ++i )
	{
		if( Recipients[ i ] == actor )
		{
			return true;
		}
	}

	if( bBroadcastRecipientsOnly )
	{
		// Don't broadcast based on anything we haven't checked already.
		return false;
	}

	if( HasLocation() )
	{
		loc = GetLocation();

		if( bBroadcastRadially )
		{
			if( VSize( actor.Location - loc ) > BroadcastRadius )
			{
				// Actor too far away.
				return false;
			}
		}

		if( bBroadcastLOSBlocked )
		{
			P = Pawn( actor );
			C = Controller( actor );

			// Don't deliver if actor doesn't have line-of-sight to message location.
			if( P != None )
			{
				if( !P.CanSeeLocation( loc ))
				{
					return false;
				}
			}
			else if( C != None )
			{
				if( !C.CanSeeLocation( loc ))
				{
					return false;
				}
			}
			else if( !actor.FastTrace( loc ))
			{
				// Actor Line-Of-Sight to message location blocked.
				return false;
			}
		}

		return true;
	}

	return false;
}


event bool ActorWasDeleted( Actor anActor )
{
	return false;
}

// DEFAULT PROPERTIES ////////////////////////////////////////////////////////////////////////////////////////

defaultproperties
{
	RecipientTag=None

	bUseSenderLocation=true
	bHasLocation=false

	bBroadcastAll=false
	bBroadcastRecipientsOnly=false
	bBroadcastLOSBlocked=false
	bBroadcastRadially=false

	bDupable=false
	NumDupes=0
}
