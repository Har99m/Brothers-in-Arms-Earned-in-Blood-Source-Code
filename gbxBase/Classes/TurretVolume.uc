class TurretVolume extends Volume;



var TurretWeapon Turret;


function PostNetBeginPlay()
{
	Super(Brush).PostNetBeginPlay();
	//Log( " TurretVolume::PostNetBeginPlay() AssociatedActorTag="$AssociatedActorTag, 'MP' );

	if ( AssociatedActorTag != '' )
	{
		ForEach AllActors(class'Actor',AssociatedActor, AssociatedActorTag)
		{
			if ( AssociatedActor.IsA( 'TurretWeapon' ) )
			break;
		}
	}

	//Log( " TurretVolume::PostNetBeginPlay() AssociatedActor="$AssociatedActor, 'MP' );

	if ( AssociatedActor != None )
	{
		Turret = TurretWeapon( AssociatedActor );
		//Log( " TurretVolume::PostNetBeginPlay() Turret="$Turret, 'MP' );

		GotoState('AssociatedTouch');
		InitialState = GetStateName();
	}
}


State AssociatedTouch
{
	event touch( Actor Other )
	{
		//log( self$" TurretVolume::AssociatedTouch:touch("$Other$") Turret="$Turret );
		
		if ( Turret != None && Other.IsA( 'gbxPawn' ) )
			Turret.CandidateAcquired( gbxPawn( Other ) );
	}

	event untouch( Actor Other )
	{
		//log( self$" TurretVolume::AssociatedTouch:untouch("$Other$")" );
		
		if ( Turret != None && Other.IsA( 'gbxPawn' ) )
			Turret.CandidateLost( gbxPawn( Other ) );
	}

	function BeginState()
	{
		local gbxPawn gbxP;

		//log( self$" TurretVolume::AssociatedTouch:BeginState()" );

		ForEach TouchingActors(class'gbxPawn', gbxP)
		{
			//log( self$" TurretVolume::AssociatedTouch:BeginState() Calling CandidateAcquired with gbxPawn="$gbxP );
			Turret.CandidateAcquired( gbxP );
		}
	}
}
