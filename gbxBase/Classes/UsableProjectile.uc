class UsableProjectile extends gbxUsableItem;



var     vector	FireOffset;			// Offset from first person eye position for projectile to launch
var class<Projectile> ProjectileClass;

simulated function vector GetFireStart(vector X, vector Y, vector Z)
{
	if (Pawn(Owner) != None)
		return (Owner.Location + Pawn(Owner).EyePosition() + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z);
	return Owner.Location;
}

function SpawnProjectile(vector Start, rotator Dir)
{
	Spawn(ProjectileClass, self,, Start,Dir);
}

function ProjectileFire()
{
	local Vector Start, X,Y,Z;

	Owner.MakeNoise(1.0);
	GetAxes(Pawn(Owner).GetViewRotation(),X,Y,Z);
	Start = GetFireStart(X,Y,Z);
	SpawnProjectile(Start,Pawn(Owner).GetViewRotation());
}
