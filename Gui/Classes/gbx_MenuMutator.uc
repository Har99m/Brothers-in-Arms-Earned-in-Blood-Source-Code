//
// gbx_MenuMutator - allow users to select mutators for bia
//
class gbx_MenuMutator extends gbx_ScreenABXY;

var Automated GUIListBox      lb_Avail, lb_Active;
var automated GUILabel          AvailTitle, ActiveTitle, DescTitle;
var automated GUIScrollTextBox			DescBox;

var int CurrentAvailIndex;
var int CurrentActiveIndex;

var localized string AvailTextLabel, ActiveTextLabel, DescTextTitle, AddTextButton, RemoveTextButton, BackTextButton, TitleScreenText; 
// jer 
var bool						bAvailFocus;
var bool						bActiveFocus;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    super.InitComponent( MyController, MyOwner );
    
    OnXButtonEvent = OnAdd;
    OnYButtonEvent = OnRemove;
	OnBButtonEvent = OnBack;


	SetCaption(TitleScreenText);
	SetupBButton(BackTextButton);
	SetupXButton(AddTextButton);
	SetupYButton(RemoveTextButton);

	lb_Avail.List.OnDrawItem	= DrawListItemAvail;
	lb_Avail.List.SelectedImage = None;
	AvailTitle.SetCaption(AvailTextLabel);

	lb_Active.List.OnDrawItem	= DrawListItemActive;
	lb_Active.List.SelectedImage = None;
	ActiveTitle.SetCaption(ActiveTextLabel);

	DescBox.MyScrollText.SetStyle("TextLabel");
	DescBox.SetContent("");
	DescTitle.SetCaption(DescTextTitle);

	BuildList();
}

function SetDescBox()
{
	local string s;
	
	if( bAvailFocus )
		s = class'Gameplay.gbxMutatorList'.static.GetMutatorDescription(CurrentAvailIndex);
	else
		s = class'Gameplay.gbxMutatorList'.static.GetMutatorDescription(CurrentActiveIndex);
	if(Len(s) >= 411) // rss: limit to 411 characters at one time!
	{
		s = Left( s , 411 );
		s = s$ "...";
	}
	DescBox.SetContent(s);
}

function SetButtons()
{
	if( lb_Avail.List.Elements.Length != 0 )
	{
		if( bAvailFocus )
		{
			SetupXButton(AddTextButton);
			SetupYButton("");
		}
		else
			SetupXButton("");
	}
	if( lb_Active.List.Elements.Length != 0 )
	{
		if( bActiveFocus )
		{
			SetupXButton("");
			SetupYButton(RemoveTextButton);
		}
		else
			SetupYButton("");
	}
}

function OnAdd()
{
    if( class'Gameplay.gbxMutatorList'.static.IsIndexValid(CurrentAvailIndex) )
    {
        if( !class'Gameplay.gbxMutatorList'.static.GetIsActive(CurrentAvailIndex) )
            class'Gameplay.gbxMutatorList'.static.Activate(CurrentAvailIndex);
    }

    BuildList();

    if( lb_Avail.List.Elements.Length == 0 )
    {
		bActiveFocus = true;
		bAvailFocus = false;
	}
}

function OnRemove()
{
    if( class'Gameplay.gbxMutatorList'.static.IsIndexValid(CurrentActiveIndex) )
    {
        if( class'Gameplay.gbxMutatorList'.static.GetIsActive(CurrentActiveIndex) )
            class'Gameplay.gbxMutatorList'.static.Deactivate(CurrentActiveIndex);
    }

    BuildList();

    if( lb_Active.List.Elements.Length == 0 )
    {
		bAvailFocus = true;
		bActiveFocus = false;
	}
}

function BuildList()
{
   local int i;

   class'Gameplay.gbxMutatorList'.static.GetMutatorList();
   lb_Avail.List.Clear();
   lb_Active.List.Clear();

   for( i=0; i < (class'Gameplay.gbxMutatorList'.static.GetMutatorListSize()); i++)
   {
       if( !class'Gameplay.gbxMutatorList'.static.GetIsActive(i) )
           lb_Avail.List.Add(class'Gameplay.gbxMutatorList'.static.GetMutatorFriendlyName(i),,class'Gameplay.gbxMutatorList'.static.GetMutatorName(i));
       else
           lb_Active.List.Add(class'Gameplay.gbxMutatorList'.static.GetMutatorFriendlyName(i),,class'Gameplay.gbxMutatorList'.static.GetMutatorName(i));
   }
}



function OnBack()
{
   BaseOnBButton();
}

function DrawListItemAvail(Canvas C, int Item, float X, float Y, float W, float H, bool bSelected)
{
	local eMenuState drawState;

	if(lb_Avail.bHasFocus)
	{
		bAvailFocus = true;
		bActiveFocus = false;
	}

	if (Item == -1)
		return;

	if( bSelected && bAvailFocus && !lb_Active.bHasFocus)
		drawState = MSAT_Focused;
	else
		drawState = MSAT_Blurry;

	lb_Avail.List.Style.DrawText( C, drawState, X, Y, W, H, TXTA_Center, lb_Avail.List.GetItemAtIndex(Item) );

	if (bSelected && bAvailFocus && !lb_Active.bHasFocus)
	{
		W += X;
		X = 0;
		CurrentAvailIndex = class'Gameplay.gbxMutatorList'.static.GetIndexByName( lb_Avail.List.GetItemAtIndex(Item) );
		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, Y+H, W);
	}

	SetDescBox();
	SetButtons();
}

function DrawListItemActive(Canvas C, int Item, float X, float Y, float W, float H, bool bSelected)
{
	local eMenuState drawState;

	if(lb_Active.bHasFocus)
	{
		bActiveFocus = true;
		bAvailFocus = false;
	}

	if (Item == -1)
		return;

	if( bSelected && bActiveFocus && !lb_Avail.bHasFocus )
		drawState = MSAT_Focused;
	else
		drawState = MSAT_Blurry;

	lb_Active.List.Style.DrawText( C, drawState, X, Y, W, H, TXTA_Center, lb_Active.List.GetItemAtIndex(Item) );

	if (bSelected && bActiveFocus && !lb_Avail.bHasFocus )
	{
		W += X;
		CurrentActiveIndex = class'Gameplay.gbxMutatorList'.static.GetIndexByName( lb_Active.List.GetItemAtIndex(Item) );
		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, Y+H, W);
	}

	SetDescBox();
	SetButtons();
}


defaultproperties
{
    ScreenTitle=""
    
   	Begin Object Class=GUIListBox Name=IAMutatorAvailList
		WinWidth=0.378955
		WinHeight=0.3
		WinLeft=0.026108
		WinTop=0.20  // 0.18
		bVisibleWhenEmpty=true
		Hint="These are the available mutators."
		TabOrder=0
		StyleName="NoBackground"
	End Object
	lb_Avail = IAMutatorAvailList;

	Begin Object Class=GUIListBox Name=IAMutatorActiveList
		WinWidth=0.378955
		WinLeft=0.584376
		WinHeight=0.3
		WinTop=0.20
		bVisibleWhenEmpty=true
		Hint="These are the current selected mutators."
		TabOrder=5
		StyleName="NoBackground"
	End Object
	lb_Active = IAMutatorActiveList
	// 0.584376

	Begin Object Class=GUILabel Name=cLblAvail
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Left
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.500000
		WinHeight=0.05000
		WinLeft=0.026108
		WinTop=0.15  // .95
		TextColor=(R=120,G=120,B=120,A=120)
	End Object
	AvailTitle = cLblAvail

	Begin Object Class=GUILabel Name=cLblActive
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Left
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.500000
		WinHeight=0.05000
		WinLeft=0.584376
		WinTop=0.15
		TextColor=(R=120,G=120,B=120,A=120)
	End Object
	ActiveTitle = cLblActive

	Begin Object Class=GUILabel Name=cLblDesc
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Left
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.500000
		WinHeight=0.05000
		WinLeft=0.026108
		WinTop=0.54  // .95
		TextColor=(R=120,G=120,B=120,A=120)
	End Object
	DescTitle = cLblDesc
	
	Begin Object Class=GUIScrollTextBox Name=stbDesc
		StyleName="NoBackground"
		RenderWeight=0.45
		InitialDelay=0.0
		CharDelay=0.075
		EOLDelay=0.075
		bNoTeletype=true
		bNoTeletypeCursor=true
		bVisibleWhenEmpty=true
		bTabStop=false
		WinWidth=0.94
		WinHeight=0.20000
		WinLeft=0.026108
		WinTop=0.59  // .95
	End Object
	DescBox = stbDesc
	
	
	ACaption="";
	BCaption="";

    XCaption="";
	YCaption="";

	// rss: for loc
    TitleScreenText = "Mutators";
    AvailTextLabel = "Available Mutators";
    ActiveTextLabel = "Active Mutators";
    AddTextButton = "Add";
    RemoveTextButton = "Remove";
    BackTextButton = "Back";
    DescTextTitle = "Mutator Description";

    bShowProfileLabels=false

}
