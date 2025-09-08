
class gbx_DemoSellSheet extends gbx_ScreenABXY;

#exec OBJ LOAD FILE=..\texture\t_sell_sheet.utx

// TODO PARIS REMOVEME
var() Automated GUILabel		lblMissionFailed;

var() Automated GUIImage		picBack;
var() Automated GUIImage		picLogo;
var() Automated GUIImage		picGBXLogo;
var() Automated GUIImage		picUBILogo;
var() Automated GUIImage		picShot;
var() Automated GUIImage		picShotBack;

var float						NextTime;
var float						FadeTime;
var int							CurrentImage;
const IMAGE_VIEW_TIME = 3.0;
const IMAGE_FADE_TIME = 1.0;

var array<Material> 			Images;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	InitExecution();

	SetupBButton();
	SetupAButton();

	OnAButtonEvent = OnReplay;
	OnBButtonEvent = OnQuit;

	NextTime = 0;
	CurrentImage = -1;

//	SetTimer(0.1, true);
//	Timer();
}

function OnReplay()
{
	ConsoleCommand("open " $PlayerOwner().GetURLMap());
	Controller.CloseAll(false);
}

function OnQuit()
{
	ConsoleCommand("open D0_0130_EAGLES_KIOSK");
	Controller.CloseAll(false);
}

function bool ScreenOnDrawPre(Canvas C)
{
	return false;
}

function bool ScreenOnPreDraw(Canvas C)
{
	local float timeNow;

	timeNow = PlayerOwner().Level.UniversalTimeSeconds;
	if (NextTime < timeNow)
	{
		ChooseNextImage();
		NextTime = timeNow + IMAGE_VIEW_TIME;
		FadeTime = timeNow + IMAGE_FADE_TIME;
	}
	else if (FadeTime < timeNow)
	{
		if (picShotBack.Image != picShot.Image)
		{
			picShot.ImageColor.A = 255;
			picShotBack.Image = picShot.Image;
		}
	}
	else
	{
		picShot.ImageColor.A = Lerp( 1.0 - ((FadeTime - timeNow) / IMAGE_FADE_TIME), 0, 255);
	}

	return false;	// still do the other stuff
}

function ChooseNextImage()
{
	CurrentImage++;
	if (CurrentImage >= Images.Length)
	{
		CurrentImage = 0;

		// enable exit buttons
		SetupBButton(StringQuit);
		SetupAButton("Replay");
	}

	picShot.Image = Images[CurrentImage];
	picShot.ImageColor.A = 0;
}

/*
function Timer()
{
	local float timeNow;

	timeNow = PlayerOwner().Level.UniversalTimeSeconds;
	if (NextTime < timeNow)
	{
		ChooseNextImage();
		NextTime = timeNow + IMAGE_VIEW_TIME;
	}
	else if ((NextTime - (IMAGE_VIEW_TIME - IMAGE_FADE_TIME)) < timeNow)
	{
		if (picShotBack.Image != picShot.Image)
		{
			picShot.ImageColor.A = 255;
			picShotBack.Image = picShot.Image;
		}
	}
	else
	{
		picShot.ImageColor.A = Lerp( (timeNow - NextTime - IMAGE_FADE_TIME) / (IMAGE_VIEW_TIME - IMAGE_FADE_TIME), 0, 255);
	}
}
*/

defaultproperties
{
	Begin Object Class=GUIImage Name=cpicBack
		Image=Texture't_sell_sheet.sell_background'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=1.0
		WinHeight=1.0
		WinLeft=0.0
		WinTop=0.0
		X1=0
		Y1=0
		X2=512
		Y2=381
	End Object
	picBack=cpicBack

	Begin Object Class=GUIImage Name=cpicBIALogo
		Image=Texture't_sell_sheet.sell_BiAlogo'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=0.5
		WinHeight=0.1
		WinLeft=0.25
		WinTop=0.1
		X1=0
		Y1=1
		X2=256
		Y2=32
		RenderWeight=0.4
	End Object
	picLogo=cpicBIALogo

	Begin Object Class=GUIImage Name=cpicGBXLogo
		Image=Texture't_sell_sheet.sell_gbxlogo'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=0.15
		WinHeight=0.18
		WinLeft=0.28
		WinTop=0.75
		X1=0
		Y1=0
		X2=127
		Y2=127
		RenderWeight=0.4
	End Object
	picGBXLogo=cpicGBXLogo

	Begin Object Class=GUIImage Name=cpicUBILogo
		Image=Texture't_sell_sheet.sell_UBIlogo'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=0.15
		WinHeight=0.18
		WinLeft=0.1
		WinTop=0.74
		X1=1
		Y1=1
		X2=127
		Y2=127
		RenderWeight=0.4
	End Object
	picUBILogo=cpicUBILogo

	Begin Object Class=GUIImage Name=cpicShot
		ImageColor=(R=255,G=255,B=255,A=0)
		ImageStyle=ISTY_Scaled
		WinWidth=0.45
		WinHeight=0.45
		WinLeft=0.275
		WinTop=0.23
		X1=0
		Y1=0
		X2=255
		Y2=205
		RenderWeight=0.4
	End Object
	picShot=cpicShot

	Begin Object Class=GUIImage Name=cpicShotBack
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=0.45
		WinHeight=0.45
		WinLeft=0.275
		WinTop=0.23
		X1=0
		Y1=0
		X2=255
		Y2=205
		RenderWeight=0.35
	End Object
	picShotBack=cpicShotBack


	Begin Object Class=GUILabel Name=cMissionFailed
		Caption="Buys teh BiA"
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.30000
		WinLeft=0.100000
		WinTop=0.500000
	End Object
//	lblMissionFailed=cMissionFailed

	Images(0)=Texture't_sell_sheet.sell_squad'
	Images(1)=Texture't_sell_sheet.sell_story'
	Images(2)=Texture't_sell_sheet.sell_events'
	Images(3)=Texture't_sell_sheet.sell_sound'
	Images(4)=Texture't_sell_sheet.sell_weapons'
}
