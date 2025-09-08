class ACTION_WaitForSubTitle extends ACTION_WaitForEvent;



function bool InitActionFor(ScriptedController C)
{
	local PlayerController	aPlayer;

	ForEach C.DynamicActors(class'PlayerController', aPlayer)
	{
		if ((WargamePlayerController(aPlayer) != None) && (WargameHUD(aPlayer.MyHUD) != None))
		{
			WargameHUD(aPlayer.MyHUD).m_eHudMode = HudModeWaitForKey;
			WargameHUD(aPlayer.MyHUD).m_szWaitTag = ExternalEvent;
			WargamePlayerController(aPlayer).bLockedMovement = true;
//			WargameHUD(aPlayer.MyHUD).bHideWargameHUD = true;
			gbxWeapon(aPlayer.Pawn.Weapon).ForceUnzoom();
			aPlayer.SetHand( 2 );
		}
	}

	return Super.InitActionFor( C );
}

defaultproperties
{
	ActionString="WaitForSubTitle"
}
