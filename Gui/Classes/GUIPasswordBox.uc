// ====================================================================
//  Class:  GUI.GUIPasswordBox
//
//	GUIPasswordBox - The basic text edit control.  I've merged Normal
//  edit, restricted edit, numeric edit and password edit in to 1 control.
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIPasswordBox extends GUIEditBox
		Native;

cpptext
{
	virtual UBOOL NativeKeyType(BYTE& iKey, TCHAR Unicode );
	virtual UBOOL NativeKeyEvent(BYTE& iKey, BYTE& State, FLOAT Delta);
	TCHAR mPassword[17];
	int mPasswordLen;
}


native function Initialize();
native function HandleBackspace(bool allSelected);
native function string GetPassword();
native function SetPassword(string password);
native function bool IsPasswordValidLength(int minLen, int maxLen);
native function bool DoesPasswordContainUserName(string userName);
native function bool DoesPasswordContainLetterAndNumber();


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Initialize();

	Super.InitComponent(MyController, MyOwner);
	bAllSelected = false;
}

function bool InternalOnKeyType(out byte Key, optional string Unicode)
{
	local string st;

	if (bReadOnly)
		return false;

	if (UniCode!="")
		st = Unicode;
	else
		st = chr(Key);

	// Handle cut/paste/copy keys
	if (key<32)
    {
		return true;
	}

	AddChar(st);

	return false;
}

function bool InternalOnKeyEvent(out byte Key, out byte State, float delta)
{
	if (bReadOnly)
		return false;

	if( (Key==8) && (State==1) ) // Process Backspace
	{
		HandleBackspace(bAllSelected);
		DoBackspace();
		return true;
	}

	return false;
}

event SetTextFromNative(string text)
{
	SetText(text);
	bAllSelected = false;
}

defaultproperties
{
}