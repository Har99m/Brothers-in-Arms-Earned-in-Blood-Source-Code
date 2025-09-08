class gbxWindowInventoryWindow extends UWindowDialogClientWindow;



var gbxWindowListBox			ObjectiveListControl;
var gbxWindowWrappedTextArea	ObjectiveDescControl;
var int							m_nSelectedIdx;

function Created()
{
	ObjectiveListControl = gbxWindowListBox(CreateWindow(class'gbxWindowListBox', 0, 0, WinWidth / 2, WinHeight));
	ObjectiveDescControl = gbxWindowWrappedTextArea(CreateControl(class'gbxWindowWrappedTextArea', WinWidth / 2, 0, WinWidth / 2, WinHeight));
	ObjectiveDescControl.SetFont(F_Normal);
	Cursor = Root.NormalCursor;
}

function ShowWindow()
{
	local bool					bSetFirst;
	local gbxWindowListBoxItem	aSelected;
	local int					i, j;
	local PlayerController		anOwner;
	local Inventory				Inv;
	local PickupUsableTrophy	aTrophy;

	Super.ShowWindow();

	bSetFirst = false;
	anOwner = GetPlayerOwner();

	if (anOwner == None)
		return;

	ObjectiveListControl.ClearList();

	aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( "Primary Weapons" ));
	aSelected.HelpText = "";
	aSelected.ItemAlign = TA_Left;

	i = 1;
	for( Inv=anOwner.Pawn.Inventory; Inv!=None; Inv=Inv.Inventory )
	{
		if (Inv.ItemName != "")
		{
			aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( "     "$Inv.ItemName ));
			aSelected.HelpText = Inv.ItemDesc;
			aSelected.ItemAlign = TA_Left;
			if (!bSetFirst)
			{
				ObjectiveDescControl.AddText( aSelected.HelpText );
				ObjectiveListControl.SetSelectedItem( aSelected );
				m_nSelectedIdx = i;
				bSetFirst = true;
			}
		}
		i++;
	}

	ObjectiveListControl.AddItem( "" );
	aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( "Secondary Items" ));
	aSelected.HelpText = "";
	aSelected.ItemAlign = TA_Left;

	if (Infantry(anOwner.Pawn) != None)
	{
		i = 0;
		j = 0;

		for( i = 0; i < (Infantry(anOwner.Pawn).MAX_SECONDARY_BUCKETS - 1); i++ )
		{
			for( Inv=Infantry(anOwner.Pawn).SecondaryInventory[i]; Inv!=None; Inv=Inv.Inventory )
			{
				if (Inv.ItemName != "")
				{
					aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( "     "$Inv.ItemName ));
					aSelected.HelpText = Inv.ItemDesc;
					aSelected.ItemAlign = TA_Left;
					if (!bSetFirst)
					{
						ObjectiveDescControl.AddText( aSelected.HelpText );
						ObjectiveListControl.SetSelectedItem( aSelected );
						m_nSelectedIdx = j;
						bSetFirst = true;
					}
					j++;
				}
			}
		}
	}

	ObjectiveListControl.AddItem( "" );
	aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( "Trophies" ));
	aSelected.HelpText = "";
	aSelected.ItemAlign = TA_Left;

	ForEach anOwner.DynamicActors(class'PickupUsableTrophy', aTrophy)
	{
		if (aTrophy.m_szTrophyName != "")
		{
			aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( "     "$aTrophy.m_szTrophyName ));
			aSelected.HelpText = aTrophy.m_szTrophyDesc;
			aSelected.ItemAlign = TA_Left;
			if (!bSetFirst)
			{
				ObjectiveDescControl.AddText( aSelected.HelpText );
				ObjectiveListControl.SetSelectedItem( aSelected );
				m_nSelectedIdx = j;
				bSetFirst = true;
			}
			j++;
		}
	}

	for( Inv=Infantry(anOwner.Pawn).SecondaryInventory[Infantry(anOwner.Pawn).MAX_SECONDARY_BUCKETS - 1]; Inv!=None; Inv=Inv.Inventory )
	{
		if (Inv.ItemName != "")
		{
			aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( "     "$Inv.ItemName ));
			aSelected.HelpText = Inv.ItemDesc;
			aSelected.ItemAlign = TA_Left;
			if (!bSetFirst)
			{
				ObjectiveDescControl.AddText( aSelected.HelpText );
				ObjectiveListControl.SetSelectedItem( aSelected );
				m_nSelectedIdx = j;
				bSetFirst = true;
			}
			j++;
		}
	}
}

function NextListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = ObjectiveListControl.Count();

//	aSelected = ObjectiveListControl.GetItemAtIdx( m_nSelectedIdx );
//	ObjectiveListControl.SetSelectedItem( aSelected );
	do
	{
		m_nSelectedIdx++;
		if (m_nSelectedIdx >= nCount)
			m_nSelectedIdx = 0;
		aSelected = ObjectiveListControl.GetItemAtIdx( m_nSelectedIdx );
		ObjectiveListControl.SetSelectedItem( aSelected );
		ObjectiveDescControl.Clear();
		ObjectiveDescControl.AddText( aSelected.HelpText );
	} until (aSelected.HelpText != "");
}

function PrevListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = ObjectiveListControl.Count();

//	aSelected = ObjectiveListControl.GetItemAtIdx( m_nSelectedIdx );
//	ObjectiveListControl.SetSelectedItem( aSelected );
	do
	{
		m_nSelectedIdx--;
		if (m_nSelectedIdx < 0)
			m_nSelectedIdx = nCount - 1;
		aSelected = ObjectiveListControl.GetItemAtIdx( m_nSelectedIdx );
		ObjectiveListControl.SetSelectedItem( aSelected );
		ObjectiveDescControl.Clear();
		ObjectiveDescControl.AddText( aSelected.HelpText );
	} until (aSelected.HelpText != "");
}

function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
{
	if (Action == IST_Press)
	{
		switch (Key)
		{
			case IK_Joy10:		// Down
			case IK_Down:
				NextListItem();
				break;
			case IK_Joy9:		// Up
			case IK_Up:
				PrevListItem();
				break;
			case IK_Joy11:		// Left
			case IK_Left:
				break;
			case IK_Joy12:		// Right
			case IK_Right:
				break;
		}
	}
	if (Action == IST_Axis)
	{
	}

	return Super.KeyEvent(Key,Action,Delta);
}

function Resized()
{
	Super.Resized();

	ObjectiveListControl.SetSize( WinWidth / 2, WinHeight );
	ObjectiveDescControl.WinLeft = WinWidth / 2;
	ObjectiveDescControl.SetSize( WinWidth / 2, WinHeight );
}
/*
function ResolutionChanged(float W, float H)
{
	Super.ResolutionChanged( W, H );
	SetDimensions();
}

function SetDimensions()
{
	ObjectiveListControl.SetSize( WinWidth / 2, WinHeight );
	ObjectiveDescControl.WinLeft = WinWidth / 2;
	ObjectiveDescControl.SetSize( WinWidth / 2, WinHeight );
}
*/
