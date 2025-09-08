//=============================================================================
// TriggeredScriptSIManager.
// Created by: Dorian Gorski
// Purpose: Easy to use, multi stage, each to use SI interface actor
//=============================================================================
class TriggeredScriptSIManager extends TriggeredScript
	placeable;

CONST TARGETBOOST = 50.0;

var name nmPlayerPosition, nmPlayerTwoPosition;
var name nmFirePosition, nmAssaultPosition;
var name nmFireP2Position, nmAssaultP2Position;

var(Events) bool bInitiallyActive;					// SI script can start inactive

var(Events) int numStartStage;						// For different stages of SI, stages change everytime the script is triggered
var(Events) int numMaxStages;						// Maximum Stages

var(Events) name nmPlayerPawnTag;
var(Events) name nmPlayerTwoPawnTag;

var(Events) name nmFireUnitTag;
var(Events) name nmFireUnitP2Tag;

var(Events) name nmAssaultUnitTag;
var(Events) name nmAssaultUnitP2Tag;

var(Events) name nmExtraTag;
var(Events) name nmExtraTag2;

var WargameSkirmish WS_Ref;

var() float UnitsPerCost;

var bool bRunning;									// Track if SI is current running

struct Movements
{
	var Unit Unit_DE;								// German Unit

	var name nmMatchTag;							// Tag of unit which caused the movement
	var name nmTriggerTag;							// Tag of trigger which caused the movement

	var float fScore;								// Value of current SI

	var int numStage;								// Which stage should this SI run in
};

var export Array<Movements> m_Movements;			// Successful moves are stored here

var Array<gbxMessageSI> gbxMT_Received;				// Every messages received is built into the array until processed then removed

//=============================================================================
// Initialize variables
//=============================================================================
function PostBeginPlay()
{
	Super.PostBeginPlay();

	bRunning = FALSE;
	WS_Ref = WargameSkirmish( GetFirstActor('WargameSkirmish') );
}

//=============================================================================
// Process incoming messages from the volumes.
//=============================================================================
function bool ReceiveGBXMessage( gbxMessage msg )
{
	local bool bResult;
	local bool bSuccess;

	bResult = Super.ReceiveGBXMessage( msg );

	// SLog( "**** Receiving GBXMessage: " $ msg );

	if ( gbxMT_Received.Length < 65 )				// Clamp array at 64
	{
		bSuccess = false;

		if ( msg.IsA('gbxMessageSI') )
		{
			SLog( "**** gbxMessageSI(msg).MatchTag: " $ gbxMessageSI(msg).MatchTag );
			SLog( "**** gbxMessageSI(msg).TriggerTag: " $ gbxMessageSI(msg).TriggerTag );

			switch ( gbxMessageSI(msg).MatchTag )
			{
				case nmPlayerPawnTag:
					bSuccess = true;
					nmPlayerPosition = gbxMessageSI(msg).TriggerTag;
					break;
				case nmPlayerTwoPawnTag:
					bSuccess = true;
					nmPlayerTwoPosition = gbxMessageSI(msg).TriggerTag;
					break;
				case nmFireUnitTag:
					bSuccess = true;
					nmFirePosition = gbxMessageSI(msg).TriggerTag;
					break;
				case nmAssaultUnitTag:
					bSuccess = true;
					nmAssaultPosition = gbxMessageSI(msg).TriggerTag;
					break;
				case nmFireUnitP2Tag:
					bSuccess = true;
					nmFireP2Position = gbxMessageSI(msg).TriggerTag;
					break;
				case nmAssaultUnitP2Tag:
					bSuccess = true;
					nmAssaultP2Position = gbxMessageSI(msg).TriggerTag;
					break;
				case nmExtraTag:
					bSuccess = true;
					break;
				case nmExtraTag2:
					bSuccess = true;
					break;
				default:
					SLog( "**** SI failed due to invalid MatchTag on " $ gbxMessageSI(msg).TriggerTag );
					break;
			}
		}

		if ( bSuccess )
		{
			gbxMT_Received.Insert( gbxMT_Received.Length, 1 );
			gbxMT_Received[gbxMT_Received.Length-1] = gbxMessageSI(msg);

			if ( !bRunning )
				Self.GoToState( 'SIMovement' );
		}
	}

	return bResult;
}

//=============================================================================
// Find all SI Data related to current information and performs SI
//=============================================================================
function DoSIMovement( gbxMessageSI m_gbxMSIProcess )
{
	local int i;

	if ( m_gbxMSIProcess != None )
	{
		for ( i = 0; i < m_gbxMSIProcess.m_GermanUnits.Length; ++i )
		{
			ACTION_TriggerEvent( m_gbxMSIProcess.m_GermanUnits[i].nmEvent );

			if ( m_gbxMSIProcess.m_GermanUnits[i].numStage == numStartStage )
			{
				if ( m_gbxMSIProcess.m_GermanUnits[i].m_ReactionSkill == RS_All || WS_Ref == None || m_gbxMSIProcess.m_GermanUnits[i].m_ReactionSkill == WS_Ref.GetSkillValue(1) + 1 )
				{
					if ( m_gbxMSIProcess.m_GermanUnits[i].Unit_DE != None && m_gbxMSIProcess.m_GermanUnits[i].Unit_DE.GetNumLivingMembers() > 0 )
					{
						if ( m_gbxMSIProcess.m_GermanUnits[i].bCheckSupressed && m_gbxMSIProcess.m_GermanUnits[i].Unit_DE.MyUnitController.GetSuppressionLevel() == SL_SUPPRESSED )
						{
							SLog( "**** Order failed " $ m_gbxMSIProcess.m_GermanUnits[i].Unit_DE.Tag $ " are suppressed." );
							ACTION_TriggerEvent( m_gbxMSIProcess.m_GermanUnits[i].nmEventFailure );
						}
						else
						{
							if ( !CheckSICollision(m_gbxMSIProcess, i) )
							{
								// SLog( "**** No SI Collision Found" );
								DoOrder( m_gbxMSIProcess, i );
								// m_gbxMSIProcess.m_GermanUnits[i], m_gbxMSIProcess.MatchTag );
							}
							else
								ACTION_TriggerEvent( m_gbxMSIProcess.m_GermanUnits[i].nmEventFailure );
						}
					}
					else
					{
						SLog( "**** Move failed all Germans are dead in unit " $ m_gbxMSIProcess.m_GermanUnits[i].Unit_DE );
						ACTION_TriggerEvent( m_gbxMSIProcess.m_GermanUnits[i].nmEventFailure );
					}
				}
				else
				{
					SLog( "**** SI Failed, Mismatched Skill Levels ****" );
					ACTION_TriggerEvent( m_gbxMSIProcess.m_GermanUnits[i].nmEventFailure );
				}
			}
			else
			{
				SLog( "**** SI Failed, mismatching stages " $ m_gbxMSIProcess.m_GermanUnits[i].numStage $ " and " $ numStartStage );
				ACTION_TriggerEvent( m_gbxMSIProcess.m_GermanUnits[i].nmEventFailure );
			}
		}

		gbxMT_Received.Remove(0, 1);
	}
}

//=============================================================================
// Performs the near final movement cull steps
//=============================================================================
function DoOrder( gbxMessageSI m_gbxMSIProcess, int numMember )
{
	local int numRand;
	local gbxMessageSI.SIData Process;
	local name MatchTag, TriggerTag;
	local TriggeredScriptDelayedMove DelayedMove;

	Process = m_gbxMSIProcess.m_GermanUnits[numMember];
	MatchTag = m_gbxMSIProcess.MatchTag;
	TriggerTag = m_gbxMSIProcess.TriggerTag;
	
	// if length is greater than 1, get a random location to move to, otherwise just use the only one in the list.
	if( Process.m_Movement.Length > 1 )
		numRand = Rand(numRand);
	else
		numRand = 0;

	if ( !CheckMovementCollision( Process, MatchTag, TriggerTag ) )
	{
		DelayedMove = TriggeredScriptDelayedMove( Process.m_Movement[numRand].DelayedMove );
		if( DelayedMove != None )
		{
			DelayedMove.m_Process = Process;
			DelayedMove.m_TriggerTag = TriggerTag;
			DelayedMove.m_MatchTag = MatchTag;
			DelayedMove.m_Location = numRand;
			DelayedMove.m_TS = self;

			DelayedMove.GotoState('ProcessMove');
			SLog( "**** DelayedMove successful!" );
		}
		else
		{			
			DoOrderFinal( Process, MatchTag, TriggerTag, numRand );
		}
	}
	else
	{
		ACTION_TriggerEvent( Process.nmEventFailure );
	}
}

//=============================================================================
// Performs final cull steps and performs the move if passed
//=============================================================================
function DoOrderFinal( gbxMessageSI.SIData m_Process, name MatchTag, name TriggerTag, int numLocation )
{
	local Actor A_MatchRef;

	local int numRand;
	local int i;

	A_MatchRef = GetFirstActor(MatchTag);

	if ( CheckClear(m_Process.m_Movement[numLocation]) )
	{
		ACTION_TriggerEvent( m_Process.nmEventSuccess );

		if ( m_Process.m_Movement[numLocation].bUnitAssault )
		{
			if ( A_MatchRef.IsA('Unit') )
			{
				ProcessOrderAssault( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, MatchTag );
			}
			else if ( A_MatchRef.IsA('gbxPawn') )
			{
				ProcessOrderAssault( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, gbxPawn(A_MatchRef).MyUnit.Tag );
			}
		}
		else
		{
			if ( m_Process.m_Movement[numLocation].nmPathNode.Length == 1 )
			{
				ProcessOrderMove( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, m_Process.m_Movement[numLocation].nmPathNode[0] );
			}
			else
			{
				for ( i = 0; i < m_Process.m_Movement[numLocation].nmPathNode.Length; ++i )
				{
					ProcessOrderMove( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, m_Process.m_Movement[numLocation].nmPathNode[i], TRUE );
				}
			}
		}

		InsertMovements( m_Process, MatchTag, TriggerTag );
	}
	else
	{
		if ( m_Process.m_Movement[numLocation].bClearFailTryAnother && m_Process.m_Movement.Length > 1 )
		{
			SLog( "**** A movement failed due to the areas given not being cleared, trying another." );

			// Give it one more try, but not multiple because it could result in a dangerous infinite loop

			do
			{
				// This loop COULD go on forever but it most likely will not

				numRand = Rand(m_Process.m_Movement.Length);
			}
			until ( numRand != numLocation );

			numLocation = numRand;
			if ( CheckClear(m_Process.m_Movement[numLocation]) )
			{
				ACTION_TriggerEvent( m_Process.nmEventSuccess );

				if ( m_Process.m_Movement[numLocation].bUnitAssault )
				{
					if ( A_MatchRef.IsA('Unit') )
					{
						ProcessOrderAssault( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, MatchTag );
					}
					else if ( A_MatchRef.IsA('gbxPawn') )
					{
						ProcessOrderAssault( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, gbxPawn(A_MatchRef).MyUnit.Tag );
					}
				}
				else
				{
					if ( m_Process.m_Movement[numLocation].nmPathNode.Length == 1 )
					{
						ProcessOrderMove( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, m_Process.m_Movement[numLocation].nmPathNode[0] );
					}
					else
					{
						for ( i = 0; i < m_Process.m_Movement[numLocation].nmPathNode.Length; ++i )
						{
							ProcessOrderMove( m_Process.m_Movement[numLocation], m_Process.Unit_DE.Tag, m_Process.m_Movement[numLocation].nmPathNode[i], TRUE );
						}
					}
				}

				InsertMovements( m_Process, MatchTag, TriggerTag );
			}
		}
		else
			SLog( "**** Order failed on " $ m_Process.Unit_DE.Tag $ " because the areas to check if clear were not clear." );
	}
}


//=============================================================================
// Checks if a delay is necessary and then Performs the ACTION_OrderMove
//=============================================================================
function ProcessOrderMove( gbxMessageSI.MoveLocation m_Movement, name unitTag, name destinationTag, optional bool bAddtoQueue )
{
	//local TriggeredScriptDelayedMove DelayedMove;
	//DelayedMove = TriggeredScriptDelayedMove( m_Movement.DelayedMove );
	//if( m_Movement.DelayedMove != None )
	//{
	//	DelayedMove.Unit_DE = unitTag;
	//	DelayedMove.nmPath = destinationTag;
	//	DelayedMove.nmMatchTag = '';
	//	DelayedMove.TS = self;

	//	DelayedMove.GotoState('ProcessMove');
	//	SLog( "**** OrderMove successful on " $ unitTag $ " to " $ destinationTag );
	//}
	//else
	//{
		ACTION_OrderMove( unitTag, destinationTag, bAddtoQueue );
		SLog( "**** OrderMove successful on " $ unitTag $ " to " $ destinationTag );
	//}
}

//=============================================================================
// Checks if a delay is necessary and then Performs the ACTION_OrderAssault
//=============================================================================
function ProcessOrderAssault( gbxMessageSI.MoveLocation m_Movement, name unitTag, name targetUnitTag )
{
	//local TriggeredScriptDelayedMove DelayedMove;
	//DelayedMove = TriggeredScriptDelayedMove( m_Movement.DelayedMove );
	//if( m_Movement.DelayedMove != None )
	//{		
	//	DelayedMove.Unit_DE = unitTag;
	//	DelayedMove.nmPath = '';
	//	DelayedMove.nmMatchTag = targetUnitTag;
	//	DelayedMove.TS = self;

	//	DelayedMove.GotoState('ProcessMove');
	//	SLog( "**** OrderAssault successful for " $ unitTag $ " on " $ targetUnitTag );
	//}
	//else
	//{
		ACTION_OrderAssault( unitTag, targetUnitTag );
		SLog( "**** OrderAssault successful for " $ unitTag $ " on " $ targetUnitTag );
	//}
}

//=============================================================================
// Adds successful moves to the movement array for new SI comparisions
//=============================================================================
function InsertMovements( gbxMessageSI.SIData m_Process, name MatchTag, name TriggerTag )
{
	m_Movements.Insert( 0, 1 );	// Insert new element at the base because it does not matter and it's easy to read
	m_Movements[0].Unit_DE = m_Process.Unit_DE;
	m_Movements[0].nmMatchTag = MatchTag;
	m_Movements[0].nmTriggerTag = TriggerTag;
	m_Movements[0].fScore = m_Process.fScore;
	// m_Movements[0].fTime = Level.TimeSeconds;
	m_Movements[0].numStage = m_Process.numStage;
}

//=============================================================================
// Examines the given areas and if they're clear return true
//=============================================================================
function bool CheckClear( gbxMessageSI.MoveLocation m_Move )
{
	local int i;

	if ( m_Move.nmgbxMT_CheckClear.Length > 0 )
	{
		for ( i = 0; i < m_Move.nmgbxMT_CheckClear.Length; ++i )
		{
			if ( m_Move.nmgbxMT_CheckClear[i] == nmPlayerPosition )
				return FALSE;

			if ( m_Move.nmgbxMT_CheckClear[i] == nmPlayerTwoPosition )
				return FALSE;

			if ( m_Move.nmgbxMT_CheckClear[i] == nmFirePosition )
				return FALSE;

			if ( m_Move.nmgbxMT_CheckClear[i] == nmFireP2Position )
				return FALSE;

			if ( m_Move.nmgbxMT_CheckClear[i] == nmAssaultPosition )
				return FALSE;

			if ( m_Move.nmgbxMT_CheckClear[i] == nmAssaultP2Position )
				return FALSE;
		}
	}

	return TRUE;
}

//=============================================================================
// Finds any pre-existing moves, if they're more valuable return TRUE
//=============================================================================
function bool CheckMovementCollision( gbxMessageSI.SIData m_Process, name MatchTag, name TriggerTag )
{
	local int i;
	local float fScore, fScorePast;
	local float fScoreDistance, fScoreDistancePast;

	// Factors include time, distance, and original score
	// Every 64 units subtracts a point
	// Every 8 seconds subtracts a point

	if ( m_Movements.Length > 0 )
	{
		// Subtract distance points from processing SI
		fScore = m_Process.fScore;

		if ( fScore > 0.0 )
		{
			fScoreDistance = vSize( GetFirstActor(MatchTag).Location - m_Process.Unit_DE.UnitCentroid );

			if ( fScoreDistance > 0.0 )
				fScoreDistance = fScoreDistance/UnitsPerCost;

			fScore -= fScoreDistance;
			SLog( "*** Calling TargetBoost for current requested SI on " $ m_Process.Unit_DE.Tag );
			fScorePast += GiveTargetBoost( m_Process.Unit_DE, MatchTag, TriggerTag );

			if ( fScore < 0.0 )
				fScore = 0.0;
		}

		for ( i = 0; i < m_Movements.Length; ++i )
		{
			if ( m_Movements[i].Unit_DE == m_Process.Unit_DE )
			{
				if ( m_Movements[i].nmTriggerTag == TriggerTag )
				{
					SLog( "**** Skipping current processing SI because it was already performed." );
					return TRUE;
				}

				if ( m_Movements[i].nmMatchTag == MatchTag )
				{
					SLog( "**** Hmm this should never happen. But it did, culling past movement to perform new. Please alert Dorian if this does occur." );
					m_Movements.Remove(i, 1);
					return FALSE;
				}

				fScorePast = m_Movements[i].fScore;

				if ( fScorePast > 0.0 )
				{
					fScoreDistancePast = vSize( GetFirstActor(m_Movements[i].nmMatchTag).Location - m_Movements[i].Unit_DE.UnitCentroid );
					if ( fScoreDistancePast > 0.0 )
						fScoreDistancePast = fScoreDistancePast/UnitsPerCost;

					fScorePast -= fScoreDistancePast;
					SLog( "*** Calling TargetBoost for past SI on " $ m_Movements[i].Unit_DE.Tag );
					fScorePast += GiveTargetBoost( m_Movements[i].Unit_DE, m_Movements[i].nmMatchTag, m_Movements[i].nmTriggerTag );
					if ( fScorePast < 0.0 )
						fScorePast = 0.0;
				}

				if ( fScorePast >= fScore )
				{
					SLog( "**** Past SI (" $ fScorePast $ ") is more valuable or equal to the current SI (" $ fScore $ ")on " $ m_Process.Unit_DE.Tag );
					return TRUE;
				}

				m_Movements.Remove(i, 1);
				SLog( "**** Current SI (" $ fScore $ ") is more valuable then past SI (" $ fScorePast $ "), culling member " $ i $ " of m_Movements" );
				return FALSE;
			}
		}
	}

	return FALSE;
}

//=============================================================================
// Finds any colliding SI data in the gbxMT_Received array, if it exists return
// true if its more valuable.
//=============================================================================

function bool CheckSICollision( gbxMessageSI m_gbxMSIProcess, int numPosition )
{
	local int i, j;

	// Mmmm painful O(n2) D: !~!!~! this script doesn't run continuously so this should be ok
	// and in most cases the size of gbxMT_Received will be 2 or less.

	if ( gbxMT_Received.Length > 1 )
		for ( i = 1; i < gbxMT_Received.Length; ++i )
		{
			for ( j = 0; j < gbxMT_Received[i].m_GermanUnits.Length; ++j )
			{
				if ( gbxMT_Received[i].m_GermanUnits[j].Unit_DE.Tag == m_gbxMSIProcess.m_GermanUnits[numPosition].Unit_DE.Tag )
				{
					if ( gbxMT_Received[i].m_GermanUnits[j].numStage == numStartStage )
						if ( !CompareScore(m_gbxMSIProcess, numPosition, gbxMT_Received[i], j) )
						{
							SLog( "**** Found SI Collision at " $ gbxMT_Received[i].TriggerTag $ " skipping order on "
							$ gbxMT_Received[gbxMT_Received.Length-1].m_GermanUnits[i].Unit_DE.Tag $ " in " $ gbxMT_Received[gbxMT_Received.Length-1].TriggerTag );
							return TRUE;
						}
				}
			}
		}
	else
		return FALSE;
}

//=============================================================================
// Compares the left score to the right, if the left is greater or equal it
// returns true
//=============================================================================
function bool CompareScore( gbxMessageSI m_Left, int numLeftPosition, gbxMessageSI m_Right, int numRightPosition )
{
	local float fScoreLeft, fScoreRight;
	local float fDistanceLeft, fDistanceRight;

	// Factors include score, distance

	// Distance compares the vSize between the gbxMessageSI.MatchTag and the
	// current GermanUnit, for every 64 units deducts 1 point

	SLog( "**** Comparing " $ m_Left $ " position " $ numLeftPosition $ " on GermanUnit " $ m_Left.m_GermanUnits[numLeftPosition].Unit_DE.Tag );
	SLog( "**** Comparing " $ m_Right $ " position " $ numRightPosition $ " on GermanUnit " $ m_Right.m_GermanUnits[numRightPosition].Unit_DE.Tag );

	fScoreLeft = m_Left.m_GermanUnits[numLeftPosition].fScore;
	fScoreRight = m_Right.m_GermanUnits[numRightPosition].fScore;

	fDistanceLeft = vSize( GetFirstActor(m_Left.MatchTag).Location - m_Left.m_GermanUnits[numLeftPosition].Unit_DE.UnitCentroid );
	if ( fDistanceLeft > 0 )
	{
		fScoreLeft -= fDistanceLeft/UnitsPerCost;

		fScoreLeft += GiveTargetBoost( m_Left.m_GermanUnits[numLeftPosition].Unit_DE, m_Left.MatchTag, m_Left.TriggerTag );
		if ( fScoreLeft < 0 )
			fScoreLeft = 0;
	}

	fDistanceRight = vSize( GetFirstActor(m_Right.MatchTag).Location - m_Right.m_GermanUnits[numRightPosition].Unit_DE.UnitCentroid );
	if ( fDistanceRight > 0 )
	{
		fScoreRight -= fDistanceRight/UnitsPerCost;
		fScoreRight += GiveTargetBoost( m_Right.m_GermanUnits[numRightPosition].Unit_DE, m_Right.MatchTag, m_Right.TriggerTag );
		if ( fScoreRight < 0 )
			fScoreRight = 0;
	}

	SLog( "**** Score of " $ m_Left $ " is " $ fScoreLeft );
	SLog( "**** Score of " $ m_Right $ " is " $ fScoreRight );

	if ( fScoreLeft >= fScoreRight )
		return TRUE;
	else
		return FALSE;
}

//=============================================================================
// Checks if the leader of the given German unit is targeting the given
// MatchTag.
//=============================================================================
function float GiveTargetBoost( Unit Unit_DE_TB, name MatchTag, name TriggerTag )
{
	local gbxPawn gbxP_DE;

	gbxP_DE = Unit_DE_TB.Leader;
	if ( gbxP_DE != None && gbxP_DE.Controller != None && gbxP_DE.Controller.IsA('Mind') )
	{
		if ( Mind(gbxP_DE.Controller).LastEnemyUnit != None )
		{
			if ( Mind(gbxP_DE.Controller).LastEnemyUnit.Tag == MatchTag )
			{
				// Check if the match is still in the same position
				switch( MatchTag )
				{
					case nmFireUnitTag:
						if ( nmFirePosition == TriggerTag )
						{
							SLog( "**** Boosting score for movement on " $ Unit_DE_TB.Tag $ " matching " $ MatchTag );
							return TARGETBOOST;
						}
						break;
					case nmFireUnitP2Tag:
						if ( nmFireP2Position == TriggerTag )
						{
							SLog( "**** Boosting score for movement on " $ Unit_DE_TB.Tag $ " matching " $ MatchTag );
							return TARGETBOOST;
						}
						break;
					case nmAssaultUnitTag:
						if ( nmAssaultPosition == TriggerTag )
						{
							SLog( "**** Boosting score for movement on " $ Unit_DE_TB.Tag $ " matching " $ MatchTag );
							return TARGETBOOST;
						}
						break;
					case nmAssaultUnitP2Tag:
						if ( nmAssaultP2Position == TriggerTag )
						{
							SLog( "**** Boosting score for movement on " $ Unit_DE_TB.Tag $ " matching " $ MatchTag );
							return TARGETBOOST;
						}
						break;
					default:
						break;
				}

				return 0;
			}
			else if ( Mind(gbxP_DE.Controller).LastEnemyUnit.Leader.Tag == MatchTag )
			{
				// Check if the match is still in the same position
				switch( MatchTag )
				{
					case nmPlayerPawnTag:
						if ( nmPlayerPosition == TriggerTag )
						{
							SLog( "**** Boosting score for movement on " $ Unit_DE_TB.Tag $ " matching " $ MatchTag );
							return TARGETBOOST;
						}
						break;
					case nmPlayerTwoPawnTag:
						if ( nmPlayerTwoPosition == TriggerTag )
						{
							SLog( "**** Boosting score for movement on " $ Unit_DE_TB.Tag $ " matching " $ MatchTag );
							return TARGETBOOST;
						}
						break;
					default:
						break;
				}

				return 0;
			}
			else
				return 0.0;
		}
		else
			return 0.0;
	}
	else
		return 0.0;
}

//=============================================================================
// Searchs through m_GermanUnits for any dead German units and culls
//=============================================================================
function ClearPosition( name nmMatchTag )
{
	switch( nmMatchTag )
	{
	case nmPlayerPawnTag:
		nmPlayerPosition='';
		break;
	case nmPlayerTwoPawnTag:
		nmPlayerTwoPosition='';
		break;
	case nmFireUnitTag:
		nmFirePosition='';
		break;
	case nmFireUnitP2Tag:
		nmFireP2Position='';
		break;
	case nmAssaultUnitTag:
		nmAssaultPosition='';
		break;
	case nmAssaultUnitP2Tag:
		nmAssaultP2Position='';
		break;
	default:
		SLog( "**** nmMatchTag=" $ nmMatchTag $ " NOT FOUND!" );
		break;
	}
}

//=============================================================================
// Searchs through m_GermanUnits for any dead German units and culls
//=============================================================================
function bool CullMovements()
{
	local int i, j;

	i = 0;
	while ( i < m_Movements.Length )
	{
		if ( m_Movements[i].Unit_DE != None && m_Movements[i].Unit_DE.GetNumLivingMembers() <= 0 )
		{
			SLog( "**** Culling m_Movements[" $ i $ "] on " $ m_Movements[i].Unit_DE.Tag $ " because the unit is dead." );
			m_Movements.Remove(i, 1);
		}
		else if ( IsDead(m_Movements[i].nmMatchTag) )
		{
			SLog( "**** Culling m_Movements[" $ i $ "] on " $ m_Movements[i].Unit_DE.Tag $ " because " $ m_Movements[i].nmMatchTag $ "  is dead." );
			ClearPosition( m_Movements[i].nmMatchTag );
			m_Movements.Remove(i, 1);
		}
		else if ( m_Movements[i].nmMatchTag == gbxMT_Received[0].MatchTag )
		{
			if ( m_Movements[i].nmTriggerTag == gbxMT_Received[0].TriggerTag )
				i++;
			else
			{
				switch ( m_Movements[i].nmTriggerTag )
				{
					case nmPlayerPosition:
						SLog( "**** Updating m_Movements[i].nmMatchTag to " $ nmPlayerPawnTag );
						m_Movements[i].nmMatchTag = nmPlayerPawnTag;
						i++;
						break;
					case nmPlayerTwoPosition:
						SLog( "**** Updating m_Movements[i].nmMatchTag to " $ nmPlayerTwoPawnTag );
						m_Movements[i].nmMatchTag = nmPlayerTwoPawnTag;
						i++;
						break;
					case nmFirePosition:
						SLog( "**** Updating m_Movements[i].nmMatchTag to " $ nmFireUnitTag );
						m_Movements[i].nmMatchTag = nmFireUnitTag;
						i++;
						break;
					case nmFireP2Position:
						SLog( "**** Updating m_Movements[i].nmMatchTag to " $ nmFireUnitP2Tag );
						m_Movements[i].nmMatchTag = nmFireUnitP2Tag;
						i++;
						break;
					case nmAssaultPosition:
						SLog( "**** Updating m_Movements[i].nmMatchTag to " $ nmAssaultUnitTag );
						m_Movements[i].nmMatchTag = nmAssaultUnitTag;
						i++;
						break;
					case nmAssaultP2Position:
						SLog( "**** Updating m_Movements[i].nmMatchTag to " $ nmAssaultUnitP2Tag );
						m_Movements[i].nmMatchTag = nmAssaultUnitP2Tag;
						i++;
						break;
					default:
						for ( j = 0; j < gbxMT_Received[0].m_GermanUnits.Length; ++j )
						{
							if ( m_Movements[i].Unit_DE == gbxMT_Received[0].m_GermanUnits[j].Unit_DE )
							{
								SLog( "**** Culling m_Movements[" $ i $ "] on " $ m_Movements[i].Unit_DE.Tag $ " because a newer position exists." );
								m_Movements.Remove(i, 1);
								break;
							}
						}

						if ( j >= gbxMT_Received[0].m_GermanUnits.Length )
							i++;

						break;
				}
			}
		}
		else
			i++;
	}

	return true;
}

//=============================================================================
// Checks if the current unit or player is dead
//=============================================================================
function bool IsDead( name nmCheck )
{
	local Actor A_Check;

	A_Check = GetFirstActor( nmCheck );

	if ( A_Check != None )
	{
		if ( A_Check.IsA('Unit') )
		{
			if ( Unit(A_Check).GetNumLivingMembers() > 0 )
			{
				return FALSE;
			}
			else
			{
				SLog( "Unit(A_Check).GetNumLivingMembers()=" $ Unit(A_Check).GetNumLivingMembers() );
				return TRUE;
			}
		}
		else if ( A_Check.IsA('gbxPlayerPawn') )
		{
			if ( gbxPawn(A_Check).Health > 0 )
			{
				return FALSE;
			}
			else
			{
				SLog( "gbxPawn(A_Check).Health=" $ gbxPawn(A_Check).Health );
				return TRUE;	
			}
		}
		else if ( nmCheck == nmExtraTag )
		{
			SLog( "**** nmCheck matched nmExtraTag ****" );
			return FALSE;
		}
		else if ( nmCheck == nmExtraTag2 )
		{
			SLog( "**** nmCheck matched nmExtraTag2 ****" );
			return FALSE;
		}
		else
		{
			SLog( "IsDead() returned FALSE POSITIVE" );
			return TRUE;
		}
	}
	else
	{
		SLog( "A_Check=" $ A_Check );
		return TRUE;
	}
}

//=============================================================================

state Default
{
	Begin:

	bRunning = TRUE;

	if ( bInitiallyActive )
		GoToState( 'SIMovement' );

	bRunning = FALSE;
}

//=============================================================================

state Triggered
{
	Begin:

	bRunning = TRUE;

	if ( bInitiallyActive )
	{
		if ( ++numStartStage > numMaxStages )
			numStartStage = 0;

		SLog( "**** TS_SIManager triggered, updating stage to: " $ numStartStage );
	}
	else
		bInitiallyActive = TRUE;

	GoToState( 'SIMovement' );
}

//=============================================================================

State SIMovement
{
	Begin:

	if ( bInitiallyActive )
	{
		while ( gbxMT_Received.Length > 0 )
		{
			bRunning = TRUE;
			sleep( 0.5 );

			CullMovements();
			DoSIMovement( gbxMT_Received[0] );
		}
	}

	bRunning = FALSE;

	ScriptEnd:
}

defaultproperties
{
    UnitsPerCost=48.0
}

