class gbx_LiveGamerFeedbackConfirm extends gbx_ScreenQuestion;

var() Automated GUILabel			lblFeedbackPrompt;
var automated array<moLabel>		ComplaintInfo;
var localized array<string>			ComplaintInfoCaptions;
var localized string				FeedbackInfo;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;

	Super.InitComponent(MyController, MyOwner);

	for (i=0; i<ComplaintInfo.Length; i++)
	{
		ComplaintInfo[i].MyLabel2.bForceCaps = true;
		ComplaintInfo[i].SetCaption(ComplaintInfoCaptions[i]);
	}

	ComplaintInfo[2].SetText(StringBiA);

	lblFeedbackPrompt.SetCaption(FeedbackInfo);
	LayoutControlArray(ComplaintInfo, 0.17, 0.0, LA_Left_Top);
	MapControls();
	FocusFirst(none);
}

function SetUp(out Gamer G, String FeedbackText)
{
	ComplaintInfo[0].SetText(FeedbackText);
	ComplaintInfo[1].SetText(G.Gamertag);
}

defaultproperties
{
	PagePlayerIndex=-3
	ScreenTitle="Feedback Confirm"

	QuestionType=SQT_YESNO
	PromptType=SPT_None
	bHideParent=true

	Begin Object Class=moLabel Name=cComplaintInfo
		CompStyle="MenuOptionLabel"
		LabelJustification=TXTA_Center
		CaptionWidth=0.50
		ComponentWidth=0.40
		WinWidth=0.7000000
		WinHeight=0.1000
		WinLeft=0.1500000
		WinTop=0.28000
		bHeightFromComponent=false
		bVerticalLayout=true
		bNeverFocus=true
		bTabStop=false
	End Object

	ComplaintInfo(0)=cComplaintInfo
	ComplaintInfo(1)=cComplaintInfo
	ComplaintInfo(2)=cComplaintInfo

	ComplaintInfoCaptions(0)="Complaint"
	ComplaintInfoCaptions(1)="Gamertag"
	ComplaintInfoCaptions(2)="Game Name"

	FeedbackInfo="The Xbox Live community is managed by its users.  Multiple reports from other users about this Gamer can lead to Voice Banning, Lockout, and Account Termination.  Do you wish to proceed with your complaint?"
	Begin Object Class=GUILabel Name=cFeedbackPrompt
		StyleName="TextLabel"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bMultiLine=true
		bTabStop=false
		bForceCaps=true
		WinWidth=0.800000
		WinHeight=0.200000
		WinLeft=0.100000
		WinTop=0.580000
	End Object
	lblFeedbackPrompt=cFeedbackPrompt
}
