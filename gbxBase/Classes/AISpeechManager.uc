class AISpeechManager extends IAISpeechManager
	transient
	native;

cpptext
{
	UBOOL ShouldRejectPlayRequest( APawn* P, FName speechName );
	void RemoveSpeechesWithBadContext( FName speechName, APawn* Speaker, UObject* oRegarding );
	int AAISpeechManager::GetPriorityByGroupName( FName GroupName );
	UBOOL IsBlocked( FSpeechInfo& speech, UBOOL& bRedundant );
	UBOOL AAISpeechManager::IsSpeechConflict( FSpeechInfo& playingSpeech, FSpeechInfo& waitingSpeech, UBOOL& bRepetitionSpeech );
	UBOOL IsSpeechFinished( const FSpeechInfo& speech )
	{
		return speech.bIsPlaying != 0 && speech.timeFinishedPlaying < Level->TimeSeconds;
	}		
}

// TODO replication issues.
// TODO incorporate gestures.

var float	UpdateInterval;
var float	SpeechOverlapDistance;	// The maximum distance between pawns within which the pawns' speeches are considered conflicting.
//var float	ShuffleProbability;		// The chance that any one waiting speech will be shuffled with similar ones behind it in the queue.

var bool	bNoGermanVoices;
var bool	bDisabled;
var bool	bNoFlankingSpeeches;
var bool	bNoPlayerWarningSpeeches;

var array< VoiceType >	ArrVoiceTypes;
var array< Name >		DisabledSpeakers;

var const int PRIORITY_INJURY;
var const int PRIORITY_URGENT_REMARK;
var const int PRIORITY_NEW_INFORMATION;
var const int PRIORITY_ORDER_RESPONSE_LEADER;
var const int PRIORITY_ORDER_RESPONSE;
var const int PRIORITY_THROWING_GRENADE;
var const int PRIORITY_BUDDY_HURT;
var const int PRIORITY_ALL_ENEMIES_KILLED;
var const int PRIORITY_ENEMY_KILLED;
var const int PRIORITY_COVERINGFIRE;
var const int PRIORITY_RELOADING;
var const int PRIORITY_RANDOM_COMMENTARY;

struct native SpeechInfo
{
	// API-set values
	var gbxPawn thePawn;					// The Pawn playing the speech.
	var gbxPawn theSpeaker;					// The Pawn saying the speech.
	var gbxPawn theListener;				// The Pawn hearing the speech.
	var name	speechName;					// The actual sound to be played.
	var name	repetitionSpeechName;		// The speech to be played if this request turns out to be a repetition.
	var name	keyName;					// specifies a keyname if desired
	var float	priority;					// The priority of this speech.
	var float	timeDelay;					// How long the Pawn should wait before actually speaking.
	var Object	oRegarding;					// The object this speech is in reference to.
	var float	timeout;					// How long the request should wait before giving up. (0 for infinite)
	var float   timeBlockRedundancies;		// How long after finishing playing the speech continues to block other speeches that say the same thing.

	// System-calculated values
	var byte	bIsPlaying;					// True if the sound is currently playing.
	var byte	bRepetition;				// A recently played speech said the same thing.
	var int		SoundHandle;				// Handle used to stop the sound mid-speech.
	var float	timeRequest;				// The time this speech request was made.
	var float	timePlayed;					// The time this sound actually started playing.
	var float	timeFinishedPlaying;		// The time we expect this sound to finish playing.
};

var array< SpeechInfo > WaitingSpeeches;
var array< SpeechInfo > PlayingSpeeches;
var array< SpeechInfo > FinishedSpeeches;

// API ////////////////////////////////////////////////////////////////////////////////////////////////////////////

// Enable/disable the speech system; useful for LDs to turn off combat dialogue while scripted sequences are playing.
function EnableSpeech() 
{
	bDisabled = false;
}

function DisableSpeech() 
{
	bDisabled = true;
	WaitingSpeeches.Remove( 0, WaitingSpeeches.Length );
	PlayingSpeeches.Remove( 0, PlayingSpeeches.Length );
	FinishedSpeeches.Remove( 0, FinishedSpeeches.Length );
}

function EnableSpeechForCharacter( Pawn P )
{
	local int ndx;

	if ( P == None )
		return;

	for( ndx=0; ndx < DisabledSpeakers.Length; ++ndx )
	{
		if ( DisabledSpeakers[ ndx ] == P.Name )
		{
			DisabledSpeakers.Remove( ndx, 1 );
			return;
		}
	}
}

function DisableSpeechForCharacter( Pawn P )
{
	local int ndx;

	if ( P == None )
		return;

	for( ndx=0; ndx < DisabledSpeakers.Length; ++ndx )
	{
		if ( DisabledSpeakers[ ndx ] == P.Name )
		{
			return;
		}
	}

	DisabledSpeakers.Length = DisabledSpeakers.Length + 1;
	DisabledSpeakers[ DisabledSpeakers.Length - 1 ] = P.Name;

	RemoveSpeechesForSpeaker( P );
}

native function PlaySpeech(
	Pawn Speaker,						// The Pawn saying the speech.
	Pawn Listener,						// The Pawn hearing the speech.
	name speechName,				// The speech to be played.
	optional name repetitionSpeechName,	// The speech to be played if this request turns out to be a repetition.
	optional String keyname,		// specific keyname if desired
	optional float timeDelay,		// How long the Pawn should wait before actually speaking.
	optional Object oRegarding,		// The object this speech is in reference to.
	optional float timeout,			// How long the request should wait before giving up. (0 for infinite)
	optional float timeBlockRedundancies // How long after finishing playing the speech continues to block other speeches that say the same thing.
);

function EnableFlankingSpeeches( bool bEnable )
{
	bNoFlankingSpeeches = !bEnable;

	if ( bNoFlankingSpeeches )
	{
		RemoveSpeeches( 'ShouldFlank' );
	}
}

function EnablePlayerWarningSpeeches( bool bEnable )
{
	bNoPlayerWarningSpeeches = !bEnable;

	if ( bNoPlayerWarningSpeeches )
	{
		RemoveSpeeches( 'WarnPlayerGetDown' );
		RemoveSpeeches( 'PlayerWounded' );
	}
}

function RemoveSpeeches( name speechName, optional Object Regarding )
{
	local int i;

	if ( speechName == '' )
		return;

	for( i = 0; i < WaitingSpeeches.Length; ++i )
	{
		if(	( WaitingSpeeches[i].speechName == speechName ) && 
			( Regarding == None || Regarding == WaitingSpeeches[i].oRegarding ) )
		{
			WaitingSpeeches.Remove( i, 1 );
			--i;
		}		
	}
}

function RemoveSpeechesForSpeaker( Pawn Speaker, optional name speechName, optional bool bKillPlayingSpeeches )
{
	local int i;

	if ( Speaker == None )
		return;

	for( i = 0; i < WaitingSpeeches.Length; ++i )
	{
		if( ( speechName == '' || WaitingSpeeches[i].speechName == speechName ) && 
			 WaitingSpeeches[i].thePawn == Speaker &&
			 WaitingSpeeches[i].speechName != 'Death' )
		{
			WaitingSpeeches.Remove( i, 1 );
			--i;
		}		
	}

	if ( bKillPlayingSpeeches )
	{
		for( i = 0; i < PlayingSpeeches.Length; ++i )
		{
			if( ( speechName == '' || PlayingSpeeches[i].speechName == speechName ) && 
			 PlayingSpeeches[i].thePawn == Speaker &&
			 PlayingSpeeches[i].speechName != 'Death')
			{
				if ( PlayingSpeeches[ i ].SoundHandle > -1 )
				{
					PlayingSpeeches[ i ].thePawn.StopSpeech( PlayingSpeeches[ i ].SoundHandle );
				}

				PlayingSpeeches.Remove( i, 1 );
				--i;
			}
		}
	}
}

// INTERNALS //////////////////////////////////////////////////////////////////////////////////////////////////////

function Initialize()
{
}

function PreBeginPlay()
{
	Super.PreBeginPlay();

	SetTimer( UpdateInterval, true );
}

function Timer()
{
	if ( !bDisabled )
	{
		UpdateSpeech();
	}

	if(TimerRate != UpdateInterval)
		SetTimer( UpdateInterval, true );	
}

function bool ShouldRejectPlayRequest( Pawn P, name speechName )
{
	local int ndx;

	// Check to see if this is a flanking-speech and also if flanking speeches are disallowed.
	if ( bNoFlankingSpeeches && speechName == 'ShouldFlank' )
	{
		return true;
	}
	else if ( bNoPlayerWarningSpeeches && ( speechName == 'WarnPlayerGetDown' || speechName == 'PlayerWounded' ) )
	{
		return true;
	}
	// Check to see if this pawn has had his mouth zipped shut.
	else
	{
		for( ndx=0; ndx < DisabledSpeakers.Length; ++ndx )
		{
			if ( DisabledSpeakers[ ndx ] == P.Name )
			{
				return true;
			}
		}
	}

	return false;
}

// Sometimes, the content of new speech means other waiting speeches should be invalidated because they no longer make sense.
// In the case of really urgent speeches (such as pain utterances), everything by the speaker is considered out of context.
function RemoveSpeechesWithBadContext( name speechName, Pawn Speaker, Object Regarding )
{
	local name ToRemove1, ToRemove2, ToRemove3;
	local bool bInterruptSpeaker, bRemoveIfSameTeamAsSpeaker;
	local int i;

	switch ( speechName )
	{
		// If new enemies are sighted, don't try to say "I think we got 'em all!"
		case 'EnemySighted':
		case 'SeeMG42':
		case 'SeeAT':
		case 'SeeEnemyTank':
		case 'MortarTeam':
		case 'See88':
		case 'RocketLauncherSighted':
			ToRemove1 = 'AllEnemiesDead';
			ToRemove2 = 'SquadKilled';
			ToRemove3 = 'CommentaryUpperHand';			
			bRemoveIfSameTeamAsSpeaker = true;
			break;

		case 'LowImpactWound':
		case 'Wounded':
		case 'Death':
			bInterruptSpeaker = true;
			break;
		default:
			break;
	}

	// If we are to interrupt this speaker, it is urgent, so stop his playing speeches and
	// remove ALL of his waiting speeches.
	if ( bInterruptSpeaker )
	{
		for( i=0; i < PlayingSpeeches.Length; ++i )
		{
			if ( PlayingSpeeches[ i ].thePawn == Speaker && PlayingSpeeches[ i ].speechName != 'Wounded' && PlayingSpeeches[ i ].speechName != 'Death' )
			{
				PlayingSpeeches[ i ].thePawn.StopSpeech( PlayingSpeeches[ i ].SoundHandle );
				PlayingSpeeches.Remove( i, 1 );
				--i;
			}
		}

		for( i=0; i < WaitingSpeeches.Length; ++i )
		{
			if ( WaitingSpeeches[ i ].thePawn == Speaker && WaitingSpeeches[ i ].speechName != 'Wounded' && WaitingSpeeches[ i ].speechName != 'Death')
			{
				WaitingSpeeches.Remove( i, 1 );
				--i;
			}
		}
	}
	// Otherwise, this is a standard case of the context changing.  Remove select waiting speeches only.
	else if ( ToRemove1 != '' )
	{
		for( i=0; i < WaitingSpeeches.Length; ++i )
		{			
			// Remove this speech if it is one of the marked speeches and either the regarding-object is the same
			// OR the speaker is on the same team (and the same-team rule applies).
			if ( ( WaitingSpeeches[ i ].speechName == ToRemove1 || WaitingSpeeches[ i ].speechName == ToRemove2 || WaitingSpeeches[ i ].speechName == ToRemove3 ) && 
				 (	WaitingSpeeches[ i ].oRegarding == Regarding || 
					( bRemoveIfSameTeamAsSpeaker && WaitingSpeeches[ i ].thePawn.SameTeamAs( Speaker ) ) ) )
			{
				WaitingSpeeches.Remove( i, 1 );
				--i;
			}
		}
	}
}

native function UpdateSpeech();


function int GetPriorityByGroupName( name GroupName )
{
	switch( GroupName )
	{
	case 'LowImpactWound':
	case 'Wounded':
	case 'Death':
		return PRIORITY_INJURY;

	case 'IncomingGrenade':
	case 'PlayerWounded':
	case 'BuddyWounded':
	case 'NearMiss':
	case 'AlliesDying':
	case 'OuttaTheWay':
	case 'Flanked':
		return PRIORITY_URGENT_REMARK;	

	case 'EnemySighted':
	case 'EnemyFireTeam':
	case 'SeeMG42':
	case 'SeeAT':
	case 'SeePak88':
	case 'SeeEnemyTank':
	case 'RocketLauncherSighted':
	case 'EnemyUnsuppressed':
		return PRIORITY_NEW_INFORMATION;

	case 'MoveOutLeader':
	case 'TargetOrderLeader':
		return PRIORITY_ORDER_RESPONSE_LEADER;

	case 'OrderResponse':		
	case 'TargetOrderResponse':
	case 'CantHitTarget':
		return PRIORITY_ORDER_RESPONSE;

	case 'ThrowingGrenade':
		return PRIORITY_THROWING_GRENADE;

	case 'BuddyWounded':
	case 'BuddyDown':
	case 'Allen':
	case 'Baker':
	case 'Campbell':
	case 'Cole':
	case 'Combs':
	case 'Corrion':
	case 'Courtland':
	case 'Desola':
	case 'Doe':
	case 'Doyle':
	case 'Friar':
	case 'Garnett':
	case 'Hartsock':
	case 'Hooper':
	case 'Jameson':
	case 'Leggett':
	case 'Locke':
	case 'Mac':
	case 'Marsh':
	case 'McConnel':
	case 'McCreary':
	case 'Muzza':
	case 'Obrieski':
	case 'Paddock':
	case 'Paige':
	case 'Rivas':
	case 'Wheaton':
	case 'York':
	case 'Zanovich':
		return PRIORITY_BUDDY_HURT;

	case 'AllEnemiesDead':
	case 'SquadKilled':
		return PRIORITY_ALL_ENEMIES_KILLED;

	case 'ConfirmedKill':
	case 'EnemyKilled':
	case 'TankKilled':
	case 'MG42Killed':
	case 'EnemyRocketLauncherKilled':	
	case 'EnemySuppressed':	
	case 'FlankTheEnemy':
		return PRIORITY_ENEMY_KILLED;

	case 'CoveringFire':
		return PRIORITY_COVERINGFIRE;

	case 'Reloading':
		return PRIORITY_RELOADING;

	case 'Commentary':
	case 'CommentaryUpperHand':
	case 'CommentaryLowerHand':
		return PRIORITY_RANDOM_COMMENTARY;

	default:
		return 0;
	}
}

event ReallyPlaySpeech( int ndxWaitingSpeech )
{
	local name actualSpeechName;
	local float Duration;
	local SpeechInfo speech;
	local int SoundHandle;

	if ( ndxWaitingSpeech < 0 || ndxWaitingSpeech >= WaitingSpeeches.Length )
		return;

	speech = WaitingSpeeches[ ndxWaitingSpeech ];

	if( speech.thePawn != None && !speech.thePawn.bDeleteMe && !IsSpeaking( speech.thePawn ) )
	{
		if( speech.bRepetition != 0 )
		{
			actualSpeechName = speech.repetitionSpeechName;
		}
		else
		{
			actualSpeechName = speech.speechName;
		}

		if( actualSpeechName != '' )
		{
			//Duration = speech.thePawn.PlaySpeech( actualSpeechName, speech.keyName, SoundHandle );
			Duration = speech.thePawn.PlayBattleDialogue( actualSpeechName, speech.theSpeaker, speech.theListener, speech.keyName, SoundHandle );
			log( "AISpeechManager::ReallyPlaySpeech() - " $ actualSpeechName $ " Duration=" $ Duration $ ", SoundHandle=" $ SoundHandle, 'RSC' );
			//if ( Duration < 0.001f )	// == 0.0
			//{
			//	actualSpeechName = GetSubstituteSpeech( actualSpeechName );
			//	if ( actualSpeechName != '' )
			//	{
			//		//Duration = speech.thePawn.PlaySpeech( actualSpeechName, speech.keyName, SoundHandle );
			//		Duration = speech.thePawn.PlayBattleDialogue( actualSpeechName, speech.theSpeaker, speech.theListener, speech.keyName );;
			//		log( "AISpeechManager::ReallyPlaySpeech() - 2ND try - " $ actualSpeechName $ " Duration=" $ Duration, 'RSC' );
			//	}
			//}

			if ( Duration > 0.0f )
			{
				speech.timePlayed			= Level.TimeSeconds;
				speech.timeFinishedPlaying	= Level.TimeSeconds + Duration;
				speech.bIsPlaying			= 1;
				speech.SoundHandle			= SoundHandle;

				PlayingSpeeches.Length = PlayingSpeeches.Length + 1;
				PlayingSpeeches[ PlayingSpeeches.Length - 1 ] = speech;
			}
		}
	}

	WaitingSpeeches.Remove( ndxWaitingSpeech, 1 );
}

//======================================================================
// IsSpeaking()
// returns true if the pawn is already saying something at the moment.
//======================================================================
function bool IsSpeaking( Pawn Speaker )
{
	local int i;
	for( i=0; i < PlayingSpeeches.Length; ++i )
	{
		if ( PlayingSpeeches[ i ].thePawn == Speaker )
		{
			if( !IsSpeechFinished( PlayingSpeeches[i] ) )
			{
				log( "AISpeechManager::IsSpeaking() returned TRUE", 'RSC' );
				return true;
			}
		}
	}

	log( "AISpeechManager::IsSpeaking() returned FALSE", 'RSC' );
	return false;
}

// In situations where a pawn doesn't have a given speech group-name, see if there's a substitute we can use instead.
function name GetSubstituteSpeech( name speechName )
{
	switch ( speechName )
	{
		case 'AllEnemiesDeadGuys':
			return 'AllEnemiesDead';
		
		default:
			return '';
	}
}

function bool IsSpeechFinished( SpeechInfo speech )
{
	return speech.bIsPlaying != 0 && speech.timeFinishedPlaying < Level.TimeSeconds;
}

function bool IsBlocked( out SpeechInfo speech, out byte bRedundant )
{
	local int i;
	local byte bRepetitionSpeech;

	bRedundant=0;

	for( i = 0; i < PlayingSpeeches.Length; ++i )
	{
		if( IsSpeechConflict( PlayingSpeeches[ i ], speech, bRepetitionSpeech ))
		{
			if( bRepetitionSpeech != 0 )
			{
				// The waiting speech is basically saying the same thing as the playing speech.

				// If the speech I'm repeating is also a repetition, don't say anything. Get rid of this speech request.
				if( PlayingSpeeches[ i ].bRepetition != 0 )
				{
					bRedundant=1;
				}
				else
				{
					// Convert it to an "agree" speech.
					speech.bRepetition = 1;
				}
			}

			return true;
		}
	}

	// Check for redundancy with finished speeches.

	// TODO finished speeches should not block non-redundant agreements.

	for( i = 0; i < FinishedSpeeches.Length; ++i )
	{
		if( IsSpeechConflict( FinishedSpeeches[ i ], speech, bRepetitionSpeech ) && 
			( FinishedSpeeches[i].priority >= speech.priority ) )
		{
			if( bRepetitionSpeech != 0 )
			{
				// The waiting speech is basically saying the same thing as the playing speech.

				// If the speech I'm repeating is also a repetition, don't say anything. Get rid of this speech request.
				if( FinishedSpeeches[ i ].bRepetition != 0 )
				{
					bRedundant=1;
				}
				else
				{
					// Convert it to an "agree" speech.
					speech.bRepetition = 1;
				}
			}

			if( bRedundant != 0 || speech.bRepetition == 0 )
			{
				return true;
			}
		}
	}

	return false;
}

function bool IsSpeechConflict( out SpeechInfo playingSpeech, out SpeechInfo waitingSpeech, out byte bRepetitionSpeech )
{
	bRepetitionSpeech = 0;

	if( playingSpeech.speechName == waitingSpeech.speechName ||
	  ( playingSpeech.oRegarding != None && playingSpeech.oRegarding == waitingSpeech.oRegarding ) ||
	    playingSpeech.thePawn != None && playingSpeech.thePawn == waitingSpeech.thePawn )
	{
		if ( playingSpeech.speechName == waitingSpeech.speechName )
		{
			bRepetitionSpeech = 1;
		}

		// These speeches are indeed similar, said by the same person, saying the same phrase or talking about the same object.

		if( playingSpeech.thePawn == None || waitingSpeech.thePawn == None )
		{
			// Pawnless speeches block every similar speech and are blocked by every similar speech.
			return true;
		}

		if(	playingSpeech.thePawn.SameTeamAs(waitingSpeech.thePawn))
		{
			return VSize( playingSpeech.thePawn.Location - waitingSpeech.thePawn.Location ) <= SpeechOverlapDistance;
		}
	}

	return false;
}

function VoiceType GetGlobalVoiceType( String VoiceTypeStr )
{
	local int i;
	local class< VoiceType > newTypeClass;
	local VoiceType newType;

	for( i = 0; i < ArrVoiceTypes.Length; ++i )
	{
		if( ArrVoiceTypes[ i ].ClassString == VoiceTypeStr )
		{
			return ArrVoiceTypes[ i ];
		}
	}

	// Found no already-existing voice type. Construct one.

	newTypeClass = class< VoiceType >( DynamicLoadObject( VoiceTypeStr, class'class' ));

	if( newTypeClass != None )
	{
		newType = new( Level.Outer ) newTypeClass;

		if( newType != None )
		{
			newType.Initialize( Self );
			ArrVoiceTypes.Length = ArrVoiceTypes.Length + 1;
			ArrVoiceTypes[ ArrVoiceTypes.Length - 1 ] = newType;

			newType.ClassString = VoiceTypeStr;

			return newType;
		}
		else
		{
			Warn( "AISpeechManager.GetGlobalVoiceType( " $ VoiceTypeStr $ " ) could not create an instance of the specified VoiceType class." );
		}
	}
	else
	{
		Warn( "AISpeechManager.GetGlobalVoiceType( " $ VoiceTypeStr $ " ) could not load the specified VoiceType class." );
	}

	return None;
}

function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local int x;
	local Name Regarding;

	Canvas.SetPos( 500, 20 );
	Canvas.SetDrawColor(255,255,0);

	Canvas.DrawText( "SPEECH MANAGER CONTENTS" );
	
	YPos += YL;
	Canvas.SetPos(500,YPos);
	Canvas.DrawText( "WAITING:" );
	
	YPos += YL;
	for( x = 0; x < WaitingSpeeches.Length; ++x )
	{
		if ( WaitingSpeeches[x].oRegarding != None )
			Regarding = WaitingSpeeches[x].oRegarding.Name;
		else
			Regarding = 'None';
		
		Canvas.SetPos(500,YPos);
		Canvas.DrawText( WaitingSpeeches[x].speechName$" : BY "$WaitingSpeeches[x].thePawn.Name$" : REG "$Regarding );
		YPos += YL;
	}

	YPos += YL;
	Canvas.SetPos(500,YPos);
	Canvas.DrawText( "PLAYING:" );

	YPos += YL;
	for( x = 0; x < PlayingSpeeches.Length; ++x )
	{
		if ( PlayingSpeeches[x].oRegarding != None )
			Regarding = PlayingSpeeches[x].oRegarding.Name;
		else
			Regarding = 'None';
		
		Canvas.SetPos(500,YPos);
		Canvas.DrawText( PlayingSpeeches[x].speechName$" : BY "$PlayingSpeeches[x].thePawn.Name$" : REG "$Regarding );
		YPos += YL;
	}

	YPos += YL;
	Canvas.SetPos(500,YPos);
	Canvas.DrawText( "FINISHED:" );

	YPos += YL;
	for( x = 0; x < FinishedSpeeches.Length; ++x )
	{
		if ( FinishedSpeeches[x].oRegarding != None )
			Regarding = FinishedSpeeches[x].oRegarding.Name;
		else
			Regarding = 'None';		

		Canvas.SetPos(500,YPos);
		Canvas.DrawText( FinishedSpeeches[x].speechName$" : BY "$FinishedSpeeches[x].thePawn.Name$" : REG "$Regarding );
		YPos += YL;
	}
}

function ShoutNameOf(
	Pawn Speaker, 
	Pawn Listener, 
	Pawn Named, 
	name AlternateSpeech, 
	optional float timeDelay, 
	optional float timeout, 
	optional float timeBlockRedundancies 
	)
{
	local name CharacterName;

	if ( Speaker != None && Named != None && Named.IsA( 'gbxPawn' ) )
	{
		CharacterName = gbxPawn( Named ).GetCharacterFName();
		if ( CharacterName != '' )
		{
			PlaySpeech( 
				Speaker, 
				Listener,
				CharacterName, 
				AlternateSpeech, 
				,
				timeDelay, 
				Named, 
				timeout, 
				timeBlockRedundancies 
			);	
		}
	}
}


defaultproperties
{
	bStatic=false
	bKeepOnClient=true
	RemoteRole=Role_NONE

	UpdateInterval=0.11
	SpeechOverlapDistance=2048
	bNoGermanVoices=false

	PRIORITY_INJURY = 100
	PRIORITY_URGENT_REMARK = 90
	PRIORITY_NEW_INFORMATION = 87
	PRIORITY_ORDER_RESPONSE_LEADER = 85
	PRIORITY_ORDER_RESPONSE = 80
	PRIORITY_THROWING_GRENADE = 70
	PRIORITY_BUDDY_HURT = 60
	PRIORITY_ALL_ENEMIES_KILLED = 50
	PRIORITY_ENEMY_KILLED = 45
	PRIORITY_COVERINGFIRE = 40
	PRIORITY_RELOADING = 30
	PRIORITY_RANDOM_COMMENTARY = 20

	//ShuffleProbability=0.5
}
