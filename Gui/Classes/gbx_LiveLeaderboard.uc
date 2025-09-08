class gbx_LiveLeaderboard extends gbx_ScreenLRWB;

const RANK_ROW_COUNT = 10;

struct RankInfo
{
	var int Rank;
	var string Name;
	var int Games;
	var int Wins;
	var int Losses;
	var int ELORating;
	var int XBLRating;
	var bool SPCompleted;
	var bool LocalPlayer;
};

var automated GUILabel					lblMode;
var automated GUILabel					lblMission;

var Automated GUIMultiColumnListBox	Gamer;
var gbx_LeaderBoardMultiColumnList		GamerList;


var int LeaderBoardID;
var() string MapName;

//#if XLIVE_STATS_WEEKLY, change 2 -> 3
var() localized String LeaderBoardDurations[2];

var() int LeaderBoardDurationIndex;

var() int LeaderBoardPivot;
var int DesiredLeaderBoardPivot;
var int OldPivot;
var() bool AtTop;
var() bool AtBottom;
var() bool NoResults;
var() string LocalGamer;

var automated gbx_LiveLeaderboardProgress ProgressMessage;

var float RequestTime; //make sure we throttle to one request per second
var bool ProcessedResults; //have we processed the results sent to us, yet?
var bool ValidResults; //did we receive valid results? or an empty leaderboard?

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	InitExecution();

	OnAButtonEvent = OnSelectGamer;
	OnBButtonEvent = OnBack;
//	OnXButtonEvent = OnShowFriends;
	OnYButtonEvent = OnChooseTimeframe;
	OnLButtonEvent = OnPageUp;
	OnRButtonEvent = OnPageDown;
	OnBlButtonEvent = OnJumpToMe;
	OnWhButtonEvent = OnJumpToTop;
	OnClose = InternalOnClose;
	GamerList = gbx_LeaderBoardMultiColumnList(Gamer.List);

	LocalGamer = ConsoleCommand("XLIVE GET_GAMER_TAG" @PagePlayerIndex);
}

event HandleParameters(string Param1, string Param2)
{
	local int MapIndex;
	Super.HandleParameters(Param1, Param2);
	LeaderBoardID = int(Param1);
	MapIndex = int(Param2);
	if( MapIndex == 0 )
		MapName = class'gbx_LeaderboardMapSelectMultiColumnList'.default.StringOverallRanking;
	else
		MapName = class'Gameplay.gbxMPMissionList'.Static.GetMissionName(MapIndex-1, true);
	
	UpdateTimeframe();

	LiveInitComponent();
}

function InternalOnClose(optional Bool bCancelled);

function ResetFocus()
{
	if( ProgressMessage.bVisible )
		SetFocus( ProgressMessage );
	else
		FocusFirst(None);
}

function OnBack()
{
	if( IsInState('AwaitingQuery') )
		ConsoleCommand("XLIVE STAT_CANCEL");
	BaseOnBButton();
}

function Clear()
{
	GamerList.Clear();
}

function OnSelectGamer()
{
	if(GamerList.Index < GamerList.PlayerList.Length)
	{
		Controller.PlayClickSound(EClickSound.CS_Click);

		Controller.OpenMenu("GUI.gbx_LiveLeaderboardPlayer", GamerList.PlayerList[GamerList.Index].Name);
	}
}

function UpdateTimeframe()
{
	lblMode.SetCaption(LeaderBoardDurations[LeaderBoardDurationIndex]);
	lblMission.SetCaption(MapName);

	SetupYButton(YCaption$LeaderBoardDurations[(LeaderBoardDurationIndex+1)%ArrayCount(LeaderBoardDurations)],YHint);
}

function OnChooseTimeframe()
{
	Controller.PlayClickSound(EClickSound.CS_Click);

	LeaderBoardPivot = 0;
	LeaderBoardDurationIndex = (LeaderBoardDurationIndex+1) % ArrayCount(LeaderBoardDurations);

	UpdateTimeframe();
	
	QueryPivot( 0 );
}

function OnPageUp()
{
	Controller.PlayClickSound(EClickSound.CS_Change);

	if( !AtTop )
	{
		QueryPivot( Max(LeaderBoardPivot - RANK_ROW_COUNT, 1) );
	}
}

function OnPageDown()
{
	Controller.PlayClickSound(EClickSound.CS_Change);

	if ( !AtBottom )
	{
		QueryPivot( LeaderBoardPivot + RANK_ROW_COUNT );
	}
}

function OnJumpToTop()
{
	Controller.PlayClickSound(EClickSound.CS_Change);

	if( !AtTop || NoResults )
	{
		QueryPivot( 1 );
	}
}

function OnJumpToMe()
{	
	Controller.PlayClickSound(EClickSound.CS_Change);

	QueryPivot( 0 );
}


function LiveInitComponent()
{
	LeaderBoardDurationIndex = 0;
	LeaderBoardPivot = 0;

	UpdateTimeframe();
	QueryPivot(0);
}

simulated function GetResults()
{
	local int i;
	local string Results;
	local int CurGamerIndex;
	local int NumResults;
	local RankInfo rank;
	
	UpdateTimeframe();

	Results = ConsoleCommand("XLIVE STAT_LEADERBOARD_RESULTS");
	
	NoResults = (Results == "");

	// If there are no results, there are a couple of scenarios
	if( NoResults )
	{
		// And of course, no results implies the bottom of the list
		// In the case of a "backed up" result set, we still want this set 
		// so they can't scroll down any further
		if( LeaderboardPivot > 0 )
			AtBottom = true;

		// If we are trying to view the top 10 and there are no results
		if( LeaderBoardPivot == 1 )
		{
			// Then we are at the top of the list
			AtTop = true;
		}
		else
		{
			// Otherwise, we tried to scroll down too far
			// So "back up" our LeaderBoardPivot to the previous screen
			DesiredLeaderBoardPivot = OldPivot;
		}
		
		// Don't do any further processing
		return;
	}

	i = 0;
	CurGamerIndex = -1;
	NumResults = 0;
	AtTop = false;
	AtBottom = false;

	GamerList.Clear();
	
	while( Len(Results)>1 )
	{
		rank.Name = ParseToken(Results);
		rank.Games = int(ParseToken(Results));
		rank.Wins = int(ParseToken(Results));
		rank.Losses = rank.Games - rank.Wins;
		rank.ELORating = int(ParseToken(Results));
		rank.XBLRating = int(ParseToken(Results));
		rank.SPCompleted = bool(int(ParseToken(Results)));
		rank.Rank = int(ParseToken(Results));
		rank.LocalPlayer = (rank.Name == LocalGamer);

		GamerList.AddPlayer(rank);

		if( rank.Rank == 1 )
		{
			AtTop = true;
		}

		if( LeaderBoardPivot == 0 && rank.Name == LocalGamer )
		{
			CurGamerIndex = i;

			LeaderBoardPivot = GamerList.PlayerList[0].Rank;
			DesiredLeaderBoardPivot = LeaderBoardPivot;
			// don't set the pivot to the player, because then pagedown jumps to pivot+RANK_ROW_COUNT, possibly skipping some
			// LeaderBoardPivot = rank.Rank;
		}
		
		i++;
	}

	NumResults = i;

	if( NumResults>0 && NumResults != RANK_ROW_COUNT )
	{
		AtBottom = true;
	}

	if( CurGamerIndex == -1 )
		CurGamerIndex = Clamp((NumResults / 2)-1, 0, RANK_ROW_COUNT);

	SetListPosition(CurGamerIndex);
}

simulated function SetListPosition( int NewPosition )
{
	GamerList.SetIndex(NewPosition);
}

function QueryPivot(int NewPivot)
{
	local string s;
	local string interval;
	local int PassedPivot;
	
	OldPivot = LeaderBoardPivot;
	LeaderBoardPivot = NewPivot;
	DesiredLeaderBoardPivot = LeaderBoardPivot;

	switch( LeaderBoardDurationIndex )
	{
	case 0:
		interval = "TOTAL";
		break;
	case 1:
		interval = "MONTH";
		break;
	case 2:
		interval = "WEEK";
		break;
	}

	// request at the pivot passed in
	PassedPivot = LeaderBoardPivot;
	// if we weren't passed a pivot:
	//   we want to center around the GamerTag for the current controller
	if( PassedPivot == 0 )
		PassedPivot = -PagePlayerIndex;
	
	s = ConsoleCommand("XLIVE STAT_GET_LEADERBOARD"@LeaderBoardID@interval@string(PassedPivot));
	if( s == "SUCCESS" )
	{
		GotoState('AwaitingQuery');
	}
	else
	{
		// show error
		ShowStatsError();
	}
}

function ShowStatsError()
{
	log("STAT ERROR!");
	//TODO
}

function ShowStatsProgress( bool bShow )
{
	ProgressMessage.SetVisibility(bShow);
	if( bShow )
		SetFocus( ProgressMessage );
	else
		SetFocus( Gamer );
}

state AwaitingQuery
{
	simulated function BeginState()
	{
		RequestTime = Controller.ViewportOwner.Actor.Level.TimeSeconds;
		bDeferControllerLoss = true;
		ProcessedResults = false;
		SetTimer( 0.1, true );
		ShowStatsProgress( true );
	}
	
	simulated function EndState()
	{
		SetTimer( 0, false );
		ShowStatsProgress( false );
		bDeferControllerLoss = false;
	}

	simulated function Timer()
	{
		local String s;
		// If we've already processed results
		if( ProcessedResults )
		{
			// Wait for the timer to elapse
			if(Controller.ViewportOwner.Actor.Level.TimeSeconds > RequestTime + 1.2)
			{
				// If the timer's elapsed, leave this state
				GotoState('');
				
				// If we have a blank leaderboard (player isn't on leaderboard)
				// and if we weren't already trying to load the top of the list...
				if( NoResults )
				{
					if( LeaderBoardPivot == 0 )
						// Force a jump to the top of the list
						OnJumpToTop();
					else if( DesiredLeaderBoardPivot != LeaderBoardPivot )
						// requery at old pivot, to re-setup player list
						// so that we can drill down into a player correctly
						QueryPivot( DesiredLeaderBoardPivot );
				}
					
			}
			// Waiting on timeout, so don't process GetResults() data
			return;
		}

		s = ConsoleCommand("XLIVE STAT_GET_STATE");
		if( s == "READING_LEADERBOARD" )
			return;
		else if ( s == "DONE" )
		{
			// Grab the data
			GetResults();
			// And set the flag for Timer()
			ProcessedResults = true;
		}
		else if ( s == "ERROR" || s == "BAD_STATE" )
		{
			ShowStatsError();
		}
	}

	function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		switch(iCode)
		{
			case XC_PadUp:
			case XC_PadDown:
			case XC_PadLeft:
			case XC_PadRight:
				return true;
		}

		return Super.SAB_OnXControllerEvent(Id, iCode);
	}

	function InternalOnClose(optional Bool bCancelled)
	{
		ConsoleCommand("XLIVE STAT_CANCEL");
	}

    simulated function OnSelectGamer(){}
    simulated function OnShowFriends(){}
    simulated function OnChooseTimeframe(){}
    simulated function OnPageUp(){}
    simulated function OnPageDown(){}
    simulated function OnJumpToMe(){}
    simulated function QueryPivot(int NewPivot){}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveLeaderboardPlayer");
}

defaultproperties
{
	ScreenTitle="Leaderboard"
	PlayerStatusDisplayStyle=CD_Signin
	bRequireLive=true
	PagePlayerIndex=-2

	Begin Object class=GUIMultiColumnListBox Name=cGamer
		WinWidth=0.9
		WinHeight=0.49
		WinLeft=0.05
		WinTop=0.205
		bVisibleWhenEmpty=true
		DefaultListClass="GUI.gbx_LeaderboardMultiColumnList"
	End Object
	Gamer=cGamer

	
	Begin Object Class=gbx_LiveLeaderboardProgress Name=cProgress
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.400000
		WinHeight=0.20000
		WinLeft=0.300000
		WinTop=0.400000
	End Object
	ProgressMessage=cProgress
	
	Begin Object Class=GUILabel Name=clblLBMode
		StyleName="MenuOptionCaption"
		TextAlign=TXTA_Left
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		WinWidth=0.45
		WinHeight=0.050000
		WinLeft=0.0500
		WinTop=0.15500000
	End Object
	lblMode=clblLBMode

	Begin Object Class=GUILabel Name=clblLBMission
		StyleName="MenuOptionCaption"
		TextAlign=TXTA_Right
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		WinWidth=0.45
		WinHeight=0.050000
		WinLeft=0.500
		WinTop=0.15500000
	End Object
	lblMission=clblLBMission

	ACaption="View Player"
//	XCaption="Show Friends"
	YCaption="Show " //changes with use
	LCaption="Page Up"
	RCaption="Page Down"
	WhCaption="Top Ten"
	BlCaption="My Ranking"

	LeaderBoardDurations(0)="All Time"
	LeaderBoardDurations(1)="Monthly"
//#if XLIVE_STATS_WEEKLY, uncomment below
//	LeaderBoardDurations(2)="Weekly"

}
