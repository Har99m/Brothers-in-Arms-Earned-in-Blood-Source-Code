//=============================================================================
// UWindowClientWindow - a blanked client-area window.
//=============================================================================
class UWindowClientWindow extends UWindowWindow;



#exec TEXTURE IMPORT FILE=Textures\Background.tga GROUP="Icons" MIPS=OFF COMPRESS=DXT1


function Close(optional bool bByParent)
{
	if(!bByParent)
		ParentWindow.Close(bByParent);

	Super.Close(bByParent);
}
