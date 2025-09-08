class AnimNotify_EjectShell extends AnimNotify_Scripted;



event Notify( Actor Owner )
{
	local gbxAmmo AmmoClass;

	AmmoClass = gbxAmmo(Weapon(Owner).Ammo[0]);

	if( AmmoClass != None && Weapon(Owner).ThirdPersonActor.IsA('gbxWeaponAttachment') )
	{
		gbxWeaponAttachment(Weapon(Owner).ThirdPersonActor).EjectShell( WeaponAttachment(Weapon(Owner).ThirdPersonActor).GetChamberLocationWorld(), AmmoClass.AmmoShellClass );
	}
}
