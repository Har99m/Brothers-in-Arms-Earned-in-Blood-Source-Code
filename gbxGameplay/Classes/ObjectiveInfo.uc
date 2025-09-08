//=============================================================================
// Object to facilitate storing an item with active objective information
//
// << GBX/PAD:created -- entire file
//
//=============================================================================

class ObjectiveInfo extends Object
	editinlinenew;



var	()	localized string	m_szShortDesc;		// A short description of the objective to be used in a list
var	()	localized string	m_szLongDesc;		// A long description to be used in a display box
var	()	EObjectiveComplete	m_eComplete;		// The status of the objective (inactive, active, complete, or failed)
var () name					m_szActivateEvent;	// The tag of Actors to trigger when this objective is activated.
var () name					m_szCompleteEvent;	// The tag of Actors to trigger when this objective is complete.
var () name					m_szFailedEvent;	// The tag of Actors to trigger when this objective fails.
var () bool					m_fCritical;		// If true, then this objective failing will end the game.
var	() bool					m_fPrimary;			// If true, this is a primary objective that must be completed to succeed in the mission

defaultproperties
{
}
