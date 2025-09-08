//=============================================================================
// Object to facilitate properties editing
//=============================================================================
//  Sequence / Mesh editor object to expose/shuttle only selected editable
//

class SequEditProps extends MeshObject
	hidecategories(Object)
	native;



cpptext
{
	void PostEditChange();
}

var const int WBrowserAnimationPtr;

var(SequenceProperties) float	Rate;
var(SequenceProperties) float	Compression;
var(SequenceProperties) EAnimCompressMethod ReCompressionMethod;
var(SequenceProperties) name	SequenceName;
var(Groups) array<name>			Groups;
var(SequenceProperties) float	MaxFrameLODDistance;
var(SequenceProperties) byte	MaxFrameLODLimit;

defaultproperties
{
	Compression=1.0
	MaxFrameLODDistance=1500.000000
	MaxFrameLODLimit=5
}
