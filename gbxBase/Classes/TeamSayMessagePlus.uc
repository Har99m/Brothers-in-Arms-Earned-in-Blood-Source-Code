class TeamSayMessagePlus extends StringMessagePlus;

var color USColor, DEColor;


static function RenderComplexMessage(
	Canvas Canvas,
	out float XL,
	out float YL,
	optional string MessageString,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	local string LocationName;

	if (RelatedPRI_1 == None)
		return;

	Canvas.SetDrawColor(0,255,0);
	Canvas.DrawText( RelatedPRI_1.GetHumanReadableName() $ " ", False );
	Canvas.SetPos( Canvas.CurX, Canvas.CurY - YL );
	LocationName = RelatedPRI_1.GetLocationName();

	if (LocationName != "")
	{
		Canvas.SetDrawColor(0,128,255);
		Canvas.DrawText( " ("$LocationName$"):", False );
	}
	else
		Canvas.DrawText( ": ", False );
	Canvas.SetPos( Canvas.CurX, Canvas.CurY - YL );
	Canvas.SetDrawColor(0,128,0);
	Canvas.DrawText( MessageString, False );
}

static function string AssembleString(
	HUD myHUD,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional String MessageString
	)
{
	local string PlayerName;
	local string TeamName;

	if ( RelatedPRI_1 == None )
		return "";

	PlayerName = RelatedPRI_1.GetHumanReadableName();
	TeamName = RelatedPRI_1.Team.GetHumanReadableName();

	if ( PlayerName == "" || TeamName == "")
		return "";

	return PlayerName $ " (" $ TeamName $ "): " $ MessageString;
}

static function color GetConsoleColor( PlayerReplicationInfo RelatedPRI_1 )
{
	if ( (RelatedPRI_1 == None) || (RelatedPRI_1.Team == None) )
		return default.DrawColor;

	if ( ETeamIdentifier(RelatedPRI_1.Team.TeamIndex) == TEAM_US )
	{
		return default.USColor;
	}
	else if ( ETeamIdentifier(RelatedPRI_1.Team.TeamIndex) == TEAM_German )
	{
		return default.DEColor;
	}
	else
	{
		return default.DrawColor;
	}
}

defaultproperties
{
	bBeep=true
	bComplexString=True
	DrawColor=(R=181,G=181,B=153,A=255)
	USColor=(R=107,G=186,B=74,A=255)
	DEColor=(R=214,G=81,B=41,A=255)
	LifeTime=6
}
