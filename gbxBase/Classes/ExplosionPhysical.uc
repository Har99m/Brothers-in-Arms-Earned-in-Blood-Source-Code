class ExplosionPhysical extends Actor
	transient
	poolable(0,0);

var() float InitialBlastDuration;
var() float TotalDuration;
var() float MaxRadius;
var() float EaseOutFactor;
var() float WindMaxFlutter;
var() float WindMaxKnockdown;
var() float KnockdownOscillationHz;

// Calculated values.
var   float StartTime;
var	  bool	bUseZoneInfoBlastValuesB;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	LifeSpan = TotalDuration;	// Ensure the actor isn't destroyed before it's finished with its work.

	StartTime = Level.TimeSeconds;

	bUseZoneInfoBlastValuesB = Region.Zone.bUseBlastB;

	// Tell the zone that the next physical explosion to come along should use the other blast values.
	Region.Zone.bUseBlastB = !Region.Zone.bUseBlastB;

	// TODO check for > 2 objects trying to use the zone blast params at once. Don't do it.

	if( !bUseZoneInfoBlastValuesB )
	{
		Region.Zone.BlastLocationA = Location;
	}
	else
	{
		Region.Zone.BlastLocationB = Location;
	}
}


simulated function Tick( float DeltaTime )
{
	local float TimeSinceStart;
	local float TimeProportion;
	local float BlastTimeProportion;
	local float LerpedTotalTime;
	local float LerpedBlastTime;
	local float TimeSinceInitialBlast;
	local float DurationPostInitialBlast;
	local float CurRadius;
	local float	WindCurFlutter;
	local float	WindCurKnockdown;

	Super.Tick( DeltaTime );

	TimeSinceStart = Level.TimeSeconds - StartTime;

	TimeProportion = TimeSinceStart / TotalDuration;
	BlastTimeProportion = FClamp( TimeSinceStart / InitialBlastDuration, 0.0, 1.0 );

	LerpedTotalTime = Lerp( EaseOutFactor, TimeProportion, 1.0 );			// TODO Maybe a cos-based smoothing would look better?
	LerpedBlastTime = Lerp( EaseOutFactor, BlastTimeProportion, 1.0 );		// TODO Maybe a cos-based smoothing would look better?

    CurRadius			= Lerp( LerpedBlastTime, 0, MaxRadius );			// Blast spreads quickly, over a space InitialBlastDuration seconds.

	WindCurFlutter		= Lerp( LerpedTotalTime, WindMaxFlutter, 0 );		// Flutter begins high and slowly trails off over the total duration.

	TimeSinceInitialBlast = TimeSinceStart - InitialBlastDuration;
	DurationPostInitialBlast = TotalDuration - InitialBlastDuration;

	if( TimeSinceInitialBlast < 0 )
	{
		// Still in the initial blast. Knockdown at the full.
		WindCurKnockdown = WindMaxKnockdown;
	}
	else
	{
		// Knockdown oscillates via cos wave and diminishes in amplitude.
		WindCurKnockdown = Cos( TimeSinceInitialBlast * KnockdownOscillationHz ) * WindMaxKnockdown * ( 1.0 - ( TimeSinceInitialBlast / DurationPostInitialBlast ));
//		Log( StartTime $ " " $ TotalDuration $ " " $ InitialBlastDuration $ " " $ TimeSinceInitialBlast $ " " $ DurationPostInitialBlast $ " " $ WindCurKnockdown $ " " $ ( TimeSinceInitialBlast / DurationPostInitialBlast ) , 'jmw' );
	}

	// TODO knockdown should move faster than flutter?

	if( !bUseZoneInfoBlastValuesB )
	{
		Region.Zone.BlastRadiusA = CurRadius;
		Region.Zone.BlastFlutterFactorA = WindCurFlutter;
		Region.Zone.BlastKnockdownFactorA = WindCurKnockdown;
	}
	else
	{
		Region.Zone.BlastRadiusB = CurRadius;
		Region.Zone.BlastFlutterFactorB = WindCurFlutter;
		Region.Zone.BlastKnockdownFactorB = WindCurKnockdown;
	}
}

simulated function Destroyed()
{
	// Clear out the blast parameters.
	if( !bUseZoneInfoBlastValuesB )
	{
		Region.Zone.BlastRadiusA = 0.0;
		Region.Zone.BlastFlutterFactorA = 0.0;
		Region.Zone.BlastKnockdownFactorA = 0.0;
	}
	else
	{
		Region.Zone.BlastRadiusB = 0.0;
		Region.Zone.BlastFlutterFactorB = 0.0;
		Region.Zone.BlastKnockdownFactorB = 0.0;
	}

	super.Destroyed();
}


defaultproperties
{
	bHidden=true
	bStatic=false
	bNoDelete=false

	InitialBlastDuration=0.2
	TotalDuration=2.0
	MaxRadius = 400.0
	EaseOutFactor = 0.1
	WindMaxFlutter = 10.0
	WindMaxKnockdown = -20.0
	KnockdownOscillationHz=8
}
