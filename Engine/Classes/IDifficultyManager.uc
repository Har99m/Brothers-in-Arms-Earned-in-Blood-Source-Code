//=============================================================================
// Interface class for gbxBase.DifficultyManager.  
// See gbxBase/DifficultyManager.uc for more details.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class IDifficultyManager extends Actor
	abstract
	notplaceable;

function SetDifficulty( EDifficulty NewDifficulty );
function EDifficulty GetDifficulty();
function bool CanDoOpBursts( ESkillLevel SkillLevel );
function float AdjustDamage( int Damage, Pawn DamagedPawn, class<DamageType> DamageType );

defaultproperties
{
	DrawType=DT_None
	bHidden=true
}