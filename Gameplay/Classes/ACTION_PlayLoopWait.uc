class ACTION_PlayLoopWait extends LatentPlayAnim;

struct AnimData
{
	var() name BaseAnim;
	var() float BlendInTime;
	var() float BlendOutTime;
	var() float AnimRate;
	var() byte AnimIterations;
	var() bool bLoopAnim;
	var() bool bRootMotionBlend;
	var() float StartFrame;
	var() int Channel;
	var() int nMaxPlayCount;
	var   int nPlayCount;		// How many times since this array was cleared has this animation played?
};

var(Action) export editinline Array<AnimData> m_AnimList;
var(Action) name ExternalEvent;	//tag to give controller (to affect triggering)
var(Action) bool	bRandom;
var			int		nCurAnimIdx;

function bool InitActionFor(ScriptedController C)
{
	Super.InitActionFor( C );
	
	ResetList();
	if ( PawnPlayBaseAnim(C,true) )
		C.CurrentAnimationWait = self;
	C.Tag = ExternalEvent;
	
	return true;
}

function SetCurrentAnimationFor(ScriptedController C)
{
	if ( C.Pawn.IsAnimating(0) )
		C.CurrentAnimationWait = self;
	else
		C.CurrentAnimationWait = None;
}

function bool PawnPlayBaseAnim(ScriptedController C, bool bFirstPlay)
{
	nCurAnimIdx = GetNextAnimIdx();
	
	if (m_AnimList[nCurAnimIdx].AnimRate == 0.0)
	{
		m_AnimList[nCurAnimIdx].AnimRate = 1.0;
	}
		
	if ( m_AnimList[nCurAnimIdx].BaseAnim == '' )
		return false;

	C.bControlAnimations = true;
	if (C.Pawn.m_bTeleportAtAnimEnd > 0)
	{
		if ( bFirstPlay )
		{
			C.Pawn.PlayAnim(m_AnimList[nCurAnimIdx].BaseAnim,m_AnimList[nCurAnimIdx].AnimRate,0.0f,,,C.Pawn.m_bTeleportAtAnimEnd);
		}
		else if ( m_AnimList[nCurAnimIdx].bLoopAnim || (C.AnimsRemaining > 0) )
		{
			C.Pawn.LoopAnim(m_AnimList[nCurAnimIdx].BaseAnim,m_AnimList[nCurAnimIdx].AnimRate,,,,C.Pawn.m_bTeleportAtAnimEnd);
		}
		else
			return false;
	}
	else
	{
		if ( bFirstPlay )
		{
			C.Pawn.PlayAnim(m_AnimList[nCurAnimIdx].BaseAnim,m_AnimList[nCurAnimIdx].AnimRate,m_AnimList[nCurAnimIdx].BlendInTime,,m_AnimList[nCurAnimIdx].bRootMotionBlend);
		}
		else if ( m_AnimList[nCurAnimIdx].bLoopAnim || (C.AnimsRemaining > 0) )
		{
			C.Pawn.LoopAnim(m_AnimList[nCurAnimIdx].BaseAnim,m_AnimList[nCurAnimIdx].AnimRate,,,m_AnimList[nCurAnimIdx].bRootMotionBlend);
		}
		else
			return false;
	}

	if( m_AnimList[nCurAnimIdx].StartFrame > 0.0 )
	{
		C.Pawn.SetAnimFrame( m_AnimList[nCurAnimIdx].StartFrame, 0, 1);
	}
	
	m_AnimList[nCurAnimIdx].nPlayCount = m_AnimList[nCurAnimIdx].nPlayCount + 1;

	return true;
}

function ResetList()
{
	local	int	i;
	
	for( i = 0; i < m_AnimList.Length; i++ )
	{
		m_AnimList[i].nPlayCount = 0;
	}
	nCurAnimIdx = -1;
}

function string GetActionString()
{
	return ActionString@m_AnimList[nCurAnimIdx].BaseAnim;
}

function bool CompleteOnAnim(ScriptedController C, int Num)
{
	if (m_AnimList[nCurAnimIdx].Channel == Num)
	{
		PawnPlayBaseAnim(C,true);

		return false;
	}
//	return (m_AnimList[nCurAnimIdx].Channel == Num);
}

function int GetNextAnimIdx()
{
	local int	nRand, i;
	
	if (bRandom)
	{
		nRand = Rand( m_AnimList.Length - 1 );
	}
	else
	{
		nRand = ++nCurAnimIdx;
		if (nRand >= m_AnimList.Length)
		{
			nRand = 0;
		}
	}
	if ((m_AnimList[nRand].nMaxPlayCount == 0) || (m_AnimList[nRand].nPlayCount < m_AnimList[nRand].nMaxPlayCount))
	{
		return (nRand);
	}
	else
	{
		for( i = nRand; i < m_AnimList.Length; i++ )
		{
			if ((m_AnimList[nRand].nMaxPlayCount == 0) || (m_AnimList[i].nPlayCount < m_AnimList[i].nMaxPlayCount))
			{
				return (i);
			}
		}
		for( i = 0; i < nRand; i++ )
		{
			if ((m_AnimList[nRand].nMaxPlayCount == 0) || (m_AnimList[i].nPlayCount < m_AnimList[i].nMaxPlayCount))
			{
				return (i);
			}
		}
	}

	ResetList();
	if (bRandom)
	{
		nRand = Rand( m_AnimList.Length - 1 );
	}
	else
	{
		nRand = 0;
	}
	
	return nRand;
}

function bool CompleteWhenTriggered()
{
	return true;
}

defaultproperties
{
	ActionString="play animation"
	bValidForTrigger=false
}
