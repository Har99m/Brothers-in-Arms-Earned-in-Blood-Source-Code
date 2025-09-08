class EmitterHorizonTracersNoFade extends EmitterHorizonTracers;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

function PostNetBeginPlay()
{
	bAlphaFogable=false;
	bIgnoreFarPlane=true;
}

defaultproperties
{
}
