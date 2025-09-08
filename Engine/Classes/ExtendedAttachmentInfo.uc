//=============================================================================
// Object to facilitate storing information about an extended attachment to a model
//
// << GBX/PAD:created -- entire file
//
//=============================================================================

class ExtendedAttachmentInfo extends Object
	editinlinenew;



var		AttachedPart		m_AttachedPart;		// The actor containing the reference information of the part being attached
var	()	name				m_nmSocketName;		// The name of the socket used to attach these two meshs.
var	()	name				m_nmPartName;		// The name of the part to attach to this socket.
var ()  string				m_szGroupName;		// The string containing the name of the attachment group to use.
var ()	bool				bUseSmirkFacialExpressions;  // display smirk facial expressions on this attachment (head)
var ()	bool				bUseScowlFacialExpressions;  // display scowl facial expressions on this attachment (head)

defaultproperties
{
}
