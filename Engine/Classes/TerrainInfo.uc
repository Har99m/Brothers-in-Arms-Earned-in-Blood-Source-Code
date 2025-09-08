class TerrainInfo extends Info
	noexport
	showcategories(Movement,Collision,Lighting,LightColor,Karma,Force)
	native
	placeable;

#exec Texture Import File=Textures\TerrainBad.tga MIPS=OFF COMPRESS=DXT1

struct NormalPair
{
	var vector Normal1;
	var vector Normal2;
};

enum ETexMapAxis
{
	TEXMAPAXIS_XY,
	TEXMAPAXIS_XZ,
	TEXMAPAXIS_YZ,
};

enum ESortOrder
{
	SORT_NoSort,
	SORT_BackToFront,
	SORT_FrontToBack
};

enum EDecoShader
{
    DECO_Basic,
    DECO_Grass,
    DECO_TallGrass,
};

struct TerrainLayer
{
	var() Material	Texture;
	var() Texture	AlphaMap;
	var() int		AlphaStreamIndex;
	var() float		UScale;
	var() float		VScale;
	var() float		UPan;
	var() float		VPan;
	var() ETexMapAxis TextureMapAxis;
	var() float		TextureRotation;
	var() Rotator	LayerRotation;
	var   Matrix	TerrainMatrix;
	var() float		KFriction;
	var() float		KRestitution;
};

struct DecorationLayer
{
	var() int			ShowOnTerrain;
	var() Texture		ScaleMap;
	var() Texture		DensityMap;
	var() Texture		ColorMap;
	var() StaticMesh	StaticMesh;
	var() rangevector	ScaleMultiplier;
	var() range			FadeoutRadius;
	var() range			DensityMultiplier;
	var() int			MaxPerQuad;
	var() int			Seed;
	var() int			AlignToTerrain;
	var() ESortOrder	DrawOrder;
	var() int			ShowOnInvisibleTerrain;
	var() int			LitDirectional;
	var() int			DisregardTerrainLighting;
	var() int			RandomYaw;
	var() Texture		SkewMap;				// << GEARBOX/jmw:add - FEATURE: Texture-skewed decorations >>
	var() range			FadeinRadius;			// << GEARBOX/ZONER:add - FEATURE: Minimum draw distance for decolayer >>
	var() EDecoShader   DecoShader;             // << GEARBOX/ZONER:add - FEATURE: deco shader selection >>
	var() range         ScaleRange;             // << GEARBOX/ZONER:add - FEATURE: vary scale of decos (uniform or shader dependant non-uniform scalar NOT VECTOR) >>
};


struct DecoInfo
{
	var vector	Location;
	var plane   NewRotation;    // really a quaternion
	var color   Color;          //
	var float   Scale;
};

struct DecoSectorInfo
{
	var array<DecoInfo>	DecoInfo;
	var vector			Location;
	var float			Radius;
};

struct DecorationLayerData
{
	var array<DecoSectorInfo> Sectors;
};

var() int						TerrainSectorSize;
var() Texture					TerrainMap;
var() vector					TerrainScale;
var() TerrainLayer				Layers[32];
var() array<DecorationLayer>	DecoLayers;
var() float						DecoLayerOffset;
var config float				DecoDrawDistanceScale;
var() plane                     SunlightColor;
var() plane                     ShadeColor;
var() bool						Inverted;

// This option means use half the graphics res for Karma collision.
// Note - Karma ignores per-quad info (eg. 'invisible' and 'edge-turned') with this set to true.
var() bool						bKCollisionHalfRes;

var() bool						m_fTerrainDisabled;

//
// Internal data
//
var transient int							RuntimeFlags;
var	native const array<DecorationLayerData> DecoLayerData;
var native const array<TerrainSector>		Sectors;
var native const int						HeightmapX;
var native const int 						HeightmapY;
var native const int 						SectorsX;
var native const int 						SectorsY;
var native const TerrainPrimitive 			Primitive;
var native const vector						ToWorld[4];
var native const vector						ToHeightmap[4];
var native const array<int>					SelectedVertices;
var native const int						ShowGrid;
var const array<int>						QuadVisibilityBitmap;
var const array<int>						EdgeTurnBitmap;
var const array<material> QuadDomMaterialBitmap;
var native const array<int>					RenderCombinations;
var native const array<int>					VertexStreams;
var native const array<int>					WeightStreams;
var native const array<color>				VertexColors;
var native const array<color>				PaintedColor;		// editor only
var native const Texture CollapsedLayers;

defaultproperties
{
	Texture=Texture'Engine.S_TerrainInfo'
	TerrainScale=(X=64,Y=64,Z=64)
	bStatic=True	// GBX:PAD - Changed this back since it wrecks terrain in multiplayer, plus there is a different, more stable way now to destroy terrain
//	bStatic=False  // GBX:jlb - changed to allow destroyable terrain
	bStaticLighting=True
	bWorldGeometry=true
    bHidden=true
	TerrainSectorSize=16
	bKCollisionHalfRes=False
	m_fTerrainDisabled=False

	bAcceptsProjectors=True
	bProjFlag_Shadow=True
	bProjFlag_VehicleShadow=True
	bProjFlag_LevelShadow=True
	bProjFlag_Blood=True
	bProjFlag_Bullet=True
	bProjFlag_Blast=True
	bProjFlag_SAVIcon=True
	bProjFlag_ObjectiveIcon=True
	bProjFlag_CommandRing=True

	DecoDrawDistanceScale=1.0f
}
