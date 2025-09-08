//=============================================================================
// gbxInspectorUnit
// Displays the pawn inspectors for members of this unit
//=============================================================================
class gbxInspectorUnit extends gbxInspectorPanel;

var float subIndent;

static function bool ShouldDrawInspectorForTeam(PlayerController owner, ETeamIdentifier team)
{
	local bool rslt;

	rslt = false;
	if ( team == TEAM_US )
	{
		rslt = true;
	}

	return rslt;
}

static function DrawGBXHud( canvas Canvas, object drawObject, gbxInspectorMan mgr, float offsetX, float offsetY, int nPass, float alpha, float timeSinceShow )
{
	local Unit drawUnit;
	local int i,count,spacing,swapMemberIndex;
	local float drawOffset;
	local class<gbxInspectorPanel> drawInspectorClass;
	local gbxPawn swapMember;

	drawUnit = Unit(drawObject);
	count = Min(drawUnit.NumMembers,3);

	// Find the index of the team leader
	for( i = 0; i < count; i++ )
	{
		if( drawUnit.Members[i].Health > 0 && drawUnit.Members[i] == drawUnit.Leader )
		{
			swapMemberIndex = i;
			break;
		}
	}

	// Move the team leader to the top, if necessary
	if( swapMemberIndex > 0 )
	{
		swapMember = drawUnit.Members[0];
		drawUnit.Members[0] = drawUnit.Members[swapMemberIndex];
		drawUnit.Members[swapMemberIndex] = swapMember;
	}

	drawOffset = offsetY;

	if ( ShouldDrawInspectorForTeam(Canvas.Viewport.Actor, drawUnit.Members[0].PawnTeam) )
	{
		for (i=0; i < count; i++)
		{
			if( drawUnit.Members[i].Health <= 0 )
			{
				// Units don't draw dead members.
				continue;
			}

			drawInspectorClass = drawUnit.Members[i].myInspectorClass;

			spacing = (default.myHeight - drawInspectorClass.Default.myHeight * 3) / 2;

			if (drawInspectorClass != None)
			{
				if( i == 0 )
				{
					drawInspectorClass.Static.DrawGBXHud( Canvas, drawUnit.Members[i], mgr, offsetX, drawOffset, nPass, alpha, timeSinceShow );
				}
				else
				{
					drawInspectorClass.Static.DrawGBXHud( Canvas, drawUnit.Members[i], mgr, offsetX + default.subIndent, drawOffset, nPass, alpha, timeSinceShow );
				}

				drawOffset += drawInspectorClass.Default.myHeight + spacing;
			}
		}
	}
	else
	{
		drawInspectorClass = drawUnit.Members[0].myInspectorClass;

		if (drawInspectorClass != None)
		{
			drawInspectorClass.Static.DrawGBXHud( Canvas, drawUnit, mgr, offsetX, drawOffset, nPass, alpha, timeSinceShow );
		}
	}
}

defaultproperties
{
	myWidth=145
	myHeight=290
	subIndent=16
}
