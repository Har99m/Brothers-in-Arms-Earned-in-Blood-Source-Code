class ACTION_PlayAnim extends ScriptedAction;



var(Action) name BaseAnim;
var(Action) float BlendInTime;
var(Action) float BlendOutTime;
var(Action) float AnimRate;
var(Action) byte AnimIterations;
var(Action) bool bLoopAnim;
var(Action) bool bRootMotionBlend;
var(Action) float StartFrame;
var(Action) string MeshAnimName;
var			MeshAnimation MeshAnim;

function bool InitActionFor(ScriptedController C)
{
	// play appropriate animation
	C.AnimsRemaining = AnimIterations;
	if ( PawnPlayBaseAnim(C,true) )
		C.CurrentAnimation = self;
	return false;
}

function SetCurrentAnimationFor(ScriptedController C)
{
	if ( C.Pawn.IsAnimating(0) )
		C.CurrentAnimation = self;
	else
		C.CurrentAnimation = None;
}

function bool PawnPlayBaseAnim(ScriptedController C, bool bFirstPlay)
{
	if ( BaseAnim == '' )
		return false;

	if ((MeshAnimName != "") && (AnimPawn(C.Pawn) != None))
	{

		AnimPawn(C.Pawn).MeshAnim = MeshAnimation(DynamicLoadObject(MeshAnimName,class'MeshAnimation'));
		if (AnimPawn(C.Pawn).MeshAnim != None)
		{
			AnimPawn(C.Pawn).MeshAnimName = MeshAnimName;
			AnimPawn(C.Pawn).CurMeshAnimName = AnimPawn(C.Pawn).MeshAnimName;
			C.Pawn.LinkSkelAnim(AnimPawn(C.Pawn).MeshAnim);
		}
	}

	C.bControlAnimations = true;
	if (C.Pawn.m_bTeleportAtAnimEnd > 0)
	{
		if ( bFirstPlay )
			C.Pawn.PlayAnim(BaseAnim,AnimRate,0.0f,,,C.Pawn.m_bTeleportAtAnimEnd);
		else if ( bLoopAnim || (C.AnimsRemaining > 0) )
			C.Pawn.LoopAnim(BaseAnim,AnimRate,,,,C.Pawn.m_bTeleportAtAnimEnd);
		else
			return false;
	}
	else
	{
		if ( bFirstPlay )
			C.Pawn.PlayAnim(BaseAnim,AnimRate,BlendInTime,,bRootMotionBlend);
		else if ( bLoopAnim || (C.AnimsRemaining > 0) )
			C.Pawn.LoopAnim(BaseAnim,AnimRate,,,bRootMotionBlend);
		else
			return false;
	}

	if( StartFrame > 0.0 )
		C.Pawn.SetAnimFrame( StartFrame, 0, 1);

	return true;
}

function string GetActionString()
{
	return ActionString@BaseAnim;
}

defaultproperties
{
    BlendInTime=0.200000
    BlendOutTime=0.200000
	AnimRate=1.000000
	StartFrame=0.000000
	ActionString="play animation"
	bValidForTrigger=false
	MeshAnimName=""
}
