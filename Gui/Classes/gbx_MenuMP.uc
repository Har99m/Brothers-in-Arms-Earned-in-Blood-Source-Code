class gbx_MenuMP extends gbx_MenuLayoutScreen;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	if(Controller.bIsDemoVersion || Controller.bIsPreviewVersion)
		MyComponents[0].EnableControl( false );
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// ubi.com
			if (class'GameService.GameService'.Static.IsOnline())
				Controller.OpenMenu("GUI.gbx_UbiWelcome");
			else
			    Controller.OpenMenu("GUI.gbx_UbiPatchScreen");

			return true;

		case 1:	// lan
			Controller.OpenMenu("GUI.gbx_BrowseMatchLanPC");
			return true;
	}

	return false;
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_UbiWelcome");
	C.PreloadMenu("GUI.gbx_UbiPatchScreen");
	C.PreloadMenu("GUI.gbx_BrowseMatchLanPC");
}

defaultproperties
{
	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton

	MyCaptions(0)="Play It on Ubi.com"
	MyCaptions(1)="Lan Play"

	ScreenTitle="MultiPlayer"
	ACaption=""
	bShowProfileLabels=false
}
