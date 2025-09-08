class gbx_DlgLogoffToMenu extends gbx_DlgQuitToMenu;

function bool MyAnswer(string answer)
{
	if (answer == "YES")
	{
		Controller.PlayClickSound(EClickSound.CS_Click);

		if ( PlayerOwner().Level.NetMode == NM_DedicatedServer || 
			PlayerOwner().Level.NetMode == NM_ListenServer)
		{
			class'GameService.GameService'.static.UnRegisterServer();
			class'GameService.GameService'.static.SetIsServer(0);
		}
		else
		{
			class'GameService.GameService'.static.LeaveServer();
		}
        Disconnect(true);
		class'GameService.GameService'.static.LogOut();
		class'GameService.GameService'.static.DisableClientService();
		Controller.CloseAll(false);
	}

	return true;
}

defaultproperties
{
	QuestionType=SQT_YESNO
	PromptType=SPT_NONE

	StringPromptMPServer="Logging off Ubi.com now will end this session. Are you sure you want to leave?"
	StringPromptMPClient="You are about log off Ubi.com and leave the current game. Are you sure you want to leave?"
}
