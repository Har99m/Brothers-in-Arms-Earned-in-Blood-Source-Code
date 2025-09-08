class WargameScriptedSequence extends ScriptedSequence;



var WargameScriptedSequence EnemyAcquisitionScript;
var Controller CurrentUser;
var WargameScriptedSequence NextScript;	// list of scripts with same tag
var bool bFirstScript;				// first script in list of scripts
var() bool bSniping;				// bots should snipe when using this script as a defense point
var() bool bDontChangeScripts;		// bot should go back to this script, not look for other compatible scripts
var bool  bFreelance;					// true if not claimed by any game objective
var() bool bRoamingScript;				// if true, roam after reaching
var() byte priority;				// used when several scripts available (e.g. defense scripts for an objective)
var() name EnemyAcquisitionScriptTag;	// script to go to after leaving this script for an acquisition
var() float EnemyAcquisitionScriptProbability;	// likelihood that bot will use acquisitionscript
// GBX:PAD: Removed the SnipingVolume script
//var() name SnipingVolumeTag;		// area defined by volume in which to look for (distant) sniping targets
var() class<Weapon> WeaponPreference;	// bots using this defense point will preferentially use this weapon

var float NumChecked;
var bool bAvoid;

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	FreeScript();
}

function FreeScript()
{
	CurrentUser = None;
}

function BeginPlay()
{
	local WargameScriptedSequence S;
//	local SnipingVolume V;

	Super.BeginPlay();

	if ( EnemyAcquisitionScriptTag != '' )
	{
		ForEach AllActors(class'WargameScriptedSequence',EnemyAcquisitionScript,EnemyAcquisitionScriptTag)
			break;
	}

	if ( bFirstScript )
	{
		// first one initialized - create script list
		ForEach AllActors(class'WargameScriptedSequence',S,Tag)
			if ( S != self )
			{
				NextScript = S;
				NextScript.bFirstScript = false;
				break;
			}
	}

// GBX:PAD: Removed the SnipingVolume script
//	if ( SnipingVolumeTag != 'None' )
//		ForEach AllActors(class'SnipingVolume',V,SnipingVolumeTag)
//			V.AddDefensePoint(self);
}

defaultproperties
{
	bFirstScript=true
	bFreelance=true
	EnemyAcquisitionScriptProbability=+1.0
//    Actions(0)=ScriptedAction'DefensePointDefaultAction1'
//    Actions(1)=ScriptedAction'DefensePointDefaultAction2'
	ScriptControllerClass=class'Gameplay.ScriptedController'
}
