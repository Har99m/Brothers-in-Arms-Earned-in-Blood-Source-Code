class AttachmentDEPak88_ extends InstantFireWeaponAttachment;

simulated function Vector GetMuzzleLocationWorld()
{
	local Coords C;

	C = Instigator.Weapon.GetTagCoords( MuzzleTagName );
	return C.Origin;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	PawnAnimInfoClass=class'PawnAnimInfoFinalPak88_'
	MuzzleTagName=barrel
}
