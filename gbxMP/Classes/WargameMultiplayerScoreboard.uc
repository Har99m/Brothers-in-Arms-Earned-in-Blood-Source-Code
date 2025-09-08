// GEARBOX 2004-10-11 JWS created
// This stole a lot of things from WargameScoreboard.
// However, I didn't base it on that class because there is
// a lot of stuff I don't want, and there isn't time for a
// proper refactoring...
class WargameMultiplayerScoreboard extends Scoreboard;

var Font ScoreboardFont;
var() float FontScaleX;
var() float FontScaleY;
var() float LineIndentX;
var() float LineSpacingY;

// stuff I got from WargameScoreboard
const MAXPLAYERS=4;
var() localized string      PlayerText;
var() localized string      PointsText;
var() localized string      PingText;
var() localized string		NetText;
var() localized string      FooterText;
var() localized string		AssaultText;
var() localized string		BaseText;
var() localized string		PlayerTotalText;
var() localized string		AlliesTotalText;
var() localized string		GermanTotalText;
var() localized string		NameText;
var() localized string		KillsText;

var localized string		OutText;

// gamestats
var() localized String		MapName, Spacer;

var() Color TextColor;
var() Color BoxColor;
var() Color OwnerColor;
var Color					PlayerColors[5];

var Canvas.CanvasIcon		IconUSA;
var Canvas.CanvasIcon		IconGerman;
var Canvas.CanvasIcon		IconBackUSA;
var Canvas.CanvasIcon		IconBackGerman;

var Material BoxMaterial;
var float BoxU, BoxV, BoxUL, BoxVL, BoxBU, BoxBV;

var() float TeamBoxHeightPercentage;
var() float TeamBoxXEdgeOffsetPercentage;
var() float TeamBoxXCenterOffsetPercentage;
var() float TeamBoxYOffsetPercentage;

simulated function UpdatePrecacheMaterials()
{
 	if ( BoxMaterial != None )
	{
		Level.AddPrecacheMaterial( BoxMaterial );
	}
}

simulated function SortPRIArray()
{
	// do nothing, since we aren't drawing a normal sorted scoreboard...
}

simulated event UpdateScoreBoard(Canvas Canvas, float ScaleX, float ScaleY, optional bool bSimplified)
{
	DrawMPTeam(Canvas, ScaleX, ScaleY, ETeamIdentifier.TEAM_US);
	DrawMPTeam(Canvas, ScaleX, ScaleY, ETeamIdentifier.TEAM_German);
}

// bDisplayType:
// 0 -- default value (to draw one team appropriately for both to be displayed e.g. end game scoreboard.
// 1 -- draw just that team, in non-splitscreen mode.
// 2 -- draw just that team, in horizontal splitscreen mode.
// 3 -- draw just that team, in vertical splitscreen mode.

simulated function DrawMPTeam(Canvas Canvas, float ScaleX, float ScaleY, ETeamIdentifier team, optional int bDisplayType )
{
	local PlayerReplicationInfo PRI, Player1, Player2;
	local bool bSplitSingleTeam;
	local TeamInfo TeamInfo;
	local float BoxXPos, BoxYPos, BoxSizeX, BoxSizeY;
	local float BoxXPos2;
//	local float TextX, TextY; // debug only
	local float TextWidth, TextHeight;
	local float TextScaleX, TextScaleY;
	local float StartX, StartY, EndX, EndY;
	local float TotalScore;
	local string TotalString;
	local color PrevColor;

	PrevColor = Canvas.DrawColor;

	if (team == ETeamIdentifier.TEAM_None)
	{
		return;
	}

	ForEach DynamicActors(class'PlayerReplicationInfo',PRI)
	{
		if ( PRI != None && !PRI.bBot && PRI.Team.TeamIndex == team )
		{
			if (PRI.TeamID == 0)
			{
				Player1 = PRI;
			}
			else
			{
				Player2 = PRI;
			}
		}
	}

	//======== begin debug code - draws left, center, and right bars
//		Canvas.DrawColor = OwnerColor;
//		Canvas.SetPos( 0, 0);
//		Canvas.DrawVertical( (0.0375)*Canvas.ClipX, Canvas.ClipY);
//		Canvas.SetPos( 0, 0);
//		Canvas.DrawVertical( (1.0 - 0.0375)*Canvas.ClipX, Canvas.ClipY);
//		Canvas.SetPos( 0, 0);
//		Canvas.DrawVertical( 0.5*Canvas.ClipX, Canvas.ClipY);
	//======== end debug code

	// Draw the background for the team
	BoxXPos  = -3;	// drop off screen to the edges
	BoxYPos  = Canvas.ClipY * TeamBoxYOffsetPercentage;
	BoxSizeX = (Canvas.ClipX * 0.5) - BoxXPos - (Canvas.ClipX * (TeamBoxXCenterOffsetPercentage / 2));
	BoxSizeY = Canvas.ClipY * TeamBoxHeightPercentage;

	bSplitSingleTeam = false;
	if (bDisplayType == 0)
	{
		// German team draws to the right of US team
		if (team == ETeamIdentifier.TEAM_German)
		{
			BoxXPos = -BoxXPos + BoxSizeX + (Canvas.ClipX * TeamBoxXCenterOffsetPercentage);
		}
	}
	else
	{
		if (bDisplayType == 2 && Player1 != None && Player2 != None)
		{
			// setup 2nd box for horizontal splitscreen 2-player case.
			BoxXPos2 = -BoxXPos + BoxSizeX + (Canvas.ClipX * TeamBoxXCenterOffsetPercentage);
			bSplitSingleTeam = true;
		}
		else
		{
			// when displaying just one scoreboard
			// average the german and american boxes
			BoxXPos = (BoxXPos + -BoxXPos + BoxSizeX + (Canvas.ClipX * TeamBoxXCenterOffsetPercentage))/2;
		}
	}

	if (bDisplayType == 3)
	{
		// the vertical case needs the width for displaying text.
		BoxXPos -= BoxSizeX * 0.2;
		BoxSizeX *= 1.4;
	}

	Canvas.Style = ERenderStyle.STY_Alpha;

	if (bDisplayType != 0)
		Canvas.DrawColor.A = 0.5 * Canvas.DrawColor.A;

	// draw team icons behind the backdrop
	StartX = (BoxXPos + 0.5*BoxSizeX);
	StartY = (BoxYPos + 0.5*BoxSizeY);

	if (bDisplayType == 0)
	{
		if (team == ETeamIdentifier.TEAM_German)
		{
			Canvas.DrawCanvasIconComposite(	StartX, StartY,
								5.0*ScaleX, 5.0*ScaleY,
								IconGerman, IconBackGerman );
		}
		else
		{
			Canvas.DrawCanvasIconComposite(	StartX, StartY,
								5.0*ScaleX, 5.0*ScaleY,
								IconUSA, IconBackUSA );
		}
	}

	// draw the backdrop
	Canvas.DrawColor = BoxColor ;
	if (bDisplayType != 0)
		Canvas.DrawColor.A = 0.5 * Canvas.DrawColor.A;

	Canvas.SetPos(BoxXPos, BoxYPos);
	Canvas.DrawTileTiledClip( BoxMaterial, BoxSizeX, BoxSizeY, BoxU, BoxV, BoxUL, BoxVL, BoxBU, BoxBV);

	if (bSplitSingleTeam)
	{
		Canvas.SetPos(BoxXPos2, BoxYPos);
		Canvas.DrawTileTiledClip( BoxMaterial, BoxSizeX, BoxSizeY, BoxU, BoxV, BoxUL, BoxVL, BoxBU, BoxBV);
	}

	// calculate scales, sizes
	Canvas.Font = ScoreboardFont;
	TextScaleX = FontScaleX*ScaleX;
	TextScaleY = FontScaleY*ScaleY;
	Canvas.StrLen("Test", TextWidth, TextHeight, TextScaleX, TextScaleY);

	// draw the thin brown line technology separator.
	if (bDisplayType == 0)
		Canvas.DrawColor.A = 255;
	
	Canvas.SetPos(BoxXPos, BoxYPos + 1.25*LineSpacingY*Canvas.ClipY + TextHeight);
	Canvas.DrawTileTiledClip(	BoxMaterial, 
							BoxSizeX, 6 * ScaleY, 
							BoxU, BoxV, BoxUL, BoxVL,
							BoxBU, BoxBV);

	if (bSplitSingleTeam)
	{
		Canvas.SetPos(BoxXPos2, BoxYPos + 1.25*LineSpacingY*Canvas.ClipY + TextHeight);
		Canvas.DrawTileTiledClip(	BoxMaterial, 
								BoxSizeX, 6 * ScaleY, 
								BoxU, BoxV, BoxUL, BoxVL,
								BoxBU, BoxBV);	
	}

	if (bDisplayType != 0)
		Canvas.DrawColor.A = 255;

	// Setup for drawing the player and fireteam data
	BoxXPos  = Canvas.ClipX * TeamBoxXEdgeOffsetPercentage;
	BoxSizeX = (Canvas.ClipX * 0.5) - BoxXPos - (Canvas.ClipX * (TeamBoxXCenterOffsetPercentage / 2));

	if (bDisplayType == 0)
	{
		if (team == ETeamIdentifier.TEAM_German)
		{
			BoxXPos = BoxXPos + BoxSizeX + (Canvas.ClipX * TeamBoxXCenterOffsetPercentage);
		}
	}
	else
	{
		if (bSplitSingleTeam)
		{
			BoxXPos2 = BoxXPos + BoxSizeX + (Canvas.ClipX * TeamBoxXCenterOffsetPercentage);
		}
		else
		{
			// when displaying just one scoreboard
			// average the german and american boxes
			BoxXPos = (BoxXPos + BoxXPos + BoxSizeX + (Canvas.ClipX * TeamBoxXCenterOffsetPercentage))/2;
		}
	}

	if (bDisplayType == 3)
	{
		// the vertical case needs the width for displaying text.
		BoxXPos -= BoxSizeX * 0.2;
		BoxSizeX *= 1.4;
	}

	Canvas.DrawColor = TextColor;

	//======== begin debug code - draws filler lines of text
//		TextX = BoxXPos + LineIndentX*Canvas.ClipX;
//		TextY = BoxYPos + LineSpacingY*Canvas.ClipY;
//		
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("Header", false, TextScaleX, TextScaleY);
//
//		TextY += 1.5*(LineSpacingY*Canvas.ClipY) + TextHeight;
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("WWWWWWWWWWWWWWW", false, TextScaleX, TextScaleY);
//
//		TextY += LineSpacingY*Canvas.ClipY + TextHeight;
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("TestTestTestTest", false, TextScaleX, TextScaleY);
//
//		TextY += LineSpacingY*Canvas.ClipY + TextHeight;
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("TestTestTestTest", false, TextScaleX, TextScaleY);
//
//		TextY += LineSpacingY*Canvas.ClipY + TextHeight;
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("TestTestTestTest", false, TextScaleX, TextScaleY);
//
//		TextY += LineSpacingY*Canvas.ClipY + TextHeight;
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("TestTestTestTest", false, TextScaleX, TextScaleY);
//
//		TextY += LineSpacingY*Canvas.ClipY + TextHeight;
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("TestTestTestTest", false, TextScaleX, TextScaleY);
//
//		TextY += LineSpacingY*Canvas.ClipY + TextHeight;
//		Canvas.SetPos(TextX, TextY);
//		Canvas.DrawText("TestTestTestTest", false, TextScaleX, TextScaleY);
	//======== end debug code

	StartX = BoxXPos + LineIndentX*Canvas.ClipX;
	StartY = BoxYPos + LineSpacingY*Canvas.ClipY;
	EndX = BoxXPos + BoxSizeX - LineIndentX*Canvas.ClipX;
	EndY = BoxYPos + BoxSizeY - LineSpacingY*Canvas.ClipY;

	StartY = DrawHeader(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight);

	if (Player1 != None)
	{
		StartY = DrawPlayer(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight, Player1, Player2 != None, bDisplayType != 0);
	}

	if (Player2 != None)
	{
		if (bSplitSingleTeam)
		{
			// reset the stuff for the other box.
			StartX = BoxXPos2 + LineIndentX*Canvas.ClipX;
			StartY = BoxYPos + LineSpacingY*Canvas.ClipY;
			EndX = BoxXPos2 + BoxSizeX - LineIndentX*Canvas.ClipX;
			EndY = BoxYPos + BoxSizeY - LineSpacingY*Canvas.ClipY;
			StartY = DrawHeader(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight);
		}

		StartY = DrawPlayer(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight, Player2, Player1 != None, bDisplayType != 0);
	}

	if (team == ETeamIdentifier.TEAM_US)
	{
		TotalString = AlliesTotalText;
	}
	else if (team == ETeamIdentifier.TEAM_GERMAN)
	{
		TotalString = GermanTotalText;
	}

	ForEach DynamicActors(class'TeamInfo',TeamInfo)
	{
		if (TeamInfo.TeamIndex == team)
		{
			TotalScore = TeamInfo.Score;
			break;
		}
	}

	Canvas.DrawColor = TextColor;
	StartY = EndY - (LineSpacingY*Canvas.ClipY + TextHeight);
	StartY = DrawTotalScore(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight, TotalString, TotalScore);

	Canvas.DrawColor = PrevColor;
}

simulated function float DrawPlayer(Canvas Canvas, float StartX, float StartY, float EndX, float EndY, float TextScaleX, float TextScaleY, float TextWidth, float TextHeight, PlayerReplicationInfo PRI, bool bShowTotal, optional bool bShowHealth)
{
	local string name;
	local float score, PlayerTotalScore;
	local UnitReplicationInfo URI;
	local int PlayerHealth;
	local gbxPawn remotePawn;
	local int	nHealth;
	local ETeamIdentifier MyTeam;
	
	if (PRI != None)
	{
		Canvas.DrawColor = PlayerColors[pri.LobbyClientNum - 1];
		Canvas.DrawColor.A = 255;

		// Display health/alive status in complex leaderboard.
		if (bShowHealth)
		{
			if (Controller(PRI.Owner) != None && Controller(PRI.Owner).Pawn != None)
				PlayerHealth = Controller(PRI.Owner).Pawn.Health;
			else
				PlayerHealth = 0;

			if (PlayerHealth <= 0)
				Canvas.SetDrawColor(92, 92, 92);
			else if (PlayerHealth < 30)
				Canvas.SetDrawColor(185, 48, 38);
			else if (PlayerHealth < 50)
				Canvas.SetDrawColor(231,144,30);
			else if (PlayerHealth < 80)
				Canvas.SetDrawColor(144,231,30);
			else
				Canvas.SetDrawColor(21,217,11);

			Canvas.SetPos(EndX - 40 + 17/2 - 25/6, StartY);
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',25/3,48/3,142,129,25,48);
		}

		name = PRI.GetHumanReadableName() /* "Guest: WWWWWWWWWWWWWWW"*/;
		score = PRI.Score     /* 100.0 */;
		StartY = DrawNameScore(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight, name, score);

		StartX += 2*LineIndentX*Canvas.ClipX;
		PlayerTotalScore = PRI.Score;

		ForEach DynamicActors(class'UnitReplicationInfo',URI)
		{
			if ( URI != None && URI.BelongsToPlayer(PRI) )
			{
				// Display health/alive status in complex leaderboard.
				if (bShowHealth)
				{
					MyTeam = ETeamIdentifier(PRI.Team.TeamIndex);
					nHealth = -1;

					foreach DynamicActors( class'gbxPawn', remotePawn )
					{
						if ( remotePawn.MyUnit != None )
						{
							if ( URI.Type == remotePawn.MyUnit.UnitType && 
								 MyTeam == remotePawn.PawnTeam )
							{
								nHealth = remotePawn.MyUnit.GetUnitEffectiveness();
								break;
							}
						}
					}

					switch (nHealth)
					{
						// case -1 occurs when the entire unit is dead.
					case -1:
						Canvas.SetDrawColor(92, 92, 92);
						break;
						
						// cases 0-3 are consistent colors with other representations of GetUnitEffectiveness
						// but it might want to be abstracted somewhere.
					case 0:
						Canvas.SetDrawColor(185,48,38);
						break;
					case 1:
						Canvas.SetDrawColor(244,95,28);
						break;
					case 2:
						Canvas.SetDrawColor(193,188,44);
						break;
					case 3:
						Canvas.SetDrawColor(107,147,28);
						break;
					}

					Canvas.SetPos(EndX - 40, StartY);

					switch (URI.Type)
					{
						case EUnitType.UnitType_Assault:
							Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17, 17, 35, 221, 17, 17);
							break;
						case EUnitType.UnitType_Base:
							Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17, 17, 35, 204, 17, 17);
							break;
						case EUnitType.UnitType_Vehicle:
							Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17, 17, 35, 238, 17, 17);
							break;
					}
				}

				StartY = DrawFireTeam(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight, URI, PlayerTotalScore);
			}
		}

		if (bShowTotal)
		{
			Canvas.DrawColor = TextColor;

			StartY = DrawTotalScore(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight, PlayerTotalText, PlayerTotalScore);
		}
	}

	return StartY;
}

simulated function float DrawFireTeam(Canvas Canvas, float StartX, float StartY, float EndX, float EndY, float TextScaleX, float TextScaleY, float TextWidth, float TextHeight, UnitReplicationInfo URI, out float PlayerTotalScore)
{
	local string UnitText;

	switch (URI.Type)
	{
		case EUnitType.UnitType_Assault:
			UnitText = AssaultText;
			break;
		case EUnitType.UnitType_Base:
			UnitText = BaseText;
			break;
		case EUnitType.UnitType_Vehicle:
		default:
			UnitText = "";
			break;
	}

	if (UnitText != "")
	{
		StartY = DrawNameScore(Canvas, StartX, StartY, EndX, EndY, TextScaleX, TextScaleY, TextWidth, TextHeight, UnitText, URI.Score);

		PlayerTotalScore += URI.Score;
	}

	return StartY;
}

// force a float->int conversion here because DrawTextJustified draws the fractional part of the number, which is bad
simulated function float DrawNameScore(Canvas Canvas, float StartX, float StartY, float EndX, float EndY, float TextScaleX, float TextScaleY, float TextWidth, float TextHeight, string NameToDraw, int ScoreToDraw)
{
	local float XL, YL, W;

	Canvas.DrawTextJustified(ScoreToDraw, 2, StartX, StartY, EndX, StartY+TextHeight, TextScaleX, TextScaleY); // Right-justified score

	// compute length used by score, roughly
	Canvas.StrLen("XX", XL, YL, TextScaleX, TextScaleY);
	EndX -= XL;
	W = EndX - StartX;

	// see if we need to compress it
	Canvas.StrLen(NameToDraw, XL, YL, TextScaleX, TextScaleY);
	if (XL > W)
		TextScaleX *= W / (XL*1.035);

	Canvas.DrawTextJustified(NameToDraw,  0, StartX, StartY, EndX, StartY+TextHeight, TextScaleX, TextScaleY); // Left-justified name
	StartY += LineSpacingY*Canvas.ClipY + TextHeight;

	return StartY;
}

// force a float->int conversion here because DrawTextJustified draws the fractional part of the number, which is bad
simulated function float DrawHeader(Canvas Canvas, float StartX, float StartY, float EndX, float EndY, float TextScaleX, float TextScaleY, float TextWidth, float TextHeight)
{
	Canvas.DrawTextJustified(NameText,  0, StartX, StartY, EndX, StartY+TextHeight, TextScaleX, TextScaleY); // Left-justified name
	Canvas.DrawTextJustified(KillsText, 2, StartX, StartY, EndX, StartY+TextHeight, TextScaleX, TextScaleY); // Right-justified score
	StartY += 1.5*(LineSpacingY*Canvas.ClipY) + TextHeight;

	return StartY;
}

// force a float->int conversion here because DrawTextJustified draws the fractional part of the number, which is bad
simulated function float DrawTotalScore(Canvas Canvas, float StartX, float StartY, float EndX, float EndY, float TextScaleX, float TextScaleY, float TextWidth, float TextHeight, string Description, int ScoreToDraw)
{
	Canvas.DrawTextJustified(Description @ ScoreToDraw, 2, StartX, StartY, EndX, StartY+TextHeight, TextScaleX, TextScaleY); // Right-justified total
	StartY += LineSpacingY*Canvas.ClipY + TextHeight;

	return StartY;
}

defaultproperties
{
	TeamBoxHeightPercentage = 0.40
	TeamBoxXEdgeOffsetPercentage = 0.05
	TeamBoxXCenterOffsetPercentage = 0.005
	TeamBoxYOffsetPercentage = 0.25

	HUDClass=class'WargameHUD'

	ScoreboardFont = Font't_gbxfonts.WargameFont'
	FontScaleX = 0.8
	FontScaleY = 0.8
	LineIndentX = 0.025
	LineSpacingY = 0.01

	// Stuff from WargameScoreboard
    PlayerText="PLAYER"
    PointsText="SCORE"
    PingText="PING:"
	NetText="NET"
	Spacer=" "
	MapName=":   "
    FooterText="Elapsed Time:"
	AssaultText="Assault Team"
	BaseText="Fire Team"
	PlayerTotalText="Player Total"
	AlliesTotalText="Americans Total"
	GermanTotalText="Germans Total"
	NameText="Name"
	KillsText="Kills"

	TextColor = (R=255,B=255,G=255,A=255)
	OwnerColor = (R=255,B=000,G=255,A=255)
	BoxColor = (R=13,G=5,B=8,A=220)
	BoxMaterial=Material't_interface_mb.hud.interface_comp';
	BoxU=284
	BoxV=128
	BoxUL=128
	BoxVL=128
	BoxBU=32
	BoxBV=32
	OutText="OUT"

	PlayerColors(0)=(R=214,G=81,B=41,A=200)
	PlayerColors(1)=(R=134,G=106,B=201,A=200)
	PlayerColors(2)=(R=231,G=211,B=57,A=200)
	PlayerColors(3)=(R=107,G=186,B=74,A=200)
	PlayerColors(4)=(R=140,G=140,B=140,A=180)

	IconUSA=(Icon=Texture't_interface_mb.hud.interface_comp',U=276,V=99,UL=29,VL=29,DrawColor=(R=128,G=128,B=128,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconGerman=(Icon=Texture't_interface_mb.hud.interface_comp',U=305,V=99,UL=29,VL=29,DrawColor=(R=0,G=0,B=0,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconBackUSA=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=44,G=52,B=24,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconBackGerman=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=90,G=28,B=21,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
}
