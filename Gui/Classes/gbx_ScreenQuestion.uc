class gbx_ScreenQuestion extends gbx_ScreenABXY;

// Param2: <eScreenQuestionType> <eScreenPromptType>

enum eScreenQuestionType
{
	SQT_CUSTOM,		// presumably set up in default properties.  Nothing changes
	SQT_OK,
	SQT_BACK,
	SQT_OKBACK,
	SQT_OKCANCEL,
	SQT_YESNO,
	SQT_YESNOCANCEL,
	SQT_CONTINUEBACK,
	SQT_CONTINUE,
	SQT_CANCEL,
};

enum eScreenPromptType
{
	SPT_NONE,
	SPT_AREYOUSURE,
	SPT_AREYOUSURE_PROGRESS,
};

enum EScreenButtonLayout
{
	SBL_Default,	// default 4-button layout
	SBL_2Centered,	// A and B buttons centered horizontally.  Do not use X,Y with this layout
	SBL_1Centered,	// A button centered horizontally.  Only use A button with this layout.
};

var() Automated GUILabel		lblTextPrompt;
var() eScreenQuestionType		QuestionType;
var() eScreenPromptType			PromptType;
var() localized string			StringAutoTextPrompt;		// automatically filled into lblTextPrompt

var() localized String			StringAreYouSure;
var() localized String			StringProgressLost;

Delegate bool OnAnswer(string answer)
{
	return true;
}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = SQ_OnAButton;
	OnBButtonEvent = SQ_OnBButton;
	OnXButtonEvent = SQ_OnXButton;

	SetQuestionType(QuestionType);
}

event HandleParameters(string Param1, string Param2)
{
	local string s;

	Super.HandleParameters(Param1, Param2);

	if (Param2 != "")
	{
		s = ParseToken( Param2 );

		if (s == "OK")					SetQuestionType(SQT_OK);
		else if (s == "BACK")			SetQuestionType(SQT_BACK);
		else if (s == "OKCANCEL")		SetQuestionType(SQT_OKCANCEL);
		else if (s == "OKBACK")			SetQuestionType(SQT_OKBACK);
		else if (s == "YESNO")			SetQuestionType(SQT_YESNO);
		else if (s == "YESNOCANCEL")	SetQuestionType(SQT_YESNOCANCEL);
		else if (s == "CONTINUEBACK")	SetQuestionType(SQT_CONTINUEBACK);
		else if (s == "CONTINUE")		SetQuestionType(SQT_CONTINUE);
		else if (s == "CUSTOM")			SetQuestionType(SQT_CUSTOM);
		else if (s == "CANCEL")			SetQuestionType(SQT_CANCEL);
		
		s = ParseToken( Param2 );
		if (s == "NONE") PromptType = SPT_NONE;
		else if (s == "AREYOUSURE") PromptType = SPT_AREYOUSURE;
		else if (s == "AREYOUSURE_PROGRESS") PromptType = SPT_AREYOUSURE_PROGRESS;
	}


	if (StringAutoTextPrompt != "")
		SetTextPrompt(StringAutoTextPrompt);
}

function SetQuestionType(eScreenQuestionType newQT)
{
	QuestionType = newQT;

	// set up the prompt buttons
	switch(QuestionType)
	{
	case SQT_OK:
		SetupAButton(StringOk);
		SetupBButton();
		SetupXButton();
		break;
	case SQT_BACK:
		SetupAButton();
		SetupBButton(StringBack);
		SetupXButton();
		hBtnB.SetFocus(None);
		break;
	case SQT_OKBACK:
		SetupAButton(StringOk);
		SetupBButton(StringBack);
		SetupXButton();
		hBtnB.SetFocus(None);
		break;
	case SQT_OKCANCEL:
		SetupAButton(StringOk);
		SetupBButton(StringCancel);
		SetupXButton();
		hBtnB.SetFocus(None);
		break;
	case SQT_YESNO:
		SetupAButton(StringYes);
		SetupBButton(StringNo);
		SetupXButton();
		hBtnB.SetFocus(None);
		break;
	case SQT_YESNOCANCEL:
		SetupAButton(StringYes);
		SetupBButton(StringCancel);
		SetupXButton(StringNo);
		hBtnB.SetFocus(None);
		break;
	case SQT_CONTINUEBACK:
		SetupAButton(StringContinue);
		SetupBButton(StringBack);
		SetupXButton();
		hBtnB.SetFocus(None);
		break;
	case SQT_CONTINUE:
		SetupAButton(StringContinue);
		SetupBButton();
		SetupXButton();
		break;
	case SQT_CANCEL:
		SetupAButton();
		SetupBButton(StringCancel);
		SetupXButton();
		hBtnB.SetFocus(None);
		break;

	case SQT_CUSTOM:
		break;
	}
}

function SetTextPrompt(string s)
{
	switch(PromptType)
	{
	case SPT_AREYOUSURE_PROGRESS:
		if ((PlayerOwner().Level.NetMode == NM_Standalone) && !PlayerOwner().Level.IsMenuMap())
			s = s @ StringProgressLost;

	// fall on through
	case SPT_AREYOUSURE:
		s = s @ StringAreYouSure;
		break;
	}

	lblTextPrompt.Caption = s;

	ReplacePromptText("<TITLENAME>", StringBiA);
}

function SetButtonLayout(EScreenButtonLayout newButtonLayout)
{
	switch(newButtonLayout)
	{
	case SBL_Default:
		hbtnA.SetLeft(default.hBtnA.WinLeft);
		hbtnA.SetWidth(default.hBtnA.WinWidth);
		hbtnB.SetLeft(default.hBtnB.WinLeft);
		hbtnB.SetWidth(default.hbtnB.WinWidth);
		break;
	case SBL_2Centered:
		hbtnA.SetLeft(0.1);
		hbtnA.SetWidth(0.35);
		hbtnB.SetLeft(0.55);
		hbtnB.SetWidth(0.35);
		break;
	case SBL_1Centered:
		hbtnA.SetLeft(0.3);
		hbtnA.SetWidth(0.40);
		break;
	}
}

function ReplacePromptText(string Replace, string With)
{
    ReplaceText( lblTextPrompt.Caption, Replace, With );
}

final function SQ_OnAButton()
{
	local bool result;

	result = true;
	switch(QuestionType)
	{
	case SQT_OKCANCEL:
	case SQT_OK:
	case SQT_OKBACK:
		result = OnAnswer("OK");
		break;
	case SQT_YESNO:
	case SQT_YESNOCANCEL:
		result = OnAnswer("YES");
		break;
	case SQT_CONTINUE:
	case SQT_CONTINUEBACK:
		result = OnAnswer("CONTINUE");
		break;

	case SQT_CANCEL:
	case SQT_CUSTOM:
		result = OnAnswer("A");
		break;
	}

	if (result)
		BaseOnAButton();
}
final function SQ_OnBButton()
{
	local bool result;

	result = true;
	switch(QuestionType)
	{
	case SQT_CANCEL:
	case SQT_OKCANCEL:
	case SQT_YESNOCANCEL:
		result = OnAnswer("CANCEL");
		break;
	case SQT_YESNO:
		result = OnAnswer("NO");
		break;
	case SQT_BACK:
	case SQT_CONTINUEBACK:
	case SQT_OKBACK:
		result = OnAnswer("BACK");
		break;

	case SQT_OK:
	case SQT_CUSTOM:
	case SQT_CONTINUE:
		result = OnAnswer("B");
		break;
	}

	if (result)
		BaseOnBButton();
}
final function SQ_OnXButton()
{
	local bool result;

	result = true;
	switch(QuestionType)
	{
	case SQT_YESNOCANCEL:
		result = OnAnswer("NO");
		break;

	case SQT_CANCEL:
	case SQT_CONTINUEBACK:
	case SQT_YESNO:
	case SQT_OKCANCEL:
	case SQT_OKBACK:
	case SQT_OK:
	case SQT_CUSTOM:
	case SQT_CONTINUE:
		result = OnAnswer("X");
		break;
	}

	if (result)
		Controller.CloseMenu(false);
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return false;
}

defaultproperties
{
    ScreenTitle="Please Confirm"

	Background=Texture'WhiteTexture'
	BackgroundColor=(R=13,G=5,B=8,A=235)
	BackgroundRStyle=MSTY_Alpha
	bHideParent=false

	Begin Object Class=GUILabel Name=cTextPrompt
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		bAcceptsInput=false;
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.50000
		WinLeft=0.100000
		WinTop=0.200000
	End Object
	lblTextPrompt=cTextPrompt

    StringAreYouSure="Are you sure?"
	StringProgressLost="Progress will only be saved up to the last checkpoint."

	BCaption=""
	QuestionType=SQT_Custom
	PromptType=SPT_None
	StringAutoTextPrompt=""
}