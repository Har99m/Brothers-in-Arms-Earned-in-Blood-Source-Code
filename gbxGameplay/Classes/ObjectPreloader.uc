//=============================================================================
// Basically a way for the level designers to preload some objects dynamically while a level is running.
//=============================================================================
class ObjectPreloader extends Actor
	placeable;

struct native export PreloadObject
{
	var() string		  ObjectPath;
	var() class<Object>   ObjectClass;
};

var(Preload) editinline array<PreloadObject>	PreloadObjects;

function Trigger(actor Other, pawn EventInstigator)
{
	local int i;
	
	super.Trigger(Other,EventInstigator);

	for( i = 0; i < PreloadObjects.Length; ++i )
	{
		DynamicLoadObject( PreloadObjects[ i ].ObjectPath, PreloadObjects[ i ].ObjectClass );
	}
	PreloadObjects.Length = 0;
}

defaultproperties
{
}
