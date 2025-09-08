class gbx_UbiPatchScreen extends gbx_MenuLayoutScreen;

var automated GUILabel			lblProgressBack;
var automated GUILabel			lblCaption;

var localized string			PatchCheck;
var localized string			PatchDownload;

var float						mTotalBytes;
var float						mTotalRecvdBytes;
var float						mFileBytes;
var float						mFileRecvdBytes;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
	class'GameService.GameService'.static.StartPatchService();
	class'GameService.GameService'.static.ApplyPatch(true);
	
	OnBButtonEvent = OnBButton;
	OnClose = InternalOnClose;

	GotoState('Init');
}

function OnBButton()
{
	class'GameService.GameService'.static.AbortPatchUpdate();
	GoToLoginScreen();
}

function InternalOnClose(optional Bool bCancelled)
{
	class'GameService.GameService'.static.EndPatchService();
}

function DrawProgressBar(Canvas C, float fraction)
{
	local float L, T, R;

	// background
	C.DrawColor = Controller.BackgroundBoxColor;
	lblProgressBack.DrawComponentBackground(C);

	// empty channel
	L = lblProgressBack.HorizontalOffset(0.05);
	R = lblProgressBack.HorizontalOffset(0.95);
	T = lblProgressBack.VerticalOffset(0.5);
	C.SetDrawColor(0, 0, 0, 255);
	DrawBackground(C, L, T, R-L, 0, 0.0, 3.0);

	// the bar
	if (fraction > 0.0)
	{
		R = lblProgressBack.HorizontalOffset(0.05 + 0.9 * fraction);

		C.DrawColor = Controller.RedLineColor;
		DrawBackground(C, L, T, R-L, 0, 0.0, 3.0);
	}
}

function GoToLoginScreen()
{
	Controller.ReplaceMenu("GUI.gbx_UbiLoginAccount", LParam1);
}

state Init
{
	function BeginState()
    {
		SetTimer(2.00, true);
		SetupBButton(BCaption);
		lblCaption.SetCaption(PatchCheck);
		lblProgressBack.Hide();
		
		OnComponentChanged(0,self);
	}

	function Timer()
	{
		SetTimer(0.25, true);
		if 	( !class'GameService.GameService'.static.PatchUpdateIsFinished(mTotalBytes,
																mTotalRecvdBytes,
																mFileBytes,
																mFileRecvdBytes) )
		{
			if (mTotalRecvdBytes>0 && mTotalBytes>0)
			{
				GotoState('Download');
			}
		}
		else
		{
			GoToLoginScreen();
		}
	}
	
	function EndState()
    {
		KillTimer();
    }
}

state Download
{
	function BeginState()
    {
		SetTimer(0.25, true);
		lblCaption.SetCaption(PatchDownload);
		lblProgressBack.Show();
	}

	function Timer()
	{
		if 	( class'GameService.GameService'.static.PatchUpdateIsFinished(mTotalBytes,
																mTotalRecvdBytes,
																mFileBytes,
																mFileRecvdBytes) )
		{
			GoToLoginScreen();
		}
	}
	
	function EndState()
    {
		KillTimer();
    }
    
    function bool ScreenOnDraw(Canvas C)
	{
		if (mTotalBytes>=0)
		{
			DrawProgressBar(C, mTotalRecvdBytes/mTotalBytes);
		}
		else
		{
			DrawProgressBar(C, 0.5);
		}
		return Super.ScreenOnDraw(C);
	}

}

defaultproperties
{
	mTotalBytes = 0
	mTotalRecvdBytes = 0
	mFileBytes = 0
	mFileRecvdBytes = 0

	PatchCheck = "Checking if a patch is available..."
	PatchDownload = "Downloading the patch..."

	// caption
	Begin Object Class=GUILabel Name=clblCaption
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bTransparent=true
		WinWidth=0.700000
		WinHeight=0.050000
		WinLeft=0.15000
		WinTop=0.3400000
	End Object
	lblCaption=clblCaption
	
	BCaption="Skip"
	
	
	// simple, empty label to contain the progress bar thingy
	Begin Object Class=GUILabel Name=clblProgressBack
		StyleName="MenuOptionLabel"
		TextAlign=TXTA_Left
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bTransparent=true
		WinWidth=0.700000
		WinHeight=0.050000
		WinLeft=0.15000
		WinTop=0.3900000
	End Object
	lblProgressBack=clblProgressBack

	bShowProfileLabels=false
}
