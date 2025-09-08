class gbxRestockWeaponsCrateTrigger extends gbxContextUseTrigger;

var gbxRestockWeaponsCrate theCrate;

var class<LocalMessage> RestockMessage;
var class<LocalMessage> PickupMessage;
var class<LocalMessage> GenericMessage;

function PostBeginPlay()
{
	RestockMessage = class<LocalMessage>( DynamicLoadObject( "gbxGamePlay.gbxWeaponRestockMessage", class'class' ) );
	PickupMessage = class<LocalMessage>( DynamicLoadObject( "gbxGamePlay.gbxWeaponPickupMessage", class'class' ) );
	GenericMessage = class<LocalMessage>( DynamicLoadObject( "gbxGamePlay.gbxContextUseHUDMessage", class'class' ) );
}

function Touch( Actor Other )
{
	local Pawn TouchedBy;
	local gbxWeapon theWeapon;
	local string strWeapon;

	if( bDisabled )
		return;

	if( bDontDisplayMessage )
		return;

	TouchedBy = Pawn( Other );

	if( TouchedBy == None || !TouchedBy.IsHumanControlled() )
		return;

	m_fMessageActive = false;

	m_aTouchedBy = TouchedBy;

	if( m_aUseTarget == None )
	{
		if( m_szUseTarget != '' )
		{
			foreach AllActors( class'Actor', m_aUseTarget, m_szUseTarget )
				break;
		}
	}

	if( (Other.Instigator != None) )
	{
		if( m_aTouchedBy == None )
			return;

		if( theCrate != None )
		{			
			if( theCrate.Weapon != None && theCrate.Weapon.m_WeaponClass != None )
			{
				strWeapon = theCrate.Weapon.m_WeaponClass.default.ItemName;
			}

			if( strWeapon != "" )
			{
				// see if we already have this weapon
				theWeapon = gbxWeapon( m_aTouchedBy.FindInventoryType( theCrate.Weapon.m_WeaponClass ) );

				if( theWeapon != None )
				{
					if( theWeapon.ClientState == WS_ReadyToFire )
					{
						m_aTouchedBy.ReceiveLocalizedMessage( RestockMessage, theCrate.Weapon.m_WeaponClass.default.WeaponName );  // display the USE message
						m_fMessageActive = true;
					}
				}
				else
				{
					m_aTouchedBy.ReceiveLocalizedMessage( PickupMessage, theCrate.Weapon.m_WeaponClass.default.WeaponName );  // display the USE message
					m_fMessageActive = true;
				}
			}
			else
			{
				m_aTouchedBy.ReceiveLocalizedMessage( GenericMessage, m_eUseType );  // display the USE message
				m_fMessageActive = true;
			}
		}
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

function Tick( float deltaTime )
{
	//Super.Tick( deltaTime );
}

event bool UsedBy( Pawn User )
{
	if( theCrate != None )
		return theCrate.UsedBy( User );
	else
		return false;
}

defaultproperties
{
	m_eUseType=RestockWeapons
}