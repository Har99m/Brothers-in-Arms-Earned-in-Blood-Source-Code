//=============================================================================
// gbxMessageSI.
//=============================================================================
class gbxMessageSI extends gbxMessage
	hidecategories(MessageBroadcast,MessageData,MessageDuplication,MessageLocation);

struct MoveLocation
{
	var() bool bClearFailTryAnother;								// If the check clear failed try another
	var() bool bUnitAssault;										// If flagged this will cause an assault on the unit which triggered the message
	var() export editinline Array<name> nmPathNode;					// PathNode to move to, if multiple paths are supplied do sub movements
	var() export editinline Array<name> nmgbxMT_CheckClear;			// Check if the follow areas are clear before moving
	var() edfindable gbxDelayedMove DelayedMove;
};

// change here
enum ReactionSkill
{
	RS_All,
	RS_Novice,
	RS_Intermediate,
	RS_Advanced,
	RS_Veteran
};

struct SIData
{
	var() ReactionSkill m_ReactionSkill;

	var() edfindable Unit Unit_DE;

	var() name nmEvent;
	var() name nmEventSuccess;
	var() name nmEventFailure;

	var() export editinline Array<MoveLocation> m_Movement;
	var() int numStage;

	var() float fScore;

	var() bool bCheckSupressed;
};

var() export editinline Array<SIData> m_GermanUnits;
var name TriggerTag;
var name MatchTag;

defaultproperties
{
}
