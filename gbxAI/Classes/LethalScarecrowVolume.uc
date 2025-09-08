class LethalScarecrowVolume extends Volume;

var bool bDisabled;

event touch( Actor Other )
{
	local FiringControllerScarecrowLethal FC;

	if ( bDisabled || !Other.IsA( 'gbxPawn' ) )
		return;
	
	foreach DynamicActors( class'FiringControllerScarecrowLethal', FC )
	{
		log("NAJ**** touch FC=="$FC.Name$" ; other="$Other, 'naj' );
		FC.NotifyEnteredVolume( gbxPawn( Other ) );
	}
}

event untouch( Actor Other )
{
	local FiringControllerScarecrowLethal FC;

	if ( !Other.IsA( 'gbxPawn' ) )
		return;
	
	foreach DynamicActors( class'FiringControllerScarecrowLethal', FC )
	{
		log("NAJ**** untouch FC=="$FC.Name$" ; other="$Other, 'naj' );
		FC.NotifyExitedVolume( gbxPawn( Other ) );
	}
}

function Trigger( actor Other, Pawn EventInstigator )
{
	local FiringControllerScarecrowLethal FC;
	local gbxPawn gbxP;
	local array<FiringControllerScarecrowLethal> FCs;
	local int x;

	bDisabled = !bDisabled;

	foreach DynamicActors( class'FiringControllerScarecrowLethal', FC )
	{
		FCs.Length = FCs.Length + 1;
		FCs[ FCs.Length - 1 ] = FC;
	}

	if ( bDisabled )
	{		
		ForEach TouchingActors( class'gbxPawn', gbxP )
		{
			for( x = 0; x < FCs.Length; ++x )
			{
				FCs[ x ].NotifyExitedVolume( gbxP );
			}
		}		
	}
	else
	{
		ForEach TouchingActors( class'gbxPawn', gbxP )
		{
			for( x = 0; x < FCs.Length; ++x )
			{
				FCs[ x ].NotifyEnteredVolume( gbxP );
			}
		}
	}

	FCs.Remove( 0, FCs.Length );
}

defaultproperties
{
	bStatic=false
}