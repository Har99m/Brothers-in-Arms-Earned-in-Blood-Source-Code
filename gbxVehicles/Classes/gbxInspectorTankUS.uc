class gbxInspectorTankUS extends gbxInspectorPawn;

var float DeathSymbolAppearDuration;
var float DeathSymbolScaleMax;
var float DeathSymbolScaleMin;
var float TankPortraitOffset;
var float TankPortraitOffsetNoCommander;
var float myNameScaleNoCommander;

simulated static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	local gbxPawn drawPawn;
	local Tank drawTank;
	local float deathSymbolScale, deathSymbolAlpha, appearTimeProportion, tankOffset, tankAppearTimeProportion, tankDeathSymbolScale, tankDeathSymbolAlpha;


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

	// Don't draw this panel if there is no portrait
	if( drawTank == None || drawTank.Portrait == None )
	{
		return;
	}

	tankOffset = default.TankPortraitOffset;

	if (nPass == 0)
	{
		DrawStylizedBackground(Canvas, mgr.myHud, offsetX, offsetY, alpha);

		// is there a tank commander pawn for this tank?...
		if( drawPawn != None && drawPawn.Portrait != None )
		{
			DrawPawnHealthBar( Canvas, drawPawn, mgr.myHud, offsetX + 4, offsetY + 2, alpha, 62, 20, true );

			Canvas.SetDrawColor(255,255,255,255 * alpha);
			Canvas.SetPos((offsetX+26)*mgr.myHud.ScaleX, (offsetY-25)*mgr.myHud.ScaleY);
			Canvas.DrawTile(drawPawn.Portrait, 64*mgr.myHud.ScaleX, 64*mgr.myHud.ScaleY, 0, 0, 64, 64);

			// Damage overlay for commander
			DrawPortraitDamageOverlay( Canvas, drawPawn, mgr.myHud, offsetX+26, offsetY-25, alpha );

			DrawPawnHealthBar( Canvas, drawTank, mgr.myHud, offsetX + tankOffset + 60, offsetY + 2, alpha, 62, 20, true );

			// Set the offset for the tank icon
			Canvas.SetDrawColor(255,255,255,255 * alpha);
			Canvas.SetPos( ( offsetX + tankOffset ) * mgr.myHud.ScaleX, ( offsetY - 17 ) * mgr.myHud.ScaleY );
			Canvas.DrawTile( drawTank.Portrait, 64 * mgr.myHud.ScaleX, 64 * mgr.myHud.ScaleY, 0, 0, 64, 64 );

			if( drawTank.Health <= 0)  // draw 'X' just over the tank?
			{
				// Animated offset/scale/alpha death symbol

				if( timeSinceShow > 0 )
				{
					appearTimeProportion = FClamp( timeSinceShow / default.DeathSymbolAppearDuration, 0.0, 1.0 );
					deathSymbolScale = default.DeathSymbolScaleMax - appearTimeProportion * ( default.DeathSymbolScaleMax - default.DeathSymbolScaleMin );
					deathSymbolAlpha = appearTimeProportion;

					if( deathSymbolAlpha * alpha > 1.0 / 255.0 )
					{
						DrawDeathSymbol( Canvas, drawPawn, mgr.myHud, offsetX + tankOffset, offsetY - 17, deathSymbolScale, deathSymbolAlpha * alpha );
					}
				}
			}

			if ( drawPawn.Health <= 0 )  // draw 'X' just over tank commander?...
			{
				// Animated offset/scale/alpha death symbol

				if( timeSinceShow > 0 )
				{
					tankAppearTimeProportion = FClamp( timeSinceShow / default.DeathSymbolAppearDuration, 0.0, 1.0 );
					tankDeathSymbolScale = default.DeathSymbolScaleMax - tankAppearTimeProportion * ( default.DeathSymbolScaleMax - default.DeathSymbolScaleMin );
					tankDeathSymbolAlpha = tankAppearTimeProportion;

					if( tankDeathSymbolAlpha * alpha > 1.0 / 255.0 )
					{
						DrawDeathSymbol( Canvas, drawTank, mgr.myHud, offsetX+26, offsetY-25, tankDeathSymbolScale, tankDeathSymbolAlpha * alpha );
					}
				}
			}
		}
		else  // just draw the tank by itself...
		{
			DrawPawnHealthBar( Canvas, drawTank, mgr.myHud, offsetX + 4, offsetY + 2, alpha, 62, 20, true );
			
			// Set the offset for the tank icon
			Canvas.SetPos((offsetX+30)*mgr.myHud.ScaleX, (offsetY-17)*mgr.myHud.ScaleY);

			Canvas.SetDrawColor(255,255,255,255 * alpha);
			Canvas.DrawTile( drawTank.Portrait, 64 * mgr.myHud.ScaleX, 64 * mgr.myHud.ScaleY, 0, 0, 64, 64 );

			if( drawTank.Health <= 0 )
			{
				// Animated offset/scale/alpha death symbol

				if( timeSinceShow > 0 )
				{
					tankAppearTimeProportion = FClamp( timeSinceShow / default.DeathSymbolAppearDuration, 0.0, 1.0 );
					tankDeathSymbolScale = default.DeathSymbolScaleMax - tankAppearTimeProportion * ( default.DeathSymbolScaleMax - default.DeathSymbolScaleMin );
					tankDeathSymbolAlpha = tankAppearTimeProportion;

					if( tankDeathSymbolAlpha * alpha > 1.0 / 255.0 )
					{
						DrawDeathSymbol( Canvas, drawTank, mgr.myHud, offsetX+30, offsetY-25, tankDeathSymbolScale, tankDeathSymbolAlpha * alpha );
					}
				}
			}
		}
	}
	else if (nPass == 1 && mgr.myHud.Level.NetMode == NM_Standalone )
	{
		Canvas.DrawColor = mgr.myHud.WhiteColor;
		Canvas.DrawColor.A = 255 * alpha;
		Canvas.Font = mgr.myHud.WargameFont;

		if( drawPawn != None && drawPawn.CharacterName != "" )
		{
			DrawGenericText(Canvas, mgr.myHud, drawPawn.CharacterName,
							offsetX+30, offsetY+Default.myHeight-24, Default.myNameScaleNoCommander,, TJ_LEFT_TOP);
		}
		else
		{
			DrawGenericText(Canvas, mgr.myHud, drawTank.CharacterName,
							offsetX+30, offsetY+Default.myHeight-24, Default.myNameScaleNoCommander,, TJ_LEFT_TOP);
		}
	}
}

defaultproperties
{
	DeathSymbolAppearDuration=0.75
	DeathSymbolScaleMax=1.5
	DeathSymbolScaleMin=1.0
	TankPortraitOffset=64.0
	TankPortraitOffsetNoCommander=30.0
	myNameScale=0.5
	myNameScaleNoCommander=0.9
	myWidth=165
}