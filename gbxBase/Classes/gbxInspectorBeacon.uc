//=============================================================================
// gbxInspectorBeacon
// Handles displaying the objective inspector
//=============================================================================
class gbxInspectorBeacon extends gbxInspectorPanel;

const OBJECTIVE_MAP_WIDTH = 192;
const OBJECTIVE_MAP_HEIGHT = 160;

const OBJECTIVE_BORDER = 8;

const OBJECTIVE_LIST_HEIGHT = 30;

static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	local class<gbxInspectorPanel> drawInspectorClass;
	local gbxBeacons drawBeacon;

	drawBeacon = gbxBeacons( drawObject );

	if (nPass == 0)
	{
		DrawStylizedBackground(Canvas, mgr.myHud, offsetX, offsetY, alpha);

        // overview map
		if ( drawBeacon.m_ObjectiveImage != None )
		{
			Canvas.SetDrawColor(255,255,255,255);
			Canvas.SetPos((offsetX+OBJECTIVE_BORDER)*mgr.myHud.ScaleX, (offsetY+OBJECTIVE_LIST_HEIGHT+(OBJECTIVE_BORDER*2))*mgr.myHud.ScaleY);
			Canvas.DrawTile( drawBeacon.m_ObjectiveImage, OBJECTIVE_MAP_WIDTH*mgr.myHud.ScaleX, OBJECTIVE_MAP_HEIGHT*mgr.myHud.ScaleY, 0, 0, 512, 512);
		}
	}
	else 
	{
		drawInspectorClass = class<gbxInspectorPanel>(DynamicLoadObject("gbxGameplay.gbxInspectorObjectiveList", class'Class'));
		drawInspectorClass.Static.DrawGBXHud( Canvas, drawObject, mgr, offsetX+OBJECTIVE_BORDER, offsetY+OBJECTIVE_BORDER, nPass, alpha, timeSinceShow );

		// This should eventually call the hints inspector panel
		//offsetY += OBJECTIVE_MAP_HEIGHT + 2*OBJECTIVE_MAP_BORDER;
	}
}

defaultproperties
{
	myWidth=212
	myHeight=280
}
