class VehicleKarmaWakeTrigger extends Trigger;

var gbxSVehicle MyVehicle;
var array<gbxSVehicle> touchers;


function Touch( Actor Other )
{
	local int num;

	if ((MyVehicle == None) || (gbxSVehicle(Other) == None))
		return;

	if (Other == MyVehicle)
		return;  // we don't touch ourselves (THAT'S PREVERTED!!!)

	num = touchers.Length;
	touchers.Length = touchers.Length + 1;
	touchers[num] = gbxSVehicle(Other);  // add this vehicle to the list of touchers

	MyVehicle.SetPhysics(PHYS_Karma);
	MyVehicle.KWake();  // make sure we're awake

	MyVehicle.KarmaSleepTime = -999.0f;  // don't go to sleep until UnTouch happens
}


defaultproperties
{
    bHidden=true
	bHardAttach=true
	bCollideActors=true
    bStatic=false
	bCollideWhenPlacing=false
    RemoteRole=ROLE_None

	touchers=0
}
