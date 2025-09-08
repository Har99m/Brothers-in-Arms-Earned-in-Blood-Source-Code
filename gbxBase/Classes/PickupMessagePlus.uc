//
// OptionalObject is an Inventory
//
class PickupMessagePlus extends LocalMessage;




static function float GetOffset(int Switch, float YL, float ClipY )
{
	return ClipY - YL - (64.0/768)*ClipY;
}

defaultproperties
{
	bFadeMessage=True
	bIsSpecial=True
	bIsUnique=True
	Lifetime=3

	DrawColor=(R=181,G=181,B=153,A=255)
	bCenter=True
	FontSize=1
}
