// This notify is called by first-person player melee animations at the point where the melee strike should do damage.

class AnimNotify_PlayerMeleeStrike extends AnimNotify_Scripted;

event Notify( Actor Owner )
{
	local gbxWeapon TheWeapon;

	TheWeapon = gbxWeapon( Owner );
	if ( TheWeapon != None )
	{
		TheWeapon.MeleeFire(0);
	}
}
