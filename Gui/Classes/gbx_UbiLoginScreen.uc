class gbx_UbiLoginScreen extends gbx_MenuLayoutScreen
	Abstract;

var() Automated GUILabel			lblStatusLine;
var moEditBox						EditUserName;
var moPasswordBox					EditPassword;

var int								UserNameMinLen, UserNameMaxLen;
var int								PasswordMinLen, PasswordMaxLen;

var localized string				StringUserNameLength;
var localized string				StringUserNameFormat;
var localized string				StringPasswordLength;
var localized string				StringPasswordChars;
var localized string				StringPasswordFormat;
var localized string				StringPwdInUserName;
var localized string				StringPwdConfirm;
var localized string				StringEmailFormat;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
}

function string GetUserName() {return EditUserName.GetText();}
function string GetPassword() {return EditPassword.GetText();}

function SetReadOnly(bool bReadOnly);


// =======================================================================================================================================================
// Input validation functions
// =======================================================================================================================================================
static function bool VI_Name(string currentString, string newChar)
{
	newChar = Left(newChar,1);
	if (IsAlphaChar(newChar))
		return true;

	return false;
}

//^[a-zA-Z][a-zA-Z0-9_\.-]{2,14}$
static function bool VI_UserName(string currentString, string newChar)
{
	newChar = Left(newChar,1);
	if (IsAlphaChar(newChar))
		return true;

	if (currentString != "")
		return IsNumChar(newChar) || IsValidSymbol(newChar);

	return false;
}

static function bool IsValidUserName(string userName, optional out string err)
{
	local int c,i;
	local string ch;
	
	c = Len(userName);
	if ((c < default.UserNameMinLen) || (c > default.UserNameMaxLen))
	{
		err = default.StringUserNameLength;
		ReplaceText(err,"<MIN>", String(default.UserNameMinLen));
		ReplaceText(err,"<MAX>", String(default.UserNameMaxLen));
		return false;
	}
	for (i=0; i<c; i++)
	{
		ch = Mid(userName, i, 1);
		if ( !IsNumChar(ch) && !IsAlphaChar(ch) && !IsValidSymbol(ch) )
			{
			err = default.StringUserNameFormat;
			return false;
			}
	}
	return true;
}

//^[a-zA-Z0-9_\.-]{6,16}$
static function bool VI_Password(string currentString, string newChar)
{
	newChar = Left(newChar,1);
	return IsAlphaChar(newChar) || IsNumChar(newChar) || IsValidSymbol(newChar);
}

static function bool IsValidPassword(string userName, GUIPasswordBox passwordBox, optional out string err)
{
	if (!passwordBox.IsPasswordValidLength(default.PasswordMinLen, default.PasswordMaxLen))
	{
		err = default.StringPasswordLength;
		ReplaceText(err,"<MIN>", String(default.PasswordMinLen));
		ReplaceText(err,"<MAX>", String(default.PasswordMaxLen));
		return false;
	}
	else if (passwordBox.DoesPasswordContainUserName(userName))
	{
		err = default.StringPwdInUserName;
		return false;
	}
	else if (!passwordBox.DoesPasswordContainLetterAndNumber())
	{
		err = default.StringPasswordChars;
		return false;
	}

	return true;
}

// ^[a-zA-Z0-9]+((\.|-)[a-zA-Z0-9]+)*\@[a-zA-Z0-9]+((\.|-)[a-zA-Z0-9]+)*\.[a-zA-Z0-9]+$
static function bool VI_Email(string currentString, string newChar)
{
	newChar = Left(newChar,1);
	if (IsAlphaChar(newChar) || IsNumChar(newChar))
		return true;

	if (currentString == "")
	{
		// only alpha/numeric is valid for the first character
		return false;
	}

	return InStr("@.-_",newChar) != -1;
}

static function bool IsValidEmail(string email, out string err)
{
	local int i, c, iGotAtPos;
	local string testChar;

	iGotAtPos = -1;
	c = Len(email);
	if (c == 0)
		return false;

	for (i=0; i<c; i++)
	{
		testChar = Mid(email, i, 1);
		if ((i == 0) || (i == iGotAtPos-1))
		{
			if (!IsAlphaChar(testChar) && !IsNumChar(testChar))
			{
				err = default.StringEmailFormat;
				return false;
			}
		}
		else if (testChar == "@")
		{
			if ((iGotAtPos != -1) || (InStr(".-",Mid(email,i-1,1)) != -1))
			{
				// name can't end in a separator
				// only one @
				err = default.StringEmailFormat;
				return false;
			}

			iGotAtPos = i;
		}
		else if (InStr(".-_",testChar) != -1)
		{
			// separators only valid if not next to each other and not valid at the end
			if ((i == c-1) || (InStr(".-_",Mid(email,i-1,1)) != -1))
			{
				err = default.StringEmailFormat;
				return false;
			}
		}
	}

	if (iGotAtPos != -1)
	{
		return true;
	}
	else
	{
		err = default.StringEmailFormat;
		return false;
	}
}


static function bool IsNumChar(string newChar)
{
	return InStr("0123456789",newChar) != -1;
}

static function bool IsValidSymbol(string newChar)
{
	return InStr("_.-",newChar) != -1;
}

static function bool IsAlphaChar(string newChar)
{
	local int aNewChar;

	aNewChar = asc(newChar);
	return (((asc("a") <= aNewChar) && (asc("z") >= aNewChar)) || 
			((asc("A") <= aNewChar) && (asc("Z") >= aNewChar)));
}

defaultproperties
{
	UserNameMinLen=3
	UserNameMaxLen=15
	PasswordMinLen=6
	PasswordMaxLen=16

	Begin Object Class=GUILabel Name=cStatusLine
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.050000
		WinLeft=0.100000
		WinTop=0.7200000
	End Object
	lblStatusLine=cStatusLine

	StringUserNameLength="Your user name must be between <MIN> and <MAX> characters in length."
	StringUserNameFormat="Your user name must can only contain symbol '-' '_' '.'."
	StringPasswordLength="Your password must be between <MIN> and <MAX> characters in length."
	StringPasswordChars="Your password must contain at least one letter and one number."
	StringPasswordFormat="Your password must contain only letters and numbers."
	StringPwdInUserName="Your user name may not appear in your password."
	StringPwdConfirm="Your password and password confirmation do not match.  Please try again."
	StringEmailFormat="The email address entered is not valid.  Please try again."

	bShowProfileLabels=false
}
