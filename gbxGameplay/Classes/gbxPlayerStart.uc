//=============================================================================
// Gearbox Player start location.
//=============================================================================
class gbxPlayerStart extends PlayerStart
	placeable;



var() name		TriggerOnDeath;
var() bool		m_fStartWithNoWeapons;
var() bool		m_fFingerMissing;
var() string	RequiredEquipment[16];	// allow L.D. to modify
var() CharacterSetup.EUSCharacterTypes	m_eCharacterType;

function AddDefaultInventory( Pawn aPlayerPawn )
{
	local int i;

	log( self$".AddDefaultInventory( "$aPlayerPawn$" )");
	if ((RequiredEquipment[0] == "") || (gbxPawn(aPlayerPawn) == None))
		return;

	for( i = 0; i < 16; i++ )
	{
		gbxPawn(aPlayerPawn).RequiredEquipment[i] = RequiredEquipment[i];
	}
	if (!Level.Game.IsA('WargameDeathMatch'))
		gbxPawn(aPlayerPawn).AddDefaultInventory();
}

defaultproperties
{
	RequiredEquipment[0]="gbxInventory.WeapUSM1_"
	RequiredEquipment[1]="gbxInventory.UsableUSHandGrenade"
    m_fStartWithNoWeapons=false
    m_eCharacterType=41
}
