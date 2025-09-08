class gbx_DlgQuitGame extends gbx_ScreenQuestion;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;
}

function bool MyAnswer(string answer)
{
	local PlayerController PC;
	
	if (answer == "YES")
	{
		if (Controller.bIsDemoVersion)
		{
			PC = PlayerOwner();
			
			if (PC.Level.GetLevelFileName() == "D08_1030_CLOSEQUARTERS")   
            {   
                    ConsoleCommand("DEMO_LEVEL_QUIT_CQ");   
            }   
            else if (PC.Level.GetLevelFileName() == "D15_1130_BOOKENDS")   
            {   
                    ConsoleCommand("DEMO_LEVEL_QUIT_INTRO");   
            }   
				
			PlayerOwner().Level.bMergeGamepadInput = true;	// hack to get bug 14904

			Controller.CloseAll(false);

			// for the demo, kick off the outro script which displays the upsell then quits the game.
			PC.TriggerEvent( 'outroscript', PC.Pawn, PC.Pawn );
			PC.MyHUD.bHideHUD = true;
		}
		else
		{
	        ConsoleCommand("quit");
			Controller.CloseAll(false);
		}
	}

	return true;
}

defaultproperties
{
	QuestionType=SQT_YESNO
	PromptType=SPT_None
	StringAutoTextPrompt="Are you sure you want to quit <TITLENAME>?"
}
