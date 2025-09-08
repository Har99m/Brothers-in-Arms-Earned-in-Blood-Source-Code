class gbx_ScreenExtendedWork extends gbx_ScreenABXY;

// param1 : ["prompt string"] ["Screen Title"] [PromptWhenDone]
// param2 : [continue menu class]

var() Automated GUILabel		lblTextPrompt;
var localized string			StringAutoTextPrompt;		// automatically filled into lblTextPrompt
var float						MinDisplayTime;				// minimum time to display this dialog
var float						StartTime;
var bool						bPromptWhenDone;			// when work is done, A=Continue prompt shows
var bool						bFinished;
var bool						bStarted;					// wait until we've drawn once before starting
var EComponentPulseStyle		LabelPulseStyle;

Delegate bool DoWork();	// return true if the work is done

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnContinue;

	lblTextPrompt.SetCaption(StringAutoTextPrompt);

	bFinished = false;
	StartTime = PlayerOwner().Level.UniversalTimeSeconds;

	lblTextPrompt.PulseStyle = LabelPulseStyle;
}

function OnContinue()
{
	if (LParam2 != "")
	{
		Controller.ReplaceMenu(LParam2);
	}
	else
	{
		if (bPromptWhenDone)
			BaseOnAButton();
		else
			Controller.CloseMenu(false);
	}
}

function bool ScreenOnDraw(Canvas C)
{
	Super.ScreenOnDraw(C);

	if (!bStarted)
	{
		bStarted = true;
		SetTimer(0.2, true);
	}

	return false;
}

function Timer()
{
	if (bFinished)
	{
		if (bPromptWhenDone)
		{
			SetupAButton(StringContinue);
			KillTimer();
		}
		else if (PlayerOwner().Level.UniversalTimeSeconds - StartTime > MinDisplayTime)
		{
			OnContinue();
		}
	}
	else
	{
		bFinished = DoWork();
	}
}

event HandleParameters(string Param1, string Param2)
{
	local string s;

	Super.HandleParameters(Param1, Param2);

	if (Param1 != "")
	{
		s = ParseToken( Param1 );
		if (s != "")
			lblTextPrompt.SetCaption(s);

		s = ParseToken( Param1 );
		if (s != "")
			SetCaption(s);

		s = ParseToken( Param1 );
		if (s ~= "PromptWhenDone")
			bPromptWhenDone = true;
	}
}

function bool ShouldShowControllerInfo(int index)
{
	return false;
}

function TestLinkLiveLoss(optional bool bOpened)
{
	if (bPromptWhenDone && bFinished)
		Super.TestLinkLiveLoss(bOpened);
}

defaultproperties
{
    ScreenTitle="Please Wait..."
	BCaption=""

	Background=Texture'WhiteTexture'
	BackgroundColor=(R=13,G=5,B=8,A=235)
	BackgroundRStyle=MSTY_Alpha
	bHideParent=false

	StringAutoTextPrompt=""
	bPromptWhenDone=false
	MinDisplayTime=0
	bShowProfileLabels=false
	bDeferControllerLoss=true
	LabelPulseStyle=CPS_None

	Begin Object Class=GUILabel Name=cTextPrompt
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		bAcceptsInput=false;
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.50000
		WinLeft=0.100000
		WinTop=0.200000
	End Object
	lblTextPrompt=cTextPrompt
	bTopMost=128
}