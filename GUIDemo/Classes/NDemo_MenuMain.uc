class NDemo_MenuMain extends gbx_MenuLayoutScreen
	Config;

var config string				DemoMapName;
var localized string			StringPromptExit;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

 	OnCanClose = MM_CanClose;
	OnOpen = MM_OnOpen;

	class'gbx_ProfileManager'.Static.SetupCameraView(self);
}

function bool MM_CanClose(optional Bool bCancelled)
{
	return false;
}

function MM_OnOpen()
{
	Controller.BindPlayerToController(0, -1);
	Controller.BindPlayerToController(1, -1);
}

function bool FinishDemoExit(string answer)
{
	if (answer ~= "YES")
	{
		ConsoleCommand("XLIVE EXIT_DEMO");
		return false;
	}

	return true;
}

function PromptDemoExit()
{
	local gbx_ScreenQuestion dlg;
	dlg = LaunchQuestionDialog(Controller, StringPromptExit, "YESNO NONE");
	dlg.OnAnswer = FinishDemoExit;
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Play Demo
			Controller.BindPlayerToController(0, Controller.ControllerId);
			Controller.ApplyControllersToViewports();
			LoadSPMap(DemoMapName, EDifficulty.DIFF_Easy );
			return true;

		case 1:	// View Tutorial
			ConsoleCommand("PLAYMOVIE ..\\media\\d_Training.bik 0 1 0 0 0 640 480");
			return true;

		case 2:	// Options
			return Controller.OpenMenu("GUIDemo.NDemo_Options" ); break;

		case 3:	// Multiplayer
			return Controller.OpenMenu("GUIDemo.NDemo_ScreenFeatureMP" ); break;

		case 4:	// Extras
			return Controller.OpenMenu("GUIDemo.NDemo_ScreenFeatureExtras" ); break;

		case 5:	// Exit
			PromptDemoExit();
			return true;
	}

	return false;
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return false;
}

defaultproperties
{
	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton
	MyComponents(4)=cBlockMenuButton
	MyComponents(5)=cBlockMenuButton

	MyCaptions(0)="Play Single Player Demo"
	MyCaptions(1)="View Tutorial"
	MyCaptions(2)="Options"
	MyCaptions(3)="Multiplayer"
	MyCaptions(4)="Extras"
	MyCaptions(5)="Exit Demo"

	bAllowedAsLast=true

	ACaption="Continue"
	BCaption=""
	DemoMapName="D0_0130_EAGLES_DEMO"
	StringPromptExit="You are about to exit the Brothers in Arms Demo.  Are you sure you want to quit?"
}
