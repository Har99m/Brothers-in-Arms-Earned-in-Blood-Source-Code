class AnimNotify_ThrowGrenade extends AnimNotify_Scripted;



event Notify( Actor Owner )
{
	if( ( Owner.Role<ROLE_Authority ) || (( PlayerController(Pawn( Owner ).Controller) != None) && (PlayerController(Pawn( Owner ).Controller).bBehindView == true)) )
		return;

	if (Weapon(Owner).FireMode[1] != None)
	{
		log("AnimNotify_ThrowGrenade( "$Owner$" )");
		Weapon(Owner).FireMode[1].FireProjectile();
	}
}
