class gbx_LiveGamerScreen extends gbx_MenuLayoutScreen
	dependson(gbx_LiveGamerList)
	Abstract;


var Automated GUILabel			lblInfo;
var automated array<moLabel>	MyGamerInfo;

var gbx_LiveGamerList.Gamer		CurrentGamer;

var localized string			StringInfoHeader;
var localized array<string>		StringGamerInfoCaptions;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	MyGamerInfo[0].MyLabel2.bForceCaps = true;
	MyGamerInfo[1].MyLabel2.bForceCaps = true;
	MyGamerInfo[0].SetCaption(StringGamerInfoCaptions[0]);
	LayoutControlArray(MyGamerInfo, 0.215, 0.005, LA_Left_Top);

	lblInfo.SetCaption(StringInfoHeader);
}

function SetUp(out gbx_LiveGamerList.Gamer G)
{
	CurrentGamer = G;

	MyGamerInfo[0].SetText(G.Gamertag);
}

function bool ScreenOnDrawPre(Canvas C)
{
	C.DrawColor = Controller.BackgroundBoxColor;

	if (MyGamerInfo[0].bVisible)
		MyGamerInfo[0].DrawComponentBackground(C, 2.0, 2.0);

	return Super.ScreenOnDrawPre(C);
}

function OpenConfirmDialog(string prompt, string cmd, string failure, optional bool bAcceptToList, optional string strErrorCode)
{
	local gbx_LiveGamerConfirm dlg;

	Controller.OpenMenu("GUI.gbx_LiveGamerConfirm");

	dlg = gbx_LiveGamerConfirm(Controller.ActivePage);
	if (dlg == None)
	{
		GUILog("##### OpenConfirmDialog failed to open the confirm dialog #####");
		return;
	}

	dlg.bAcceptToList = bAcceptToList;
	dlg.CurrentGamer = CurrentGamer;
	dlg.FailedErrorCode = strErrorCode;
	dlg.SetUp(prompt, cmd, failure);
}

function OpenFeedbackDialog(string FeedbackScreen)
{
	local gbx_LiveFeedbackScreen dlg;

	Controller.OpenMenu(FeedbackScreen);

	dlg = gbx_LiveFeedbackScreen(Controller.ActivePage);
	if (dlg == None)
	{
		GUILog("##### OpenFeedback failed to open the feedback dialog #####");
		return;
	}

	dlg.PagePlayerIndex = PagePlayerIndex;
	dlg.SetUp(CurrentGamer);
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveGamerConfirm");
}

defaultproperties
{
	PagePlayerIndex=-3

	Begin Object Class=GUILabel Name=clblInfo
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bMultiLine=false
		bNeverFocus=true
		WinWidth=0.700000
		WinHeight=0.050000
		WinLeft=0.150000
		WinTop=0.160000
		TabOrder=0
	End Object
	lblInfo=clblInfo

	Begin Object Class=moLabel Name=cGamerInfo
		CompStyle="MenuOptionLabel"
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
	MyGamerInfo(0)=cGamerInfo

//	StringInfoHeader="Feedback For :"
	StringGamerInfoCaptions(0)="Gamertag :"

	bRequireLink=true
	bRequireLive=true
	PlayerStatusDisplayStyle=CD_Signin
}
