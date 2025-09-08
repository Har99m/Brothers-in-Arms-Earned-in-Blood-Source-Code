class gbxMachineGunShells extends gbxWeaponShells;


defaultproperties
{
    Begin Object Class=MeshEmitter Name=MeshEmitter3
		SecondsBeforeInactive=0
        // GBX:najnaj
		// StaticMesh=StaticMesh's_military_us.Weapon.m1_shell'
        Acceleration=(Z=-900.000000)
        UseCollision=True
        //DampingFactorRange=(X=(Min=0.700000,Max=0.700000),Y=(Min=0.700000,Max=0.700000),Z=(Min=0.700000,Max=0.700000))
		DampingFactorRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.200000,Max=0.200000),Z=(Min=0.200000,Max=0.200000))
        MaxParticles=40
        UseRotationFrom=PTRS_Offset
		SpinParticles=True
        SpinsPerSecondRange=(X=(Min=-1.000000,Max=4.000000),Y=(Min=-2.000000,Max=2.000000),Z=(Min=-1.000000,Max=2.000000))
        DampRotation=True
        //RotationDampingFactorRange=(X=(Min=0.700000,Max=0.700000),Y=(Min=0.700000,Max=0.700000),Z=(Min=0.700000,Max=0.700000))
		RotationDampingFactorRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.200000,Max=0.200000),Z=(Min=0.200000,Max=0.200000))
		StartSizeRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.200000,Max=0.200000),Z=(Min=0.200000,Max=0.200000))
		AutomaticInitialSpawning=False
        ParticlesPerSecond=0.000000
        InitialParticlesPerSecond=0.000000
        //LifetimeRange=(Min=2.000000,Max=2.000000)
		LifetimeRange=(Min=1.000000,Max=1.000000)
		RespawnDeadParticles=False
        StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=20.000000,Max=100.000000),Z=(Min=100.000000,Max=200.000000))
		StartLocationOffset=(X=20,Y=20,Z=10)
    End Object

    Emitters(0)=MeshEmitter'MeshEmitter3'
}
