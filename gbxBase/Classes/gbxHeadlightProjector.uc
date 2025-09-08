class gbxHeadlightProjector extends Projector
	native;

defaultproperties
{
	DrawScale=0.65
	bHidden=true
//jlb	FrameBufferBlendingOp=PB_Add
//jlb	MaterialBlendingOp=PB_Modulate
    FOV=40
    MaxTraceDistance=2048
    bProjectOnUnlit=True
    bGradient=True
    bProjectOnAlpha=True
    bLightChanged=True
    bHardAttach=True
    bProjectActor=True
//jlb    bProjectOnParallelBSP=True
	bClipBSP=True
	RemoteRole=ROLE_None
//jlb	bNoProjectOnOwner=True
	bStatic=False
	bDynamicAttach=True
	CullDistance=2000.0
//jlb    bDetailAttachment=true
}
