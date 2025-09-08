class TimeMessage extends CriticalEventPlus;



//#exec OBJ LOAD FILE=..\Sounds\announcer.uax

var localized string TimeMessage[16];
var Sound TimeSound[16];

static function string GetString(
	optional int N,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	N = Static.TranslateSwitch(N);
	if ( N > 0 )
		return Default.TimeMessage[N];
}

/* Translate the number of seconds passed in to the appropriate message index
*/
static function int TranslateSwitch(int N)
{
	if ( N <= 10 )
		return (N-1);

	if ( N == 30 )
		return 10;

	N = N/60;
	if ( (N > 0) && (N < 6) )
		return (N + 10);

	return -1;
}

static simulated function ClientReceive(
	PlayerController P,
	optional int N,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	N = Static.TranslateSwitch(N);
	if ( N > 0 )
		P.ViewTarget.PlaySound(Default.TimeSound[N],,4.0,,,,false);
}

defaultproperties
{
	 bBeep=False
	 TimeMessage(15)="5 minutes left in the game!"
	 TimeMessage(14)="4 minutes left in the game!"
	 TimeMessage(13)="3 minutes left in the game!"
	 TimeMessage(12)="2 minutes left in the game!"
	 TimeMessage(11)="1 minute left in the game!"
	 TimeMessage(10)="30 seconds left!"
	 TimeMessage(9)="10 seconds left!"
	 TimeMessage(8)="9..."
	 TimeMessage(7)="8..."
	 TimeMessage(6)="7..."
	 TimeMessage(5)="6..."
	 TimeMessage(4)="5 seconds and counting..."
	 TimeMessage(3)="4..."
	 TimeMessage(2)="3..."
	 TimeMessage(1)="2..."
	 TimeMessage(0)="1..."
//	 TimeSound(15)=sound'Announcer.CD5Min'
	 TimeSound(14)=None
//	 TimeSound(13)=sound'Announcer.CD3Min'
	 TimeSound(12)=None
//	 TimeSound(11)=sound'Announcer.CD1Min'
//	 TimeSound(10)=sound'Announcer.CD30Sec'
//	 TimeSound(9)=sound'Announcer.CD10'
//	 TimeSound(8)=sound'Announcer.CD9'
//	 TimeSound(7)=sound'Announcer.CD8'
//	 TimeSound(6)=sound'Announcer.CD7'
//	 TimeSound(5)=sound'Announcer.CD6'
//	 TimeSound(4)=sound'Announcer.CD5'
//	 TimeSound(3)=sound'Announcer.CD4'
//	 TimeSound(2)=sound'Announcer.CD3'
//	 TimeSound(1)=sound'Announcer.CD2'
//	 TimeSound(0)=sound'Announcer.CD1'
}
