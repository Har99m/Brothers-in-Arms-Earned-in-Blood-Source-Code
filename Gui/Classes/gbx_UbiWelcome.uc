
class gbx_UbiWelcome extends gbx_MenuLayoutScreen;

var automated GUILabel				lblMOTD, lblESRB;
var string							strMOTDUbi, strMOTDGame;

var localized string				StringMOTDRequestLanguage;
var localized string				StringMOTDRetrieving;
var localized string				StringMOTDlabel;
var localized string				StringESRB;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
	
//###+ lbouchard : LINKLOSS: Check the connection link for Ubi.com Games
    if (!IsSystemLinkGame())
		bRequireLink=true;
//###- 
	
	OnAButtonEvent = OnAButton;
	OnBButtonEvent = OnBButton;
	
	lblESRB.SetCaption(StringESRB);

	GotoState('GetMOTD');
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// find game
			Controller.OpenMenu("GUI.gbx_InternetQuery", LParam1);
			return true;

		case 1:	// create game
			Controller.OpenMenu("GUI.gbx_InternetCreateMatch", LParam1);
			return true;

		case 2:	// Modify account
			Controller.OpenMenu("GUI.gbx_UbiModifyAccount");
			return true;
		
		case 3:	// log out
			class'GameService.GameService'.static.LogOut();
			class'GameService.GameService'.static.DisableClientService();
			Controller.CloseMenu(false);
			return true;
	}

	return false;
}

function Timer();
function OnBButton()
{
	BaseOnBButton();
}

function OnAButton();

function SkipMOTD()
{
    if (!IsInState('Menu'))
        GotoState('Menu');
}

/*
function bool ScreenOnDrawPre(Canvas C)
{
	C.DrawColor = Controller.BackgroundBoxColor;
	lblMOTD.DrawComponentBackground(C, 2.0, 2.0);

	return Super.ScreenOnDrawPre(C);
}
*/
state GetMOTD
{
    function BeginState()
    {
		GUILog("GetMOTD::BeginState");
		MyComponents[0].Hide();
		MyComponents[1].Hide();
		MyComponents[2].Hide();
		MyComponents[3].Hide();
		hBtnA.SetFocus(None);

		SetupAButton();

		lblMOTD.Show();
		lblMOTD.SetCaption(StringMOTDRetrieving);
		lblMOTD.TextAlign = TXTA_Center;

		SetTimer(0.25, true);
		class'GameService.GameService'.static.RequestMOTD(StringMOTDRequestLanguage);
	}
	function EndState()
	{
		GUILog("GetMOTD::EndState");
		KillTimer();
	}

	function Timer()
	{
		local bool result;
		if (class'GameService.GameService'.static.RequestMOTDIsFinished())
		{
			result = class'GameService.GameService'.static.RequestMOTDGetResult(strMOTDUbi, strMOTDGame);
			if (result)
			{
				ReplaceText(strMOTDUbi, Chr(10), "");
				ReplaceText(strMOTDUbi, Chr(13), "|");
				ReplaceText(strMOTDGame, Chr(10),"");
				ReplaceText(strMOTDGame, Chr(13),"|");
			}
			else
			{
				GUILog("Error requesting MOTD");
			}

			GotoState('GotMOTD');
		}
	}

	function OnAButton()
	{
		GotoState('Menu');
	}
	function bool OnComponentActivate(int button, GUIComponent Sender) {return true;}

}

state GotMOTD
{
    function BeginState()
    {
		lblMOTD.SetCaption(StringMOTDlabel $ "|" $ strMOTDUbi $ "||" $ strMOTDGame);
		lblMOTD.TextAlign = TXTA_Left;
		SetTimer(15.0, true);
		SetupAButton(ACaption);
	}

	function EndState()
	{
		KillTimer();
	}

	function Timer()
	{
		GotoState('Menu');
	}
	function OnAButton()
	{
		GotoState('Menu');
	}
	function bool OnComponentActivate(int button, GUIComponent Sender) {return true;}
}

state Menu
{
    function BeginState()
    {
		MyComponents[0].Show();
		MyComponents[1].Show();
		MyComponents[2].Show();
		MyComponents[3].Show();
		
		SetupAButton();

		lblMOTD.Hide();
		MyComponents[0].SetFocus(None);
		if (!class'GameService.GameService'.static.IsOnline())
		{
			class'GameService.GameService'.static.Logout();
			Controller.CloseMenu(false);
		}
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_InternetQuery");
	C.PreloadMenu("GUI.gbx_InternetCreateMatch");
}

defaultproperties
{
	ScreenTitle="Welcome to Ubi.com"

	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton
	MyCaptions(0)="Find Game"
	MyCaptions(1)="Create Game"
	MyCaptions(2)="Modify Account"
	MyCaptions(3)="Log Out"

	Begin Object Class=GUILabel Name=clblMOTD
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Center
		DrawMenuState=1
		WinWidth=0.90
		WinHeight=0.55
		WinLeft=0.05
		WinTop=0.18
		bNeverFocus=true
		bMultiLine=true
		bClientBounded=true
	End Object
	lblMOTD=clblMOTD

	Begin Object Class=GUILabel Name=clblESRB
		StyleName="TextLabel"
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		DrawMenuState=1
		WinWidth=0.90
		WinHeight=0.12
		WinLeft=0.05
		WinTop=0.73
		bNeverFocus=true
		bMultiLine=true
		bClientBounded=true
	End Object
	lblESRB=clblESRB

	ACaption="Continue"

	StringMOTDRequestLanguage="EN"
	StringMOTDRetrieving="Retrieving Message of the Day..."
	StringMOTDlabel="Message of the day : "
	StringESRB="ESRB Notice : Game Experience May Change During Online Play"

	bShowProfileLabels=false
    bShowOnlineIcon=true
}
