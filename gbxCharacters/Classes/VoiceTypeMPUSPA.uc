//----------------------------------------------------------------
// VoiceTypeMPUSPA
//
// US Player 1 for Multiplayer games
//----------------------------------------------------------------
class VoiceTypeMPUSPA extends VoiceType;
 
defaultproperties
{
	PackageName="BD_HARTSOCK"

	SpeechSoundInfos(0)=(GroupName="Dummy",KeyName="Dummy");

	// Assault Command - Generic
	SpeechSoundInfos(1)=(GroupName=AssaultGeneric,KeyName=AssaultThatPosition,SoundName="M_ASSAULT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(2)=(GroupName=AssaultGeneric,KeyName=AssaultNow,SoundName="M_ASSAULT_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(3)=(GroupName=AssaultGeneric,KeyName=TakeEmOut,SoundName="M_ASSAULT_C",Volume=1.0,Pitch=1.0,Radius=500)

	// Attack Command - Generic
	SpeechSoundInfos(4)=(GroupName=AttackGeneric,KeyName=FireOnThatPosition,SoundName="M_ATTACK_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(5)=(GroupName=AttackGeneric,KeyName=FireNow,SoundName="M_ATTACK_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(6)=(GroupName=AttackGeneric,KeyName=PutSomeFireOnEm,SoundName="M_ATTACK_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(7)=(GroupName=AttackGeneric,KeyName=LetGiveEmAllWeGot,SoundName="M_ATTACK_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(8)=(GroupName=AttackGeneric,KeyName=Fire,SoundName="M_ATTACK_E",Volume=1.0,Pitch=1.0,Radius=500)

	// Death
	SpeechSoundInfos(9)=(GroupName=Death,KeyName=DeathA,SoundName="M_DEATH_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(10)=(GroupName=Death,KeyName=DeathB,SoundName="M_DEATH_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(11)=(GroupName=Death,KeyName=DeathC,SoundName="M_DEATH_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(12)=(GroupName=Death,KeyName=DeathD,SoundName="M_DEATH_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Fall-In Command
	SpeechSoundInfos(13)=(GroupName=FallIn,KeyName=FallIn,SoundName="M_FALLIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(14)=(GroupName=FallIn,KeyName=StayOnMe,SoundName="M_FALLIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(15)=(GroupName=FallIn,KeyName=FollowMe,SoundName="M_FALLIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(16)=(GroupName=FallIn,KeyName=StayWithMe,SoundName="M_FALLIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(17)=(GroupName=FallIn,KeyName=YoureWithMe,SoundName="M_FALLIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(18)=(GroupName=FallIn,KeyName=LetsStickTogether,SoundName="M_FALLIN_F",Volume=1.0,Pitch=1.0,Radius=500)

	// Fall-Out Command
	SpeechSoundInfos(19)=(GroupName=FallOut,KeyName=FallOut,SoundName="M_FALLOUT_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(20)=(GroupName=FallOut,KeyName=TakeCover,SoundName="M_FALLOUT_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Fire Team
	SpeechSoundInfos(21)=(GroupName=FireTeam,KeyName=FireTeam1,SoundName="M_FIRETEAM_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(22)=(GroupName=FireTeam,KeyName=FireTeam2,SoundName="M_FIRETEAM_B",Volume=1.0,Pitch=1.0,Radius=500)

	// Melee
	SpeechSoundInfos(23)=(GroupName=Melee,KeyName=MeleeA,SoundName="M_MELEE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(24)=(GroupName=Melee,KeyName=MeleeB,SoundName="M_MELEE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(25)=(GroupName=Melee,KeyName=MeleeC,SoundName="M_MELEE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(26)=(GroupName=Melee,KeyName=MeleeD,SoundName="M_MELEE_D",Volume=1.0,Pitch=1.0,Radius=500)

	// Move Command - Generic
	SpeechSoundInfos(27)=(GroupName=MoveGeneric,KeyName=MoveToPosition1,SoundName="M_MOVE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(28)=(GroupName=MoveGeneric,KeyName=MoveToPosition2,SoundName="M_MOVE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(29)=(GroupName=MoveGeneric,KeyName=GetToThatCover2,SoundName="M_MOVE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(30)=(GroupName=MoveGeneric,KeyName=GetToThatCover3,SoundName="M_MOVE_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(31)=(GroupName=MoveGeneric,KeyName=TakeCoverThere,SoundName="M_MOVE_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(32)=(GroupName=MoveGeneric,KeyName=SetUpThere1,SoundName="M_MOVE_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(33)=(GroupName=MoveGeneric,KeyName=SetUpThere2,SoundName="M_MOVE_G",Volume=1.0,Pitch=1.0,Radius=500)

	// Pain
	SpeechSoundInfos(34)=(GroupName=Pain,KeyName=PainA,SoundName="M_PAIN_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(35)=(GroupName=Pain,KeyName=PainB,SoundName="M_PAIN_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(36)=(GroupName=Pain,KeyName=PainC,SoundName="M_PAIN_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(37)=(GroupName=Pain,KeyName=PainD,SoundName="M_PAIN_D",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(38)=(GroupName=Pain,KeyName=PainE,SoundName="M_PAIN_E",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(39)=(GroupName=Pain,KeyName=PainF,SoundName="M_PAIN_F",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(40)=(GroupName=Pain,KeyName=PainG,SoundName="M_PAIN_G",Volume=1.0,Pitch=1.0,Radius=500)

	// Change Squad Leader
	SpeechSoundInfos(41)=(GroupName=ShiftLeader,KeyName=ShiftLeaderA,SoundName="M_SHIFTLEADER_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(42)=(GroupName=ShiftLeader,KeyName=ShiftLeaderB,SoundName="M_SHIFTLEADER_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(43)=(GroupName=ShiftLeader,KeyName=ShiftLeaderC,SoundName="M_SHIFTLEADER_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(44)=(GroupName=ShiftLeader,KeyName=ShiftLeaderD,SoundName="M_SHIFTLEADER_D",Volume=1.0,Pitch=1.0,Radius=500)	
	SpeechSoundInfos(45)=(GroupName=ShiftLeader,KeyName=FollowMe,SoundName="M_PROMOTION_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(46)=(GroupName=ShiftLeader,KeyName=TakingCommand,SoundName="M_PROMOTION_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(47)=(GroupName=ShiftLeader,KeyName=AssumingCommand,SoundName="M_PROMOTION_A",Volume=1.0,Pitch=1.0,Radius=500)

	// Action - ThrowingGrenade
	SpeechSoundInfos(48)=(GroupName=ThrowingGrenade,KeyName=FireInTheHole,SoundName="M_THROWGRENADE_A",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(49)=(GroupName=ThrowingGrenade,KeyName=ThrowingGrenade,SoundName="M_THROWGRENADE_B",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(50)=(GroupName=ThrowingGrenade,KeyName=WatchOut,SoundName="M_THROWGRENADE_C",Volume=1.0,Pitch=1.0,Radius=500)
	SpeechSoundInfos(51)=(GroupName=ThrowingGrenade,KeyName=Cover,SoundName="M_THROWGRENADE_D",Volume=1.0,Pitch=1.0,Radius=500)
}