class AnimNotify_ThrowGrenadeAI extends AnimNotify_Scripted;



event Notify( Actor Owner )
{
//	if( ( Owner.Role<ROLE_Authority ) || (( PlayerController(Pawn( Owner ).Controller) != None) && (PlayerController(Pawn( Owner ).Controller).bBehindView == false)) )
//		return;
	if( Owner.Role<ROLE_Authority )
		return;
//	gbxAIController( gbxPawn( Owner ).Controller ).GrenadeTossCallBack();
//	if (gbxPawn( Owner ).Weapon.FireMode[1] != None )
//	{
//		gbxPawn( Owner ).Weapon.FireMode[1].FireProjectile();
//	}
}
