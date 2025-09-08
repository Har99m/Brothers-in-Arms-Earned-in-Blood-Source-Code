class InWorldTurretIcon extends InWorldAttachTarget
	native;

//#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

var TurretWeapon MyTurret;

function SetTurret( TurretWeapon aTurret )
{
	MyTurret = aTurret;
}

simulated function Actor GetAssociatedActor() 
{ 
	return MyTurret; 
}

simulated function bool CanAcceptAttachmentsFrom( Pawn Attacher ) 
{ 
	return true; 
}

// TEMP DEBUG - Remove this when you want turret icons to show up again.
simulated function Show()
{
}


defaultproperties
{
	LocationOffset=(Z=0.008)
}
