class gbxPawnList extends IgbxPawnList
	native
	notplaceable
	dependson(gbxPawn);



//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var gbxPawnList		MyInstance;		// Singleton instance.
var Array<gbxPawn>	Germans;
var Array<gbxPawn>	Americans;
var Array<gbxPawn>	AllPawns;
var class<gbxPawn>	GermanClass, AmericanClass;

const SPAWN_CHARACTER_DELAY	=	0.1f;
var float			m_flNextSpawnTime;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	GermanClass   = class<gbxPawn>( DynamicLoadObject( "gbxCharacters.InfantryGermany", class'Class' ) );
	AmericanClass = class<gbxPawn>( DynamicLoadObject( "gbxCharacters.InfantryUSA", class'Class' ) );
}

function bool CanSpawnNow()
{
	if (m_flNextSpawnTime > Level.TimeSeconds)
		return false;
	return true;
}

function float GetRespawnDelay()
{
	return (m_flNextSpawnTime - Level.TimeSeconds);
}

function IncrementRespawnDelay()
{
	if (m_flNextSpawnTime < Level.TimeSeconds)
		m_flNextSpawnTime = Level.TimeSeconds + SPAWN_CHARACTER_DELAY;
	else
		m_flNextSpawnTime = m_flNextSpawnTime + SPAWN_CHARACTER_DELAY;
}

function Pawn GetRespawnPawn( class<Pawn> pawnType )
{
	local	gbxPawn	aPawn;
	local	bool	bReturn;

	bReturn = false;
	if (pawnType.IsA('InfantryUSA'))
	{
		bReturn = GetRespawnAmerican( aPawn );
	}
	else if (pawnType.IsA('InfantryGermany'))
	{
		bReturn = GetRespawnGerman( aPawn );
	}
	
	if (bReturn)
	{
		return aPawn;
	}
	
	return None;
}

function Pawn GetGermanSpawn()
{
	local	gbxPawn	aPawn;
	local	bool	bReturn;
	
	bReturn = GetRespawnGerman( aPawn );
	if (bReturn)
	{
		return aPawn;
	}
	
	return None;
}

function Pawn GetAmericanSpawn()
{
	local	gbxPawn	aPawn;
	local	bool	bReturn;
	
	bReturn = GetRespawnAmerican( aPawn );
	if (bReturn)
	{
		return aPawn;
	}
	
	return None;
}

//---------------------------------------------------------
// NotRegistered
//---------------------------------------------------------
function bool IsRegistered( gbxPawn gbxP, Array<gbxPawn> theArray )
{
	local int x;
	for( x=0; x < theArray.Length; ++x)
		if ( theArray[x] == gbxP )
			return true;

	return false;
}

function execDumpPawnLists()
{
	local	int	i;
	
	for( i = 0; i < Germans.Length; i++ )
	{
		if ((Germans[ i ].Health > 0) && (Germans[ i ].bHidden == false))
			log("GermanPawnInList - "$Germans[ i ]$"- "$Germans[ i ].tag$" - "$Germans.Length);
	}

	for( i = 0; i < Americans.Length; i++ )
	{
		if ((Americans[ i ].Health > 0) && (Americans[ i ].bHidden == false))
			log("AmericanPawnInList - "$Germans[ i ]$"- "$Americans[ i ].tag$" - "$Americans.Length);
	}
}

function DumpGermanPawnList()
{
	local	int	i, count;
	
	count = 0;
	for( i = 0; i < Germans.Length; i++ )
	{
		if ((Germans[ i ].Health > 0) && (Germans[ i ].bDeleteMe != true))
		{
			log(Germans[ i ]$".DumpGermanPawnList() - "$Germans[ i ].tag$" - "$Germans[ i ].bHidden);
			count++;
		}
	}
	log(self$".DumpGermanPawnList() - "$count$" - "$Germans.Length);
}

function DumpAmericanPawnList()
{
	local	int	i, count;
	
	for( i = 0; i < Americans.Length; i++ )
	{
		if ((Americans[ i ].Health > 0) && (Americans[ i ].bDeleteMe != true))
		{
			log(Americans[ i ]$".DumpAmericanPawnList() - "$Americans[ i ].tag$" - "$Americans[ i ].bHidden);
			count++;
		}
	}
	log(self$".DumpAmericanPawnList() - "$count$" - "$Americans.Length);
}

//---------------------------------------------------------
// RegisterGbxPawn
//---------------------------------------------------------
function RegisterGbxPawn( gbxPawn gbxP )
{
	if ( gbxP.IsA( 'InfantryGermany' ) )
	{
//		DumpGermanPawnList();
		if ( !IsRegistered( gbxP, Germans ) )
		{
			Germans[ Germans.Length ] = gbxP;			// Implicitly lengthens array by 1.
		}
	}
	else if ( gbxP.IsA( 'InfantryUSA' ) )
	{
//		DumpAmericanPawnList();
		if ( !IsRegistered( gbxP, Americans ) )
		{
			//log("NAJ**** RegisterGbxPawn(): Added "$gbxP.Name, 'naj');
			Americans[ Americans.Length ] = gbxP;		// Implicitly lengthens array by 1.
		}
	}

	AllPawns[ AllPawns.Length ] = gbxP;			// Implicitly lengthens array by 1.
}

//---------------------------------------------------------
// RegisterGbxPawnByTeam
//---------------------------------------------------------
function RegisterGbxPawnByTeam( gbxPawn gbxP, int team)
{
	local ETeamIdentifier eTeam;

	// Thanks alot UnrealScript
	eTeam = ETeamIdentifier(team);

	if (eTeam == TEAM_US)
	{
//		DumpAmericanPawnList();
		if ( !IsRegistered( gbxP, Americans ) )
		{
			Americans[ Americans.Length ] = gbxP;		// Implicitly lengthens array by 1.
		}
	}
	else
	{
		if (eTeam == TEAM_German)
		{
//			DumpGermanPawnList();
			if ( !IsRegistered( gbxP, Germans ) )
			{
				Germans[ Germans.Length ] = gbxP;			// Implicitly lengthens array by 1.
			}
		}
	}

	AllPawns[ AllPawns.Length ] = gbxP;			// Implicitly lengthens array by 1.
}

//---------------------------------------------------------
// UnRegisterGbxPawn
//---------------------------------------------------------
function UnRegisterGbxPawn( gbxPawn gbxP )
{
	local int index;

	if ( gbxP.IsA( 'InfantryGermany' ) )
	{
		for( index = 0; index < Germans.Length; ++index )
		{
			if ( Germans[index] == gbxP )
			{
				Germans.Remove( index, 1 );
				break;
			}
		}
	}
	else if( gbxP.IsA( 'InfantryUSA' ) )
	{
		for( index = 0; index < Americans.Length; ++index )
		{
			if ( Americans[index] == gbxP )
			{
				//log("NAJ**** Removing American "$gbxP.Name, 'naj');
				Americans.Remove( index, 1 );
				break;
			}
		}
	}
	else
	{
		// Otherwise do nothing; don't allow unregister from AllPawns unless gbxP belongs to one of the two classes.
		return;
	}

	// Remove the gbxP from AllPawns
	for( index = 0; index < AllPawns.Length; ++index )
	{
		if ( AllPawns[index] == gbxP )
		{
			AllPawns.Remove( index, 1 );
			return;
		}
	}
}

//---------------------------------------------------------
// Reset
//---------------------------------------------------------
function Reset()
{
	//log("NAJ**** Reset() called.", 'naj');

	if ( AllPawns.Length > 0 )
	{
		Americans.Remove( 0, Americans.Length );
		Germans.Remove( 0, Germans.Length );
		AllPawns.Remove( 0, AllPawns.Length );
	}
}

native function int GetGbxPawn( class<gbxPawn> WGClass, int index, out gbxPawn gbxP );
native function int GetGbxPawnByTeam( int team, int index, out gbxPawn gbxP );
native function int GetGerman( int index, out gbxPawn gbxP );
native function int GetAmerican( int index, out gbxPawn gbxP );
//native function int GetEither( int index, out gbxPawn gbxP );
native function bool GetRespawnGerman( out gbxPawn gbxP );
native function bool GetRespawnAmerican( out gbxPawn gbxP );

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bHidden=true
	
	m_flNextSpawnTime=0.0
	RemoteRole=ROLE_None
	bKeepOnClient=true
}
