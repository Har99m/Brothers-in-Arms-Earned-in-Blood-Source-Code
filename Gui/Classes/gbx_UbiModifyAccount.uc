class gbx_UbiModifyAccount extends gbx_UbiCreateAccount;

var localized string				StringErrorModify;

var localized string                stringConfirmTitle;
var localized string                stringConfirmMessage;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local string username;
	local string password;
	
	Super.InitComponent(MyController, MyOwner);
	
//###+ lbouchard : LINKLOSS: Check the connection link for Ubi.com Games
    if (!IsSystemLinkGame())
		bRequireLink=true;
//###- 	
	
	class'GameService.GameService'.static.GetUserName(username);
	class'GameService.GameService'.static.GetPassword(password);
	
	//log("LAPSUSY1 : username=" $ username);
	//log("LAPSUSY2 : password=" $ password);
	
	EditUserName.SetText(username);
	EditPassword.SetText(password);
	EditPasswordConfirm.SetText(password);

    EditUserName.bTabStop=false;
    EditUserName.bNeverFocus=true;
	EditUserName.bAcceptsInput=false;
    EditPassword.SetFocus(None);

//	rss: EditFirstName is being used for old password confirm in this menu!
//	EditFirstName.Hide();
	EditFirstName.MyEditBox.VerifyInput = VI_Password;
	EditFirstName.MaskText(true);
	EditLastName.Hide();
	EditEmail.Hide();
	ComboCountry.Hide();
	
	OnAButtonEvent = OnModifyAccount;
}

function OnComponentChanged(int button, GUIComponent Sender)
{
	if (GetUserName() != "" && GetPassword() != "" && GetPasswordConfirm() != "")
		SetupAButton(ACaption);
	else
		SetupAButton();
}

function bool DoCModify()
{
	// rss: added security check!
	if (!class'GUI.gbx_GUIProfile'.static.ModifyAccount( EditFirstName.GetText(), GetPassword() ))
	{
		LaunchErrorDialog(Controller, StringErrorModify, "OK NONE");
		return false;
	}
	else
		class'GUI.gbx_GUIProfile'.static.SetPassword(GetPassword());
	
	GotoState('ModifyAcct');
	return true;
}

function OnModifyAccount()
{
	local string err;

    if (!IsValidPassword(GetUserName(), EditPassword.MyEditBox, err))
	{
	    //log("LAPSUSK2 : GetUserName()=" $ GetUserName() $ " GetPassword()=" $ GetPassword());
		LaunchErrorDialog(Controller, err, "OK NONE");
		return;
	}
	else if (GetPassword() != GetPasswordConfirm())
	{
        //log("LAPSUSK3 : GetPassword()=" $ GetPassword() $ " GetPasswordConfirm()=" $ GetPasswordConfirm());
		LaunchErrorDialog(Controller, StringPwdConfirm, "OK NONE");
		return;
	}

	DoCModify();
}


function SetReadOnly(bool bReadOnly)
{
	Super.SetReadOnly(bReadOnly);
	EditUserName.ReadOnly(true);
}


state ModifyAcct
{
	function BeginState()
    {
		SetTimer(0.25, true);

		lblStatusLine.SetCaption(StringStatusCreate);
		SetReadOnly(true);
		SetupAButton();
		SetupBButton(StringBack);
	}

	function EndState()
    {
		KillTimer();
    }

	function Timer()
	{
		local bool test;
		local int errorType;
		local int error;
		local string errorMessage;
		local GUIController pCtrl;

		test = class'GameService.GameService'.static.ModifyAccountIsFinished();
		if (test)
		{
			test = class'GameService.GameService'.static.ModifyAccountGetResult(errorType, error);
			if (test)
			{                    
                pCtrl = Controller;
				Controller.CloseMenu(false);
				LaunchQuestionDialog(pCtrl, stringConfirmMessage, "OK NONE", stringConfirmTitle);
			}
			else
			{
				errorMessage = class'GameService.GameServiceError'.static.GetErrorMessage(errorType, error);
				LaunchErrorDialog(Controller, errorMessage, "OK NONE");
				GotoState('Init');
			}
		}
	}
}

defaultproperties
{
	ScreenTitle="Modify Ubi.com Account"

	MyCaptions(1)="Current Password"

	MyCaptions(5)="New Password"
	MyCaptions(6)="Confirm New Password"

	ACaption="Update"
	StringStatusCreate="Modifying account with Ubi.com service.  Please wait..."
	StringErrorModify="Unable to modify account Ubi.com service.  Please try again."

    stringConfirmTitle="Ubi.com"
    stringConfirmMessage="Account modification successful."
    bShowOnlineIcon=true
}
