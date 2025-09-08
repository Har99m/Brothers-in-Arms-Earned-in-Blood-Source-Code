//=============================================================================
// TriggeredScriptCheckpoint.
// Created by: Dorian Gorski
//=============================================================================
class TriggeredScriptCheckpoint extends TriggeredScript
	placeable;

var(Events) export editinline Array<name> nmDestroyList;
var(Events) export editinline Array<name> nmEventList;
var(Events) export editinline Array<name> nmPostFadeEventList;

var(Events) int numObjective;

var WargamePlayerController WPC_Ref;

//=============================================================================
function DestroyList()
{
	local int i;

	// Destroy all in Destroy list
	for ( i = 0; i < nmDestroyList.Length; ++i )
		ACTION_DestroyActor( nmDestroyList[i] );
}

//=============================================================================
function EventList( Array<name> nmList )
{
	local int i;

	// Trigger all in nmList
	for ( i = 0; i < nmList.Length; ++i )
		ACTION_TriggerEvent( nmList[i] );
}

//=============================================================================
// Used to lock or unlock/lock the players movement, 
// hide/show hud, and disable/enable battle dialogue
//=============================================================================
function LockPlayer( bool bLock )
{
	if ( bLock )
	{
		WPC_Ref = GetLocalPlayerController();

		ACTION_DisableBattleDialogue();
		ACTION_HideHUD( WPC_Ref, TRUE );
		ACTION_LockPlayerMovement( GetLocalPlayerPawn() );
	}
	else
	{
		// ACTION_ClearForcedFaceActor();
		ACTION_EnableBattleDialogue();
		ACTION_HideHUD( WPC_Ref, FALSE );
		ACTION_UnLockPlayerMovement( GetLocalPlayerPawn() );
	}
}

//=============================================================================
state Triggered
{
	function OnTrigger()
	{
		// Trigger Once
	}

	Begin:

	LockPlayer( TRUE );
	DestroyList();

	ACTION_TriggerEvent( Event );
	EventList( nmEventList );

	ACTION_FadeOverlay( WPC_Ref, 2, 2.0 );
	sleep( 1.0 );
	LockPlayer( FALSE );
	sleep( 1.0 );

	EventList( nmPostFadeEventList );   // Moved nmPostFadeEventList up before objective display

	// Display Objective
	ACTION_SetObjectiveStatus( numObjective, OI_Active, 'ObjectiveList' );
	ACTION_DisplayObjective( numObjective, 'ObjectiveList', 4.0 );
	sleep( 4.0 );

	ScriptEnd:
}
