class TriggeredPlayerStart extends PlayerStart;



function Trigger( actor Other, pawn EventInstigator )
{
	bEnabled = !bEnabled;
}

defaultproperties
{
	Texture=Texture'Engine.S_PlayerStartTriggered'
	bStatic=false
}
