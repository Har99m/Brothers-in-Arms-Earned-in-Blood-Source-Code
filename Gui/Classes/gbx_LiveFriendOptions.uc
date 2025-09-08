
class gbx_LiveFriendOptions extends gbx_LiveGamerOptions;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function InitCustomOptions()
{
	local bool bCanCancelInvite;

	Super.InitCustomOptions();

    if( CurrentGamer.bIsFriend != 0 )
	{
		// already friends...
		// remove
		MyComponents[EOptionButton.OB_FRIEND_REMOVE].Show();

		bCanCancelInvite = (CurrentGamer.bSentInvite != 0) && ( CurrentGamer.bInviteAccepted == 0 ) && ( CurrentGamer.bInviteRejected == 0 );

		// send invitaion
        if( (CurrentGamer.bInvitable != 0) && !bCanCancelInvite)
			MyComponents[EOptionButton.OB_INVITATION_SEND].Show();

		// sent invitation
		// cancel
        if( bCanCancelInvite )
        {
			MyComponents[EOptionButton.OB_INVITATION_CANCEL].Show();
        }

        if( CurrentGamer.bReceivedInvite != 0 )
        {
			// received invitaion
			// accept, decline
			MyComponents[EOptionButton.OB_INVITATION_ACCEPT].Show();
			MyComponents[EOptionButton.OB_INVITATION_DECLINE].Show();

			if (CurrentGamer.bReceivedInviteHasVoiceAttachment != 0)
			{
				MyComponents[EOptionButton.OB_PLAY_VOICE_ATTACHMENT].Show();
			}
        }
        else if( (CurrentGamer.bOnline != 0) && (CurrentGamer.bJoinable != 0) )
        {
			// didn't receive an invite but they're joinable
			// join game
			MyComponents[EOptionButton.OB_FRIEND_JOIN_GAME].Show();
        }
	}
	else
	{
		if ( (CurrentGamer.bSentRequest != 0) && (CurrentGamer.bReceivedRequest != 0))
		{
			GUILog("Yikes, non-friend in friends list!");
			MyComponents[EOptionButton.OB_FRIEND_REMOVE].Show();
			MyComponents[EOptionButton.OB_FRIEND_REQUEST_SEND].Hide();
		}
	}
}


defaultproperties
{
	ScreenTitle="Friend Options"
}
