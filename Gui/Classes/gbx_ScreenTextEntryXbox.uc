class gbx_ScreenTextEntryXbox extends gbx_ScreenTextEntry;

/*
	<Prompt :>

	| edit text area								 |

	 --- --- --- --- --- --- --- --- --- ---
	| 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 0 |
	 -------- --- --- --- --- --- --- --- -- --------
	| a | b | c | d | e | f | g | h | i | j |Symbols |
	 -------- --- --- --- --- --- --- --- -- --------
	| k | l | m | n | o | p | q | r | s | t |  Caps  |
	 -------- --- --- --- --- --- --- ------ --------
	| u | v | w | x | y | z |  <=   |  =>   | Shift  |
	 -------- --- --- --- --- --- --- ------ --------
	|         Space         |   Backspace   |  Done  |
     ----------------------- ------- ------- --------
*/

// Param1 = [default string] [max length]
// Param2 = prompt string

var Automated array<GUIButton>				vkbButtons1;
var Automated array<GUIButton>				vkbButtons2;
var Automated array<GUIButton>				vkbButtons3;
var Automated array<GUIButton>				vkbButtons4;
var Automated array<GUIButton>				vkbButtons5;

var GUIButton								vkbButtonDone;
var GUIButton								vkbButtonAccents;
var GUIButton								vkbButtonSymbols;
var GUIButton								vkbButtonCaps;
var GUIButton								vkbButtonShift;
var GUIButton								vkbButtonSpace;
var GUIButton								vkbButtonBackspace;
var GUIButton								vkbButtonLeft;
var GUIButton								vkbButtonRight;

// character tables
var localized array<string>					vkbCharsNormal1;
var localized array<string>					vkbCharsNormal2;
var localized array<string>					vkbCharsNormal3;
var localized array<string>					vkbCharsNormal4;

var localized array<string>					vkbCharsShift1;
var localized array<string>					vkbCharsShift2;
var localized array<string>					vkbCharsShift3;
var localized array<string>					vkbCharsShift4;

var localized array<string>					vkbCharsCaps1;
var localized array<string>					vkbCharsCaps2;
var localized array<string>					vkbCharsCaps3;
var localized array<string>					vkbCharsCaps4;

var localized array<string>					vkbCharsSymbols1;
var localized array<string>					vkbCharsSymbols2;
var localized array<string>					vkbCharsSymbols3;
var localized array<string>					vkbCharsSymbols4;
var localized array<string>					vkbCharsShiftSymbols1;
var localized array<string>					vkbCharsShiftSymbols2;
var localized array<string>					vkbCharsShiftSymbols3;
var localized array<string>					vkbCharsShiftSymbols4;

var localized array<string>					vkbCharsAccents1;
var localized array<string>					vkbCharsAccents2;
var localized array<string>					vkbCharsAccents3;
var localized array<string>					vkbCharsAccents4;
var localized array<string>					vkbCharsShiftAccents1;
var localized array<string>					vkbCharsShiftAccents2;
var localized array<string>					vkbCharsShiftAccents3;
var localized array<string>					vkbCharsShiftAccents4;

var localized string						vkbStringDone;
var localized string						vkbStringAccents;
var localized string						vkbStringSymbols;
var localized string						vkbStringCaps;
var localized string						vkbStringShift;
var localized string						vkbStringSpace;
var localized string						vkbStringBackspace;
var localized string						vkbStringLeft;
var localized string						vkbStringRight;

// which bank to display
var bool									bShift, bCaps, bSymbols, bAccents;
var bool									bUseSymbols, bUseAccents;

var float									vkbButtonTop1;	// in winTop style coords
var float									vkbButtonTop2;
var float									vkbButtonTop3;
var float									vkbButtonTop4;
var float									vkbButtonTop5;
var float									vkbButtonPivot;
var float									vkbButtonSpacing;

var int										iLastFocusKeyRow, iLastFocusKeyCol;
var int										iLastAlphaKeyCol;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnXButtonEvent = OnBackspace;
	OnYButtonEvent = OnShift;
	OnKeyType = InternalOnKeyType;

	// no focusing the edit box!
	editText.bNeverFocus = true;
	editText.bAlwaysShowCursor = true;

	LayoutControlArray(vkbButtons1, vkbButtonPivot, vkbButtonSpacing, LA_Left_Top, LO_Horizontal);
	LayoutControlArray(vkbButtons2, vkbButtonPivot, vkbButtonSpacing, LA_Left_Top, LO_Horizontal);
	LayoutControlArray(vkbButtons3, vkbButtonPivot, vkbButtonSpacing, LA_Left_Top, LO_Horizontal);
	LayoutControlArray(vkbButtons4, vkbButtonPivot, vkbButtonSpacing, LA_Left_Top, LO_Horizontal);
	LayoutControlArray(vkbButtons5, vkbButtonPivot, vkbButtonSpacing, LA_Left_Top, LO_Horizontal);

	SetArrayTop(vkbButtons1, vkbButtonTop1);
	SetArrayTop(vkbButtons2, vkbButtonTop2);
	SetArrayTop(vkbButtons3, vkbButtonTop3);
	SetArrayTop(vkbButtons4, vkbButtonTop4);
	SetArrayTop(vkbButtons5, vkbButtonTop5);

	vkbButtonAccents = vkbButtons1[10];

	vkbButtonSymbols = vkbButtons2[10];
	vkbButtonCaps = vkbButtons3[10];

	vkbButtonLeft = vkbButtons4[6];
	vkbButtonRight = vkbButtons4[7];
	vkbButtonShift = vkbButtons4[8];

	vkbButtonSpace = vkbButtons5[0];
	vkbButtonBackspace = vkbButtons5[1];
	vkbButtonDone = vkbButtons5[2];

	// set up the vertical links for our special buttons
	vkbButtonAccents.LinkOverrides[0] = vkbButtonDone;
	vkbButtonAccents.LinkOverrides[1] = vkbButtonSymbols;
	vkbButtonSymbols.LinkOverrides[0] = vkbButtonAccents;
	vkbButtonSymbols.LinkOverrides[1] = vkbButtonCaps;
	vkbButtonCaps.LinkOverrides[0] = vkbButtonSymbols;
	vkbButtonCaps.LinkOverrides[1] = vkbButtonShift;
	vkbButtonShift.LinkOverrides[0] = vkbButtonCaps;
	vkbButtonShift.LinkOverrides[1] = vkbButtonDone;
	vkbButtonDone.LinkOverrides[0] = vkbButtonShift;
	vkbButtonDone.LinkOverrides[1] = vkbButtonAccents;

	bUseSymbols = StringListHasEntry(vkbCharsSymbols1) && StringListHasEntry(vkbCharsSymbols2) && StringListHasEntry(vkbCharsSymbols3) && StringListHasEntry(vkbCharsSymbols4);
	bUseAccents = StringListHasEntry(vkbCharsAccents1) && StringListHasEntry(vkbCharsAccents2) && StringListHasEntry(vkbCharsAccents3) && StringListHasEntry(vkbCharsAccents4);

	if (!bUseSymbols)
		vkbButtonSymbols.Hide();
	if (!bUseAccents)
		vkbButtonAccents.Hide();

	SetupXButton(vkbStringBackspace);
	SetupYButton(vkbStringShift);

	MapControls();
	vkbButtonDone.SetFocus(None);
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);
	UpdateArrayCaptions();
}

function SetArrayTop(out array<GUIComponent> list, float fTop)
{
	local int i;
	for (i=0; i<list.Length; i++)
	{
		list[i].WinTop = fTop;
		list[i].OnClick = vkbButtonClick;

		// set up the horizontal links
		if (i == 0)
		{
			list[i].LinkOverrides[2] = list[list.Length-1];
			list[i].LinkOverrides[3] = list[i+1];
		}
		else if (i == list.Length-1)
		{
			list[i].LinkOverrides[2] = list[i-1];
			list[i].LinkOverrides[3] = list[0];
		}
		else
		{
			list[i].LinkOverrides[2] = list[i-1];
			list[i].LinkOverrides[3] = list[i+1];
		}
	}
}

function string FilterCharacter(string inChar)
{
	if (inChar ~= "<QUOT>")
		inChar = "\"";
	return inChar;
}

function SetArrayCaptions(out array<GUIComponent> list, out array<string> captions)
{
	local int i, c;
	local string s;

	c = Min(list.Length, captions.Length);
	for (i=0; i<c; i++)
	{
		s = FilterCharacter(captions[i]);
		list[i].SetCaption(s);
		list[i].EnableControl(DoInputVerify(s));
	}
}

function SetSpecialButtonCaptions()
{
	vkbButtonDone.SetCaption(vkbStringDone);
	vkbButtonAccents.SetCaption(vkbStringAccents);
	vkbButtonSymbols.SetCaption(vkbStringSymbols);
	vkbButtonCaps.SetCaption(vkbStringCaps);
	vkbButtonShift.SetCaption(vkbStringShift);
	vkbButtonBackspace.SetCaption(vkbStringBackspace);
	vkbButtonLeft.SetCaption(vkbStringLeft);
	vkbButtonRight.SetCaption(vkbStringRight);

	vkbButtonSpace.SetCaption(vkbStringSpace);
	vkbButtonSpace.EnableControl(DoInputVerify(" "));
}

function bool FindControlInRow(GUIComponent control, int rowIndex, out int index)
{
	local int i;
	local array<GUIComponent> list;

	GetButtonList(list, rowIndex);
	index = -1;
	for (i=0; i<list.Length; i++)
	{
		if (list[i] == control)
		{
			index = i;
			break;
		}
	}

	return index != -1;
}

function GetButtonList(out array<GUIComponent> result, int rowIndex)
{
	switch(rowIndex)
	{
	case 0: result = vkbButtons1; break;
	case 1: result = vkbButtons2; break;
	case 2: result = vkbButtons3; break;
	case 3: result = vkbButtons4; break;
	case 4: result = vkbButtons5; break;
	}
}

function bool FindControl(GUIComponent control, out int lineIndex, out int colIndex)
{
	local int i, found;

	if (control != None)
	{
		for (i=0; i<5; i++)
		{
			if (FindControlInRow(control, i, found))
			{
				lineIndex = i;
				colIndex = found;
				return true;
			}
		}
	}

	lineIndex = -1;
	colIndex = -1;
	return false;
}

function GUIComponent GetKeyInRow(out array<GUIComponent> list, int colIndex)
{
	if ((colIndex < list.Length) && (colIndex >= 0))
		return list[colIndex];
}

function GUIComponent GetAlphaKeyInColumn(int colIndex, bool bStartFromTop)
{
	local GUIComponent result;

	if (bStartFromTop)
	{
		result = GetKeyInRow(vkbButtons1, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
		result = GetKeyInRow(vkbButtons2, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
		result = GetKeyInRow(vkbButtons3, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
		result = GetKeyInRow(vkbButtons4, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
	}
	else
	{
		result = GetKeyInRow(vkbButtons4, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
		result = GetKeyInRow(vkbButtons3, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
		result = GetKeyInRow(vkbButtons2, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
		result = GetKeyInRow(vkbButtons1, colIndex);
		if ((result != None) && IsAlphaKey(result) && !result.bDisabled && result.bVisible)
			return result;
	}

	return None;
}

function bool IsAlphaKey(GUIComponent control)
{
	return !((control == vkbButtonDone) || (control == vkbButtonAccents) || (control == vkbButtonSymbols) || (control == vkbButtonCaps) ||
			(control == vkbButtonShift) || (control == vkbButtonSpace) || (control == vkbButtonBackspace) || (control == vkbButtonBackspace) ||
			(control == vkbButtonLeft) || (control == vkbButtonRight));
}

function DrawArrayBackgrounds(Canvas C, out array<GUIComponent> list)
{
	local int i;
	local Color oldColor;

	for (i=0; i<list.Length; i++)
	{
		if (!list[i].bVisible)
			continue;

		if (list[i] == FocusedControl)
		{
			oldColor = C.DrawColor;
			C.DrawColor = Controller.RedLineColor;
			C.DrawColor.A = oldColor.A;
			
			list[i].DrawComponentBackground(C, 2.0, 2.0);

			C.DrawColor = oldColor;
		}

		if ((GUIButton(list[i]).Caption == "") || (list[i].bDisabled))
		{
			oldColor = C.DrawColor;
			C.DrawColor.A = 120;

			list[i].DrawComponentBackground(C);

			C.DrawColor = oldColor;
		}
		else
		{
			list[i].DrawComponentBackground(C);
		}
	}
}

function bool ScreenOnDrawPre(Canvas C)
{
	C.SetDrawColor(250,218,77,220);

	if (bShift)
	{
		vkbButtonShift.DrawComponentBackground(C, 2.0, 2.0);
	}
	if (bCaps)
	{
		vkbButtonCaps.DrawComponentBackground(C, 2.0, 2.0);
	}
	if (bSymbols)
	{
		vkbButtonSymbols.DrawComponentBackground(C, 2.0, 2.0);
	}
	if (bAccents)
	{
		vkbButtonAccents.DrawComponentBackground(C, 2.0, 2.0);
	}

	C.DrawColor = Controller.BackgroundBoxColor;
	DrawArrayBackgrounds(C,vkbButtons1);
	DrawArrayBackgrounds(C,vkbButtons2);
	DrawArrayBackgrounds(C,vkbButtons3);
	DrawArrayBackgrounds(C,vkbButtons4);
	DrawArrayBackgrounds(C,vkbButtons5);

	return Super.ScreenOnDrawPre(C);
}

/*
function bool ScreenOnDraw(Canvas C)
{
	local float X, Y, XL;

	if ((FocusedControl != None) && (FocusedControl != hbtnA) && (FocusedControl != hbtnB) && (FocusedControl != hbtnX) && (FocusedControl != hbtnY))
	{
		XL = HorizontalOffset(0.003125);
		X = FocusedControl.HorizontalOffset(0) - XL;
		XL = XL + FocusedControl.HorizontalOffset(1) - X;
		Y = FocusedControl.VerticalOffset(1.0);

		DrawTheThinRedLine(Controller, C, X, Y, XL);
	}

	return Super.ScreenOnDraw(C);	// still do the other stuff
}
*/
function UpdateArrayCaptions()
{
	if (bSymbols)
	{
		if (bShift)
		{
			if (StringListHasEntry(vkbCharsShiftSymbols1))
				SetArrayCaptions(vkbButtons1, vkbCharsShiftSymbols1);
			else
				SetArrayCaptions(vkbButtons1, vkbCharsSymbols1);

			if (StringListHasEntry(vkbCharsShiftSymbols2))
				SetArrayCaptions(vkbButtons2, vkbCharsShiftSymbols2);
			else
				SetArrayCaptions(vkbButtons2, vkbCharsSymbols2);

			if (StringListHasEntry(vkbCharsShiftSymbols3))
				SetArrayCaptions(vkbButtons3, vkbCharsShiftSymbols3);
			else
				SetArrayCaptions(vkbButtons3, vkbCharsSymbols3);

			if (StringListHasEntry(vkbCharsShiftSymbols4))
				SetArrayCaptions(vkbButtons4, vkbCharsShiftSymbols4);
			else
				SetArrayCaptions(vkbButtons4, vkbCharsSymbols4);
		}
		else
		{
			SetArrayCaptions(vkbButtons1, vkbCharsSymbols1);
			SetArrayCaptions(vkbButtons2, vkbCharsSymbols2);
			SetArrayCaptions(vkbButtons3, vkbCharsSymbols3);
			SetArrayCaptions(vkbButtons4, vkbCharsSymbols4);
		}
	}
	else if (bAccents)
	{
		if (bShift ^^ bCaps)
		{
			if (StringListHasEntry(vkbCharsShiftAccents1))
				SetArrayCaptions(vkbButtons1, vkbCharsShiftAccents1);
			else
				SetArrayCaptions(vkbButtons1, vkbCharsAccents1);

			if (StringListHasEntry(vkbCharsShiftAccents2))
				SetArrayCaptions(vkbButtons2, vkbCharsShiftAccents2);
			else
				SetArrayCaptions(vkbButtons2, vkbCharsAccents2);

			if (StringListHasEntry(vkbCharsShiftAccents3))
				SetArrayCaptions(vkbButtons3, vkbCharsShiftAccents3);
			else
				SetArrayCaptions(vkbButtons3, vkbCharsAccents3);

			if (StringListHasEntry(vkbCharsShiftAccents4))
				SetArrayCaptions(vkbButtons4, vkbCharsShiftAccents4);
			else
				SetArrayCaptions(vkbButtons4, vkbCharsAccents4);
		}
		else
		{
			SetArrayCaptions(vkbButtons1, vkbCharsAccents1);
			SetArrayCaptions(vkbButtons2, vkbCharsAccents2);
			SetArrayCaptions(vkbButtons3, vkbCharsAccents3);
			SetArrayCaptions(vkbButtons4, vkbCharsAccents4);
		}
	}
	else if (bShift && bCaps)
	{
		SetArrayCaptions(vkbButtons1, vkbCharsShift1);
		SetArrayCaptions(vkbButtons2, vkbCharsNormal2);
		SetArrayCaptions(vkbButtons3, vkbCharsNormal3);
		SetArrayCaptions(vkbButtons4, vkbCharsNormal4);
	}
	else if (bShift)
	{
		SetArrayCaptions(vkbButtons1, vkbCharsShift1);
		SetArrayCaptions(vkbButtons2, vkbCharsShift2);
		SetArrayCaptions(vkbButtons3, vkbCharsShift3);
		SetArrayCaptions(vkbButtons4, vkbCharsShift4);
	}
	else if (bCaps)
	{
		SetArrayCaptions(vkbButtons1, vkbCharsCaps1);
		SetArrayCaptions(vkbButtons2, vkbCharsCaps2);
		SetArrayCaptions(vkbButtons3, vkbCharsCaps3);
		SetArrayCaptions(vkbButtons4, vkbCharsCaps4);
	}
	else
	{
		SetArrayCaptions(vkbButtons1, vkbCharsNormal1);
		SetArrayCaptions(vkbButtons2, vkbCharsNormal2);
		SetArrayCaptions(vkbButtons3, vkbCharsNormal3);
		SetArrayCaptions(vkbButtons4, vkbCharsNormal4);
	}

	SetSpecialButtonCaptions();
}

function bool StringListHasEntry(out array<string> captions)
{
	local int i;

	for (i=0; i<captions.Length; i++)
	{
		if (captions[i] != "")
			return true;
	}

	return false;
}

function bool vkbButtonClick(GUIComponent Sender)
{
	if (GUIButton(Sender) == None)
		return false;

	if (Sender == vkbButtonDone)
	{
		Controller.CloseMenu(false);
		return true;
	}
	else if (Sender == vkbButtonAccents)
	{
		bSymbols = false;
		bAccents = !bAccents;
		UpdateArrayCaptions();
	}
	else if (Sender == vkbButtonSymbols)
	{
		bAccents = false;
		bSymbols = !bSymbols;
		UpdateArrayCaptions();
	}
	else if (Sender == vkbButtonCaps)
	{
		bCaps = !bCaps;
		UpdateArrayCaptions();
	}
	else if (Sender == vkbButtonShift)
	{
		bShift = !bShift;
		UpdateArrayCaptions();
	}
	else if (Sender == vkbButtonSpace)
	{
		editText.AddChar( " " );
	}
	else if (Sender == vkbButtonBackspace)
	{
		editText.DoBackspace();
	}
	else if (Sender == vkbButtonLeft)
	{
		editText.DoCursorLeft();
	}
	else if (Sender == vkbButtonRight)
	{
		editText.DoCursorRight();
	}
	else
	{
		editText.AddChar( GUIButton(Sender).Caption );

		// undo shift if it's pressed
		if (bShift)
		{
			bShift = !bShift;
			UpdateArrayCaptions();
		}
	}

	Controller.PlayClickSound(EClickSound.CS_Change);

	return true;
}

function OnBackspace()
{
	Controller.PlayClickSound(EClickSound.CS_Change);
	editText.DoBackspace();
}

function OnShift()
{
	Controller.PlayClickSound(EClickSound.CS_Change);
	bShift = !bShift;
	UpdateArrayCaptions();
}


function bool InternalOnKeyType(out byte Key, optional string Unicode)
{
	return editText.OnKeyType(Key, Unicode);
}

function GUIComponent vkbButtonCursor(GUIComponent start, eXControllerCodes iCode)
{
	local GUIComponent result;
	local int iRow, iCol;
	local array<GUIComponent> list;

	if (GUIButton(start) == None)
		return None;

	if (start == vkbButtonDone)
	{
		switch(iCode)
		{
		case XC_PadUp:
			result = vkbButtonShift;
			break;
		case XC_PadDown:
			result = vkbButtonAccents;
			break;
		case XC_PadLeft:
			result = vkbButtonBackspace;
			break;
		case XC_PadRight:
			result = vkbButtonSpace;
			break;
		}
	}
	else if (start == vkbButtonAccents)
	{
		switch(iCode)
		{
		case XC_PadUp:
			result = vkbButtonDone;
			break;
		case XC_PadDown:
			result = vkbButtonSymbols;
			break;
		case XC_PadLeft:
			result = vkbButtons1[9];
			break;
		case XC_PadRight:
			result = vkbButtons1[0];
			break;
		}
	}
	else if (start == vkbButtonSymbols)
	{
		switch(iCode)
		{
		case XC_PadUp:
			result = vkbButtonAccents;
			break;
		case XC_PadDown:
			result = vkbButtonCaps;
			break;
		case XC_PadLeft:
			result = vkbButtons2[9];
			break;
		case XC_PadRight:
			result = vkbButtons2[0];
			break;
		}
	}
	else if (start == vkbButtonCaps)
	{
		switch(iCode)
		{
		case XC_PadUp:
			result = vkbButtonSymbols;
			break;
		case XC_PadDown:
			result = vkbButtonShift;
			break;
		case XC_PadLeft:
			result = vkbButtons3[9];
			break;
		case XC_PadRight:
			result = vkbButtons3[0];
			break;
		}
	}
	else if (start == vkbButtonShift)
	{
		switch(iCode)
		{
		case XC_PadUp:
			result = vkbButtonCaps;
			break;
		case XC_PadDown:
			result = vkbButtonDone;
			break;
		case XC_PadLeft:
			result = vkbButtonRight;
			break;
		case XC_PadRight:
			result = vkbButtons4[0];
			break;
		}
	}
	else if (start == vkbButtonSpace)
	{
		switch(iCode)
		{
		case XC_PadUp:
			if ((iLastAlphaKeyCol >= 0) && (iLastAlphaKeyCol <= 5))
				result = vkbButtons4[iLastAlphaKeyCol];
			else
				result = vkbButtons4[0];
			break;
		case XC_PadDown:
			if ((iLastAlphaKeyCol >= 0) && (iLastAlphaKeyCol <= 5))
				result = vkbButtons1[iLastAlphaKeyCol];
			else
				result = vkbButtons1[0];
			break;
			break;
		case XC_PadLeft:
			result = vkbButtonDone;
			break;
		case XC_PadRight:
			result = vkbButtonBackspace;
			break;
		}
	}
	else if (start == vkbButtonBackspace)
	{
		switch(iCode)
		{
		case XC_PadUp:
			if ((iLastAlphaKeyCol >= 8) && (iLastAlphaKeyCol <= 9))
				result = vkbButtonRight;
			else
				result = vkbButtonLeft;
			break;
		case XC_PadDown:
			if ((iLastAlphaKeyCol >= 6) && (iLastAlphaKeyCol <= 9))
				result = vkbButtons1[iLastAlphaKeyCol];
			else
				result = vkbButtons1[6];
			break;
		case XC_PadLeft:
			result = vkbButtonSpace;
			break;
		case XC_PadRight:
			result = vkbButtonDone;
			break;
		}
	}
	else if (start == vkbButtonLeft)
	{
		switch(iCode)
		{
		case XC_PadUp:
			if (iLastAlphaKeyCol == 7)
				result = vkbButtons3[iLastAlphaKeyCol];
			else
				result = vkbButtons3[6];
			break;
		case XC_PadDown:
			result = vkbButtonBackspace;
			break;
		case XC_PadLeft:
			result = vkbButtons4[5];
			break;
		case XC_PadRight:
			result = vkbButtonRight;
			break;
		}
	}
	else if (start == vkbButtonRight)
	{
		switch(iCode)
		{
		case XC_PadUp:
			if (iLastAlphaKeyCol == 9)
				result = vkbButtons3[iLastAlphaKeyCol];
			else
				result = vkbButtons3[8];
			break;
		case XC_PadDown:
			result = vkbButtonBackspace;
			break;
		case XC_PadLeft:
			result = vkbButtonLeft;
			break;
		case XC_PadRight:
			result = vkbButtonShift;
			break;
		}
	}
	else if (FindControl(start, iRow, iCol))
	{
		GetButtonList(list, iRow);
		switch(iCode)
		{
		case XC_PadUp:
			if (iRow == 0)
			{
				if ((iCol >= 0) && (iCol <= 5))
					result = vkbButtonSpace;
				else
					result = vkbButtonBackspace;
			}
			else
			{
				GetButtonList(list, iRow-1);
				result = list[iCol];
			}
			break;
		case XC_PadDown:
			if ((iRow == 3) && (iCol >= 0) && (iCol <= 5))
			{
				result = vkbButtonSpace;
			}
			else if ((iRow == 2) && (iCol >= 6) && (iCol <= 7))
			{
				result = vkbButtonLeft;
			}
			else if ((iRow == 2) && (iCol >= 8) && (iCol <= 9))
			{
				result = vkbButtonRight;
			}
			else
			{
				GetButtonList(list, iRow+1);
				result = list[iCol];
			}
			break;
		case XC_PadLeft:
			iCol--;
			if (iCol < 0) iCol = list.Length-1;
			result = list[iCol];
			break;
		case XC_PadRight:
			iCol++;
			if (iCol >= list.Length) iCol = 0;
			result = list[iCol];
			break;
		}
	}

	if (result != None)
	{
		if (result.bDisabled || !result.bVisible)
			result = vkbButtonCursor(result, iCode);
	}

	return result;
}


function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	local GUIComponent comp;

	switch(iCode)
	{
	case XC_PadUp:
	case XC_PadDown:
	case XC_PadLeft:
	case XC_PadRight:
		comp = vkbButtonCursor(FocusedControl, iCode);
		if (comp != None)
		{
			comp.SetFocus(None);
		}
		return true;
	}

	return Super.SAB_OnXControllerEvent(Id, iCode);
}

event SetFocus(GUIComponent Who)
{
	Super.SetFocus(Who);

	FindControl(FocusedControl, iLastFocusKeyRow, iLastFocusKeyCol);

	// ok this is weird but we need to force the last alpha key if we come to one of the arrow buttons
	if ((FocusedControl == vkbButtonLeft) && ((iLastAlphaKeyCol < 6) || (iLastAlphaKeyCol > 7)))
	{
		iLastAlphaKeyCol = 6;
	}
	else if ((FocusedControl == vkbButtonRight) && ((iLastAlphaKeyCol < 8) || (iLastAlphaKeyCol > 9)))
	{
		iLastAlphaKeyCol = 8;
	}
	else if ((iLastFocusKeyCol == -1) || IsAlphaKey(FocusedControl))
	{
		iLastAlphaKeyCol = iLastFocusKeyCol;
	}

	GUILog("FocusedControl=" $GUIButton(FocusedControl).Caption $" LastAlphaKeyCol=" $iLastAlphaKeyCol $" iLastFocusKeyRow=" $iLastFocusKeyRow $" iLastFocusKeyCol=" $iLastFocusKeyCol);
}

defaultproperties
{
	ACaption="Select"

	Begin Object Class=GUIButton Name=cvkbBtnSmall
		StyleName="MenuOptionCaption"
		WinWidth=0.0625		// 40pix
		WinHeight=0.07
		WinLeft=0.09375
		WinTop=0.4
	End Object
	Begin Object Class=GUIButton Name=cvkbBtnMed
		StyleName="MenuOptionCaption"
		WinWidth=0.13125	// 80pix + 1 gap
		WinHeight=0.07
		WinLeft=0.09375
		WinTop=0.4
	End Object
	Begin Object Class=GUIButton Name=cvkbBtnMed2
		StyleName="MenuOptionLabel"
		WinWidth=0.13125	// 80pix + 1 gap
		WinHeight=0.07
		WinLeft=0.09375
		WinTop=0.4
	End Object
	Begin Object Class=GUIButton Name=cvkbBtnLg
		StyleName="MenuOptionCaption"
		WinWidth=0.26875	// 160pix + 3 gaps
		WinHeight=0.07
		WinLeft=0.09375
	End Object
	Begin Object Class=GUIButton Name=cvkbBtnGrande
		StyleName="MenuOptionCaption"
		WinWidth=0.40625	// 240pix + 5 gaps
		WinHeight=0.07
		WinLeft=0.09375
	End Object

	vkbButtons1(0)=cvkbBtnSmall
	vkbButtons1(1)=cvkbBtnSmall
	vkbButtons1(2)=cvkbBtnSmall
	vkbButtons1(3)=cvkbBtnSmall
	vkbButtons1(4)=cvkbBtnSmall
	vkbButtons1(5)=cvkbBtnSmall
	vkbButtons1(6)=cvkbBtnSmall
	vkbButtons1(7)=cvkbBtnSmall
	vkbButtons1(8)=cvkbBtnSmall
	vkbButtons1(9)=cvkbBtnSmall
	vkbButtons1(10)=cvkbBtnMed2

	vkbButtons2(0)=cvkbBtnSmall
	vkbButtons2(1)=cvkbBtnSmall
	vkbButtons2(2)=cvkbBtnSmall
	vkbButtons2(3)=cvkbBtnSmall
	vkbButtons2(4)=cvkbBtnSmall
	vkbButtons2(5)=cvkbBtnSmall
	vkbButtons2(6)=cvkbBtnSmall
	vkbButtons2(7)=cvkbBtnSmall
	vkbButtons2(8)=cvkbBtnSmall
	vkbButtons2(9)=cvkbBtnSmall
	vkbButtons2(10)=cvkbBtnMed2

	vkbButtons3(0)=cvkbBtnSmall
	vkbButtons3(1)=cvkbBtnSmall
	vkbButtons3(2)=cvkbBtnSmall
	vkbButtons3(3)=cvkbBtnSmall
	vkbButtons3(4)=cvkbBtnSmall
	vkbButtons3(5)=cvkbBtnSmall
	vkbButtons3(6)=cvkbBtnSmall
	vkbButtons3(7)=cvkbBtnSmall
	vkbButtons3(8)=cvkbBtnSmall
	vkbButtons3(9)=cvkbBtnSmall
	vkbButtons3(10)=cvkbBtnMed2

	vkbButtons4(0)=cvkbBtnSmall
	vkbButtons4(1)=cvkbBtnSmall
	vkbButtons4(2)=cvkbBtnSmall
	vkbButtons4(3)=cvkbBtnSmall
	vkbButtons4(4)=cvkbBtnSmall
	vkbButtons4(5)=cvkbBtnSmall
	vkbButtons4(6)=cvkbBtnMed
	vkbButtons4(7)=cvkbBtnMed
	vkbButtons4(8)=cvkbBtnMed2

	vkbButtons5(0)=cvkbBtnGrande
	vkbButtons5(1)=cvkbBtnLg
	vkbButtons5(2)=cvkbBtnMed2

	vkbCharsNormal1=("1","2","3","4","5","6","7","8","9","0")
	vkbCharsNormal2=("a","b","c","d","e","f","g","h","i","j")
	vkbCharsNormal3=("k","l","m","n","o","p","q","r","s","t")
	vkbCharsNormal4=("u","v","w","x","y","z")

	vkbCharsShift1=("!","@","#","$","%","^","&","*","(",")")
	vkbCharsShift2=("A","B","C","D","E","F","G","H","I","J")
	vkbCharsShift3=("K","L","M","N","O","P","Q","R","S","T")
	vkbCharsShift4=("U","V","W","X","Y","Z")

	vkbCharsCaps1=("1","2","3","4","5","6","7","8","9","0")
	vkbCharsCaps2=("A","B","C","D","E","F","G","H","I","J")
	vkbCharsCaps3=("K","L","M","N","O","P","Q","R","S","T")
	vkbCharsCaps4=("U","V","W","X","Y","Z")

	vkbCharsSymbols1=("!","@","#","$","%","^","&","*","(",")")
	vkbCharsSymbols2=("[","]","{","}","\\","|",";",":","'","<QUOT>")
	vkbCharsSymbols3=("<",">","?",",",".","/","-","_","+","=")
	vkbCharsSymbols4=("~","`","¿","¡","ª","º")
	vkbCharsShiftSymbols1=("","","","","","","","","","")
	vkbCharsShiftSymbols2=("","","","","","","","","","")
	vkbCharsShiftSymbols3=("","","","","","","","","","")
	vkbCharsShiftSymbols4=("","","","","","")

	vkbCharsAccents1=("á","à","â","ä","å","æ","é","è","ê","ë")
	vkbCharsAccents2=("í","ì","î","ï","œ","ó","ò","ô","ö","")
	vkbCharsAccents3=("ú","ù","û","ü","","","","","","")
	vkbCharsAccents4=("ç","ñ","ø","ß","","")
	vkbCharsShiftAccents1=("Á","À","Â","Ä","Å","Æ","É","È","Ê","Ë")
	vkbCharsShiftAccents2=("Í","Ì","Î","Ï","Œ","Ó","Ò","Ô","Ö","")
	vkbCharsShiftAccents3=("Ú","Ù","Û","Ü","","","","","","")
	vkbCharsShiftAccents4=("Ç","Ñ","Ø","ß","","")

	vkbStringDone="Done"
	vkbStringAccents="Accents"
	vkbStringSymbols="Symbols"
	vkbStringCaps="Caps"
	vkbStringShift="Shift"
	vkbStringSpace="Space"
	vkbStringBackspace="Backspace"
	vkbStringLeft="<--"
	vkbStringRight="-->"

	vkbButtonTop1=0.325
	vkbButtonTop2=0.405
	vkbButtonTop3=0.485
	vkbButtonTop4=0.565
	vkbButtonTop5=0.645
	vkbButtonPivot=0.09375
//	vkbButtonPivot=0.90625
	vkbButtonSpacing=0.00625

	iLastAlphaKeyCol=-1
	iLastFocusKeyRow=-1
	iLastFocusKeyCol=-1
	bPortLockedOnly=true
}
