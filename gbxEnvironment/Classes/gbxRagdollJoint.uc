//=============================================================================
// The Ball-and-Socket joint class.
//=============================================================================

class gbxRagdollJoint extends KBSJoint
    placeable;



event PostBeginPlay()
{
	SetTimer( 0.5, false );
}

function Timer()
{
	local	gbxRagDollUS	aRagdoll;
	local	bool		fFound1, fFound2;

	fFound1 = false;
	fFound2 = false;

	foreach AllActors(class'gbxRagDollUS', aRagdoll)
	{
		if (KConstraintActor1 != None)
		{
			if (aRagdoll == KConstraintActor1)
			{
				aRagdoll.m_aJoint = self;
				fFound1 = true;
				log(self$".SetRagdollJoint1 - "$aRagdoll);
			}
		}
		else
			fFound1 = true;

		if (KConstraintActor2 != None)
		{
			if (aRagdoll == KConstraintActor2)
			{
				aRagdoll.m_aJoint = self;
				fFound2 = true;
				log(self$".SetRagdollJoint2 - "$aRagdoll);
			}
		}
		else
			fFound2 = true;
	}
	if (!fFound1 || !fFound2)
		SetTimer( 0.5, false );
}

defaultproperties
{
    Texture=Texture'Engine.S_KBSJoint'
}
