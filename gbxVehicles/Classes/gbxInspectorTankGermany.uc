class gbxInspectorTankGermany extends gbxInspectorPawn;

var float TankPortraitOffset;
var float TankPortraitOffsetNoCommander;
var float myNameScaleNoCommander;

simulated static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	local gbxPawn drawPawn;
	local Tank drawTank;
	local float tankOffset;

	if( drawObject.IsA('Unit') )
	{
		drawTank = Tank( Unit(drawObject).Members[0] );
	}
	else
	{
		drawTank = Tank(drawObject);
	}

	if( drawTank == None )
		return;

	drawPawn = drawTank.CommanderPawn;

	//Log( "********* Tank Inspector Status *********", 'SJP' );
	//Log( "Tank           = "$drawTank, 'SJP' );
	//Log( "Tank Portrait  = "$drawTank.Portrait, 'SJP' );
	//Log( "Tank Name      = "$drawTank.CharacterName, 'SJP' );
	//Log( "Cmdr           = "$drawPawn, 'SJP' );
	//Log( "Cmdr Portrait  = "$drawPawn.Portrait, 'SJP' );
	//Log( "Cmdr Name      = "$drawPawn.CharacterName, 'SJP' );

	// Don't draw this panel if there is no portrait
	if( drawTank == None || drawTank.Portrait == None )
	{
		return;
	}

	tankOffset = default.TankPortraitOffset;

	if (nPass == 0)
	{
		DrawStylizedBackground(Canvas, mgr.myHud, offsetX, offsetY, alpha);

		// First draw the tank commander

		if( drawPawn != None && drawPawn.Portrait != None )
		{
			// DrawPawnHealthBar( Canvas, drawPawn, mgr.myHud, offsetX + 4, offsetY + 2, alpha, 62, 20, true );

			Canvas.SetDrawColor(255,255,255,255 * alpha);
			Canvas.SetPos((offsetX+8)*mgr.myHud.ScaleX, (offsetY-25)*mgr.myHud.ScaleY);
			Canvas.DrawTile(drawPawn.Portrait, 64*mgr.myHud.ScaleX, 64*mgr.myHud.ScaleY, 0, 0, 64, 64);
		}
		else
		{
			tankOffset = default.TankPortraitOffsetNoCommander;
		}

		// Now draw the tank
		Canvas.SetPos( ( offsetX + tankOffset ) * mgr.myHud.ScaleX, ( offsetY - 17 ) * mgr.myHud.ScaleY );

		Canvas.SetDrawColor(255,255,255,255 * alpha);
		Canvas.DrawTile( drawTank.Portrait, 64 * mgr.myHud.ScaleX, 64 * mgr.myHud.ScaleY, 0, 0, 64, 64 );
	}
	else if (nPass == 1 && mgr.myHud.Level.NetMode == NM_Standalone )
	{
		Canvas.DrawColor = mgr.myHud.WhiteColor;
		Canvas.DrawColor.A = 255 * alpha;
		Canvas.Font = mgr.myHud.WargameFont;

		DrawGenericText(Canvas, mgr.myHud, drawTank.CharacterName,
						offsetX+6, offsetY+Default.myHeight-24, Default.myNameScaleNoCommander * 0.85f,, TJ_LEFT_TOP);
	}
}

defaultproperties
{
	TankPortraitOffset=58.0
	TankPortraitOffsetNoCommander=30.0
	myNameScale=0.5
	myNameScaleNoCommander=0.9
}