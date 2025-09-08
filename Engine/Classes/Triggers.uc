//=============================================================================
// Event.
//=============================================================================
class Triggers extends Actor
	abstract
	placeable
	native;

// If set, then this will search all actors for a match, not just dynamic actors
var() bool bSearchAllActors;

event Destroyed()
{
	local	Volume	aVolume;
	
	Super.Destroyed();
	ForEach AllActors(class'Volume', aVolume)
	{
		if (aVolume.AssociatedActor == self)
		{
			aVolume.AssociatedActor = None;
		}
	}
//	SetCollision( false, false, false );
}

/*
Trigger an event
*/
event TriggerEvent( Name EventName, Actor Other, Pawn EventInstigator )
{
	local Actor A;

	if ( EventName == '' )
		return;

	if (bSearchAllActors)
	{
		ForEach AllActors( class 'Actor', A, EventName )
		{
			A.Trigger(Other, EventInstigator);
		}
	}
	else
	{
		ForEach DynamicActors( class 'Actor', A, EventName )
		{
			A.Trigger(Other, EventInstigator);
		}
	}
}


defaultproperties
{
     bHidden=True
     CollisionRadius=+00040.000000
     CollisionHeight=+00040.000000
     bCollideActors=True
     bSearchAllActors=False
}
