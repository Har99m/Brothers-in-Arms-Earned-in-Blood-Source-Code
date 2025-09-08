//=============================================================================
// TriggeredVolumeToggle.
//=============================================================================
class TriggeredVolumeToggle extends TriggeredVolume
    placeable;
 
event Trigger( Actor Other, Pawn EventInstigator )
{
    Super.Trigger( Other, EventInstigator );
 
    // Log( "*** Toggle ***", 'TriggeredScript' );
 
    // Toggle between blocking and not blocking.
    SetCollision( !bCollideActors, bBlockActors, bBlockPlayers );
}