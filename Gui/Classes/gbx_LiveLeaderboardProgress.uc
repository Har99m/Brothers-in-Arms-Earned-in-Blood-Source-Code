
class gbx_LiveLeaderboardProgress extends GUIPanel;

var Automated GUILabel				lblProgress;
var localized string				StringMessage;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	SetCaption(StringMessage);
}

function SetCaption(optional string S)
{
	lblProgress.SetCaption(S);
}

defaultproperties {
	StyleName="SquareBar"
	StringMessage="Loading Leaderboard Data..."

	// mission title
	Begin Object Class=GUILabel Name=clblMissionTitle
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		WinWidth=0.96
		WinHeight=0.96000
		WinLeft=0.02
		WinTop=0.02
		bNeverFocus=true
		bMultiLine=true
	End Object
	lblProgress=clblMissionTitle
}

