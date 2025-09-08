class gbx_ExtrasDisplayPicture extends gbx_ScreenABXY;

// param1: asset list
// <picture name>&[audio name],<picture name 2>&[audio name 2],...

struct ExtraPicture_s
{
	var string		TextureName;
	var string		AudioClipName;
	var string		CaptionText;
	var string		CalloutText;
};

var int									CurrentImage;
var array<ExtraPicture_s>				MyPictures;

const IMAGE_TWEEN_TIME = 1.0;
var float								FadeTime;
var automated GUIImage					MyImageFront;
var automated GUIImage					MyImageBack;
//var automated GUILabel					lblCaption;
var automated GUIScrollText				lblCaption;
var automated GUIScrollTextBox			txtCaptionBox;
var int									ilblFadeMode;	// -1: out; 0: done; 1: in

// audio play management
var bool								bHasSoundClips;
var float								ClipFinishTime;
var int									iClipSoundId;

var localized string					strPlayAudio;
var localized string					strStopAudio;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnClose = ScreenOnClose;
	OnAButtonEvent = NextImage;
	OnYButtonEvent = PrevImage;
	OnXButtonEvent = AudioControl;

	MyImageFront.Image = Controller.GUITexturePool.AllocRenderMaterial();
	MyImageBack.Image = Controller.GUITexturePool.AllocRenderMaterial();

	txtCaptionBox.MyScrollText.SetStyle("MenuOptionLabel");
	//lblCaption.MyScrollText.SetStyle("MenuOptionLabel");

	// RSC: move the buttons down
	hbtnA.SetTop(0.84);
	hbtnB.SetTop(0.84);
	hbtnX.SetTop(0.84);
	hbtnY.SetTop(0.84);

	SetTimer(0.1, true);
}

function ScreenOnClose(optional Bool bCancelled)
{
	local int i;

	StopClip();

	Controller.GUITexturePool.FreeRenderMaterial(MyImageFront.Image);
	Controller.GUITexturePool.FreeRenderMaterial(MyImageBack.Image);
	for (i=0; i<MyPictures.Length; i++)
	{
		Controller.GUITexturePool.MarkAsUnneeded(MyPictures[i].TextureName);
	}

	// if we stopped the music, restart it
	Controller.StartMusic();
}

function ParseAssetEntry(string strIn)
{
	local string s, texName, soundName, captionText, calloutText;
	GUILog("-Parsing : " $s);

	s = ParseTokenDelimited(strIn, "?");
	while(s != "")
	{
		if (ParseCommand(s, "IMG="))
			texName = s;
		else if (ParseCommand(s, "SND="))
			soundName = s;
		else if (ParseCommand(s, "TEXT="))
			captionText = s;
		else if (ParseCommand(s, "CALL="))
			calloutText = s;
		else
			GUILog("--Unknown token parsing " $s);

		s = ParseTokenDelimited(strIn, "?");
	}

	if (texName != "")
	{
		AddPicture(texName, soundName, captionText, calloutText);
	}
	else
	{
		GUILog("--Found no TEXT= entry in string; skipping.");
	}
}

event HandleParameters(string Param1, string Param2)
{
	local string s;//, TextureName;

	Super.HandleParameters(Param1, Param2);

	if (Param1 == "")
	{
		GUILog("Warning: invalid parameters to gbx_ExtrasDisplayPicture");
		return;
	}

	GUILog("----------------------------------------------------");
	GUILog("gbx_ExtrasDisplayPicture parsing params");
    s = ParseTokenDelimited(Param1, ",");
    while( s != "" )
    {
		ParseAssetEntry(s);
		s = ParseTokenDelimited(Param1, ",");
	}

	GUILog("----------------------------------------------------");

	if (MyPictures.Length < 2)
	{
		SetupAButton();
		SetupYButton();
	}

	// if we have sound, stop the menu music!
	if (bHasSoundClips)
	{
		Controller.StopMusic();
	}

	SelectImage(0);
}

function bool ShouldShowControllerInfo(int index)
{
	return false;
}

function bool ScreenOnPreDraw(Canvas C)
{
	ImageTween();
	return Super.ScreenOnPreDraw(C);	// still do the other stuff
}

function bool ScreenOnDrawPre(Canvas C)
{
	return false;	// short-circuit abxy behavior
}

function string LoadCaption(string keyString, string defaultResult)
{
	local string s;
	if (keyString == "")
		return "";

	s = Localize( "Captions", keyString, "Extras" );
	if ((s == "") || (Left(s, 2) ~= "<?"))
		s = defaultResult;

	return s;
}

function int AddPicture(string TextureName, string AudioName, string captionText, string calloutText)
{
	local int i, j;
	local string s;
	local PlayerController PC;
	local string subtitleText;

	GUILog("---Adding : Picture=" $MakeQuotedString(TextureName) $", Audio=" $MakeQuotedString(AudioName) $", Caption=" $MakeQuotedString(captionText) $", Callout=" $MakeQuotedString(calloutText));

	if (Left(TextureName,1) == "#")
		ReplaceText(TextureName, "#", "t_extras.Extras.");

	i = MyPictures.Length;
	MyPictures.Length = i+1;
	MyPictures[i].TextureName = TextureName;
	MyPictures[i].CalloutText = "";
	MyPictures[i].CaptionText = LoadCaption( captionText, "<"$captionText$">" );
	MyPictures[i].AudioClipName = AudioName;

	if (AudioName != "")
	{
		// if subtitles are enabled, try to load the subtitle
		PC = PlayerOwner().Level.GetLocalPlayerController();
		if( !PC.bDisableSubtitles ) 
		{
			subtitleText = captionText $ "_capt";
			s = LoadCaption( subTitleText, "" );
			if (s != "")
			{
				MyPictures[i].CaptionText = s;
			}
		}

		bHasSoundClips = true;
	}

	if (calloutText != "")
	{
		MyPictures[i].CalloutText = LoadCaption( calloutText, "<"$calloutText$">" );

		for (j=1; j<5; j++)
		{
			s = LoadCaption(calloutText$j, "");
			if (s != "")
				MyPictures[i].CalloutText = MyPictures[i].CalloutText $ s;
			else
				break;
		}
	}
	
	return i;
}

function SelectImage(int index)
{
	// if we're still fading, put the current texture to the back image
	if (FadeTime != 0)
		Controller.GUITexturePool.GetTexture(MyImageBack.Image, MyPictures[CurrentImage].TextureName);

	StopClip();

	// put the new image in the front slot, start the tween timer
	Controller.GUITexturePool.GetTexture(MyImageFront.Image, MyPictures[index].TextureName);
	MyImageFront.ImageColor.A = 0;
	ilblFadeMode = -1;
	FadeTime = PlayerOwner().Level.UniversalTimeSeconds + IMAGE_TWEEN_TIME;
	txtCaptionBox.SetContent("");

	CurrentImage = index;
	SetupAudioControl(true);
}

// =======================================================================================================================================================
// Image control related
// =======================================================================================================================================================
function NextImage()
{
	local int i;

	Controller.PlayClickSound(EClickSound.CS_Click);

	i = CurrentImage+1;
	if( i >= MyPictures.Length )
		i = 0;

	if( txtCaptionBox.MyScrollBar.bVisible )
		txtCaptionBox.MyScrollBar.UpdateGripPosition( 0 );

	SelectImage(i);
}

function PrevImage()
{
	local int i;

	Controller.PlayClickSound(EClickSound.CS_Click);

	i = CurrentImage-1;
	if (i < 0)
		i = MyPictures.Length-1;

	SelectImage(i);
}

function ImageTween()
{
	local float timeNow, alpha;

	timeNow = PlayerOwner().Level.UniversalTimeSeconds;
	if (FadeTime != 0)
	{
		if (FadeTime < timeNow)
		{
			// done tweening, copy to the back
			Controller.GUITexturePool.GetTexture(MyImageBack.Image, MyPictures[CurrentImage].TextureName);
			MyImageBack.ImageColor.A = 255;
			MyImageFront.ImageColor.A = 255;
			//lblCaption.TextColor.A = 255;

			ilblFadeMode = 0;
			FadeTime = 0;

			StartClip(MyPictures[CurrentImage].AudioClipName);
		}
		else
		{
			alpha = Lerp( 1.0 - ((FadeTime - timeNow) / IMAGE_TWEEN_TIME), 0, 255);
			MyImageFront.ImageColor.A = alpha;

			if (ilblFadeMode < 0)
			{
				// fade out the old caption by the time the image fades half-way in
				if (alpha > 128)
				{
					txtCaptionBox.SetContent(MyPictures[CurrentImage].CalloutText);
					lblCaption.SetContent(MyPictures[CurrentImage].CaptionText);
					//lblCaption.SetCaption(MyPictures[CurrentImage].CaptionText);
					//lblCaption.TextColor.A = 0;
					ilblFadeMode = 1;
				}
				else
				{
					//lblCaption.TextColor.A = (127-alpha)*2;
				}
			}
			else if (ilblFadeMode > 0)
			{
				// fade in the new caption in the time the new image fades the rest of the way in
				//lblCaption.TextColor.A = (alpha-127)*2;
			}
		}
	}
}

// =======================================================================================================================================================
// Audio control related
// =======================================================================================================================================================
function AudioControl()
{
	Controller.PlayClickSound(EClickSound.CS_Click);

	if (iClipSoundID != default.iClipSoundID)
		StopClip();
	else
		StartClip(MyPictures[CurrentImage].AudioClipName);
}

function StopClip()
{
	if (iClipSoundId != default.iClipSoundID)
	{
		PlayerOwner().StopMusic(iClipSoundId, 0.5);
		iClipSoundId = default.iClipSoundID;

		SetupAudioControl();
	}

	ClipFinishTime = 0.0;
}

function StartClip(string clipName)
{
	local float duration;

	StopClip();

	if ( Len(clipName) > 0 )
	{
		iClipSoundId = PlayerOwner().PlayMusic(clipName, 0.0, duration, false);
	
		// add a small delay as any hitch in framerate can cause sounds to take a tad longer than they are supposed to
		ClipFinishTime = PlayerOwner().Level.UniversalTimeSeconds + PlayerOwner().GetMusicDuration(clipName, iClipSoundId) + 0.5;

		SetupAudioControl();
	}
}

function SetupAudioControl(optional bool bDisable)
{
	if (bDisable)
		SetupXButton();
	else if (iClipSoundID != default.iClipSoundID)
		SetupXButton(strStopAudio);
	else if (Len(MyPictures[CurrentImage].AudioClipName) > 0)
		SetupXButton(strPlayAudio);
	else
		SetupXButton();
}

function Timer()
{
	if (iClipSoundId != default.iClipSoundID)
	{
		if (PlayerOwner().Level.UniversalTimeSeconds > ClipFinishTime)
		{
			iClipSoundId = default.iClipSoundID;

			SetupAudioControl();

			ClipFinishTime = 0.0;
		}
	}
}

defaultproperties
{
	Background=Texture'WhiteTexture'
	BackgroundColor=(R=0,G=0,B=0,A=255)
	ACaption="View Next"
	YCaption="View Prev"
	strPlayAudio="Play Audio"
	strStopAudio="Stop Audio"

	
	Begin Object Class=GUIImage Name=cExtraImageFront
		ImageColor=(R=255,G=255,B=255,A=0)
		ImageStyle=ISTY_Scaled
		ImageAlign=IMGA_Center
		WinLeft=0.20
		WinTop=0.075
		WinHeight=0.59		// RSC: changed from 0.6
		WinWidth=0.59		// RSC: changed from 0.6
		RenderWeight=0.4
	End Object
	MyImageFront=cExtraImageFront

	Begin Object Class=GUIImage Name=cExtraImageBack
		ImageColor=(R=255,G=255,B=255,A=0)
		ImageStyle=ISTY_Scaled
		ImageAlign=IMGA_Center
		WinLeft=0.20
		WinTop=0.075
		WinHeight=0.59		// RSC: changed from 0.6
		WinWidth=0.59		// RSC: changed from 0.6
		RenderWeight=0.35
	End Object
	MyImageBack=cExtraImageBack

	Begin Object Class=GUIScrollTextBox Name=ctxtCaptionBox
		WinLeft=0.52
		WinTop=0.075
		WinHeight=0.59		// RSC: changed from 0.6
		WinWidth=0.33
		RenderWeight=0.45
		InitialDelay=0.0
		CharDelay=0
		EOLDelay=0.075
		bNoTeletype=true
		bNoTeletypeCursor=true
		bNeverFocus=false
		bAcceptsInput=true
		bTabStop=true
	End Object
	txtCaptionBox=ctxtCaptionBox

	Begin Object Class=GUIScrollText Name=clblCaption
		StyleName="MenuOptionLabel"
		TextAlign=TXTA_Left
		WinLeft=0.1
		WinTop=0.67			// RSC: changed from 0.68
		WinHeight=0.175		// RSC: changed from 0.13
		WinWidth=0.9
		RenderWeight=0.40
		InitialDelay=0.0
		CharDelay=0.035
		EOLDelay=0.5
		RepeatDelay=8.0
		bNoTeletype=false
		bAcceptsInput=false
		bTabStop=false
		bNoTeletypeCursor=true
		bNeverFocus=true
		bRepeat=true
	End Object
	lblCaption=clblCaption

	//Begin Object Class=GUILabel Name=clblCaption
	//	StyleName="MenuOptionLabel"
	//	DrawMenuState=1
	//	bUseTextColorForStyle=true
	//	TextColor=(R=221,G=211,B=193,A=255)
	//	TextAlign=TXTA_Center
	//	TextAlignV=TXTA_Center
	//	bAcceptsInput=false
	//	bMultiline=true
	//	bTabStop=false
	//	bClientBounded=false
	//	WinLeft=0.05
	//	WinTop=0.67			// RSC: changed from 0.68
	//	WinHeight=0.175		// RSC: changed from 0.13
	//	WinWidth=0.9
	//End Object
	//lblCaption=clblCaption

	CurrentImage=-1
	ilblFadeMode=0
//	iClipSoundID=-1
	iClipSoundID=0
}
