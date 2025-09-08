
class gbx_LiveVoicePlaybackOptions extends gbx_LiveGamerScreen;


var() localized String 			StringDeleteMessageInvite;
var() localized String 			StringBlockMessageInvite;

var() localized String 			StringDeleteMessageRequest;
var() localized String 			StringBlockMessageRequest;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	SetupAButton(StringSelect);
}

function SetUp(out Gamer G)
{
	Super.SetUp(G);

	InitOptions();
	DoComponentLayout();
}

// =======================================================================================================================================================
// input handler
// =======================================================================================================================================================
function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
	case 0:
		if( CurrentGamer.bIsFriend == 0 )
		{
			OpenConfirmDialog(StringDeleteMessageRequest, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REQUEST DECLINE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_DECLINE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		}
		else
		{
			OpenConfirmDialog(StringDeleteMessageInvite, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "INVITE DECLINE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_INVITE_DECLINE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		}
		return true;

	case 1:
		if( CurrentGamer.bIsFriend == 0 )
		{
			OpenConfirmDialog(StringBlockMessageRequest, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REQUEST BLOCK GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_BLOCK_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		}
		else
		{
			OpenConfirmDialog(StringBlockMessageInvite, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "FRIEND REMOVE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_REMOVE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		}
		return true;

	case 2:
		OpenFeedbackDialog("GUI.gbx_LiveVoiceFeedback");
		return true;
	}

	return false;
}

function InitOptions()
{
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveVoiceFeedback");
}

defaultproperties
{
	ScreenTitle="Message Options"
	PagePlayerIndex=-3
	LayoutPivotPoint=0.55
	LayoutSpacing=0.005
	LayoutPivotStyle=LA_Center

	MyComponents(0)=cBtnOption
	MyComponents(1)=cBtnOption
	MyComponents(2)=cBtnOption

	MyCaptions(0)="Delete Message"
	MyCaptions(1)="Block Message"
	MyCaptions(2)="Send Feedback"

	StringInfoHeader="Message From :"
	StringDeleteMessageInvite="Deleting this message will also decline the game invitation from <GAMER>.  Really delete this message?"
	StringBlockMessageInvite="Blocking this message will remove <GAMER> from your friends list.  Really block this message?"

	StringDeleteMessageRequest="Deleting this message will also decline the friend request from <GAMER>.  Really delete this message?"
	StringBlockMessageRequest="Blocking this message will block all future friend requests from <GAMER>.  Really block this message?"
}


