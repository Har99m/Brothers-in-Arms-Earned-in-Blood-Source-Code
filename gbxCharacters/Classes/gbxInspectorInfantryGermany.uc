//=============================================================================
// gbxInspectorInfantryGermany
//=============================================================================
class gbxInspectorInfantryGermany extends gbxInspectorPawn;


static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	local Unit drawUnit;
	//local float maxWeaponHeight, weaponScale;
	local int i, count, textOffset, imageWidth, imageX;
	local float overlappingPercentage, portraitPercentage;
	local int movingX, halfPanel, smallPortraitSize;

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

		// Portraits are scaled and drawn in a different order depending on the number of Germans in the Unit.
		// 1 German: 100% scale and centered, 		// 2 Germans: 1st is 100% scale on left drawn last, 2nd is 90% scaled on right.
		// 3 Germans: 1st guy is scaled 90% and on the left, 2nd guy is scaled 90% and on the right, 3rd guy is 100% scale and in center drawn last.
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
		/*Canvas.SetDrawColor(255,255,255,255*alpha);
		maxWeaponHeight = class'gbxInspectorPawn'.default.MyHeight * 1.2;
		weaponScale = maxWeaponHeight / drawPawn.Weapon.nIconH;

		Canvas.SetPos((offsetX+100)*mgr.myHud.ScaleX, (offsetY+class'gbxInspectorPawn'.default.MyHeight-4-(drawPawn.Weapon.nIconH*weaponScale))*
						mgr.myHud.ScaleY);
		Canvas.DrawTile(drawPawn.Weapon.Icon, drawPawn.Weapon.nIconW*mgr.myHud.ScaleX, drawPawn.Weapon.nIconH*weaponScale*mgr.myHud.ScaleY,
						drawPawn.Weapon.nIconX, drawPawn.Weapon.nIconY, drawPawn.Weapon.nIconW, drawPawn.Weapon.nIconH);*/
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

defaultproperties
{
}
