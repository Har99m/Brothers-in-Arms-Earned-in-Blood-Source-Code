class UsableBandage extends gbxUsableItem;



var() int		m_nHealAmount;

//=============================================================================
// Using.

simulated function Use( float Value )
{
	if (Pawn( Owner ) != None)
	{
		Pawn( Owner ).Health += min( m_nHealAmount, 100 - Pawn( Owner ).Health );
	}
}

defaultproperties
{
//	Icon=material'WG_HUD.HUD.wpn_bandage'
	m_nHealAmount = 20
	m_bItemBucket = 2
	ItemName="Bandage"
	ItemDesc="Bandage. Heals 20 points of damage."
}
