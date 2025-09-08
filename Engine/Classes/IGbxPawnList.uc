class IGbxPawnList extends Actor
	native
	abstract
	notplaceable;



function Reset();

function bool CanSpawnNow()
{
	return true;
}
function Pawn GetRespawnPawn( class<Pawn> pawnType )
{
	return None;
}
function float GetRespawnDelay()
{
	return 0.0f;
}
function IncrementRespawnDelay();
