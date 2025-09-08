class gbx_TVCalibration extends gbx_ScreenABXY;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnDone;
}

function OnDone()
{
	BaseOnAButton();
}

defaultproperties
{
	ScreenTitle="TV Calibration"
}
