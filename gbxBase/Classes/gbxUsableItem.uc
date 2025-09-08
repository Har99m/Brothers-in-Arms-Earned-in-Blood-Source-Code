//=============================================================================
// gbxUsableItem - activatable inventory.
//=============================================================================
class gbxUsableItem extends Powerups
	abstract;



var () byte		m_bItemBucket;
var class<gbxDummyGrenade>	DummyGrenadeType;
var gbxDummyGrenade DummyGrenade;

replication
{
    // Functions called by server on client
    reliable if( Role==ROLE_Authority )
        ClientWeaponSet;
}

// Compare self to current weapon.  If better than current weapon, then switch
simulated function ClientWeaponSet(bool bOptionalSet)
{
	local gbxPawn	aPlayer;

    Instigator = Pawn(Owner);
    if( Instigator == None )
    {
        GotoState('PendingClientWeaponSet');
        return;
    }

	if (gbxPawn( Instigator ) != None)
	{
		aPlayer = gbxPawn( Instigator );

		if ( aPlayer.SecondaryWeapon == None )
		{
			aPlayer.PendingSecondaryWeapon = self;
			aPlayer.ChangedSecondaryWeapon();
		}
	}

	Instigator = Pawn(Owner); //weapon's instigator isn't replicated to client
	GotoState('');
}

simulated function name GetUseAnimation()
{
	return '';
}

// Called in ModeDoFire(), before Use() is called in FireSecondary.
function Prepare()
{
}

state PendingClientWeaponSet
{
    simulated function Timer()
    {
        if ( Pawn(Owner) != None )
            ClientWeaponSet(true);
    }

    simulated function BeginState()
    {
        SetTimer(0.05, true);
    }

    simulated function EndState()
    {
        SetTimer(0.0, false);
    }
}

defaultproperties
{
}
