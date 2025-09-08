// ====================================================================
//  Class:  GUI.GUIHelpButton
//
//	GUIHelpButton - Special icon button that provides help only on xbox
//	but is a clickable button on PC.
// ====================================================================

class GUIHelpButton extends GUIIconButton;

var(Menu)	string			PCStyleName;
var(Menu)	string			ConsoleStyleName;
var(Menu)	bool			bAppendColonToCaption;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	if (!MyController.bIsConsole)
	{
		StyleName = PCStyleName;
		Align = TXTA_Center;
		Layout = IBL_ICON_LEFT;
		Icon = None;
		bNeverFocus = false;
		bTabStop = true;
		bAppendColonToCaption = false;
		bFocusOnWatch = true;
		bTransparent = true;
	}
	else
	{
		StyleName = ConsoleStyleName;
		bNeverFocus = true;
		bTabStop = false;
	}

	Super.Initcomponent(MyController, MyOwner);

	GetTexCoords(self, U, V, UL, VL);
}

function SetCaption(optional string s)
{
	if (bAppendColonToCaption && (s != ""))
	{
		if (Layout == IBL_ICON_LEFT)
			s = ":" @ s;
		else if (Layout == IBL_ICON_RIGHT)
			s = s @ ":";
	}

	Super.SetCaption(s);
}

static function GetTexCoords(GUIComponent me, out int tU, out int tV, out int tUL, out int tVL)
{
	tU = default.U;
	tV = default.V;
	tUL = default.UL;
	tVL = default.VL;
}

defaultproperties
{
	StyleName=""
	PCStyleName="TextLabel"
	ConsoleStyleName="HelpButton"
	Icon=Material't_interface_mb.hud.interface_comp'
	//DS-BEGIN/END: Don't use colons for our buttons. Used to be on, 
	//              but no one ever used LEFT/RIGHT help buttons on a Console before.
	//              This makes things easier to fit on the Leaderboard window
	bAppendColonToCaption=false
	bNoArrowNavigation=true  //reverting; this screws stuff up.  I handle this manually now.
	bForceCaps=true

	WinWidth=0.23125
	WinHeight=0.085000
	WinTop=0.850000
	IconSize=0.65
}