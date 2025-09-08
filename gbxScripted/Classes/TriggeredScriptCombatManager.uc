//=============================================================================
// TriggeredScriptCombatManager.
// Created by: Dorian Gorski
// Purpose: To enable and disable combat triggers, allowing a maximum of 2
// combats to run.
//=============================================================================
class TriggeredScriptCombatManager extends TriggeredScript
	placeable;

struct Combat
{
	var() edfindable TriggeredScriptCombat TSC_Combat;
};

var(Events) export editinline Array<Combat> m_TS_Combats;
var(Events) export editinline Array<name> m_nmCombatTriggers;

var bool bOff;
var int numActive;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	bOff = FALSE;
}

//=============================================================================
// Counts the number of active combats in the Combat list
//=============================================================================
function int CountActive()
{
	local int i, numCount;

	numCount = 0;
	for ( i = 0; i < m_TS_Combats.Length; ++i )
	{
		if ( m_TS_Combats[i].TSC_Combat.bActive )
			++numCount;
	}

	return numCount;
}

//=============================================================================
// Toggles all of the triggers in the list
//=============================================================================
function ToggleTriggers()
{
	local int i;

	bOff = !bOff;

	for ( i = 0; i < m_nmCombatTriggers.Length; ++i )
		ACTION_TriggerEvent( m_nmCombatTriggers[i] );
}

//=============================================================================

state Triggered
{
	Begin:

	numActive = CountActive();
	SLog( "**** numActive: " $ numActive );

	if ( numActive > 1 )
	{
		if ( !bOff )
		{
			SLog( "Toggling combat triggers off" );
			ToggleTriggers();
		}
	}
	else if ( bOff )
	{
		SLog( "Toggling combat triggers on" );
		ToggleTriggers();
	}

	ScriptEnd:
}


