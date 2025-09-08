class MG42Trigger extends gbxContextUseTrigger;

var Actor		m_aAngleTarget;
var float		facingAngle;


function Touch( Actor Other )
{
	local Pawn TouchedBy;

	if (bDisabled)
		return;

	if (bDontDisplayMessage)
		return;

	TouchedBy = Pawn( Other );

	if ( TouchedBy == None || !TouchedBy.IsHumanControlled() )
		return;

	m_fMessageActive = false;

	m_aTouchedBy = TouchedBy;

	if (m_aUseTarget == None)
	{
		if (m_szUseTarget != '')
		{
			foreach AllActors( class'Actor', m_aUseTarget, m_szUseTarget )
				break;
		}
	}

	if( (Other.Instigator != None) )
	{
		if (m_aTouchedBy == None)
			return;


		if (m_aAngleTarget != None)
		{
			if (isBehind(m_aTouchedBy, m_aAngleTarget, facingAngle) == false)
			{
				m_aTouchedBy.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
				return;
			}
		}

		m_aTouchedBy.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', m_eUseType);  // display the USE message
		m_fMessageActive = true;
	}
}

function UnTouch( Actor Other )
{
	local Pawn User;
	local Pawn UnTouchedBy;

	UnTouchedBy = Pawn( Other );

	if ( UnTouchedBy == None || UnTouchedBy != m_aTouchedBy )
		return;

	m_aTouchedBy = None;

	bDontDisplayMessage = false;  //NAC: you've walked out of the trigger zone, so make sure that you allow the message to display again no matter what.

	if( (Other.Instigator != None) )
	{
		User = Pawn(Other);

		if (m_fMessageActive)
		{
			User.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
			m_fMessageActive = false;
		}
	}
}

function bool isBehind(Actor Main, Actor Other, float dotProduct)
{
	local vector vRotOther;
	local vector vRotAngle;
	local float dotResult;

	vRotOther = Vector(Other.Rotation);

	vRotAngle = normal(Other.Location - Main.Location);

	dotResult = vRotAngle dot vRotOther;

	if (dotResult > dotProduct)
		return true;

	return false;
}

function Tick( float deltaTime )
{
	Super.Tick( deltaTime );

	if (m_aTouchedBy != None)
	{
		if (m_aAngleTarget != None)
		{
			if (isBehind(m_aTouchedBy, m_aAngleTarget, facingAngle) == false)
			{
				if (m_fMessageActive)
				{
					m_aTouchedBy.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
					m_fMessageActive = false;
				}
			}
			else if (!m_fMessageActive)
			{
				m_aTouchedBy.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', m_eUseType);  // display the USE message
				m_fMessageActive = true;
			}
		}
	}
}

event bool UsedBy( Pawn User )
{
	local PlayerController	aPlayer;

	if (bDisabled)
		return false;

	if (m_aTouchedBy == None)
		return false;

	if (m_aTouchedBy != None)
	{
		if (m_aAngleTarget != None)
		{
			if (isBehind(m_aTouchedBy, m_aAngleTarget, facingAngle) == false)
			{
				return false;
			}
		}
	}

	if( (User != None) )
	{
		aPlayer = PlayerController(User.Controller);
		if (aPlayer != None)
		{
			bDontDisplayMessage = true;
			User.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -2);  // remove the message from the HUD
		}
	}

	// make SURE TriggerEvent is called with 'self' as second parameter (this is necessary for tanks
	// which have multiple triggers and the tank weapon code needs to know which gbxContextUseTrigger
	// was used to trigger it, since 2 or more triggers can trigger the same actor).
	TriggerEvent(Event, self, User);

	return true;
}


defaultproperties
{
	facingAngle = 0.5 // Within 45 deg each way.
}