class GUIHelpRButton extends GUIHelpLRWBButton;

static function GetTexCoords(GUIComponent me, out int tU, out int tV, out int tUL, out int tVL)
{
	local string S;

	S = me.PlayerOwner().GetLanguage();

	if (S ~= "frt")
	{
		tU = 51;
		tV = 37;
		tUL = 51;
		tVL = 37;
	}
	else if (S ~= "itt")
	{
		tU = 51;
		tV = 74;
		tUL = 51;
		tVL = 37;
	}
	else if (S ~= "est")
	{
		tU = 51;
		tV = 37;
		tUL = 51;
		tVL = 37;
	}
	else
	{
		Super.GetTexCoords(me, tU, tV, tUL, tVL);
	}
}

defaultproperties
{
	U=51
	V=0
	UL=51
	VL=37
}