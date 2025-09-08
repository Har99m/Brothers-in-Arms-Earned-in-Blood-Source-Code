class TankGrenadeTrigger extends gbxContextUseTrigger;

var gbxPawn m_aTouchedByPawn;


event Destroyed()
{
	m_aTouchedBy = m_aTouchedByPawn;
	Super.Destroyed();
}

function Touch( Actor Other )
{
	if (bDisabled)
		return;

	if (bDontDisplayMessage)
		return;

	m_fMessageActive = false;

	m_aTouchedByPawn = gbxPawn( Other );

	if (m_aUseTarget == None)
	{
		if (m_szUseTarget != '')
		{
			foreach AllActors( class'Actor', m_aUseTarget, m_szUseTarget )
				break;
		}
	}

	if (Other.Instigator != None)
	{
		if (m_aTouchedByPawn == None)
			return;

		if ( !m_aTouchedByPawn.CanGrenadeTank() )
		{
			m_aTouchedByPawn = None;  // clear this out so Tick() won't display the message
			return;
		}

		if (m_aUseTarget != None)
		{
			if (m_aTouchedByPawn.IsPawnLookingAtActor(m_aUseTarget, UseAngleCos) == false)  // about 60 degrees from straight ahead
			{
				m_aTouchedByPawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
				return;
			}
		}

		m_aTouchedByPawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', m_eUseType);  // display the USE message
		m_fMessageActive = true;
	}
}

function UnTouch( Actor Other )
{
	local Pawn User;

	m_aTouchedByPawn = None;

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
	local gbxPawn PlayerPawn;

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
		PlayerPawn = gbxPawn( User );
		if (PlayerPawn != None)
		{
			if ( !PlayerPawn.CanGrenadeTank() )
				return false;

			User.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -2);  // remove the message from the HUD
			bDisabled = true;

			if (Level.NetMode != NM_Client)
			{
				if( !PlayerPawn.bUnloaded ) {	// RSC: added for infinte ammo cheat
					if (gbxUsableItem(PlayerPawn.SecondaryWeapon).bCanHaveMultipleCopies)
						gbxUsableItem(PlayerPawn.SecondaryWeapon).NumCopies -= 1;
				}
			}

			PlayerPawn.GrenadeTank( gbxPawn(m_aUseTarget) );

			if (gbxSVehicle(Owner) != None)
			{
				gbxSVehicle(Owner).GrenadeHasBeenPlanted(User);
			}

			return true;
		}
	}

	return false;
}

event Trigger(actor Other, Pawn EventInstigator)
{
	bDisabled = !bDisabled;
}

function Tick( float deltaTime )
{
	Super.Tick( deltaTime );

	if (m_aTouchedByPawn != None)
	{
		if (m_aUseTarget != None)
		{
			if (m_aTouchedByPawn.IsPawnLookingAtActor(m_aUseTarget, UseAngleCos) == false)  // about 60 degrees from straight ahead
			{
				if (m_fMessageActive)
				{
					m_aTouchedByPawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
					m_fMessageActive = false;
				}
			}
			else if (!m_fMessageActive)
			{
				m_aTouchedByPawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', m_eUseType);  // display the USE message
				m_fMessageActive = true;
			}
		}
	}
}


defaultproperties
{
	m_eUseType=UseTankGrenade
	UseAngleCos=0.0  // +/- 60 degrees
}