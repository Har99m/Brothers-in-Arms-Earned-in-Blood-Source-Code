class VoiceType extends Object
	config( user )
	transient;

// TODO replication/multiplayer

struct SpeechSoundInfo
{
	var Name	GroupName;
	var Name	KeyName;
	var	String	SoundName;
	var Sound	Sound;
	var float	Volume;
	var float	Pitch;
	var float	Radius;
	var bool	bPreload;

	// System calculated values
	var int		NumRequests;
};

struct SpeechGroupInfo
{
	var name		GroupName;
	var int			SpeechLastPlayed;
	var array<int>	SpeechList;
};

var bool bSpeechesSorted;

var String ClassString;

const MAX_SPEECH_SOUND_INFOS=350;
var array<SpeechSoundInfo> SpeechSoundInfos;
var array<SpeechGroupInfo> GroupList;

var Cue		PlayerSayingMyName;
var Cue		Player2SayingMyName;
var String	PlayerSayingMyNameString;
var String	Player2SayingMyNameString;

var	String	PackageName;	// GBX:RSC - package that all dialogue for this voicetype can be found in

var int ndxLastSpeechSoundInfo;

var globalconfig bool bPlayRandomBattleDialogue;


function Initialize( Actor LoaderActor )
{
	//log( "Voicetype::Initialize() called on " $ self, 'RSC' );
	if ( PlayerSayingMyNameString != "" )
	{
		PlayerSayingMyName = LoaderActor.LoadSound( PlayerSayingMyNameString );
	}

	// sort the sounds
	//SortSpeeches();
}

//
// sort all the sounds into groups so we can randomize the playback
//
function SortSpeeches()
{
	local int speech;

	//log( "Voicetype::SortSpeeches() called on " $ self $ " SpeechSoundInfos.Length=" $ SpeechSoundInfos.Length, 'RSC' );

	if( bSpeechesSorted )
	{
		return;
	}

	for( speech=0; speech<SpeechSoundInfos.Length; ++speech )
	{
		// if the group exists, add the speech to it
		if( GroupExists( speech ) )
		{
			AddSpeech( speech );
		}
		else	// if not, add the group, then the speech
		{
			AddGroup( speech );
			AddSpeech( speech );
		}
	}

	bSpeechesSorted=true;
}

// 
// return true if the group exists
//
function bool GroupExists( int speechIndex )
{
	local int groupIndex;

	for( groupIndex=0; groupIndex<GroupList.Length; ++groupIndex )
	{
		if( GroupList[groupIndex].GroupName == SpeechSoundInfos[speechIndex].GroupName )
		{
			return true;
		}
	}

	return false;
}

// 
// add the given group to the group list
//
function AddGroup( int speechIndex )
{
	local int groupIndex;

	groupIndex=GroupList.Length;
	GroupList.Length=groupIndex+1;

	GroupList[groupIndex].GroupName = SpeechSoundInfos[speechIndex].GroupName;
	//log( "Voicetype::AddGroup() - " $ self $ ": " $ GroupList[groupIndex].GroupName $ "[" $ groupIndex $ "] ADDED", 'RSC' );
}

//
// add the given speech to the speech list
//
function AddSpeech( int speechIndex )
{
	local int groupIndex, SpeechListIndex;

	for( groupIndex=0; groupIndex<GroupList.Length; ++groupIndex )
	{
		// if the group name matches, add the speech
		if( GroupList[groupIndex].GroupName == SpeechSoundInfos[speechIndex].GroupName )
		{
			SpeechListIndex = GroupList[groupIndex].SpeechList.Length;
			GroupList[groupIndex].SpeechList.Length = GroupList[groupIndex].SpeechList.Length + 1;

			GroupList[groupIndex].SpeechList[SpeechListIndex] = speechIndex;
			//log( "Voicetype::AddSpeech() - " $ self $ ": " $ SpeechSoundInfos[speechIndex].KeyName $ "[" $ speechIndex $ "] ADDED to " $ GroupList[groupIndex].GroupName $ "[" $ SpeechListIndex $ "]", 'RSC' );
			return;
		}
	}
			
	// if we get here, something happened where we didn't find the group...BAAADDDD!!!
	//log( "Voicetype::AddSpeech() - " $ self $ ": ~WARNING~ " $ SpeechSoundInfos[speechIndex].GroupName $ " NOT FOUND!", 'RSC' );
	return;
}

//
// preload all the audio for this voicetype so they will show up in the preload files
//
function Preload()
{
	local int i;
	local string strSound;
	local sound sndHandle;

	//log( "VoiceType::Preload() - Preloading Sounds For " $ self, 'RSC' );

	for( i=0; i<SpeechSoundInfos.Length; ++i )
	{
		// dont preload if the sound is blank or flagged
		if( SpeechSoundInfos[i].SoundName == "" || !SpeechSoundInfos[i].bPreload )
			continue;

		// load the soft version of the sound
		sndHandle=None;
		strSound="";
		strSound = GetPackage() $ ".S" $ Right( SpeechSoundInfos[i].SoundName, Len(SpeechSoundInfos[i].SoundName)-1 );
		sndHandle = sound( DynamicLoadObject( strSound, class'Sound' ) );

		// double check that the sound loaded
		//if( sndHandle != None )
		//	log( "VoiceType::Preload() - " $ strSound $ " Loaded SUCCESSFULLY!", 'RSC' );
		//else
		//	log( "VoiceType::Preload() - " $ strSound $ " Load FAILED!", 'RSC' );

		// load the medium version of the sound
		sndHandle=None;
		strSound="";
		strSound = GetPackage() $ ".M" $ Right( SpeechSoundInfos[i].SoundName, Len(SpeechSoundInfos[i].SoundName)-1 );
		sndHandle = sound( DynamicLoadObject( strSound, class'Sound' ) );

		// double check that the sound loaded
		//if( sndHandle != None )
		//	log( "VoiceType::Preload() - " $ strSound $ " Loaded SUCCESSFULLY!", 'RSC' );
		//else
		//	log( "VoiceType::Preload() - " $ strSound $ " Load FAILED!", 'RSC' );

		// load the loud version of the sound
		sndHandle=None;
		strSound="";
		strSound = GetPackage() $ ".L" $ Right( SpeechSoundInfos[i].SoundName, Len(SpeechSoundInfos[i].SoundName)-1 );
		sndHandle = sound( DynamicLoadObject( strSound, class'Sound' ) );

		// double check that the sound loaded
		//if( sndHandle != None )
		//	log( "VoiceType::Preload() - " $ strSound $ " Loaded SUCCESSFULLY!", 'RSC' );
		//else
		//	log( "VoiceType::Preload() - " $ strSound $ " Load FAILED!", 'RSC' );
	}
}

function string GetPackage()
{
	return PackageName;
}

function sound GetSound( name keyName )
{
	local SpeechSoundInfo ssInfo;
	ssInfo = FindSpeechSoundInfo( keyName );

	return ssInfo.Sound;
}

function string GetSoundName( name keyName )
{
	local SpeechSoundInfo ssInfo;
	ssInfo = FindSpeechSoundInfo( keyName );

	return ssInfo.SoundName;
}

function float GetVolume( name keyName )
{
	local SpeechSoundInfo ssInfo;
	ssInfo = FindSpeechSoundInfo( keyName );

	return ssInfo.Volume;
}


function float GetRadius( name keyName )
{
	local SpeechSoundInfo ssInfo;
	ssInfo = FindSpeechSoundInfo( keyName );

	return ssInfo.Radius;
}


function float GetPitch( name keyName )
{
	local SpeechSoundInfo ssInfo;
	ssInfo = FindSpeechSoundInfo( keyName );

	return ssInfo.Pitch;
}

function SpeechSoundInfo FindSpeechSoundInfo( name keyName )
{
	local int i;

	// Check the cached value.
	if( ndxLastSpeechSoundInfo >= 0 && SpeechSoundInfos[ ndxLastSpeechSoundInfo ].KeyName == keyName )
	{
		return SpeechSoundInfos[ ndxLastSpeechSoundInfo ];
	}

	for( i = 0; i < SpeechSoundInfos.Length; ++i )
	{
		if( SpeechSoundInfos[ i ].KeyName == keyName )
		{
			// Cache this return value.
			ndxLastSpeechSoundInfo = i;

			//Log( "WARNING: " $ class $ ".FindSpeechSoundInfo( " $ keyName $ " ) found a keyName=" $ SpeechSoundInfos[ i ].KeyName, 'speech' );
			return SpeechSoundInfos[ i ];
		}
	}

	//Log( "WARNING: " $ class $ ".FindSpeechSoundInfo( " $ keyName $ " ) could not find keyName", 'speech' );
	return SpeechSoundInfos[ 0 ];
}

function SpeechSoundInfo GetSpeechSoundInfo( int i )
{
	return SpeechSoundInfos[i];
}

function name GetKeyName( int i )
{
	return SpeechSoundInfos[i].keyName;
}

function name GetGroupMember( name KeyGroupName )
{
	if( bPlayRandomBattleDialogue )
	{
		//log( "Voicetype::GetGroupMember() - GetRandomGroupMember() called.", 'RSC' );
		return GetRandomGroupMember( KeyGroupName );
	}
	else
	{
		//log( "Voicetype::GetGroupMember() - GetOrderedGroupMember() called.", 'RSC' );
		return GetOrderedGroupMember( KeyGroupName );
	}
}

//
// get a random group member from the given group
//
function name GetRandomGroupMember( name KeyGroupName )
{
	local int groupIndex, memberIndex, randomIndex, loopCount;

	memberIndex=-1;
	loopCount=0;

	for( groupIndex=0; groupIndex<GroupList.Length; ++groupIndex )
	{
		if( GroupList[groupIndex].GroupName == KeyGroupName )
		{
			if( GroupList[groupIndex].SpeechList.Length == 0 )
				return '';

			// if our list has more than 3 entries, get a random one
			if( GroupList[groupIndex].SpeechList.Length > 3 )
			{
				// never play the same speech twice in a row, but don't do the loop more than 5 times
				do
				{
					randomIndex = RandRange( 0, GroupList[groupIndex].SpeechList.Length-1 );
					memberIndex = GroupList[groupIndex].SpeechList[ randomIndex ];
					//log("VoiceType::GetRandomGroupMember() - " $ self $ ": memberIndex=" $ memberIndex $ ", randomIndex=" $ randomIndex $ ", SpeechLastPlayed=" $ GroupList[groupIndex].SpeechLastPlayed, 'RSC');
				} until( memberIndex != GroupList[groupIndex].SpeechLastPlayed || ++loopCount > 5 );
				
				//log("VoiceType::GetRandomGroupMember() - " $ self $ ": randomly returned " $ memberIndex, 'RSC');
			}
			else	// just get the ordered member since this group only has a few entries
			{
				return GetOrderedGroupMember( KeyGroupName );
			}
			
			GroupList[groupIndex].SpeechLastPlayed = memberIndex;
			break;
		}
	}

	if( memberIndex < 0 )
	{
		//log( "Voicetype::GetRandomGroupMember() - " $ self $ ": Group " $ KeyGroupName $ " NOT FOUND!", 'VoiceType' );
		return '';
	}

	SpeechSoundInfos[ memberIndex ].NumRequests++;
	//log("VoiceType::GetRandomGroupMember() - " $ self $ ": " $ SpeechSoundInfos[ memberIndex ].KeyName $ " has been used " $ SpeechSoundInfos[ memberIndex ].NumRequests $ " times.", 'RSC');
	return SpeechSoundInfos[ memberIndex ].KeyName;
}

function name GetOrderedGroupMember( Name KeyGroupName )
{
	local int i, j, UseIndex;

	j = -1;
	UseIndex = 0;

	// Find sounds in the group
	for( i = 0; i < SpeechSoundInfos.Length; ++i )
	{
		if( SpeechSoundInfos[ i ].GroupName == 'None' )
		{
			// Reached illegal struct.
			//break;
		}
		else if( SpeechSoundInfos[ i ].GroupName == KeyGroupName && (SpeechSoundInfos[ i ].NumRequests < j || j < 0) )
		{
			UseIndex = i;
			j = SpeechSoundInfos[ i ].NumRequests;
		}
	}

	if( j < 0 )
		return '';

	// Keep track of how many times this sound was requested
	SpeechSoundInfos[ UseIndex ].NumRequests++;

	//log("VoiceType::GetOrderedGroupMember() - " $ SpeechSoundInfos[ UseIndex ].KeyName $ " has been used " $ SpeechSoundInfos[ UseIndex ].NumRequests $ " times.", 'VoiceType');
	return SpeechSoundInfos[ UseIndex ].KeyName;
}

function Cue GetCuePlayerSayingMyName()
{
	return PlayerSayingMyName;
}

function String GetStringPlayerSayingMyName()
{
	return PlayerSayingMyNameString;
}

function Name GetGroupFromSoundName( String strSoundName )
{
	local int i;
	for( i=0; i<SpeechSoundInfos.Length; ++i )
	{
		if( SpeechSoundInfos[i].SoundName ~= strSoundName )
		{
			return SpeechSoundInfos[i].GroupName;
		}
	}

	//log( "WARNING: VoiceType::GetGroupFromSoundName() could not find SoundName - " $ strSoundName, 'RSC' );
	return '';
}

defaultproperties
{
	//bHidden=true
	//bStatic=false

	ndxLastSpeechSoundInfo=-1

	bSpeechesSorted=false
	bPlayRandomBattleDialogue=true
}
