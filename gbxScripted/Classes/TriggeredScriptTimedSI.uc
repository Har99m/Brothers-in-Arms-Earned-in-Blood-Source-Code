//=============================================================================
// TriggeredScriptTimedSI.
// Created by: Dorian Gorski
// Purpose: For LD to create timed counter attacks reusing the SI system
//=============================================================================
class TriggeredScriptTimedSI extends TriggeredScript
	placeable;

var(Events) export editinline Array<gbxWave> m_Waves;
var(Events) edfindable TriggeredVolume TrigVolume_CheckActive;	// Every TimerSI should have a fail safe volume setup for assaults that is triggered on, but off after a wave is complete
var(Events) bool bLoopable;

var Array<Unit> Units_InCurrent;

var int numLivingInCurrent;	// This should never exceed 8
var int numCurrentWave;		// This should never exceed m_Waves.Length
var int numCurrentTimer;	// This should never exceed m_Waves[n].m_TimerSI.Length

//=====================================
function PostBeginPlay()
{
	local int i, j;

	Super.PostBeginPlay();

	numLivingInCurrent = 0;
	numCurrentWave = 0;
	numCurrentTimer = 0;

	for ( i = 0; i < m_Waves.Length; i++ )
	{
		for ( j = 0; j < m_Waves[i].m_GermanUnits.Length; j++ )
			m_Waves[i].m_GermanUnits[j].bSelected = FALSE;
	}
}

//=====================================
// Looks at Units_InCurrent and removes bad or dead units
//=====================================
function CullUnits()
{
	local int i;

	for ( i = 0; i < Units_InCurrent.Length; i++ )
	{
		if ( Units_InCurrent[i] == None )
		{
			SLog( "**** Culling member " $ i $ " of Units_InCurrent because the Unit does not exist. ****" );
			Units_InCurrent.Remove(i, 1);
		}
		else if ( Units_InCurrent[i].GetNumLivingMembers() <= 0 )
		{
			SLog( "**** Culling member " $ i $ " of Units_InCurrent because all members are dead. ****" );
			Units_InCurrent.Remove(i, 1);
		}
	}
}

//=====================================
// Find number of living from Units_InCurrent
//=====================================
function int GetLivingInCurrent()
{
	local int i;

	CullUnits();

	numLivingInCurrent = 0;
	for ( i = 0; i < Units_InCurrent.Length; i++ )
	{
		if ( Units_InCurrent[i] != None )
			numLivingInCurrent += Units_InCurrent[i].GetNumLivingMembers();
	}	

	return numLivingInCurrent;
}

//==========================================================================================================================================================

state Triggered
{
	function OnTrigger()
	{
		SLog( "**** " $ Tag $ " was triggered while in the Triggered state. This is an error and was prevented. *****" );
	}

	Begin:

	// Start first wave
	if ( m_Waves.Length > 0 )
		GoToState( 'ProcessWave' );
	else
	{
		SLog( "**** No waves exist ****" );
		GoToState( 'ErrorState' );
	}

	ScriptEnd:
}

//==========================================================================================================================================================

state ProcessWave
{
	function OnTrigger()
	{
		SLog( "**** " $ Tag $ " was triggered while in the ProcessWave state. This is an error and was prevented. *****" );
	}

	//=====================================
	// This randomly selects Germans from the m_GermanUnits list before moving on to the timer state
	//=====================================
	function SelectGermans( gbxWave m_CWave )
	{
		local int numSelected;
		local int numRand;

		if ( m_CWave.m_GermanUnits.Length <= 0 )
		{
			SLog( "**** No m_GermanUnits given in m_Waves[" $ numCurrentWave $ "]. ****" );
			return;
		}

		if ( m_CWave.numUnitsToSelect >= m_CWave.m_GermanUnits.Length )
		{
			m_CWave.numUnitsToSelect = m_CWave.m_GermanUnits.Length;
			
			SLog( "**** Spawning all Germans in current wave *****" );

			for ( numSelected = 0; numSelected < m_CWave.m_GermanUnits.Length; numSelected++ )
				SpawnGroup(m_CWave.m_GermanUnits[numSelected]);

			return;
		}
		else
		{
			SLog( "**** Randomly selecting " $ m_CWave.numUnitsToSelect $ " from the list *****" );

			numSelected = 0;
			while( numSelected < m_CWave.numUnitsToSelect )
			{
				numRand = RAND(m_CWave.m_GermanUnits.Length);
				if ( !m_CWave.m_GermanUnits[numRand].bSelected )
				{
					m_CWave.m_GermanUnits[numRand].bSelected = TRUE;
					SpawnGroup(m_CWave.m_GermanUnits[numRand]);
					++numSelected;
				}
			}

			return;
		}
	}

	//=====================================
	// A group has been selected to be spawned, process it
	//=====================================
	function SpawnGroup( gbxWave.GermanUnit m_GUSelected )
	{
		if ( m_GUSelected.Unit_DE != None )
		{
			SLog( "**** Spawning group " $ m_GUSelected.nmSpawnTag $ " ****" );

			ACTION_TriggerEvent( m_GUSelected.nmSpawnTag );

			Units_InCurrent.Insert( Units_InCurrent.Length, 1 );
			Units_InCurrent[Units_InCurrent.Length-1] = m_GUSelected.Unit_DE;
		}
		else
			SLog( "**** No Unit Specified for m_GermanUnits given in m_Waves[" $ numCurrentWave $ "]. ****" );
	}

	//=====================================
	function Timer()
	{
		SLog( "**** " $ Tag $ " was had a timer event while in the ProcessWave state. This is an error and was prevented. *****" );
	}

	Begin:

	// Clear timer
	SetTimer( 0, FALSE );

	// Check for delays before starting next wave
	if ( numCurrentWave > 0 )
		sleep(m_Waves[numCurrentWave-1].fDelayAfterComplete);

	SLog( "**** Processing Wave " $ numCurrentWave $ " *****" );

	SelectGermans(m_Waves[numCurrentWave]);
	GoToState( 'WaitingForWaveToComplete' );
}

//==========================================================================================================================================================

state WaitingForWaveToComplete
{
	//=====================================
	// Checks if all Germans in current wave are dead and if the current wave is done processing.
	//=====================================
	function OnTrigger()
	{
		local int i;

		SLog( "**** Triggered while in the WaitingForWaveToComplete state, checking if wave is complete. ****" );

		if ( GetLivingInCurrent() <= 0 )
		{
			// Trigger wave complete event
			ACTION_TriggerEvent( m_Waves[numCurrentWave].nmCompleteEvent );

			if (m_Waves[numCurrentWave].bIncrementSkill)
			{
				ACTION_IncrementEnemyAISkillSet();
			}

			// Disable fail safe assault volume
			if ( TrigVolume_CheckActive.bInitiallyActive )
			{
				SLog( "**** " $ TrigVolume_CheckActive $ " is being disabled. ****" );
				TrigVolume_CheckActive.bInitiallyActive = FALSE;
			}

			// Look for next wave
			++numCurrentWave;
			if ( numCurrentWave < m_Waves.Length )
			{
				if ( Units_InCurrent.Length > 0 )
					CullUnits();

				numLivingInCurrent = 0;
				numCurrentTimer = 0;

				for ( i = 0; i < m_Waves.Length; i++ )
					m_Waves[numCurrentWave-1].m_GermanUnits[i].bSelected = FALSE;

				GoToState( 'ProcessWave' );
			}
			else
				GoToState( 'Complete' );
		}
	}

	//=====================================
	// Processes current m_TimerSI
	//=====================================
	function Timer()
	{
		local gbxWave.TimerSI m_TSI;

		SLog( "**** Processing timer " $ numCurrentTimer $ " from wave " $ numCurrentWave $ " *****" );

		m_TSI = m_Waves[numCurrentWave].m_TimerSI[numCurrentTimer];

		if ( m_TSI.gbxMT_Signal != None )
			m_TSI.gbxMT_Signal.Touch( Self );

		ACTION_TriggerEvent( m_TSI.nmEvent );

		++numCurrentTimer;
		if ( numCurrentTimer < m_Waves[numCurrentWave].m_TimerSI.Length )
			SetTimer( m_Waves[numCurrentWave].m_TimerSI[numCurrentTimer].fDelayTillTrigger, FALSE );
		else
			numCurrentTimer = 0;
	}

	Begin:

	if ( m_Waves[numCurrentWave].m_TimerSI.Length > 0 )
		SetTimer( m_Waves[numCurrentWave].m_TimerSI[numCurrentTimer].fDelayTillTrigger, FALSE );
	else
		SLog( "*** No TimerSI members existed for m_Waves[" $ numCurrentWave $ "]. *****" );

	OnTrigger();
}

//==========================================================================================================================================================

state Complete
{
	//=====================================
	function OnTrigger()
	{
		SLog( "**** " $ Tag $ " was triggered while in the Complete state. This is an error and was prevented. *****" );
	}

	//=====================================
	function Timer()
	{
		SLog( "**** " $ Tag $ " was had a timer event while in the Complete state. This is an error and was prevented. *****" );
	}

	Begin:

	SLog( "**** " $ Tag $ " is complete. All waves have been performed and timed events. *****" );

	// Clear timer
	SetTimer( 0, FALSE );

	// Check for delays before starting completion event
	if ( numCurrentWave > 0 )
		sleep(m_Waves[numCurrentWave-1].fDelayAfterComplete);

	GoToState( 'StartOver' );
}

state StartOver
{
	function OnTrigger()
	{
		if ( bLoopable )
		{
		SLog( "**** Starting over ****" );
		PostBeginPlay();
		GoToState( 'Triggered' );
	}
	}

	Begin:
	ACTION_TriggerEvent( Event );
	ScriptEnd:
}

//==========================================================================================================================================================

state ErrorState
{
	function OnTrigger()
	{
		SLog( "**** " $ Tag $ " was triggered while in the ErrorState state. This is an error and was prevented. *****" );
	}

	Begin:

	SLog( "**** In Error State, TimedSI Script Halted ****" );
}

