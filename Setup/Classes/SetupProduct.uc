//=============================================================================
// SetupProduct: Information about an installable product.
//=============================================================================
class SetupProduct extends SetupObject
	native
	perobjectconfig;



// Per product information.
var config string Product;
var config string Version;

// Per product, per-language information.
var localized string LocalProduct, Developer, Publisher;
var localized string ProductURL, VersionURL, DeveloperURL, AdobeInstallURL, XFireURL;

defaultproperties
{
	Product="Earned In Blood"
	Version="100"
	LocalProduct="Earned In Blood"
	Developer="Gearbox Software"
	Publisher="Ubisoft"
	ProductURL="http://www.brothersinarmsgame.com/"
	VersionURL="http://www.brothersinarmsgame.com/"
	DeveloperURL="http://www.gearboxsoftware.com/"
	AdobeInstallURL="http://www.adobe.com/products/acrobat/readstep2.html?c=us"
	XFireURL="http://www.xfire.com/xf/index.php"	
}
