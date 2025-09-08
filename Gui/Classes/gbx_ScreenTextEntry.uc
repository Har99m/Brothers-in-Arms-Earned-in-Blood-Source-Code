class gbx_ScreenTextEntry extends gbx_ScreenABXY;

var Automated GUIEditBox					editText;
var string									strInputMode;


var string									strBadCharsFileName;
var string									strBadCharsUserName;
var string									strBadCharsPassword;

delegate EntryFinished(string currentString, bool bCancelled);
delegate bool VerifyInput(string currentString, string newChar) {return true;}



function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnClose = ScreenOnClose;
}

event HandleParameters(string Param1, string Param2)
{
	local string s, newText;

	Super.HandleParameters(Param1, Param2);

	s = ParseToken( Param1 );
	newText = s;

	s = ParseToken( Param1 );

	editText.MaxWidth = int(s);
	editText.SetText(newText);

	strInputMode = Param2;
	if (strInputMode != "")
	{
		if (strInputMode == "PROFILE")
		{
			GUILog("gbx_ScreenTextEntry using profile naming rules");
			VerifyInput = VI_Profilename;
		}
		else if (strInputMode == "FILE")
		{
			GUILog("gbx_ScreenTextEntry using file naming rules");
			VerifyInput = VI_Filename;
		}
		else
		{
			strInputMode = "";
		}
	}
}

function ScreenOnClose(optional Bool bCancelled)
{
	EntryFinished(GetText(), bCancelled);
}

static function bool VI_Filename(string currentString, string newChar)
{
	local int ascChr;

	newChar = Left(newChar,1);

	if (InStr(default.strBadCharsFileName $ "\"", newChar) != -1)
		return false;

	ascChr = Asc(newChar);
	if ((ascChr <= 31) || (ascChr >= 128))
		return false;

	return true;
}

static function bool VI_Profilename(string currentString, string newChar)
{
	local int ascChr;

	newChar = Left(newChar,1);

	if (InStr(default.strBadCharsFileName $ "\"# .", newChar) != -1)
		return false;

	ascChr = Asc(newChar);
	if (ascChr <= 31)
		return false;

	return true;
}

function bool DoInputVerify(string newChar)
{
	if (newChar == "")
		return false;

	return VerifyInput(GetText(), newChar);
}

function string GetText()
{
	return editText.TextStr;
}

defaultproperties
{
	PagePlayerIndex=-3
	ScreenTitle="Enter Text"
	BCaption="Cancel"

	Begin Object Class=GUIEditBox Name=cTextEntryEditBox
		TextStr=""
		WinWidth=0.8125
		WinHeight=0.070000
		WinLeft=0.09375
		WinTop=0.22500000
	End Object
	editText=cTextEntryEditBox

	strBadCharsFileName="<>=?:;*+,/\\|"
	strBadCharsUserName=""
	strBadCharsPassword=""
}
