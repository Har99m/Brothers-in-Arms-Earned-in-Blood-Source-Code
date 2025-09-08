//=============================================================================
// gbxWave.
// Created by: Dorian Gorski
// Purpose: Used by TriggeredScriptTimedSI
//=============================================================================
class gbxWave extends Object
	hidecategories(Object)
	editinlinenew;

struct GermanUnit
{
	var() edfindable Unit Unit_DE;
	var() name nmSpawnTag;

	var bool bSelected;
};

struct TimerSI
{
	var() edfindable gbxMessageTriggerSI gbxMT_Signal;
	var() float fDelayTillTrigger;
	var() name nmEvent;
};

var() editinline Array<GermanUnit> m_GermanUnits;
var() editinline Array<TimerSI> m_TimerSI;

var() int numUnitsToSelect;
var() float fDelayAfterComplete;

var() name nmCompleteEvent;

var() bool bIncrementSkill;
