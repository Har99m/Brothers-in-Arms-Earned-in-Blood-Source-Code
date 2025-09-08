class gbx_DlgLoadingProfiles extends gbx_ScreenExtendedWork;

// param1 : ["prompt string"] ["Screen Title"] [PromptWhenDone]
// param2 : [continue menu class]


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	DoWork = OnWork;
}

function bool OnWork()
{
	PlayerOwner().Level.SaveGameGetManifest();
	return true;
}

defaultproperties
{
	StringAutoTextPrompt="Retrieving profile list..."
	bPromptWhenDone=false
	MinDisplayTime=0
}
