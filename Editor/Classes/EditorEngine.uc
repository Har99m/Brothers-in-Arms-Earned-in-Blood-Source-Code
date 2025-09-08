//=============================================================================
// EditorEngine: The UnrealEd subsystem.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class EditorEngine extends Engine
	native
	noexport
	transient;



#exec Texture Import File=Textures\Bad.tga				MIPS=OFF COMPRESS=DXT1
#exec Texture Import File=Textures\BadHighlight.tga		MIPS=OFF COMPRESS=DXT1
#exec Texture Import File=Textures\Bkgnd.dds
#exec Texture Import File=Textures\BkgndHi.tga			MIPS=OFF COMPRESS=DXT1
#exec Texture Import File=Textures\MaterialArrow.tga	MIPS=OFF MASKED=1 COMPRESS=DXT1A
#exec Texture Import File=Textures\MaterialBackdrop.tga MIPS=OFF COMPRESS=DXT1

#exec NEW StaticMesh File="models\TexPropCube.Ase" Name="TexPropCube"
#exec NEW StaticMesh File="models\TexPropSphere.Ase" Name="TexPropSphere"
#exec NEW StaticMesh File="models\TexPropCube.Ase" Name="GbxShaderPreviewCube"

// Objects.
var const level       Level;
var const model       TempModel;
var const texture     CurrentTexture;
var const staticmesh  CurrentStaticMesh;
var const mesh		  CurrentMesh;
var const class       CurrentClass;
var const transbuffer Trans;
var const textbuffer  Results;
var const int         Pad[8];

// Textures.
var const texture Bad, Bkgnd, BkgndHi, BadHighlight, MaterialArrow, MaterialBackdrop;

// Used in UnrealEd for showing materials
var staticmesh	TexPropCube;
var staticmesh	TexPropSphere;
var staticmesh	GbxShaderPreviewCube;

// Toggles.
var const bool bFastRebuild, bBootstrapping;

// Other variables.
var const config int AutoSaveIndex;
var const int AutoSaveCount, Mode, TerrainEditBrush, ClickFlags;
var const bool MightNeedSave;
var const float MovementSpeed;
var const package PackageContext;
var const vector AddLocation;
var const plane AddPlane;

// Misc.
var const array<Object> Tools;
var const class BrowseClass;

// Grid.
var const int ConstraintsVtbl;
var(Grid) config bool GridEnabled;
var(Grid) config bool SnapVertices;
var(Grid) config float SnapDistance;
var(Grid) config vector GridSize;

// Rotation grid.
var(RotationGrid) config bool RotGridEnabled;
var(RotationGrid) config rotator RotGridSize;

// Advanced.
var(Advanced) config bool UseSizingBox;
var(Advanced) config bool UseAxisIndicator;
var(Advanced) config float FovAngleDegrees;
var(Advanced) config bool GodMode;
var(Advanced) config bool AutoSave;
var(Advanced) config byte AutosaveTimeMinutes;
var(Advanced) config string GameCommandLine;
var(Advanced) config array<string> EditPackages;
var(Advanced) config bool AlwaysShowTerrain;
// changed by Demiurge (3DDragRot)
var(Advanced) config bool LoadEntirePackageWhenSaving;
var(Advanced) config bool UseOldInterface;
var(Advanced) config bool DontUseArcball;
var(Advanced) config bool HideOrthoAxes;
// end Demiurge (3DDragRot)
// << GEARBOX/jmw:add - FEATURE: ViewCorrected3DDrag
var(Advanced) config bool ViewCorrected3DDrag;
// GEARBOX >>
// << GEARBOX/ZONER:add - FEATURE: Gearcraft style camera control
var(Advanced) config bool CameraControlGbxStyle;
var(Advanced) config bool CameraControlNoRoll;
var(Advanced) config bool CameraControlFlyAffectsZ;
// GEARBOX >>
// << GEARBOX/jmw:add - Feature: Measuring Tool displays configurable units.
// MeasuringToolUnits defines what unit the measuring tool uses.
// If MeasuringToolUnits == MTU_Custom, the unit multiplier is provided by
// MeasuringToolUnitsMultiplier and string suffix is provided by MeasuringToolUnitsStr.
var(MeasuringTool) config enum EMeasuringToolUnitType
{
	MTU_Unreal,
	MTU_Inches,
	MTU_Feet,
	MTU_FeetAndInches,
	MTU_Yards,
	MTU_Miles,
	MTU_Centimeters,
	MTU_Meters,
	MTU_Kilometers,
	MTU_Custom
} MeasuringToolUnits;
var(MeasuringTool) config float		MeasuringToolUnitsMultiplier;
var(MeasuringTool) config string	MeasuringToolUnitsStr;
// GEARBOX >>

defaultproperties
{
     Bad=Bad
     Bkgnd=Bkgnd
     BkgndHi=BkgndHi
	 MaterialArrow=MaterialArrow
	 MaterialBackdrop=MaterialBackdrop
	 BadHighlight=BadHighlight
	 GridSize=(X=16,Y=16,Z=16)
	 TexPropCube=StaticMesh'TexPropCube'
	 TexPropSphere=StaticMesh'TexPropSphere'
	 GbxShaderPreviewCube=StaticMesh'GbxShaderPreviewCube'
}
