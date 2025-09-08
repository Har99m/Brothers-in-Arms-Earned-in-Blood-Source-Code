//=============================================================================
// gbxInspectorPawn
//=============================================================================
class gbxInspectorPawn extends gbxInspectorPanel;

var float				myNameScale;


const DEF_BARGRAPH_WIDTH = 100.0;
const DEF_BARGRAPH_HEIGHT = 20.0;

static function DrawPawnHealthBar( canvas Canvas, gbxPawn drawPawn, gbxHud Hud, float offsetX, float offsetY, float alpha, optional float length, optional float thickness, optional bool bVertical )
{
	local float healthFrac;
	local float dX, dY;
	local float w, h;
	local Rotator myRot;

	// if drawing a vertical bar, calculate the rotation
	// and also adjust the offset so upper left becomes lower left
	if (bVertical)
	{
		myRot = Rot(0,-16384,0);
		offsetY += length;
	}

	offsetX *= Hud.ScaleX;
	offsetY *= Hud.ScaleY;

	if (length == 0)
	{
		length = 1.0;
	}
	else
	{
		length = length / DEF_BARGRAPH_WIDTH;
	}
	if (thickness == 0)
	{
		thickness = 1.0;
	}
	else
	{
		thickness = thickness / DEF_BARGRAPH_HEIGHT;
	}

	healthFrac = float( drawPawn.Health ) / float( drawPawn.default.Health );
	
	healthFrac = FClamp( healthFrac, 0.0, 1.0);
	
	w = 100*length;
	h = 20*thickness;

	Canvas.SetDrawColor(26,20,14,175 * alpha);
	Canvas.SetPos(offsetX, offsetY);
	if (bVertical)
		Canvas.DrawTileRotated(material't_interface_mb.hud.interface_comp',w*Hud.ScaleY,h*Hud.ScaleX,412,205,65,31, offsetX, offsetY, myRot);
	else
		Canvas.DrawTile(material't_interface_mb.hud.interface_comp',w*Hud.ScaleX,h*Hud.ScaleY,412,205,65,31);

	dX = offsetX + (3 * Hud.ScaleX);
	dY = offsetY + (3 * Hud.ScaleY);
	w = 90*length;
	h = 14*thickness;
	Canvas.SetDrawColor(52,40,28,175 * alpha);
	Canvas.SetPos(dX, dY);
	if (bVertical)
		Canvas.DrawTileRotated(material't_interface_mb.hud.interface_comp',w*Hud.ScaleY,h*Hud.ScaleX, 412,205,65,31, offsetX, offsetY, myRot);
	else
		Canvas.DrawTile(material't_interface_mb.hud.interface_comp',w*Hud.ScaleX,h*Hud.ScaleY, 412,205,65,31);

	// get the color
	if (healthFrac < 0.3)
		Canvas.SetDrawColor(185, 48, 38, alpha * 255);
	else if (healthFrac < 0.5)
		Canvas.SetDrawColor(223,95,28, alpha * 255);
	else if (healthFrac < 0.8)
		Canvas.SetDrawColor(193,188,44, alpha * 255);
	else
		Canvas.SetDrawColor(107,147,28, alpha * 255);

	w = w*healthFrac;

	Canvas.SetPos(dX, dY);
	if (bVertical)
		Canvas.DrawTileRotated(material't_interface_mb.hud.interface_comp',w*Hud.ScaleY,h*Hud.ScaleX,412,205,(65 * healthFrac),31, offsetX, offsetY, myRot);
	else
		Canvas.DrawTile(material't_interface_mb.hud.interface_comp',w*Hud.ScaleX,h*Hud.ScaleY,412,205,(65 * healthFrac),31);
}

static function DrawPortraitDamageOverlay( canvas Canvas, gbxPawn drawPawn, gbxHud Hud, float offsetX, float offsetY, float alpha )
{
	local float healthFrac;
	local int damageIndex;

	if ( drawPawn.Portrait != None )
	{
		healthFrac = float( drawPawn.Health ) / 100.0;
		healthFrac = FClamp( healthFrac, 0.0, 100.0);

		// Scale damage overlays if necessay
		damageIndex = GetDamageOverlayIndex(drawPawn);
		if ( damageIndex >= 0 )
		{
			Canvas.SetDrawColor(255,255,255,255 * alpha);
			Canvas.SetPos(offsetX*Hud.ScaleX, offsetY*Hud.ScaleY);

			if( !Hud.bIsSplitScreen )
			{
				Canvas.DrawTile(Hud.PortraitDamageOverlays[damageIndex], 64*Hud.ScaleX, 64*Hud.ScaleY, 0, 0, 64, 64);
			}
			else
			{
				Canvas.DrawTile(Hud.PortraitDamageOverlays[damageIndex], 48*Hud.flSplitScreenScale, 48*Hud.flSplitScreenScale, 0, 0, 64, 64);
			}
		}
	}
}

static function DrawDeathSymbol( canvas Canvas, gbxPawn drawPawn, gbxHud Hud, float offsetX, float offsetY, float scale, float alpha )
{
	Canvas.SetDrawColor(255,255,255,255 * alpha );
	Canvas.SetPos((offsetX - 32 * ( scale - 1 ))*Hud.ScaleX, (offsetY - 32 * ( scale - 1 ))*Hud.ScaleY);

	if( !Hud.bIsSplitScreen )
	{
		Canvas.DrawTile(Hud.PortraitDeathOverlay, 64*Hud.ScaleX * scale, 64*Hud.ScaleY * scale, 0, 0, 64, 64);
	}
	else
	{
		Canvas.DrawTile(Hud.PortraitDeathOverlay, 48*Hud.flSplitScreenScale * scale, 48*Hud.flSplitScreenScale * scale, 0, 0, 64, 64);
	}
}

static function DrawDeathSymbolScaled( canvas Canvas, gbxPawn drawPawn, gbxHud Hud, float offsetX, float offsetY, float scaleX, float scaleY, float alpha )
{
	Canvas.SetDrawColor(255,255,255,255 * alpha );
	Canvas.SetPos((offsetX - 32 * ( scaleX - 1 ))*Hud.ScaleX, (offsetY - 32 * ( scaleY - 1 ))*Hud.ScaleY);

	if( !Hud.bIsSplitScreen )
	{
		Canvas.DrawTile(Hud.PortraitDeathOverlay, 64*Hud.ScaleX * scaleX, 64*Hud.ScaleY * scaleY, 0, 0, 64, 64);
	}
	else
	{
		Canvas.DrawTile(Hud.PortraitDeathOverlay, 48*Hud.flSplitScreenScale * scaleX, 48*Hud.flSplitScreenScale * scaleY, 0, 0, 64, 64);
	}
}

static function int GetDamageOverlayIndex( gbxPawn drawPawn )
{
	local float healthFrac;

	healthFrac = float( drawPawn.Health ) / 100.0;
	healthFrac = FClamp( healthFrac, 0.0, 100.0);

	// get the overlay material
	if (healthFrac < 0.3)
		return 2;
	else if (healthFrac < 0.5)
		return 1;
	else if (healthFrac < 0.8)
		return 0;
	else
		return -1;
}

defaultproperties
{
	myNameScale=0.9
	myWidth=145
	myHeight=66
}
