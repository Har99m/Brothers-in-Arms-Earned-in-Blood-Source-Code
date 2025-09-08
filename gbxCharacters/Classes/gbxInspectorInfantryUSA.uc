//=============================================================================
// gbxInspectorInfantryUSA
//=============================================================================
class gbxInspectorInfantryUSA extends gbxInspectorPawn;

var float DeathSymbolAppearDuration;
var float DeathSymbolScaleMax;
var float DeathSymbolScaleMin;

simulated static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	local gbxPawn drawPawn;
	local Unit drawUnit;
	local float maxWeaponHeight, weaponScale, deathSymbolScale, deathSymbolAlpha, appearTimeProportion;
	local int i, count, textOffset, imageWidth, imageX;
	local float overlappingPercentage, portraitPercentage;
	local int movingX, halfPanel, smallPortraitSize;

	drawUnit = Unit(drawObject);

	// check if drawObject is a Unit or a gbxPawn...
	if (drawUnit != None)  // are we drawing a Unit full of Pawns?...
	{
		overlappingPercentage = 0.5;
		portraitPercentage = 0.9;
		smallPortraitSize = 64 * portraitPercentage;
		halfPanel = default.myWidth / 2;

		drawUnit = Unit(drawObject);

		count = Min(drawUnit.NumMembers,3);

		movingX = offsetX - (Canvas.ClipX - default.myWidth);

		if (nPass == 0)
		{
			DrawStylizedBackground(Canvas, mgr.myHud, offsetX, offsetY, alpha);

			Canvas.SetDrawColor(255,255,255,255*alpha);

			// Portraits are scaled and drawn in a different order depending on the number of Pawns in the Unit.
			// 1 Pawn: 100% scale and centered,
			// 2 Pawns: 1st is 100% scale on left drawn last, 2nd is 90% scaled on right.
			// 3 Pawns: 1st guy is scaled 90% and on the left, 2nd guy is scaled 90% and on the right, 3rd guy is 100% scale and in center drawn last.
			switch ( count )
			{
				case 2:
					imageWidth = 32 + (smallPortraitSize * overlappingPercentage) + smallPortraitSize;
					//Log( "imageWidth: " $imageWidth, 'PSV');

					for ( i=0; i<count; i++ )
					{
						if ( drawUnit.Members[i].Portrait != None )
						{
							if ( i == 0 )
							{
								imageX = (Canvas.ClipX - (halfPanel + (imageWidth/2))) + 32 + (smallPortraitSize/2) + movingX;
								Canvas.SetPos( imageX*mgr.myHud.ScaleX, (offsetY-25+(64-smallPortraitSize))*mgr.myHud.ScaleY);
								Canvas.DrawTile(drawUnit.Members[i].Portrait, 64*portraitPercentage*mgr.myHud.ScaleX,
												64*portraitPercentage*mgr.myHud.ScaleY, 0, 0, 64, 64);
							}
							else
							{
								imageX = Canvas.ClipX - (halfPanel + (imageWidth/2)) + movingX;
								Canvas.SetPos( imageX*mgr.myHud.ScaleX, (offsetY-25)*mgr.myHud.ScaleY);
								Canvas.DrawTile(drawUnit.Members[i].Portrait, 64*mgr.myHud.ScaleX, 64*mgr.myHud.ScaleY, 0, 0, 64, 64);
							}
							//Log( "mgr.myHud.ScaleX: " $mgr.myHud.ScaleX$ " ["$i$"] imageX: " $imageX, 'PSV');
						}
					}
					break;
				case 3:
					imageWidth = smallPortraitSize * 2 + (32);
					//Log( "imageWidth: " $imageWidth, 'PSV');

					for ( i=0; i<count; i++ )
					{
						if ( drawUnit.Members[i].Portrait != None )
						{
							if ( i == 0 )
							{
								imageX = Canvas.ClipX - halfPanel + movingX;
								Canvas.SetPos( imageX*mgr.myHud.ScaleX, (offsetY-25+(64-smallPortraitSize))*mgr.myHud.ScaleY);
								Canvas.DrawTile(drawUnit.Members[i].Portrait, 64*portraitPercentage*mgr.myHud.ScaleX,
												64*portraitPercentage*mgr.myHud.ScaleY, 0, 0, 64, 64);
							}
							else if ( i == 1 )
							{
								imageX = Canvas.ClipX - (halfPanel + smallPortraitSize) + movingX;
								Canvas.SetPos( imageX*mgr.myHud.ScaleX, (offsetY-25+(64-smallPortraitSize))*mgr.myHud.ScaleY);
								Canvas.DrawTile(drawUnit.Members[i].Portrait, 64*portraitPercentage*mgr.myHud.ScaleX,
												64*portraitPercentage*mgr.myHud.ScaleY, 0, 0, 64, 64);
							}
							else
							{
								imageX = Canvas.ClipX - (halfPanel + (32)) + movingX;
								Canvas.SetPos( imageX*mgr.myHud.ScaleX, (offsetY-25)*mgr.myHud.ScaleY);
								Canvas.DrawTile(drawUnit.Members[i].Portrait, 64*mgr.myHud.ScaleX, 64*mgr.myHud.ScaleY, 0, 0, 64, 64);
							}
							//Log( "mgr.myHud.ScaleX: " $mgr.myHud.ScaleX$ " ["$i$"] imageX: " $imageX, 'PSV');
						}
					}
					break;
				case 1:
				default:
					imageWidth = 64 + ((count-1) * 64 * overlappingPercentage);
					imageX = Canvas.ClipX - ((default.myWidth / 2) + (imageWidth/2)) + movingX;

					Canvas.SetPos( imageX*mgr.myHud.ScaleX, (offsetY-25)*mgr.myHud.ScaleY);
					if ( drawUnit.Members[0].Portrait != None )
					{
						Canvas.DrawTile(drawUnit.Members[0].Portrait, 64*mgr.myHud.ScaleX, 64*mgr.myHud.ScaleY, 0, 0, 64, 64);
					}
			}

			// weapon graphic
			/*
			Canvas.SetDrawColor(255,255,255,255*alpha);
			maxWeaponHeight = class'gbxInspectorPawn'.default.MyHeight * 1.2;
			weaponScale = maxWeaponHeight / drawPawn.Weapon.nIconH;

			Canvas.SetPos((offsetX+100)*mgr.myHud.ScaleX, (offsetY+class'gbxInspectorPawn'.default.MyHeight-4-(drawPawn.Weapon.nIconH*weaponScale))*
							mgr.myHud.ScaleY);
			Canvas.DrawTile(drawPawn.Weapon.Icon, drawPawn.Weapon.nIconW*mgr.myHud.ScaleX, drawPawn.Weapon.nIconH*weaponScale*mgr.myHud.ScaleY,
							drawPawn.Weapon.nIconX, drawPawn.Weapon.nIconY, drawPawn.Weapon.nIconW, drawPawn.Weapon.nIconH);
			*/
		}
		else if (nPass == 1)
		{
			Canvas.DrawColor = mgr.myHud.WhiteColor;
			Canvas.DrawColor.A = 255 * alpha;

			textOffset = Canvas.ClipX - (offsetX+30+32);
			DrawGenericText(Canvas, mgr.myHud, drawUnit.Members[i].CharacterName,
							Canvas.ClipX - (default.myWidth/2) + movingX, offsetY+Default.myHeight-24, Default.myNameScale, TJ_CENTER, TJ_LEFT_TOP);
		}
	}
	else  // if not drawing a Unit, assume drawing a Pawn...
	{
		drawPawn = gbxPawn(drawObject);

		// Don't draw this panel if there is no portrait
		if( drawPawn == None || drawPawn.Portrait == None )
		{
			return;
		}

		if (nPass == 0)
		{
			DrawStylizedBackground(Canvas, mgr.myHud, offsetX, offsetY, alpha);

			DrawPawnHealthBar( Canvas, drawPawn, mgr.myHud, offsetX + 4, offsetY + 2, alpha, 62, 20, true );

			// portrait
			Canvas.SetDrawColor(255,255,255,255 * alpha);

			if( mgr.myHud.Level.NetMode == NM_Standalone )
			{
				Canvas.SetPos((offsetX+30)*mgr.myHud.ScaleX, (offsetY-25)*mgr.myHud.ScaleY);
			}
			else
			{
				Canvas.SetPos((offsetX+30)*mgr.myHud.ScaleX, (offsetY-4)*mgr.myHud.ScaleY);
			}

			if( !mgr.myHud.bIsSplitScreen )
			{
				Canvas.DrawTile(drawPawn.Portrait, 64*mgr.myHud.ScaleX, 64*mgr.myHud.ScaleY, 0, 0, 64, 64);
			}
			else
			{
				Canvas.DrawTile(drawPawn.Portrait, 48*mgr.myHud.flSplitScreenScale, 48*mgr.myHud.flSplitScreenScale, 0, 0, 64, 64);
			}

			// portrait damage overlay

			if( mgr.myHud.Level.NetMode == NM_Standalone )
			{
				DrawPortraitDamageOverlay( Canvas, drawPawn, mgr.myHud, offsetX+30, offsetY-25, alpha );
			}
			else
			{
				DrawPortraitDamageOverlay( Canvas, drawPawn, mgr.myHud, offsetX+30, offsetY-4, alpha );			
			}

			if( drawPawn.Health <= 0 )
			{
				// Animated offset/scale/alpha death symbol

				if( timeSinceShow > 0 )
				{
					appearTimeProportion = FClamp( timeSinceShow / default.DeathSymbolAppearDuration, 0.0, 1.0 );
					deathSymbolScale = default.DeathSymbolScaleMax - appearTimeProportion * ( default.DeathSymbolScaleMax - default.DeathSymbolScaleMin );
					deathSymbolAlpha = appearTimeProportion;

					if( deathSymbolAlpha * alpha > 1.0 / 255.0 )
					{
						if( mgr.myHud.Level.NetMode == NM_Standalone )
						{
							DrawDeathSymbol( Canvas, drawPawn, mgr.myHud, offsetX+30, offsetY-25, deathSymbolScale, deathSymbolAlpha * alpha );
						}
						else
						{
							DrawDeathSymbol( Canvas, drawPawn, mgr.myHud, offsetX+30, offsetY-4, deathSymbolScale, deathSymbolAlpha * alpha );
						}
					}
				}
			}

			// weapon graphic
			if( drawPawn.CurrentPawnWeaponClass != None )
			{
				Canvas.SetDrawColor(255,255,255,255 * alpha);
				maxWeaponHeight = class'gbxInspectorPawn'.default.MyHeight * 1.2;
				weaponScale = maxWeaponHeight / drawPawn.CurrentPawnWeaponClass.default.nIconH;

				if( !mgr.myHud.bIsSplitScreen )
				{
					Canvas.SetPos((offsetX+100)*mgr.myHud.ScaleX, (offsetY + class'gbxInspectorPawn'.default.MyHeight - 4 - FMin( drawPawn.CurrentPawnWeaponClass.default.nIconH, drawPawn.CurrentPawnWeaponClass.default.nIconH*weaponScale ) ) * mgr.myHud.ScaleY);

					Canvas.DrawTile(drawPawn.CurrentPawnWeaponClass.default.Icon, drawPawn.CurrentPawnWeaponClass.default.nIconW*mgr.myHud.ScaleX, FMin( drawPawn.CurrentPawnWeaponClass.default.nIconH*mgr.myHud.ScaleY, drawPawn.CurrentPawnWeaponClass.default.nIconH*weaponScale*mgr.myHud.ScaleY ),
									drawPawn.CurrentPawnWeaponClass.default.nIconX, drawPawn.CurrentPawnWeaponClass.default.nIconY, drawPawn.CurrentPawnWeaponClass.default.nIconW, drawPawn.CurrentPawnWeaponClass.default.nIconH);
				}
				else
				{
					Canvas.SetPos((offsetX+76)*mgr.myHud.ScaleX, (offsetY + class'gbxInspectorPawn'.default.MyHeight - 4 - FMin( drawPawn.CurrentPawnWeaponClass.default.nIconH, drawPawn.CurrentPawnWeaponClass.default.nIconH*weaponScale ) ) * mgr.myHud.ScaleY);

					Canvas.DrawTile(drawPawn.CurrentPawnWeaponClass.default.Icon, drawPawn.CurrentPawnWeaponClass.default.nIconW*mgr.myHud.flSplitScreenScale*mgr.myHud.ScaleX, FMin( drawPawn.CurrentPawnWeaponClass.default.nIconH*mgr.myHud.ScaleY, drawPawn.CurrentPawnWeaponClass.default.nIconH*weaponScale*mgr.myHud.ScaleY ),
									drawPawn.CurrentPawnWeaponClass.default.nIconX, drawPawn.CurrentPawnWeaponClass.default.nIconY, drawPawn.CurrentPawnWeaponClass.default.nIconW, drawPawn.CurrentPawnWeaponClass.default.nIconH);
				}
			}
		}
		else if (nPass == 1 && mgr.myHud.Level.NetMode == NM_Standalone )
		{
			Canvas.DrawColor = mgr.myHud.WhiteColor;
			Canvas.DrawColor.A = 255 * alpha;

			DrawGenericText(Canvas, mgr.myHud, drawPawn.CharacterName,
							offsetX+30+32, offsetY+Default.myHeight-24, Default.myNameScale, TJ_CENTER, TJ_LEFT_TOP);
		}
	}
}

defaultproperties
{
	DeathSymbolAppearDuration=0.75
	DeathSymbolScaleMax=1.5
	DeathSymbolScaleMin=1.0
}