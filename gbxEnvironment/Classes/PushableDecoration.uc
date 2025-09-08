class PushableDecoration extends Decoration
	abstract;



/* This is the superclass of non-static decorations which interact with players and
the world.
Static Decorations should be subclassed directly from Engine.Decoration
*/

//#exec AUDIO IMPORT FILE="..\botpack\sounds\general\bPush1.wav" NAME="ObjectPush" GROUP="General"
//#exec AUDIO IMPORT FILE="..\botpack\sounds\general\EndPush.wav" NAME="Endpush" GROUP="General"

defaultproperties
{
	 Health=30
     bPushable=True
	 bDamageable=True
//     PushSound=Sound'ObjectPush'
//     EndPushSound=Sound'Endpush'
     bStatic=False
     CollisionRadius=24.000000
     CollisionHeight=29.000000
     bCollideActors=True
     Mass=50.000000
     Buoyancy=40.000000
     bCollideWorld=True
     bBlockActors=True
     bBlockPlayers=True
}
