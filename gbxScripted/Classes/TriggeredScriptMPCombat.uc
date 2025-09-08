//=============================================================================
// TriggeredScriptMPCombat.
// Created by: Dorian Gorski
//=============================================================================
class TriggeredScriptMPCombat extends TriggeredScript
	placeable;

struct Orders
{
	var() edfindable Unit Unit_DE;
	var() name nmPathNode;
};

struct EventList
{
	var() float fSleep;
	var() name nmEvent;
};

var(Events) edfindable gbxFollowBeacon gbxFB_Beacon;
var(Events) edfindable TriggeredScriptMPCombat TSC_NextCombat;

var(Events) export editinline Array<Orders> m_Orders;
var(Events) export editinline Array<EventList> m_EventList;

var(Events) export editinline Array<name> nmDestroyList;
var(Events) export editinline Array<name> nmReTriggerEventList;

var int i;
var bool bActive;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	bActive = FALSE;
}

//=============================================================================
// Checks if the current combat is complete, if not it updates the beacon
//=============================================================================
function bool IsComplete()
{
	local int i;

	for ( i = 0; i < m_Orders.Length; ++i )
	{
		if ( m_Orders[i].Unit_DE != None && m_Orders[i].Unit_DE.GetNumLivingMembers() > 0 )
		{
			if ( gbxFB_Beacon != None )
				gbxFB_Beacon.m_anOwner = m_Orders[i].Unit_DE.Leader;

			return FALSE;
		}
	}

	return TRUE;
}

//=============================================================================
// Finds and enables beacon for next combat
//=============================================================================
function HandleNext( TriggeredScriptMPCombat TSC_NC )
{
	if ( TSC_NC != Self )
	{
		if ( TSC_NC.bActive )
		{
			if ( TSC_NC.gbxFB_Beacon != None && !TSC_NC.gbxFB_Beacon.bEnabled )
			{
				SLog( "**** " $ Tag $ " is triggering " $ TSC_NC.gbxFB_Beacon.Tag $ " because it is active and disabled." );
			 	ACTION_TriggerEvent( TSC_NC.gbxFB_Beacon.Tag );
			}
		}
		else
		{
			if ( TSC_NC.GetStateName() == 'ReTriggered' )
				HandleNext( TSC_NC.TSC_NextCombat );
			else
			{
				SLog( "**** " $ Tag $ " is triggering " $ TSC_NC.gbxFB_Beacon.Tag $ " because it is the next combat, but not active." );
				ACTION_TriggerEvent( TSC_NC.gbxFB_Beacon.Tag );
			}
		}
	}
	else
	{
		SLog( "**** Map Complete ****" );
		ACTION_TriggerEvent( Event );
	}
}

//=============================================================================

state Triggered
{
	function OnTrigger()
	{
		SLog( "*** Error Trigger Multiple" );
		// GoToState( 'ReTriggered' );
	}

	Begin:

	// Destroy all in Destroy list
	for ( i = 0; i < nmDestroyList.Length; ++i )
		ACTION_DestroyActor( nmDestroyList[i] );

	bActive = TRUE;

	// Trigger all in Event list
	for ( i = 0; i < m_EventList.Length; ++i )
	{
		sleep( m_EventList[i].fSleep );
		ACTION_TriggerEvent( m_EventList[i].nmEvent );
	}

	// Order all in Order list
	for ( i = 0; i < m_Orders.Length; ++i )
	{
		if( m_Orders[i].nmPathNode != '' )
			ACTION_OrderMove( m_Orders[i].Unit_DE.Tag, m_Orders[i].nmPathNode );
	}

	GoToState( 'ReTriggered' );

	ScriptEnd:
}

state ReTriggered
{
	function OnTrigger()
	{
		GoToState( 'ReTriggered' );
	}

	Begin:

	if ( IsComplete() && bActive )
	{
		SLog( "**** Combat " $ Tag $ " is complete." );

		bActive = FALSE;

		if ( gbxFB_Beacon.bEnabled )
		{
			ACTION_TriggerEvent( gbxFB_Beacon.Tag );
			HandleNext(TSC_NextCombat);
		}

		// Trigger all in ReTriggerEvent list
		for ( i = 0; i < nmReTriggerEventList.Length; ++i )
			ACTION_TriggerEvent( nmReTriggerEventList[i] );
	}

	ScriptEnd:
}
