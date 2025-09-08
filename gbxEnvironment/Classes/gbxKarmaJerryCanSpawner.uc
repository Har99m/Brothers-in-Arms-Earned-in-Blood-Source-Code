//////////////////////////////////////////////////////////////////////////////////////////
// * gbxKarmaJerryCanSpawner *
// This class can be used within a level to create Karma jerry cans at runtime.
// Trigger this actor to make it spawn a Karma jerry can.
//////////////////////////////////////////////////////////////////////////////////////////

class gbxKarmaJerryCanSpawner extends gbxKarmaSpawner
	hidecategories(Collision,Lighting,LightColor,Karma,Force)
	placeable;



//*********************************************************
//	BeginPlay
//*********************************************************
function BeginPlay()
{
	// Let base class do its thang chicken wang
	Super.BeginPlay();

	// Now handle my business
}

//*********************************************************
//	PostBeginPlay
//*********************************************************
function PostBeginPlay()
{
	// Let base class do its thang chicken wang
	Super.PostBeginPlay();

	// Now handle my business
}

//*********************************************************
//	Trigger
//*********************************************************
function Trigger( actor Other, Pawn EventInstigator )
{
	// Let base class do its thang chicken wang
	Super.Trigger( Other, EventInstigator );

	// Now handle my business
}

//*********************************************************
//	SpawnKarmaActor
//	Spawn the karma actor
//*********************************************************
function KActor SpawnKarmaActor()
{
	local KActor newActor;

	if ( TargetTag == '')
	{
		Log(name $ ".SpawnKarmaActor() - WARNING, TargetTag is NULL!");
		return None;
	}

	//newActor = Spawn( ActorClass,,, Location, Rotation );
	newActor = Spawn( class'gbxJerryCan',,, Location, Rotation );

	if( newActor == None )
	{
		Log( "WARNING: " $ class $ ".SpawnKarmaActor() unable to spawn Actor gbxJerryCan." );
	}
	else
	{
		// Set em up...and knock em out
		ConfigureActor( newActor );

		// give derived class a chance to be returned to...
		if ( bDestroyAfterSpawn )
			SetTimer(0.1, false);
	}

	return newActor;
}

//*********************************************************
//	ConfigureActor
//	Called after SpawnKarmaActor to setup properties and
//	Assume newActor != None because calling function
//	handles this for us...
//*********************************************************
function ConfigureActor( KActor newActor )
{
	local vector v_push, v_pushAngVel;
	local rotator currentRot;
	local int nRandomNum;

	// Let base class do its thang chicken wang
	Super.ConfigureActor( newActor );

	// Setup Event
	newActor.Event = Event;

	Log("ConfigureActor in gbxKarmaSpawner!");

	if (TargetActor == None)
	{
		Log( name $ ".ConfigureActor( '" $ TargetTag $ "' ): no Target Actor with that tag found.", 'gbxKarmaSpawner' );
		return;
	}

	// Calculate trajectory
	v_push = Normal(TargetActor.Location - Location);

	// Apply random direction if requested
	if ( RandomRotation.Pitch != 0 || RandomRotation.Yaw != 0 || RandomRotation.Roll != 0 )
	{
		currentRot = Rotator(Normal(v_push));

		if ( RandomRotation.Yaw != 0 )
		{
			nRandomNum = rand(RandomRotation.Yaw * 2);
			if ( nRandomNum < RandomRotation.Yaw )
				nRandomNum *= -1;
			currentRot.Yaw += nRandomNum;
		}

		if ( RandomRotation.Pitch != 0 )
		{
			nRandomNum = rand(RandomRotation.Pitch * 2);
			if ( nRandomNum < RandomRotation.Pitch )
				nRandomNum *= -1;
			currentRot.Pitch += nRandomNum;
		}

		if ( RandomRotation.Roll != 0 )
		{
			nRandomNum = rand(RandomRotation.Roll * 2);
			if ( nRandomNum < RandomRotation.Roll )
				nRandomNum *= -1;
			currentRot.Roll += nRandomNum;
		}

		v_push = Vector(currentRot);
	}

	v_push = v_push * fPushForce;

	// Wake jerry can's ass up and send it on its way...wee!
	newActor.KWake();
	v_pushAngVel = Normal(v_push) Cross ( Normal(v_push) * vect(1,1,0)) * fPushForce;
	newActor.KAddImpulse( v_push, newActor.Location );
}

//---------------------------------------------------------
// Default Properties
//---------------------------------------------------------
defaultproperties
{
	bGameRelevant = True
}

