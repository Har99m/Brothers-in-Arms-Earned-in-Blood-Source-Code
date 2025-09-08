//=============================================================================
// gbxInspectorObjectiveList
// Display an objectivelist, dishing out the work to gbxInspectorObjective
//=============================================================================
class gbxInspectorObjectiveList extends gbxInspectorPanel;

const OBJECTIVE_LIST_SCALE = 0.80;
const OBJECTIVE_LIST_LONG_SCALE = 0.725;
const OBJECTIVE_LIST_HINT_SCALE = 0.725;
const OBJECTIVE_LIST_ITEM_HEIGHT = 24.0;
const OBJECTIVE_LIST_LONG_INDENT = 8.0;
const OBJECTIVE_LIST_BORDER = 4.0;

static function float DrawObjective( canvas Canvas, ObjectiveInfo drawObjective, gbxHUD Hud, float offsetX, float offsetY, int nPass, float alpha )
{
	local float result;
	local float x1, y1, w, h;
	result = 0;

	if (drawObjective != None)
	{
		Canvas.Font = Hud.WargameFont;

		// Short objective text

		Canvas.DrawColor = Hud.WhiteColor;
		Canvas.DrawColor.A = 255*alpha;

		x1 = offsetX * Hud.ScaleX;
		y1 = offsetY * Hud.ScaleY;
		w = (Default.myWidth - OBJECTIVE_LIST_BORDER) * Hud.ScaleX;
		h = 0.0f;
		
		Canvas.DrawTextBounded( drawObjective.m_szShortDesc, 0, 0, x1, y1, w, h,
								OBJECTIVE_LIST_SCALE * Hud.ScaleX, OBJECTIVE_LIST_SCALE * Hud.ScaleY );

		// Long objective text

		Canvas.SetDrawColor( 192, 192, 192, 192);

		x1 = ( offsetX + OBJECTIVE_LIST_LONG_INDENT ) * Hud.ScaleX;
		y1 = ( offsetY + 4.0 ) * Hud.ScaleY + h;
		w = ( Default.myWidth - OBJECTIVE_LIST_LONG_INDENT - OBJECTIVE_LIST_BORDER ) * Hud.ScaleX;
		h = 0.0f;

		Canvas.DrawTextBounded( drawObjective.m_szLongDesc, 0, 0, x1, y1, w, h,
								  OBJECTIVE_LIST_LONG_SCALE * Hud.ScaleX, OBJECTIVE_LIST_LONG_SCALE * Hud.ScaleY );
	}

	result = OBJECTIVE_LIST_ITEM_HEIGHT;

	return result;
}


static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	local PlayerController		anOwner;
	local ObjectiveList			anObjectiveList;
	local int					i;
	local float x1, y1, w, h;

	if ( nPass == 1)
	{
		// objectives
		anOwner = mgr.myHud.PlayerOwner;

		//DHW -- Changed to AllActors because the objective list is a static not dynamic actor
		ForEach anOwner.AllActors(class'ObjectiveList', anObjectiveList)
		{
			for (i=0; i<anObjectiveList.Objectives.Length; i++)
			{
				if ( anObjectiveList.Objectives[i].m_eComplete == OI_Active )
				{
					DrawObjective( Canvas, anObjectiveList.Objectives[i], mgr.myHud, offsetX+OBJECTIVE_LIST_BORDER, offsetY, nPass, alpha );
					break;
				}
			}
		}

		// Current hint

		if( mgr.myHud.m_szHintMessage != "" )
		{
			Canvas.DrawColor = mgr.myHud.WhiteColor;
			Canvas.DrawColor.A = 255*alpha;			

			x1 = offsetX * mgr.myHud.ScaleX;
			y1 = offsetY * mgr.myHud.ScaleY;
			w = Default.myWidth * mgr.myHud.ScaleX;
			h = 0.0f;

			// Determine the height
			Canvas.DrawTextBounded( mgr.myHud.m_szHintText$": "$mgr.myHud.m_szHintMessage, 0, 0, x1, y1, w, h,
								OBJECTIVE_LIST_HINT_SCALE * mgr.myHud.ScaleX, OBJECTIVE_LIST_HINT_SCALE * mgr.myHud.ScaleY, true );

			x1 = offsetX * mgr.myHud.ScaleX;
			y1 = ( offsetY + Default.myHeight - OBJECTIVE_LIST_BORDER * 2.0 ) * mgr.myHud.ScaleY  - h;
			w = Default.myWidth * mgr.myHud.ScaleX;
			h = 0.0f;

			// Draw hint justified to the bottom of the panel
			Canvas.DrawTextBounded( mgr.myHud.m_szHintText$": "$mgr.myHud.m_szHintMessage, 0, 0, x1, y1, w, h,
								OBJECTIVE_LIST_HINT_SCALE * mgr.myHud.ScaleX, OBJECTIVE_LIST_HINT_SCALE * mgr.myHud.ScaleY );
		}
	}
}

defaultproperties
{
	myWidth=204
	myHeight=275
}
