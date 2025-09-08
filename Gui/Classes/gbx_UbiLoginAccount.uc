class gbx_UbiLoginAccount extends gbx_UbiLoginScreen;

var localized string				StringErrorLogin;
var localized string				StringStatusLogin;
var	moCheckBox         	            RememberPasswordCheckBox;
var bool                            bRefreshFromOnlineProfileOnOpen;
var float                           fTimer;
var bool                            bLockLogging;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local string						password; // rss: used for testing stuff
    
	Super.InitComponent(MyController, MyOwner);

	EditUserName = moEditBox(MyComponents[0]);
	EditUserName.MyEditBox.MaxWidth = UserNameMaxLen;
	EditUserName.MyEditBox.VerifyInput = VI_UserName;

	EditPassword = moPasswordBox(MyComponents[1]);
	EditPassword.MaskText(true);
	EditPassword.MyEditBox.MaxWidth = PasswordMaxLen;
	//EditPassword.MyEditBox.VerifyInput = VI_Password;

    RememberPasswordCheckBox = moCheckBox(MyComponents[2]);
    
	OnAButtonEvent = OnLogin;
	OnBButtonEvent = OnBack;
	OnYButtonEvent = OnCreateAccount;
	
		
	// rss: get the old password from the old ini (if there is one)
	class'GUI.gbx_GUIProfile'.static.SetPassword("");

	EditUserName.SetText(class'GUI.gbx_GUIProfile'.static.GetLoginName());
    RememberPasswordCheckBox.Checked(class'GUI.gbx_GUIProfile'.static.GetRememberPassword());
    class'GUI.gbx_GUIProfile'.static.GetPassword(password);
	if (class'GUI.gbx_GUIProfile'.static.GetRememberPassword())
		EditPassword.SetText(password);
    
	class'GameService.GameService'.static.EnableClientService();

	GotoState('Init');
}

function OnComponentChanged(int button, GUIComponent Sender)
{
    if (bLockLogging)
    {
		SetupAButton();
		return;
    }
	if (GetUserName() != "" && GetPassword() != "")
	{
		SetupAButton(ACaption);
	}
	else
	{
		SetupAButton();
    }
}

event Opened(GUIComponent Sender)
{
    local string						password;
    
    class'GUI.gbx_GUIProfile'.static.GetPassword(password);

	Super.Opened(Sender);

    if (bRefreshFromOnlineProfileOnOpen)
    {
	    EditUserName.SetText(class'GUI.gbx_GUIProfile'.static.GetLoginName());
        EditPassword.SetText(password);
        bRefreshFromOnlineProfileOnOpen=false;
    }
}

function bool DoLogin()
{
	class'GUI.gbx_GUIProfile'.static.SetRememberPassword(RememberPasswordCheckBox.IsChecked());
	if( class'GUI.gbx_GUIProfile'.static.GetRememberPassword() )
	{
		class'GUI.gbx_GUIProfile'.static.SetLoginName(GetUserName());
		class'GUI.gbx_GUIProfile'.static.SetPassword(GetPassword());
	}
	if ( !class'GameService.GameService'.static.EiBLogin(
		GetUserName(), 
		GetPassword(), 
		class'gbx_UbiCDKey'.static.GetCDKey()) )
	{
	    //log("LAPSUSW1 : GetPassword()=" $ GetPassword() );
		LaunchErrorDialog(Controller, StringErrorLogin, "OK NONE");
		return false;
	}
	
	GotoState('LoggingIn');
	return true;
}

function OnBack()
{
	DoBack();
	BaseOnBButton();
}

function DoBack()
{
}

function OnLogin()
{
	local string err;

	Controller.PlayClickSound(EClickSound.CS_Click);

	if (!IsValidUserName(GetUserName(), err))
	{
	    //log("LAPSUSW2 : GetPassword()=" $ GetPassword() );
		LaunchErrorDialog(Controller, err, "OK NONE");
		return;
	}

	/*
	// Dont check for password consistency on login, just on accound creation and modification.  Bug 11860.
	else if (!IsValidPassword(GetUserName(), GetPassword(), err))
	{
	    //log("LAPSUSW3 : GetPassword()=" $ GetPassword() );
		LaunchErrorDialog(Controller, err, "OK NONE");
		return;
	}
	*/

	if (class'GameService.GameService'.static.NeedCDKey())
	{
	    //log("LAPSUSW4 : GetPassword()=" $ GetPassword() );
		Controller.OpenMenu("GUI.gbx_UbiCDKey");
		GotoState('WaitingCDKey');
	}
	else
	{
		DoLogin();
	}
}

function OnCreateAccount()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	bRefreshFromOnlineProfileOnOpen=true;
    Controller.OpenMenu("GUI.gbx_UbiTermsOfUse");
}

function OnModifyAccount()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	bRefreshFromOnlineProfileOnOpen=true;
	Controller.OpenMenu("GUI.gbx_UbiModifyAccount");
}

function SetReadOnly(bool bReadOnly)
{
	EditUserName.ReadOnly(bReadOnly);
	EditPassword.ReadOnly(bReadOnly);
	EditUserName.EnableControl(!bReadOnly);
	EditPassword.EnableControl(!bReadOnly);
    RememberPasswordCheckBox.EnableControl(!bReadOnly);
}

static function bool IsLoggedIn()
{
	local int error;
	local int errorType;
	return (class'GameService.GameService'.static.LoginIsFinished()==true 
		&& class'GameService.GameService'.static.LoginGetResult(error, errorType) == true);
}

state Init
{
	function BeginState()
    {
		bLockLogging = true;
		SetTimer(1.5, true);
		
		SetReadOnly(false);
		SetupYButton(YCaption);
		SetupBButton(StringBack);

		OnComponentChanged(0,self);
		lblStatusLine.SetCaption("");
	}

	function EndState()
    {
		bLockLogging = false;
		OnComponentChanged(0,None);
		KillTimer();
    }

	function Timer()
	{
		bLockLogging = false;
		OnComponentChanged(0,None);
		KillTimer();
	}
}

state WaitingCDKey
{
	function BeginState()
    {
		SetTimer(0.25, true);
	}

	function EndState()
    {
		KillTimer();
    }

	function Timer()
	{
		if 	( class'gbx_UbiCDKey'.static.IsCDKeyMenuClose() )
		{
			if 	( class'gbx_UbiCDKey'.static.IsCDKeyValidated() )
			{
				if (!DoLogin())
				{
					GotoState('Init');
				}
			}
			else
			{
				GotoState('Init');
			}
		}
	}
}

state LoggingIn
{
	function BeginState()
    {
		SetTimer(0.25, true);

		lblStatusLine.SetCaption(StringStatusLogin);
		SetReadOnly(true);
		SetupAButton();
		SetupYButton();
		
		SetupBButton();
		
		fTimer = PlayerOwner().Level.TimeSeconds + 10;
	}

	function EndState()
    {
		SetupBButton(StringBack);
		KillTimer();
    }

	function Timer()
	{
		local int error;
		local int errorType;
		local bool test;
		local string errorMessage;

		if (fTimer > 0 && fTimer < PlayerOwner().Level.TimeSeconds)
		{
		    fTimer = -1;
    		SetupBButton(StringBack);
		}

		test = class'GameService.GameService'.static.LoginIsFinished();

		if (test)
		{
			test = class'GameService.GameService'.static.LoginGetResult(errorType, error);
			if (test)
			{
				//Loggin successful

                class'GUI.gbx_GUIProfile'.static.SetLoginName(GetUserName());
                class'GUI.gbx_GUIProfile'.static.SetRememberPassword(RememberPasswordCheckBox.IsChecked());
                if(!RememberPasswordCheckBox.IsChecked())
					class'GUI.gbx_GUIProfile'.static.ClearPassword();
				else
					class'GUI.gbx_GUIProfile'.static.SetPassword(GetPassword());

				Controller.ReplaceMenu("GUI.gbx_UbiWelcome", LParam1);
			}
			else
			{
        	    //log("LAPSUSW5 : GetPassword()=" $ GetPassword() );
				KillTimer();
				errorMessage = class'GameService.GameServiceError'.static.GetErrorMessage(errorType, error);
				LaunchErrorDialog(Controller, errorMessage, "OK NONE");
				GotoState('Init');
			}
		}
	}

	function DoBack()
	{
		class'GameService.GameService'.static.Logout();
		GotoState('Init');	
	}	
}


static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_UbiTermsOfUse");
	C.PreloadMenu("GUI.gbx_UbiCreateAccount");
	C.PreloadMenu("GUI.gbx_UbiCDKey");
}

defaultproperties
{
	Begin Object Class=GUICheckBoxButton Name=cTheBox
		Graphic=Texture't_interface_mb.hud.dead_x'
	End Object

	Begin Object Class=moCheckBox Name=cRememberPasswordCheckBox
	    MyCheckBox=cTheBox
		LabelJustification=TXTA_Right
		CaptionWidth=0.8411
		ComponentWidth=0.0748
		WinWidth=0.535
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
	End Object

	MyComponents(0)=cEditMenuOption
	MyComponents(1)=cEditPasswordMenuOption
	MyComponents(2)=cRememberPasswordCheckBox
    
	MyCaptions(0)="User Name"
	MyCaptions(1)="Password"
	MyCaptions(2)="Remember Password"

	ScreenTitle="Log In to Ubi.com"
	ACaption="Log In"
	YCaption="Create Account"

	StringErrorLogin="Unable to log in to Ubi.com service.  Please try again."
	StringStatusLogin="Logging in to Ubi.com service.  Please wait..."

	bShowProfileLabels=false
	bRefreshFromOnlineProfileOnOpen=false;
	bLockLogging=false;
}