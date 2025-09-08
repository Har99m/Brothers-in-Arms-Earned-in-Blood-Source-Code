class GorePackSetup extends Object
	abstract;

var	array<string>		PackGoreTextureNames;
var	array<Texture>		PackGoreTextures;
var array<Color>		PackGoreHandState;

simulated static function InitGorePackObject()
{
	local	int	i;
	
	if ((Default.PackGoreTextures.Length > 0) && (Default.PackGoreTextures[ 0 ] != None))
	{
		return;
	}
	
	for (i = 0; i < Default.PackGoreTextureNames.Length; i++)
	{
		Default.PackGoreTextures[ i ] = Texture(DynamicLoadObject( Default.PackGoreTextureNames[ i ], class'Texture' ));
	}
}

simulated static function int GetNumPackGoreTextures()
{
	InitGorePackObject();
	return Default.PackGoreTextures.Length;
}

simulated static function Texture GetPackGoreTexture(int nPackLimb)
{
	InitGorePackObject();

	if (nPackLimb >= Default.PackGoreTextures.Length)
		return None;  // nPackLib parameter was larger than the number of Textures in the array

	return Default.PackGoreTextures[ nPackLimb ];
}

simulated static function Color GetPackGoreHandState(int nPackLimb)
{
	return Default.PackGoreHandState[ nPackLimb ];
}

defaultproperties
{
	PackGoreHandState(0)=(R=1,G=1,B=1)
	PackGoreHandState(1)=(R=0,G=1,B=1)
	PackGoreHandState(2)=(R=0,G=1,B=1)
	PackGoreHandState(3)=(R=1,G=1,B=1)
	PackGoreHandState(4)=(R=1,G=0,B=1)
	PackGoreHandState(5)=(R=1,G=1,B=1)
}
