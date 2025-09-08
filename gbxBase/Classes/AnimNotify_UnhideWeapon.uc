class AnimNotify_UnhideWeapon extends AnimNotify_Scripted;


event Notify( Actor Owner )
{
	if( (Pawn(Owner) != None) && (Pawn(Owner).Weapon != None) && (Pawn(Owner).Weapon.ThirdPersonActor != None) )
	{
		Pawn(Owner).Weapon.ThirdPersonActor.bHidden = false;
	}
}
