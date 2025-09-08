class UtilityPole extends StaticMeshActor
	native
	placeable;

enum WireLinkup
{
    WL_Undefined,
    WL_Wire1,
    WL_Wire2,
    WL_Wire3,
    WL_Wire4,
};

var(Wire) edfindable UtilityPole NextPole;             // Next pole in the list
var(Wire) vector      WireOffset[4];        // Location relative to self->Location for wire attachment
var(Wire) byte        NumSegments[4];
var(Wire) float       Slack[4];
var(Wire) float       Width[4];
var(Wire) WireLinkup  Linkup[4];            // what index it connects to on NextPole (if its active)
var(Wire) byte        Active[4];            // should be bool but complicates c++ code badly

defaultproperties
{
    Linkup[0]=WL_Wire1
    Linkup[1]=WL_Wire2
    Linkup[2]=WL_Wire3
    Linkup[3]=WL_Wire4
    
    Width[0]=4.0
    Width[1]=4.0
    Width[2]=4.0
    Width[3]=4.0
}
