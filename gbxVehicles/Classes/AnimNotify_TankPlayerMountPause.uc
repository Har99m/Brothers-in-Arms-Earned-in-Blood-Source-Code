class AnimNotify_TankPlayerMountPause extends AnimNotify_Scripted;


event Notify( Actor Owner )
{
	local TankStuart MyTankStuart;
	local TankSherman MyTankSherman;

	if (Owner.IsA('gbxPawn'))
	{
		if (Owner.Base.IsA('gbxSVehicle'))
		{
			if (Owner.Base.IsA('TankStuart'))
			{
				MyTankStuart = TankStuart(Owner.Base);

				if ((MyTankStuart.TurretYaw != 0) && (MyTankStuart.Controller != None))
				{
					Owner.PauseAnim();  // pause the animation until the turret rotates to 0 degrees

					if (MyTankStuart.WeapUSStuart30calMachineGun != None)
					{
						MyTankStuart.WeapUSStuart30calMachineGun.bCameraNeedsToPause = true;
					}
				}
			}
			else if (Owner.Base.IsA('TankSherman'))
			{
				MyTankSherman = TankSherman(Owner.Base);

				if ((MyTankSherman.TurretYaw != 0) && (MyTankSherman.Controller != None))
				{
					Owner.PauseAnim();  // pause the animation until the turret rotates to 0 degrees

					if (MyTankSherman.WeapUSSherman50calMachineGun != None)
					{
						MyTankSherman.WeapUSSherman50calMachineGun.bCameraNeedsToPause = true;
					}
				}
			}
		}
	}
}
