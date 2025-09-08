
class gbx_ProfileChooser_LiveSignIn extends gbx_ProfileChooserSubMenu;

var Automated GUIListBox			AccountListBox;
var int								GuestAccountIndex;

var localized string				strGuest;
var localized string				strNewAccount;

var string							LastAccountList;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	AccountListBox.List.OnDrawItem	= DrawListItem;
	AccountListBox.List.SelectedImage = None;
}

function Tick()
{
	RefreshAccountList();
}

function SubMenuOnShow()
{
	Super.SubMenuOnShow();

	if (Controller.LiveFunc.GetAuthState() ~= "SIGNING_ON_SILENT")
	{
		Controller.OpenMenu("GUI.gbx_LiveEnterPasscode", "SILENT");
	}
	else if ((MyChooserRoot.PagePlayerIndex == 0) && (MyChooserRoot.ChooserBase.AutoSignInAccount != ""))
	{
		BeginSignIn( MyChooserRoot.ChooserBase.AutoSignInAccount );
		MyChooserRoot.bNoForceSignIn = true;
		MyChooserRoot.StateNext();
//		MyChooserRoot.ChooserBase.AutoSignInAccount = "";
	}
	else
	{
		RefreshAccountList();
	}
}

function FullUpdate()
{
	RefreshAccountList();
}

function DrawListItem(Canvas C, int Item, float X, float Y, float W, float H, bool bSelected)
{
	local eMenuState drawState;
	local int XL, YL;
	local string S;

	if (Item == -1)
		return;

	if( bSelected )
		drawState = MSAT_Focused;
	else
		drawState = MSAT_Blurry;

	S = AccountListBox.List.GetItemAtIndex(Item);
	AccountListBox.List.Style.DrawTextToFit( C, drawState, X, Y, W, H, TXTA_Center, S );
	AccountListBox.List.Style.TextSize( C, drawState, S, XL, YL );

	if (bSelected)
	{
		Y += YL-2;

		if (MyChooserRoot.PagePlayerIndex == 0)
		{
			W = X + 0.5*(W+XL);
			X = 0;
		}
		else
		{
			X = X + 0.5*(W-XL);
			W = C.ClipX - X;
		}

		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, Y, W);
	}
}

function int GuestLoginController()
{
	local int i;

	for (i=0; i<2; i++)
	{
		if (i == (MyChooserRoot.PagePlayerIndex)) continue;

		if (Controller.LiveFunc.IsSignedIn(i))
			return i;
	}

	return -1;
}

function RefreshAccountList()
{
	local string s, currentSelection, name;
	local int newFocusIndex;
	local bool bEnableGuest;

	s = ConsoleCommand( "XLIVE GETACCOUNTS" );

	// only enable guest if we have a known account to guest to
	bEnableGuest = (s != "") && (GuestLoginController() != -1);

	// don't early-out if the list is empty; still need to enable the new account item
	if ((s != "") && (s == LastAccountList))
	{
		// account list the same, see if guest login changed
		if ((bEnableGuest && (GuestAccountIndex != -1)) ||
			(!bEnableGuest && (GuestAccountIndex == -1)))
		{
			return;
		}
	}

	LastAccountList = s;
	GuestAccountIndex = -1;

	// remember our last selection and clear
	currentSelection = AccountListBox.List.GetExtra();
	AccountListBox.List.Clear();

	// set up the new list
	newFocusIndex = 0;
    name = ParseToken(s);
    while( name != "" )
    {
		AccountListBox.List.Add(name,,name);

		if (CurrentSelection == name)
		{
			newFocusIndex = AccountListBox.List.ItemCount-1;
		}

        name = ParseToken(s);
    }

	// add the guest account
	if (bEnableGuest)
	{
		AccountListBox.List.Add(strGuest,,"GuestAccount");
		GuestAccountIndex = AccountListBox.List.ItemCount-1;

		if (CurrentSelection == "GuestAccount")
			newFocusIndex = GuestAccountIndex;
	}

	// add the New Account item and select the old selection
	AccountListBox.List.Add(strNewAccount,,"NewAccount");
	if (CurrentSelection == "NewAccount")
		newFocusIndex = AccountListBox.List.ItemCount-1;

	// select the old item
	AccountListBox.List.SetIndex(newFocusIndex);
}

function BeginSignIn(string GamerTag, optional bool bIsGuest)
{
	local string S;

	// don't try to sign in with the same gamertag again.
	if (GamerTag ~= Controller.LiveFunc.GetGamerTag(MyChooserRoot.PagePlayerIndex))
	{
		MyChooserRoot.StateBack();
		return;
	}

	S = MyChooserRoot.PagePlayerIndex @ MakeQuotedString(GamerTag);
	if (bIsGuest)
		S = S @ "TRUE";
	else
		S = S @ "FALSE";

	MyChooserRoot.bSignInShouldAutoExit = true;

	if (Controller.LiveFunc.IsSignedIn( MyChooserRoot.PagePlayerIndex ))
	{
		class'gbx_LiveDlgSignOut'.static.PromptSignOut(Controller, MyChooserRoot.PagePlayerIndex, S);
	}
	else
	{
		Controller.OpenMenu("GUI.gbx_LiveEnterPasscode", S);
	}
}

function OnAButton()
{
	local int i;

	Controller.PlayClickSound(EClickSound.CS_Click);

	if (AccountListBox.List.Index == AccountListBox.List.ItemCount-1)
	{
		Controller.OpenMenu("GUI.gbx_LiveDashboardConfirm","XLD_LAUNCH_DASHBOARD_NEW_ACCOUNT_SIGNUP 1");
		Controller.ActivePage.PagePlayerIndex = MyChooserRoot.PagePlayerIndex;	// force the controller index for the dialog.
	}
	else if (AccountListBox.List.Index == GuestAccountIndex)
	{
		i = GuestLoginController();
		if (i != -1)
		{
			BeginSignIn( Controller.LiveFunc.GetGamerTag(i), true );
		}
	}
	else
	{
		BeginSignIn( AccountListBox.List.GetExtra(), Controller.LiveFunc.IsAccountSignedIn(AccountListBox.List.GetExtra()) );
	}
}

function bool OnCursor(byte Id, eXControllerCodes iCode)
{
	return AccountListBox.List.OnXControllerEvent(Id, iCode);
}

function SetupHelpButtons()
{
	MyChooserRoot.SetupAButton(MyChooserRoot.StrSignIn);
	MyChooserRoot.SetupBButton(MyChooserRoot.ChooserBase.StringCancel);
}


defaultproperties
{
	Begin Object class=GUIListBox Name=cAC_AcctList
		WinWidth=0.9
		WinHeight=0.4
		WinLeft=0.05
		WinTop=0.35
        bVisibleWhenEmpty=true
	End Object
	AccountListBox=cAC_AcctList

	StringPanelHeader="Select Account"
	strGuest="Guest"
	strNewAccount="New Account"

	bRequireLive=true
}
