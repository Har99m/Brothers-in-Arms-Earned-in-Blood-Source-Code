class TankTrackDustEmitter extends Emitter
    native;

var color DefaultColorScaleA;
var color DefaultColorScaleB;
var float MinLuminosity;
var float MaxLuminosity;

simulated native final function	SetupLighting();

simulated function PostBeginPlay()
{
    SetupLighting();
    Super.PostBeginPlay();
}

defaultproperties
{
    DefaultColorScaleA=(B=150,G=175,R=188,A=255)
    DefaultColorScaleB=(B=150,G=175,R=188,A=255)
    MinLuminosity=0.00
    MaxLuminosity=1.00
}