//=============================================================================
// Object to facilitate properties editing
//
// << GEARBOX/rmm:created -- entire file
//
//=============================================================================

class AttachmentsEditProps extends Object
	hidecategories(Object)
	collapsecategories
	native;



cpptext
{
	void PostEditChange();
}

//============================================================================= structs
struct native AttachmentSocketInfo
{
	var()	name		AttSocketName;
	var()	name		InterfaceMaterial;
	var()	bool		InterfaceMaterialDraw;
	var()	bool		PositionByBone;
	var()	name		PositionByBoneName;
	var()	rotator		RelativeRotation;
	var()	vector		RelativeScale;
	var()	vector		RelativeTranslation;
	var()	bool		SeamBlend;
	var()	FLOAT		SeamBlendAlpha;
	var()	FLOAT		SeamBlendThreshhold;
};

//-------------------------------------------------------
struct native AttachmentPartInfo
{
	var()	name		AttPartName;
	var()	name		InterfaceMaterial;
	var()	bool		InterfaceMaterialDraw;
	var()	name		MeshName;
};

//-------------------------------------------------------
struct native NamedAttachmentGroupInfo
{
	var()	string			GroupName;
	var()	array<string>	Parts;
};

//============================================================================= the vars

var		const int								WBrowserExtendedAnimationPtr;

var()	array<AttachmentSocketInfo>				Sockets;
var()	array<AttachmentPartInfo>				Parts;
var()	array<NamedAttachmentGroupInfo>			NamedGroups;


defaultproperties
{
	// TODO: (RMM) handle this in code because it's in a struct
}

//============================================================================= END.
