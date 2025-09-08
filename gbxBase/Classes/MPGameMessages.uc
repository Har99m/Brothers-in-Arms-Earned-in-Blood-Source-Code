class MPGameMessages extends LocalMessage;

var localized string ReinforcementsArriveString;

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	switch(Switch)
	{
	case 0:
		return Default.ReinforcementsArriveString;
		break;
	}
}

defaultproperties
{
	bBeep=false
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=5

	DrawColor=(R=0,G=160,B=255,A=255)
	FontSize=1

	YPos=240

	ReinforcementsArriveString="Reinforcements have arrived!"

}