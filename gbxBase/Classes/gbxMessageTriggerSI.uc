//=============================================================================
// gbxMessageTriggerSI.
//=============================================================================
class gbxMessageTriggerSI extends gbxMessageTrigger
	placeable;

var(Trigger) name MatchTags[6];
var(Trigger) edfindable gbxMessageTriggerSI gbxMT_Leave;
var(Trigger) float fDelayTillActive;

function UnTouch( actor Other )
{
	Super.UnTouch( Other );

	if ( Messages.Length > 0 )
		if ( gbxMessageSI(Messages[0]).MatchTag == Other.tag )
		{
			Log( "****<" $ Tag $ "> Untouching Other.tag: " $ Other.tag $ " ****", 'TriggeredScript' );

			if ( Level.TimeSeconds - TriggerTime < ReTriggerDelay )
			{
				Log( "****<" $ Tag $ "> Untouching Canceled ****", 'TriggeredScript' );
				return;
			}

			if ( gbxMT_Leave != None )
				gbxMT_Leave.Touch( Other );
		}
}

function PostMessages()
{
	local int i;

	// Post the specified gbxMessages.
	for( i = 0; i < Messages.Length; ++i )
	{
		if ( Messages[i].IsA('gbxMessageSI') )
			gbxMessageSI(Messages[ i ]).TriggerTag = Self.Tag;

		PostGBXMessage( Messages[ i ] );
	}
}

function SetMatch( actor Other )
{
	local int i;

	// Log( "Match Found." );

	for ( i = 0; i < Messages.Length; ++i )
	{
		if ( Messages[i].IsA('gbxMessageSI') )
			gbxMessageSI(Messages[i]).MatchTag = Other.Tag;
	}
}

function bool IsRelevant( actor Other )
{
	local int i;

	if ( Super.IsRelevant(Other) )
	{
		for ( i = 0; i < 6; ++i )
		{
			if ( MatchTags[i] != '' && MatchTags[i] == Other.Tag )
			{
				SetMatch( Other );
				return TRUE;
			}
		}

		return FALSE;
	}
	else
		return FALSE;
}

function Touch( actor Other )
{
	if ( !bInitiallyActive )
		SetTimer( fDelayTillActive, FALSE );
	else
		Super.Touch( Other );
}

function Timer()
{
	if ( !bInitiallyActive )
		bInitiallyActive = TRUE;

	Super.Timer();
}

defaultproperties 	 
{ 	 
	RepeatTriggerTime=4.0 	 
	ReTriggerDelay=0.3 	 
	TriggerType=TT_AnyProximity 	 
} 	 
