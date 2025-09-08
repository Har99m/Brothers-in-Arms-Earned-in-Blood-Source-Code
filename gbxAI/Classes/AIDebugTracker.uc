class AIDebugTracker extends Object
	native
	transient;

cpptext
{
	void AddFiringFactor( BYTE aReason );
#ifndef SHIP
	void StartNewMove();
	void PrepareForNewPathNodes();
	void StartNewFiringCycle( UBOOL bAvoidDuplicates );
	void AddMoveReason( BYTE aReason );
	void SetMoveSuccess( UBOOL bWasSuccess );
	FSNodeInfo& CreateNewNodeRecord( int ndx, UActorLite* pNode, FVector& NodeLocation );
	void AddCachedPathNode( UActorLite* pNode );
	void AddCandidatePathNode( UActorLite* pNode );
	void AddExcludedPathNode( UActorLite* pNode );	
	void AddCoverPathNode( UActorLite* pNode );	
	void AddVantagePathNode( UActorLite* pNode );	
	void AddFearedNode( UActorLite* pNode );
	void RemoveVantagePathNode( UActorLite* pNode );
	void FinalizePathNodes();
	void TranslateMoveReasonCode( BYTE ReasonCode, FLOAT& U, FLOAT& V );
	bool GetTargetPriorityUVOffset( int ndx, int Order, FLOAT& U, FLOAT& V );
	void AddEnemy( AgbxPawn* NewEnemy );
	void UpdateLastKnownLoc( int ndx, const FVector& NewLoc );
	void UpdateTargetExposure( int ndx, float Exposure );
	void RemoveEnemy( int ndx );
	void RemoveAllEnemies();
	void AnalyzeTarget( int TargetNdx );
	void AnalyzeReject( int TargetNdx, int RejectNdx );	
	void GetMoveHistoryUVOffset( int HistoryNdx, int ndx, FLOAT& U, FLOAT& V );
	void GetNodeReasonUVOffset( BYTE ReasonCode, FLOAT& U, FLOAT& V );
	bool ConsiderNodeScore( UActorLite* pNode, FLOAT NewScore );
	void AddNodeRejectionFactor( UActorLite* pNode, BYTE aFactor );
	void AddNodeScoreFactor( int ndx, BYTE aFactor, float FactorScore );
	void AddNodeScoreFactor( UActorLite* pNode, BYTE aFactor, float FactorScore=-1.0f );
	void AddNodeScoreFactors( UActorLite* pNode, FLOAT ScoreCover, bool bTotalCover, bool bPartialCover, FLOAT ScoreAwayFromThreats, FLOAT ScoreDistPawn, FLOAT ScoreDistFORMC, FLOAT ScoreDistIdeal, FLOAT ScoreDistVantage, bool bCoverIsVantage, FLOAT ScoreCorner, FLOAT ScoreFear, FLOAT ScoreParallel, FLOAT ScoreNoCross );
	void SortNodesByScore();
	void PushFiringHistory();	
	void RenderMoveReasons( UCanvas* Canvas, UTexture* IconsTex, FLOAT LeftX, FLOAT TopY, int IconSize );
	void RenderMoveHistory( UCanvas* Canvas, UTexture* IconsTex, FLOAT LeftX, FLOAT StartY, int IconSize );	
	void RenderTargetPriorities( int ndx, UCanvas* Canvas, UTexture* IconsTex, FLOAT StartX, FLOAT StartY, int IconSize );
	void RenderNodeReasons( int ndx, UCanvas* Canvas, UTexture* IconsTex, FLOAT LeftX, FLOAT LeftY, int IconSize, FLOAT TextScale );
	void RenderFiringFactors( UCanvas* Canvas, UTexture* IconsTex, FLOAT StartX, FLOAT StartY, int IconSize );
	void RenderFiringHistory( UCanvas* Canvas, UTexture* IconsTex, FLOAT StartX, FLOAT StartY, int IconSize );
	UBOOL RenderCSSData( UCanvas* Canvas, UTexture* IconsTex, FVector& FailLoc );
	void TranslateFiringReasonCode( BYTE ReasonCode, FLOAT& U, FLOAT& V );
	void UpdateCSSData( const FVector& SeeLoc, const FVector& SuppressLoc, const FVector& FailLoc );
#endif	// ifndef SHIP
}

struct native SHistoryInfo
{
	var int Reasons[10];
};

struct native SNodeInfo
{
	var ActorLite pNode;
	var Vector Location;
	var byte bIsExcluded;
	var byte bIsCandidate;
	var byte bIsCover;
	var byte bIsVantage;
	var byte bIsFeared;
	var int Reasons[10];
	var float Scores[10];
	var float TotalScore;
};

struct native STargetInfo
{
	var gbxPawn Target;
	var byte bIsTarget;
	var byte bIgnored;
	var byte bRelegated;
	var float Importances[9];
	var SHistoryInfo TargetHistory[6];
	var int HistoryHead, HistoryTail;
	var Vector LastKnownLoc;
	var float TargetExposure;
};

enum ENodeScoreFactor
{
	NodeScore_Excluded,
	NodeScore_AlreadyClaimed,	
	NodeScore_TotalCover,
	NodeScore_PartialCover,
	NodeScore_SomeCover,
	NodeScore_Corner,
	NodeScore_CloseToFORMC,
	NodeScore_CloseToIdeal,
	NodeScore_CloseToPawn,
	NodeScore_CloseToVantage,
	NodeScore_CoverIsVantage,
	NodeScore_AwayFromThreats,
	NodeScore_Restricted,
	NodeScore_NoCover,
	NodeScore_NoVantage,
	NodeScore_Feared,
	NodeScore_CloseToThreats,
	NodeScore_OutsideSearchRadius,
	NodeScore_ParallelToMove,
	NodeScore_NoCrossPaths,
};

enum EFiringFactor
{
	Firing_ShotOK,
	Firing_FriendlyInWay,
	Firing_TargetDead,
	Firing_NoVantage,
	Firing_ShotBlocked,
	Firing_CantSeeOrSuppress,
	Firing_CantAim,
	Firing_OpBurst,
	Firing_Terrified,
};

var Mind	MyMind;
var Vector MyThreatDir_Temp;
var Vector MyThreatDir;
var Vector SeeLoc, SuppressLoc, FailLoc;
var array<SNodeInfo> MyPathNodes_Temp;	// Temporary repository for pathnode scores that is moved over to MyPathNodes when the transaction is "finalized."
var array<SNodeInfo> MyPathNodes;
var int  LastSuccessfulMove[10];
var int LastFailedMove[10];
var int PendingMove[10];
var int LastFiringCycle[10];
var int FiringFactors_Temp[10];
var array<STargetInfo> Enemies;
var SHistoryInfo MoveHistory[6];
var SHistoryInfo FiringHistory[6];
var float LeftHistoryY;	// temp
var int			MoveHistoryHead, MoveHistoryTail;
var int			FiringHistoryHead, FiringHistoryTail;
//var bool		bStartedNewFiringCycle;
var bool		bFiringHistoryPushed;
var bool		bIgnoreDupeFiringCycles;

var const int  TARGETFACTOR_DISTANCE;
var const int  TARGETFACTOR_ATTACKLEVEL;
var const int  TARGETFACTOR_ASSIGNED;
var const int  TARGETFACTOR_ALREADYTARGETTED;
var const int  TARGETFACTOR_HUMAN;
var const int  TARGETFACTOR_TARGETEXPOSURE;
var const int  TARGETFACTOR_MYEXPOSURE;
var const int  TARGETFACTOR_IMPERVIOUS;

native function InitializeTracker();
native function StartNewMove();
native function StartNewFiringCycle( optional bool bAvoidDuplicates );
native function SetMoveSuccess( bool bWasSuccess );
native function AddCachedPathNode( ActorLite aNode );
native function AddCandidatePathNode( ActorLite aNode );
native function AddExcludedPathNode( ActorLite aNode );
native function AddCoverPathNode( ActorLite aNode );
native function AddVantagePathNode( ActorLite aNode );
native function RemoveVantagePathNode( ActorLite aNode );
native function AddMoveReason( EMoveReason aReason );
native function AddEnemy( gbxPawn NewEnemy );
native function UpdateLastKnownLoc( int ndx, Vector NewLoc );
native function RemoveEnemy( int ndx );
native function RemoveAllEnemies();
native function AnalyzeEnemies();
native function AddFiringFactor( EFiringFactor aReason );
native function UpdateCSSData( Vector SeeLoc, Vector SuppressLoc, Vector FailLoc );

function SetMind( Mind NewMind )
{
	MyMind = NewMind;
	InitializeTracker();
}

defaultproperties
{
	TARGETFACTOR_DISTANCE=0
	TARGETFACTOR_ATTACKLEVEL=1
	TARGETFACTOR_ASSIGNED=2
	TARGETFACTOR_ALREADYTARGETTED=3
	TARGETFACTOR_HUMAN=4
	TARGETFACTOR_TARGETEXPOSURE=5
	TARGETFACTOR_MYEXPOSURE=6
	TARGETFACTOR_IMPERVIOUS=7

	MoveHistoryHead=-1
	MoveHistoryTail=-1
	LeftHistoryY=106.0
}