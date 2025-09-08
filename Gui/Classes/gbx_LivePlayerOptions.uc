
class gbx_LivePlayerOptions extends gbx_LiveGamerOptions;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function InitCustomOptions()
{
	Super.InitCustomOptions();

    if( CurrentGamer.bIsMuted == 0 )
	{
		MyComponents[EOptionButton.OB_VOICE_MUTE].Show();
	}
	else
	{
		MyComponents[EOptionButton.OB_VOICE_UNMTE].Show();
	}

	MyComponents[EOptionButton.OB_SEND_FEEDBACK].Show();
}

defaultproperties
{
	ScreenTitle="Player Options"
}
