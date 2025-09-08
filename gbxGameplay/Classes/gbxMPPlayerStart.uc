//=============================================================================
// Gearbox Multiplayer Player start location.
//=============================================================================
class gbxMPPlayerStart extends gbxPlayerStart
	placeable;

var() ETeamMemberID TeamMemberID;			// which team member can spawn at this start
var() bool RandomInsteadOfTeamMemberID;		// if true, the player start will have a random modifier so that the player doesn't always spawn
											// at the same location. This is used in lieu of normal TeamMemberID spawn rules.
var() bool bNotInObjective;
var() bool bNotInDefense;
var() bool bNotInTimed;

var() Name BriefingRoomViewActor;			// Tag name of an actor to take Location and Rotation from when in briefing room. Set to None to make this actor
											// invalid in the briefing room
var() Name AssignedPawnName;				// If set, this name will be given to the newly spawned player pawn

defaultproperties
{
	RandomInsteadOfTeamMemberID = false
	BriefingRoomViewActor = None
	CollisionHeight = 100.0f	// Fix Bug 5580: inaccuracy could lead to client players popping up and down on spawn. Making the collision height slightly
								// higher than it needs to be fixes this problem, since the players will now spawn just a hair in the air...
}
