class PathExclusionTracker extends Actor;



var array<ActorLite>	TheList;
var array<FLOAT>		TimeStamps;
var float				ShelfLife;

//---------------------------------------------------------
//	PostBeginPlay
//---------------------------------------------------------
function PostBeginPlay()
{
	SetTimer( 1.0, true );
}

//---------------------------------------------------------
//	AddToList
//---------------------------------------------------------
function AddToList( ActorLite NewPoint )
{
	local int x;

	if ( NewPoint == None )
		return;

	// TBD: Iterate over list, check that there is not a dupe.
	for( x=0; x < TheList.Length; ++x)
	{
		if ( TheList[x] == NewPoint )
			return;
	}

	// Ensure that there are no more than 2 items in the list at any one time. 
	//if ( TheList.Length >= 2 )
		//Deque();

	TheList[ TheList.Length ] = NewPoint;
	TimeStamps[ TimeStamps.Length ] = Level.TimeSeconds;
}

//---------------------------------------------------------
//	GetList
//---------------------------------------------------------
function GetList( out array<ActorLite> OutList )
{
	local int x;

	OutList.Length = TheList.Length;

	for(x=0; x<TheList.Length; ++x)
	{
		OutList[x] = TheList[x];
	}
}

//---------------------------------------------------------
//	ClearList
//---------------------------------------------------------
function ClearList()
{
	if ( TheList.Length > 0 )
	{
		TheList.Remove( 0, TheList.Length );
		TimeStamps.Remove( 0, TimeStamps.Length );
	}
}

//---------------------------------------------------------
//	Timer
//---------------------------------------------------------
function Timer()
{
	local int x;

	// Once per seconds, check for stale records.
	for( x=0; x < TheList.Length; ++x) 
	{
		if ( Level.TimeSeconds > ( TimeStamps[ x ] + ShelfLife ) )
		Deque();
		else
			return;
	}
}

//---------------------------------------------------------
//	Deque
//---------------------------------------------------------
function Deque()
{
	TheList.Remove( 0, 1 );
	TimeStamps.Remove( 0, 1 );
}

//---------------------------------------------------------
//	RemoveFromList
//---------------------------------------------------------
function RemoveFromList( ActorLite PointToRemove )
{
	local int x;

	if ( PointToRemove == None )
		return;

	for( x=0; x < TheList.Length; ++x) 
	{
		if ( TheList[x] == PointToRemove )
		{
			TheList.Remove( x, 1 );
			TimeStamps.Remove( x, 1 );
			return;
		}
	}
}

//---------------------------------------------------------
//	PrintList
//---------------------------------------------------------
function String PrintList()
{
	local int x;
	local String ListContents;

	ListContents = "";

	for( x = 0; x < TheList.Length; ++x )
	{
		ListContents = ListContents$GetItemName( String( TheList[x] ) );
		if ( x < TheList.Length )
			ListContents = ListContents$" ; ";
	}

	return ListContents;
}

defaultproperties
{
	bHidden=true
	ShelfLife=30.0

	RemoteRole=ROLE_None
}
