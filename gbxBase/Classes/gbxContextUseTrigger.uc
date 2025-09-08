class gbxContextUseTrigger extends Trigger
	placeable;

var() EContextUseType	m_eUseType;
var() bool		bDontDisplayMessage;
var() name		m_szUseTarget;
var Actor		m_aUseTarget;
var Pawn		m_aTouchedBy;
var bool		m_fMessageActive;
var() bool		bDisabled;
var() float		UseAngleCos;


event Destroyed()
{
	if (m_aTouchedBy != None)
	{
		if (m_fMessageActive)
		{
			m_aTouchedBy.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
			m_fMessageActive = false;
		}
	}

	Super.Destroyed();
}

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

		if (m_aUseTarget != None)
		{
			if (m_aTouchedBy.IsPawnLookingAtActor(m_aUseTarget, UseAngleCos) == false)  // about 60 degrees from straight ahead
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

	// the Use message should always be enabled if you've untouched the trigger
	bDontDisplayMessage = false;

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

event bool UsedBy( Pawn User )
{
	local PlayerController	aPlayer;

	if (bDisabled)
		return false;

	if (m_aUseTarget == None)
	{
		if (m_szUseTarget != '')
		{
			foreach AllActors( class'Actor', m_aUseTarget, m_szUseTarget )
				break;
			if (m_aUseTarget != None)
			{
				if (User.IsPawnLookingAtActor(m_aUseTarget, UseAngleCos) == false)  // about 60 degrees from straight ahead
				{
					return false;
				}
			}
		}
	}

	if( (User != None) )
	{
		aPlayer = PlayerController(User.Controller);
		if (aPlayer != None)
		{
			// Using the ContextUseTrigger automatically disables the USE message in the Touch() function.
			//  This needed to be done to prevent "USE messages" and "clear messages" from getting out
			// of order when players used the MG42 machine gun.  You could get a UsedBy() immediately
			// followed by a UnTouch() immediately followed by a Touch(), which would leave the "USE"
			// message displayed on the HUD when it wasn't supposed to be.

			// The USEable item will have to re-enable the USE message in the gbxContextUse trigger
			// if it want's the USE message to appear again.
			if (m_eUseType != GammonBomb)
				bDontDisplayMessage = true;

			User.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -2);  // remove the message from the HUD
		}
	}

	// make SURE TriggerEvent is called with 'self' as second parameter (this is necessary for tanks
	// which have multiple triggers and the tank weapon code needs to know which gbxContextUseTrigger
	// was used to trigger it, since 2 or more triggers can trigger the same actor).
	TriggerEvent(Event, self, User);
	if (m_aUseTarget != None)
		TriggerEvent( m_szUseTarget, self, User );

	return true;
}

event Trigger(actor Other, Pawn EventInstigator)
{
	bDisabled = !bDisabled;
}

function Tick( float deltaTime )
{
	Super.Tick( deltaTime );

	if (m_aTouchedBy != None)
	{
		if (m_aUseTarget != None)
		{
			if (m_aTouchedBy.IsPawnLookingAtActor(m_aUseTarget, UseAngleCos) == false)  // about 60 degrees from straight ahead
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

defaultproperties
{
	Texture=Texture'Engine.S_TriggerContextUse'
    bHidden=true
	bCollideActors=true
    bStatic=false
    CollisionRadius=+0040.000000
	CollisionHeight=+040.000000
	bCollideWhenPlacing=false
    RemoteRole=ROLE_None
    m_eUseType=DoorUse
	UseAngleCos=0.9
}
