//=============================================================================
// TexturePool
// maintains a pool of in-use textures, freeing textures as needed to load new ones
//=============================================================================
class TexturePool extends object
	native;

cpptext
{
	void UnloadTexture(int index);
	INT FindOldestTexture();
	UBOOL CanLoadTexture(UTexture *tex);
	void PurgeTextures(UTexture *newTexture=NULL);
}

struct native TexturePoolItem_s
{
	var() Texture						MyTexture;
	var() bool							bLoaded;
	var() bool							bNeeded;
	var() int							UseCount;
};


var ObjectPool							RenderTextures;		// freelist of textures that are proxy textures for the pool

var private array<TexturePoolItem_s>	Textures;			// source data to be displayed through RenderTextures

var private int							MaxTextureCount;
var private int							MaxTextureSize;
var private int							CurrentTextureSize;		// size of textures currently loaded
var private int							PeakTextureSize;
var private int							CurrentTextureCount;	// number of textures currently loaded
var private int							PeakTextureCount;
var private int							CurrentUseCount;		// used to track textures that haven't been used in a while
var bool								bStrictTextureLimit;	// if set, will not load a texture that's too large even transiently

// =======================================================================================================================================================
// Initialization
// =======================================================================================================================================================
function Init(Object Outer, optional int maxSize, optional int maxCount)
{
	RenderTextures = new( Outer )class'ObjectPool';
	CurrentUseCount = 1;
	MaxTextureCount = maxCount;
	MaxTextureSize = maxSize;
}

function Flush()
{
	local int i;

	log("--------------------------------------------------------",'guilog');
	log("TexturePool::Flush",'guilog');
	log("Loaded Count : (cur=" $CurrentTextureCount $", peak=" $PeakTextureCount $") / max=" $MaxTextureCount, 'guilog');
	log("Loaded Size  : (cur=" $CurrentTextureSize $", peak=" $PeakTextureSize $") / max=" $MaxTextureSize, 'guilog');
	log("RenderTextureCount=" $RenderTextures.Objects.Length, 'guilog');
	log("Textures: Count=" $Textures.Length, 'guilog');

	for (i=0; i<Textures.Length; i++)
	{
		log(String(Textures[i].MyTexture), 'guilog');
		UnloadTexture(i);
	}

	log("--------------------------------------------------------",'guilog');

	Textures.Length = 0;
}

function Material AllocRenderMaterial()
{
	local Texture result;

	result = Texture( RenderTextures.AllocateObject(class'Texture', Outer) );
	result.bNoFlushMipMaps = true;

	return result;
}

function FreeRenderMaterial(out Material tex)
{
	SetCurrentTexture(Texture(tex), -1);
	RenderTextures.FreeObject(tex);
	tex = None;
}

// =======================================================================================================================================================
// The good stuff
// =======================================================================================================================================================
// while any texture will do
function bool GetTexture(Material dst, optional string texName)
{
	local Texture src;
	local int i;

	if (Texture(dst) == None)
	{
		log("WARNING: TexturePool::GetTexture - dst must be a texture object.");
		return false;
	}

	if (texName == "")
	{
		SetCurrentTexture(Texture(dst), -1);
		return true;
	}

	src = Texture(DynamicLoadObject(texName, class'Texture'));

	if (src == None)
		return false;

	i = FindTexture(src);
	if (i == -1)
		i = AddTexture(src);

	if (i == -1)
		return false;

	SetCurrentTexture(Texture(dst), i);

	return true;
}

function MarkAsUnneeded(string texName)
{
	local Texture tex;
	local int i;

	tex = Texture(FindObject(texName, class'Texture'));
	log("Marking texture " $texName $" (" $tex $") as unneeded.", 'guilog');
	if (tex == None)
		return;

	i = FindTexture(tex);
	if (i != -1)
		Textures[i].bNeeded = false;
}

private function SetCurrentTexture(Texture dst, int index)
{
	local bool bMustUnload;

	if (index != -1)
	{
		// load the texture.  If it fails but the texture was loaded, it must be unloaded
		bMustUnload = !LoadTexture(index);
		if (Textures[index].bLoaded)
		{
			MirrorTexture(dst, Textures[index].MyTexture);

			Textures[index].bNeeded = true;
			Textures[index].UseCount = CurrentUseCount;
			CurrentUseCount++;

			if (bMustUnload)
			{
				UnloadTexture(index);		
			}
		}
	}
	else
	{
		MirrorTexture(dst, None);
	}
}

// MirrorTexture
// Copies important parts of the texture and its data from src to dst
private native function MirrorTexture(Texture dst, Texture src);

// LoadTexture
// Loads the texture data for the given index
// Will attempt to free the oldest of current in-use textures if this is a limited size pool
// If the texture is greater than the size of the whole pool, result will be false
// Texture will still load if bStrictTextureLimit is false but it should be unloaded immediately
// Result will also be false if  the load failed.
private native function bool LoadTexture(int index);

// UnloadTexture
// Unloads the texture data for the given index
private native function UnloadTexture(int index);

// =======================================================================================================================================================
// list management
// =======================================================================================================================================================
private function int AddTexture(Texture tex)
{
	local int i;

	i = Textures.Length;
	Textures.Length = i+1;
	Textures[i].MyTexture = tex;
	Textures[i].bLoaded = false;
	Textures[i].bNeeded = true;
	Textures[i].UseCount = 0;

	return i;
}

private function int FindTexture(Texture tex)
{
	local int i;

	if (tex == None)
		return -1;

	for (i=0; i<Textures.Length; i++)
	{
		if (Textures[i].MyTexture == tex)
			return i;
	}

	return -1;
}

defaultproperties
{
	MaxTextureCount=0
	MaxTextureSize=0

}
