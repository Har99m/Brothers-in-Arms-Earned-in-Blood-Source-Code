class OracleCamLookTarget extends LookTarget;

var() localized	string	TitleString;


function SetTextLabel( String NewTitleString )
{
	TitleString = NewTitleString;
}

simulated function String GetHumanReadableName()
{
	return TitleString;
}


defaultproperties
{
	TitleString=""
}