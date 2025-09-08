class SalutationsController extends Actor;

var int		NumGoodbyes;
var int		MaxGoodbyes;
var float	EngagePlayerDist;
var float	EngagedPlayerTime;
var float	DisengagePlayerDist;
var float	LastSpokenTime;
var float	CommentaryInterval;
var Pawn	TheHumanPlayer;
var Mind	MyMind;
var WargamePawn	WGPawn;
var bool	bSpokenAtLeastOnce;
var bool	bEngagedPlayer;
var bool	bTrackingPlayer;
var bool	bActivated;
var bool	bSpokenLowAmmo;

function Initialize( Mind NewMind, WargamePawn NewPawn )
{
	MyMind = NewMind;
	WGPawn = NewPawn;
	StartTrackingPlayer();

	bEngagedPlayer = false;
	bTrackingPlayer = true;
	bActivated = false;
	bSpokenLowAmmo = false;
	NumGoodbyes = 0;
	
	LastSpokenTime = 0.0f;
}

function RespondToPlayerUse()
{
	if( MyMind.IsInCombat() )
	{
		SpeakUsedDuringCombat();
	}
	else if( bTrackingPlayer )
	{		
		MyMind.SetPlayerAddressingMe( true );
		bEngagedPlayer = true;

		SpeakCommentary();
	}
	else
	{
		SpeakCommentary();
	}
}

function SpeakUsedDuringCombat()
{
	local Name nameSpeech;

	// dont speak too often
	if( Level.TimeSeconds - LastSpokenTime < CommentaryInterval )
	{
		return;
	}

	if( WGPawn.numTimesSpokenTo > 2 )
	{
		nameSpeech = 'Annoyed';

		WGPawn.numTimesSpokenTo = 0;
	}
	else 
	{
		nameSpeech = 'CombatUse';
		
		WGPawn.numTimesSpokenTo++;
	}

	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		TheHumanPlayer,
		nameSpeech,
		,
		,
		0.0,
		WGPawn.MyUnit,
		0.0,
		1.0
	);

	bSpokenAtLeastOnce = true;
	bSpokenLowAmmo=false;
	LastSpokenTime = Level.TimeSeconds;
}

function SpeakCommentary()
{
	local String strLevel;
	local Name nameSpeech;

	// dont speak too often
	if( Level.TimeSeconds - LastSpokenTime < CommentaryInterval )
	{
		return;
	}

	if( MyMind.IsInCombat() )
	{
		return;
	}

	if( !bSpokenAtLeastOnce )
	{
		strLevel = Left( Level.GetLevelFileName(), 8 );	// get the first 8 characters, hopefully this never changes
		nameSpeech = FindNameFromString( strLevel );

		if( nameSpeech == '' )
		{
			nameSpeech = 'NonCombatGreeting';
		}
		
		WGPawn.numTimesSpokenTo++;
	}
	else if( WGPawn.numTimesSpokenTo > 2 )
	{
		nameSpeech = 'HangAround';

		WGPawn.numTimesSpokenTo = 0;
	}
	else 
	{
		nameSpeech = 'NonCombatGreeting';
		
		WGPawn.numTimesSpokenTo++;
	}

	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		TheHumanPlayer,
		nameSpeech,
		,
		,
		0.0,
		WGPawn.MyUnit,
		0.0,
		1.0
	);

	bSpokenAtLeastOnce = true;
	bSpokenLowAmmo=false;
	LastSpokenTime = Level.TimeSeconds;
}

function SpeakLowAmmo()
{
	if( MyMind.IsInCombat() )
	{
		return;
	}

	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		TheHumanPlayer,
		'NeedAmmo',
		,
		,
		0.0,
		None,
		0.0,
		1.0
	);

	LastSpokenTime = Level.TimeSeconds;
	bSpokenLowAmmo=true;
}

function SpeakGoodbye()
{
	if( MyMind.IsInCombat() )
	{
		return;
	}

	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		TheHumanPlayer,
		'NonCombatDismissal',
		,
		,
		0.0,
		None,
		0.0,
		1.0
	);

	LastSpokenTime = Level.TimeSeconds;
	bSpokenLowAmmo=false;
}

function StartTrackingPlayer()
{
	// This check is not absolutely necessary, but it helps me sleep at night.
	if ( Level.NetMode == NM_Standalone && TimerRate <= 0.000001f )
		SetTimer( 1.0, true );

	bTrackingPlayer = true;
}

function StopTrackingPlayer()
{
	SetTimer( 0.0, false );
	bTrackingPlayer = false;
	NumGoodbyes = 0;
}

function Timer()
{
	local PlayerController	PC;
	local float DistToPlayer;
	local bool bPlayerIsFacingMe, bIAmFacingPlayer;

	if ( MyMind == None || WGPawn == None )
	{
		return;
	}

	if( TheHumanPlayer == None )
	{		
		if( TheHumanPlayer == None )
		{
			PC = Level.GetLocalPlayerController();
			if ( PC != None )
				TheHumanPlayer = PC.Pawn;
		}
	}

	DistToPlayer = VSize( TheHumanPlayer.Location - WGPawn.Location );
	bIAmFacingPlayer = WGPawn.IsPawnFacingActor( TheHumanPlayer, 0.4 );
	bPlayerIsFacingMe = TheHumanPlayer.IsPawnFacingActor( WGPawn, 0.5 );

	// Require the player to first be outside our range before we consider engaging him.
	// This removes the problem of pawns talking right after the map starts just because they are spawned right in front of his face.
	if ( !bActivated )
	{
		if ( DistToPlayer >= DisengagePlayerDist )
		{
			bActivated = true;
		}
	}
	else if ( bEngagedPlayer )
	{
		bPlayerIsFacingMe = TheHumanPlayer.IsPawnFacingActor( WGPawn, 0.3 );

		if ( DistToPlayer >= DisengagePlayerDist /*|| !bPlayerIsFacingMe*/ )		// Uncomment if you want the pawn to disengage when the player turns away from him.
		{
			MyMind.SetPlayerAddressingMe( false );
			bEngagedPlayer = false;
			EngagedPlayerTime = 0.0f;			

			// Say goodbye.
			if ( NumGoodbyes < MaxGoodbyes && bSpokenAtLeastOnce )
			{
				SpeakGoodbye();
				NumGoodbyes++;
			}

			WGPawn.numTimesSpokenTo = 0;
			bSpokenAtLeastOnce = false;
		}
		else
		{
			// Still engaging player; should I say something?
			if ( Level.TimeSeconds > ( EngagedPlayerTime + 2.5 ) && Level.TimeSeconds > ( LastSpokenTime + CommentaryInterval ) && bIAmFacingPlayer && bPlayerIsFacingMe )
			{
				// Should I speak about ammo or other stuff
				if( !TheHumanPlayer.Weapon.IsAmmoFull() /*&& TheHumanPlayer.Weapon.AmmoMatches( WGPawn.Weapon )*/ && !bSpokenLowAmmo )
				{
					SpeakLowAmmo();
				}
				else
				{
					SpeakCommentary();
				}
			}
		}
	}
	else
	{
		// Not yet engaging the player.
		if ( DistToPlayer <= EngagePlayerDist && bPlayerIsFacingMe && bIAmFacingPlayer )
		{
			MyMind.SetPlayerAddressingMe( true );
			bEngagedPlayer = true;
			EngagedPlayerTime = Level.TimeSeconds;
			
			// Always say something the first time I engage the player.
			if( !TheHumanPlayer.Weapon.IsAmmoFull() /*&& TheHumanPlayer.Weapon.AmmoMatches( WGPawn.Weapon )*/ && !bSpokenLowAmmo )
			{
				SpeakLowAmmo();
			}
			else
			{
				SpeakCommentary();
			}
			//LastSpokenTime = Level.TimeSeconds;
		}
	}	
}

defaultproperties
{
	DrawType=DT_None
	EngagePlayerDist=185.0f
	DisengagePlayerDist=200.0f
	CommentaryInterval=3.0f
	MaxGoodbyes=2
	bHidden=true

	bSpokenLowAmmo=false
}
