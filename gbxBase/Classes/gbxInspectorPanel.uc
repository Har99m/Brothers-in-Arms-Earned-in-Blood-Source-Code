//=============================================================================
// gbxInspectorPanel
// Base class that handles the display of an inspector
//=============================================================================
class gbxInspectorPanel extends object
	transient;

var float				myWidth, myHeight;	// in 640x480 units

enum EGenTextJust
{
	TJ_LEFT_TOP,
	TJ_CENTER,
	TJ_BOTTOM_RIGHT,
};

static function DrawGenericText( Canvas C, gbxHUD Hud, string text, float posX, float posY, float scale, optional EGenTextJust justX, optional EGenTextJust justY)
{
	local float XL, YL, sX, sY;

	sX = scale * Hud.ScaleX;
	sY = scale * Hud.ScaleY;
	posX *= Hud.ScaleX;
	posY *= Hud.ScaleY;

	C.StrLen(text, XL, YL, sX, sY);
	switch(justX)
	{
	case TJ_LEFT_TOP: break;

	case TJ_CENTER:
		posX -= (XL/2);
		break;

	case TJ_BOTTOM_RIGHT:
		posX -= XL;
		break;
	}
	switch(justY)
	{
	case TJ_LEFT_TOP: break;

	case TJ_CENTER:
		posY -= (YL/2);
		break;

	case TJ_BOTTOM_RIGHT:
		posY -= YL;
		break;
	}

	C.SetPos( posX, posY );
	C.DrawTextClipped( text, false, sX, sY );
}

static function float GetWidth( optional gbxHUD Hud )
{
	if (Hud != None)
		return Default.myWidth*Hud.ScaleX;
	else
		return Default.myWidth;
}

static function float GetHeight( optional gbxHUD Hud )
{
	if (Hud != None)
		return Default.myHeight*Hud.ScaleY;
	else
		return Default.myHeight;
}

static function DrawStylizedBackground(canvas Canvas, gbxHUD Hud, float offsetX, float offsetY, float alpha)
{
	Canvas.SetPos(offsetX*Hud.ScaleX, offsetY*Hud.ScaleY);

	Canvas.SetDrawColor(0, 0, 0, alpha * 92 );
	Canvas.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
								(645 - offsetX)*Hud.ScaleX, Default.myHeight*Hud.ScaleY, 
								284, 128, 128, 128,
								32, 32);
}

static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	DrawStylizedBackground(Canvas, mgr.myHud, offsetX, offsetY, alpha);
}

defaultproperties
{
	myWidth=220
	myHeight=240
}
