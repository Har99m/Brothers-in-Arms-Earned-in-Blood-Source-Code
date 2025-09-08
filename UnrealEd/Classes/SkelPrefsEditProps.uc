//=============================================================================
// Object to facilitate properties editing
//=============================================================================
//  Preferences tab for the animation browser...
//

class SkelPrefsEditProps extends MeshObject
	native
	hidecategories(Object)
	collapsecategories;



cpptext
{
	void PostEditChange();
}

var const int WBrowserAnimationPtr;

var(Import) int            LODStyle;
var(Interface) int         RootZero;
var(Interface) float       AnimSlomo;

defaultproperties
{
	LODStyle = 10;
	RootZero = 0;
	AnimSlomo = 1.0;
}
