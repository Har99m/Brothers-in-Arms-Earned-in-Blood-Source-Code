// GEARBOX 2004-12-11 JWS created
// Used to display MP Training Messages
class gbxMPTrainingMessage extends LocalMessage;

var string GeneralMessageFile;
var string GeneralSkirmishMessageFile;

var string GeneralHintSection;
var string HintCaption;
var string USHintSection;
var string DEHintSection;

// Switch values: 0 = General Message, 1 = Mission Message
static simulated function ClientReceive( 
	PlayerController P,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	local gbxHUD HUD;
	local string HintText;
	local string ButtonizedText;

	HUD = gbxHUD(P.MyHud);

	HintText = GetRandomHintText(P, Switch);
	ButtonizedText = HUD.ConvertToButtonizedMessage(HintText);

	if (Switch == 1)
	{
	        // Mission-specific messages are displayed in-game
		if (gbxPlayerController(P).bDisplayMPMissionHints)
		{
			HUD.SetTrainingText(ButtonizedText, default.Lifetime, true);
		}
	}
	else 
	{
		// General messages goto the PlayerController's ProgressMessages array for display during load
		P.SetProgressMessage(2, ButtonizedText, class'Canvas'.Static.MakeColor(255,255,255));
	}

}

static function GetHintFileAndSection(PlayerController P, int Type, out string File, out string HintSection)
{
	if (Type == 0)
	{
		File = default.GeneralMessageFile;
		HintSection = default.GeneralHintSection;
	}
	else if (Type == 1)
	{
		File = "";

		if (P.PlayerReplicationInfo.Team.TeamIndex == ETeamIdentifier.TEAM_US)
		{
			HintSection = default.USHintSection;
		}
		else if (P.PlayerReplicationInfo.Team.TeamIndex == ETeamIdentifier.TEAM_German)
		{
			HintSection = default.DEHintSection;
		}
	}
	else
	{
		File = default.GeneralSkirmishMessageFile;
		HintSection = default.GeneralHintSection;
	}
}

static function string GetRandomHintText(PlayerController P, int Type)
{
	local string File;
	local string HintSection;

	local LevelInfo TheLevel;
	local int Count;
	local int Index;

	local string HintName;
	local string Caption;
	local string Text;

	GetHintFileAndSection(P, Type, File, HintSection);

	TheLevel = P.Level;
	Count = int(TheLevel.S_Localize("HintCount", File, HintSection));
	Index = Rand(Count);

	//Log("MPTrainingMessage Select File = " $ File $ " Section = " $ HintSection $ " Count = " $ Count $ " Index = " $ Index, 'JWS');

	HintName = "Hint" $ Index;
	Caption = TheLevel.S_Localize(default.HintCaption, File, HintSection);
	Text = Caption $ TheLevel.S_Localize(HintName, File, HintSection);

	//Log("MPTrainingMessage Return HintName = " $ HintName $ " Text = " $ Text, 'JWS');

	return Text;
}

defaultproperties
{
	GeneralMessageFile="S_MP_HINTS"
	GeneralSkirmishMessageFile="S_SKR_HINTS"

	GeneralHintSection = "HINTS"
	HintCaption="HintCaption"
	USHintSection = "USHINTS"
	DEHintSection = "DEHINTS"

	Lifetime = 8
}