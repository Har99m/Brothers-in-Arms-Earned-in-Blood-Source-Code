class WireManager extends Actor
	native
	abstract
	notplaceable
	dependson(UtilityPole);
	
#exec TEXTURE IMPORT NAME=WireNormals FILE=Textures\WireNormals.dds UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP

var() Material WireMaterial;
var transient array<UtilityPole> UtilityPoles;
var transient int NumCachedVertices;
var transient box WireBoundingBox;
var transient const WirePrimitive WirePrimitive;
var transient bool WireBoundsValid;

defaultproperties
{
	bStatic=True
	bAlphaFogable=True
	DrawType=DT_GbxWires
	SpecialSort=SS_Wires
}
