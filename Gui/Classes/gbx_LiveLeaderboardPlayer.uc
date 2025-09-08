class gbx_LiveLeaderboardPlayer extends gbx_MenuLayoutScreen;

var string GamerTag;

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	GamerTag = Param1;
	GetResults();
}

simulated function GetResults()
{
	local int Games, Wins;
	local string Percent;
	local int DotLoc;
	local int i;
	local string Temp;
	
	local string Results;

	Results = ConsoleCommand("XLIVE STAT_GAMER_LEADERBOARD_DETAILS \""$GamerTag$"\"");
	Log("Player Detail Results: "$Results,'Stats');

	moLabel(MyComponents[i]).SetText(ParseToken(Results));
	i++;
	Games = int(ParseToken(Results));
	Wins = int(ParseToken(Results));
	moLabel(MyComponents[i]).SetText(String(Games));
	i++;
	moLabel(MyComponents[i]).SetText(String(Wins));
	i++;
	moLabel(MyComponents[i]).SetText(String(Games-Wins));
	i++;

	if (Games == 0)
		Percent = "0.0";
	else
		Percent = string(100.0*Wins/Games);

	DotLoc = InStr(Percent,".");
	moLabel(MyComponents[i]).SetText( Left(Percent,DotLoc+2)$"%" );
	i++;

	ParseToken(Results); //elo rating
	moLabel(MyComponents[i]).SetText(ParseToken(Results));
	i++;
	Temp = ParseToken(Results);
	log("Just parsed sp completed, and got "$Temp@int(Temp)@(int(Temp)!=0));
	if( int(Temp) != 0 )
		moLabel(MyComponents[i]).SetText(class'gbx_ScreenABXY'.default.StringYes);
	else
		moLabel(MyComponents[i]).SetText(class'gbx_ScreenABXY'.default.StringNo);
	i++;
	moLabel(MyComponents[i]).SetText(ParseToken(Results));
	i++;

	MyComponents[6].Hide();
	DoComponentLayout();
}

function bool ScreenOnDrawPre(Canvas C)
{
	local int i;

	C.DrawColor = Controller.BackgroundBoxColor;

	for (i=0; i<MyComponents.Length; i++)
	{
		if (MyComponents[i].bVisible)
			MyComponents[i].DrawComponentBackground(C, 2.0, 2.0);
	}

	return Super.ScreenOnDrawPre(C);
}

defaultproperties
{
	ScreenTitle="Player Statistics"
	PagePlayerIndex=-2
	PlayerStatusDisplayStyle=CD_Signin
	bRequireLive=true

	LayoutSpacing=0.005
	LayoutPivotStyle=LA_Center

	Begin Object Class=moLabel Name=cLBPlayerInfo
		CompStyle="MenuOptionCaption"
		LabelStyle="MenuOptionLabel"
		CompTextAlign=TXTA_Left
		LabelJustification=TXTA_Right
		CaptionWidth=0.495
		ComponentWidth=0.5
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
		bNeverFocus=true
		bAcceptsInput=false
		bFocusOnWatch=false
	End Object

	MyComponents(0)=cLBPlayerInfo
	MyComponents(1)=cLBPlayerInfo
	MyComponents(2)=cLBPlayerInfo
	MyComponents(3)=cLBPlayerInfo
	MyComponents(4)=cLBPlayerInfo
	MyComponents(5)=cLBPlayerInfo
	MyComponents(6)=cLBPlayerInfo
	MyComponents(7)=cLBPlayerInfo

	MyCaptions(0)="Name: "
	MyCaptions(1)="Games: "
	MyCaptions(2)="Wins: "
	MyCaptions(3)="Losses: "
	MyCaptions(4)="Win Percentage: "
	MyCaptions(5)="Rating: "
	MyCaptions(6)="Singleplayer Completed: "
	MyCaptions(7)="Ranking: "
}
