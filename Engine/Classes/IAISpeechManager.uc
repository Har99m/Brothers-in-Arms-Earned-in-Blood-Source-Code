class IAISpeechManager extends Actor
	abstract
	notplaceable
	transient
	native;

// Enable/disable the speech system; useful for LDs to turn off combat dialogue while scripted sequences are playing.
function EnableSpeech();
function DisableSpeech();
function EnableSpeechForCharacter( Pawn P );
function DisableSpeechForCharacter( Pawn P );

// Make a speech request (it will be queued up and the system will decide whether to play it later on).
function PlaySpeech(
	Pawn Speaker,						// The Pawn saying the speech.
	Pawn Listener,						// The Pawn hearing the speech.
	name speechName,				// The speech to be played.
	optional name repetitionSpeechName,	// The speech to be played if this request turns out to be a repetition.
	optional String keyName,			// specify a keyName if desired
	optional float timeDelay,		// How long the Pawn should wait before actually speaking.
	optional Object oRegarding,		// The object this speech is in reference to.
	optional float timeout,			// How long the request should wait before giving up. (0 for infinite)
	optional float timeBlockRedundancies // How long after finishing playing the speech continues to block other speeches that say the same thing.
);

// Tell the Speech Manager not to allow any speeches related to flanking the enemy
// (useful for maps like ChurchTower, where it's impossible for the player to flank).
function EnableFlankingSpeeches( bool bEnable );

// Tell the Speech Manager not to allow any speeches warning the player to "watch out!"
// This is used when the player mounts a turret weapon, in which case it would be confusing for his
// allies to be telling him to get down.
function EnablePlayerWarningSpeeches( bool bEnable );

// Pass in a Regarding object if you want to only remove speeches of regarding that object; otherwise,
// pass in nothing to remove all speeches of the supplied group name.
function RemoveSpeeches( name speechName, optional Object Regarding );

// Remove all speeches for a particular speaker.  This should be called when the speaker dies, for instance.
// Alternatively, supply a speechName to only remove speeches of that type.
function RemoveSpeechesForSpeaker( Pawn Speaker, optional name speechName, optional bool bKillPlayingSpeeches );

function ShoutNameOf( 
	Pawn Speaker, 
	Pawn Listener,
	Pawn Named, 
	name AlternateSpeech, 
	optional float timeDelay, 
	optional float timeout, 
	optional float timeBlockRedundancies 
);

defaultproperties
{
	DrawType=DT_None
	bHidden=true
	bHiddenEd=true
}
	
