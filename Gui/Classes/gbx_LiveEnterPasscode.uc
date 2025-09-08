
class gbx_LiveEnterPasscode extends gbx_ScreenABXY;

enum ePasscodeEntryState
{
	PES_EnteringPasscode,
	PES_SigningIn,
	PES_SignedIn,
};

var Automated GUILabel				lblHeader;
var Automated GUILabel				lblAccount;
var Automated GUILabel				lblPasscode;

var	ePasscodeEntryState				PasscodeEntryState;
var string							PassCode[4];
var int								nCurrentPasscodeDigit;

var string							SignInAccountName;
var string							GuestLoginMode;
var bool							bAccountHasPassword;
var bool							bCloseOnActivate;	// close when reactivated...
var bool							bIsSilentSignIn;

var localized string				strPasscodeHeader;
var localized string				strSignInHeader;
var localized string				strHeaderEnterPasscode;
var localized string				strHeaderSignIn;
var localized string				strSignInSilent;
var localized string				strPasscodeErase;

// =======================================================================================================================================================
// Initialization
// =======================================================================================================================================================
function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnXControllerEvent = HandleXControllerEvent;
	OnActivate = InternalOnActivate;

	lblHeader.Hide();
	lblAccount.Hide();
}

event HandleParameters(string Param1, string Param2)
{
	local string S;

	Super.HandleParameters(Param1, Param2);

	S = ParseToken(Param1);
	if (S ~= "SILENT")
	{
		bIsSilentSignIn = true;
		lblAccount.Caption = strSignInSilent;
		BeginWaitForSignIn();
	}
	else
	{
		PagePlayerIndex = int(S);	// override default controller
		SignInAccountName = ParseToken(Param1);
		GuestLoginMode = Caps(ParseToken(Param1));

		lblAccount.Caption = SignInAccountName;

		GUILog("gbx_LiveEnterPasscode::HandleParameters=" $PagePlayerIndex $"," $SignInAccountName $"," $GuestLoginMode);
		bAccountHasPassword = Controller.LiveFunc.AccountNeedsPassword(SignInAccountName);

		if (!UsePasscodeEntry())
		{
			BeginAccountSignIn(false);
		}
		else
		{
			BeginPasscodeEntry();
		}
	}
}

function InternalOnActivate()
{
	if (bCloseOnActivate)
		Controller.CloseMenu(true);
}

// =======================================================================================================================================================
// Passcode entry functions
// =======================================================================================================================================================
function BeginPasscodeEntry()
{
	ResetPasscodeEntry();
	PasscodeEntryState = PES_EnteringPasscode;
	lblHeader.Caption = strPasscodeHeader;
	lblHeader.Show();
	lblAccount.Show();

	SetCaption(strHeaderEnterPasscode);
}

function ResetPasscodeEntry()
{
	PassCode[0] = "";
	PassCode[1] = "";
	PassCode[2] = "";
	PassCode[3] = "";
	nCurrentPasscodeDigit=0;

	lblPasscode.Caption = "";
	SetupAButton();
	SetupBButton(StringBack);
}

function string BuildPasscodeString(bool bRealCodes)
{
	local string s;
	local int i;

	s = "";
	if (bRealCodes)
	{
		for (i=0; i<nCurrentPasscodeDigit; i++)
		{
			s = s $ Passcode[i] $ " ";
		}
	}
	else
	{
		for (i=0; i<nCurrentPasscodeDigit; i++)
		{
			s = s $ "* ";
		}
	}

	return s;
}

function EnterPasscodeDigit(string s)
{
	if (nCurrentPasscodeDigit < 4)
	{
		Passcode[nCurrentPasscodeDigit] = s;
		nCurrentPasscodeDigit++;

		lblPasscode.Caption = BuildPasscodeString(false);

		Controller.PlayClickSound(EClickSound.CS_Change);

		// turn off the A button
		if (nCurrentPasscodeDigit == 4)
			SetupAButton(StringContinue);

		// set B button to Erase
		SetupBButton(strPasscodeErase);
	}
	else
	{
		// TODO play a beep or something
	}
}

function bool RewindPasscodeDigit()
{
	if (nCurrentPasscodeDigit > 0)
	{
		nCurrentPasscodeDigit--;
		Passcode[nCurrentPasscodeDigit] = "";

		lblPasscode.Caption = BuildPasscodeString(false);

		Controller.PlayClickSound(EClickSound.CS_Change);

		// turn off the A button
		SetupAButton();

		if (nCurrentPasscodeDigit == 0)
			SetupBButton(StringBack);

		return true;
	}
	else
	{
		SetupBButton(StringBack);
		// TODO play a beep or something
	}

	return false;
}

function bool UsePasscodeEntry()
{
	return ((GuestLoginMode != "TRUE") && bAccountHasPassword);
}

// =======================================================================================================================================================
// Account sign-in functions
// =======================================================================================================================================================
function CancelAccountSignIn(bool bSignOut)
{
	if (bSignOut)
		Controller.LiveFunc.SignOut(PagePlayerIndex);

	if (!UsePasscodeEntry())
	{
		BaseOnBButton();
	}
	else
	{
		BeginPasscodeEntry();
	}
}

function BeginWaitForSignIn()
{
	SetTimer(0.25f, true);

	PasscodeEntryState = PES_SigningIn;
	lblHeader.Caption = strSignInHeader;
	lblHeader.Show();
	lblAccount.Show();

	// set up help buttons
	SetupAButton();
	SetupBButton();
	SetCaption(strHeaderSignIn);
}

function BeginAccountSignIn(bool bPasscodeRequired)
{
	local string passcode, loginString;
	local gbx_LiveErrorMessage msgBox;

	// build the passcode
	if (bPasscodeRequired && (GuestLoginMode != "TRUE"))
		passcode = BuildPasscodeString(true);
	else
		passcode = " ";

	// build the login string
	loginString = Controller.LiveFunc.SignIn(PagePlayerIndex, SignInAccountName, passcode, GuestLoginMode);
	GUILog("BeginAccountSignIn: " $loginString);

	if (loginString == "SUCCESS")
	{
		GUILog("BeginAccountSignIn: Success");
		BeginWaitForSignIn();
	}
    else if (loginString == "FAILED_MUST_UPDATE")
    {
		Controller.ReplaceMenu("GUI.gbx_LiveDlgAutoUpdate");
	}
	else
	{
		msgBox = Controller.LiveFunc.LiveErrorMessage("");
		if (msgBox != None)
		{
			if (msgBox.LiveErrorCode != "BAD_PASSCODE")
			{
				bCloseOnActivate = true;
			}
			else
			{
				ResetPasscodeEntry();
			}
		}
	}
}

event Timer()
{
	local string s;

	s = Controller.LiveFunc.GetAuthState();
    if( s == "SIGNING_ON" || s == "CHANGING_LOGON" )
	{
        return;
	}
	else
	{
		GUILog("SignIn(Controller " $PagePlayerIndex $") : " $s $ " : " $SignInAccountName);

		if (s == "ONLINE")
		{
			// wait until the sign-in logic thinks we're signed in...
			if (bIsSilentSignIn || Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
			{
				KillTimer();
				PasscodeEntryState = PES_SignedIn;
				Controller.CloseMenu(false);
			}
		}
		else if ( s == "FAILED_MUST_UPDATE" )
		{
			KillTimer();
			Controller.LiveFunc.SignOut(PagePlayerIndex);
			Controller.ReplaceMenu("GUI.gbx_LiveDlgAutoUpdate");
		}
		else if ( s == "FAILURE" || s == "BAD_STATE" || s == "ERROR" )
		{
			KillTimer();
			Controller.LiveFunc.LiveErrorMessage("", true);
		}
	}
}

// =======================================================================================================================================================
// Input handling
// =======================================================================================================================================================
function bool HandleXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if ((PasscodeEntryState == PES_SignedIn) || !bVisible) return false;

	if (PasscodeEntryState == PES_SigningIn)
	{
		if ((iCode == XC_B) || (iCode == XC_Back))
		{
//			Controller.PlayClickSound(EClickSound.CS_Back);
//			CancelAccountSignIn(true);
			return true;
		}
	}
	else if (PasscodeEntryState == PES_EnteringPasscode)
	{
		switch(iCode)
		{
		case XC_B:
		case XC_Back:
			if (!RewindPasscodeDigit())
			{
				ResetPasscodeEntry();
				BaseOnBButton();
			}
			return true;
			break;

		case XC_A:
		case XC_Start:
			if (nCurrentPasscodeDigit == 4)
			{
				Controller.PlayClickSound(EClickSound.CS_Click);
				BeginAccountSignIn(true);
			}
			else
			{
				// GUITODO play a beep or something
			}

			return true;
			break;

		case XC_PadUp:
			EnterPasscodeDigit("U"); return true; break;
		case XC_PadDown:
			EnterPasscodeDigit("D"); return true; break;
		case XC_PadLeft:
			EnterPasscodeDigit("L"); return true; break;
		case XC_PadRight:
			EnterPasscodeDigit("R"); return true; break;
		case XC_X:
			EnterPasscodeDigit("X"); return true; break;
		case XC_Y:
			EnterPasscodeDigit("Y"); return true; break;
		case XC_LeftTrigger:
			EnterPasscodeDigit("LT"); return true; break;
		case XC_RightTrigger:
			EnterPasscodeDigit("RT"); return true; break;
//		case XC_Black:
//			EnterPasscodeDigit("K"); return true; break;
//		case XC_White:
//			EnterPasscodeDigit("W"); return true; break;
		}
	}

	return false;
}

// =======================================================================================================================================================
// Dialog Callbacks
// =======================================================================================================================================================

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveDlgAutoUpdate");
}

function bool TestControllerLoss(optional bool bOpened)
{
	if (PasscodeEntryState == PES_SigningIn)
		return false;

	return Super.TestControllerLoss(bOpened);
}

defaultproperties
{
	Begin Object Class=GUILabel Name=cEP_Header
		StyleName="Header"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Right
		bMultiline=true
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.15000
		WinLeft=0.050000
		WinTop=0.250000
	End Object
	lblHeader=cEP_Header

	Begin Object Class=GUILabel Name=cEP_Account
		StyleName="Header"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.10000
		WinLeft=0.050000
		WinTop=0.400000
	End Object
	lblAccount=cEP_Account

	Begin Object Class=GUILabel Name=cEP_Passcode
		StyleName="Header"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.10000
		WinLeft=0.050000
		WinTop=0.6000000
	End Object
	lblPasscode=cEP_Passcode


	strPasscodeHeader="Please enter the Pass Code for:"
	strSignInHeader="Signing in:"
	strSignInSilent="Completing Silent Sign-In"
	strHeaderEnterPasscode="Enter Pass Code"
	strHeaderSignIn="Sign-In"
	strPasscodeErase="Erase"

	PasscodeEntryState=PES_EnteringPasscode
	nCurrentPasscodeDigit=0

	bCloseOnActivate=false
	bMergeAxesToPads=false

}
