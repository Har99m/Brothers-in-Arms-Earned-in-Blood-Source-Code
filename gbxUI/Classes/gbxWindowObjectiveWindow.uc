class gbxWindowObjectiveWindow extends UWindowDialogClientWindow;



var gbxWindowListBox			ObjectiveListControl;
var gbxWindowWrappedTextArea	ObjectiveDescControl;
var int							m_nSelectedIdx;
var	Color						m_CompleteColor;
var	Color						m_FailedColor;

function Created()
{
	ObjectiveListControl = gbxWindowListBox(CreateWindow(class'gbxWindowListBox', 0, 0, WinWidth / 2, WinHeight));
	if (ObjectiveDescControl != None)
	{
		ObjectiveDescControl.Clear();
		ObjectiveDescControl = gbxWindowWrappedTextArea(CreateControl(class'gbxWindowWrappedTextArea', WinWidth / 2, 0, WinWidth / 2, WinHeight));
		ObjectiveDescControl.SetFont(F_Normal);
	}
	if (Root != None)
		Cursor = Root.NormalCursor;
}

function ShowWindow()
{
	local ObjectiveList			anObjectiveList;
	local bool					bSetFirst;
	local gbxWindowListBoxItem	aSelected;
	local int					i;
	local PlayerController		anOwner;

	Super.ShowWindow();

	bSetFirst = false;
	anOwner = GetPlayerOwner();

	if (anOwner == None)
		return;

	ObjectiveListControl.ClearList();
	ForEach anOwner.DynamicActors(class'ObjectiveList', anObjectiveList)
	{
		for( i = 0; i < anObjectiveList.Objectives.Length; i++ )
		{
			if (anObjectiveList.Objectives[ i ] != None)
			{
				if (anObjectiveList.Objectives[ i ].m_eComplete != OI_Inactive)
				{
					if (anObjectiveList.Objectives[ i ].m_eComplete == OI_Complete)
					{
						if (anObjectiveList.Objectives[i].m_fPrimary)
							aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( ""$i+1$": Primary - "$anObjectiveList.Objectives[ i ].m_szShortDesc$" (Completed)" ));
						else
							aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( ""$i+1$": Secondary - "$anObjectiveList.Objectives[ i ].m_szShortDesc$" (Completed)" ));
						aSelected.ItemColor = m_CompleteColor;
					}
					else if (anObjectiveList.Objectives[ i ].m_eComplete == OI_Failed)
					{
						if (anObjectiveList.Objectives[i].m_fPrimary)
							aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( ""$i+1$": Primary - "$anObjectiveList.Objectives[ i ].m_szShortDesc$" (Failed)" ));
						else
							aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( ""$i+1$": Secondary - "$anObjectiveList.Objectives[ i ].m_szShortDesc$" (Failed)" ));
						aSelected.ItemColor = m_FailedColor;
					}
					else
						if (anObjectiveList.Objectives[i].m_fPrimary)
							aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( ""$i+1$": Primary - "$anObjectiveList.Objectives[ i ].m_szShortDesc ));
						else
							aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( ""$i+1$": Secondary - "$anObjectiveList.Objectives[ i ].m_szShortDesc ));
					aSelected.HelpText = anObjectiveList.Objectives[ i ].m_szLongDesc;
					aSelected.ItemAlign = TA_Left;
					if (!bSetFirst)
					{
						ObjectiveDescControl.AddText( aSelected.HelpText );
						ObjectiveListControl.SetSelectedItem( aSelected );
						m_nSelectedIdx = i;
						bSetFirst = true;
					}
				}
				else
				{
					aSelected = gbxWindowListBoxItem(ObjectiveListControl.AddItem( ""$i+1$": Objective Unknown" ));
					aSelected.HelpText = "Objective not assigned yet";
					aSelected.ItemAlign = TA_Left;
				}
			}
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
	m_nSelectedIdx++;
	if (m_nSelectedIdx >= nCount)
		m_nSelectedIdx = 0;
	aSelected = ObjectiveListControl.GetItemAtIdx( m_nSelectedIdx );
	ObjectiveListControl.SetSelectedItem( aSelected );
	ObjectiveDescControl.Clear();
	ObjectiveDescControl.AddText( aSelected.HelpText );
}

function PrevListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = ObjectiveListControl.Count();

//	aSelected = ObjectiveListControl.GetItemAtIdx( m_nSelectedIdx );
//	ObjectiveListControl.SetSelectedItem( aSelected );
	m_nSelectedIdx--;
	if (m_nSelectedIdx < 0)
		m_nSelectedIdx = nCount - 1;
	aSelected = ObjectiveListControl.GetItemAtIdx( m_nSelectedIdx );
	ObjectiveListControl.SetSelectedItem( aSelected );
	ObjectiveDescControl.Clear();
	ObjectiveDescControl.AddText( aSelected.HelpText );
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

	if ((ObjectiveListControl != None) && (ObjectiveDescControl != None))
	{
		ObjectiveListControl.SetSize( WinWidth / 2, WinHeight );
		ObjectiveDescControl.WinLeft = WinWidth / 2;
		ObjectiveDescControl.SetSize( WinWidth / 2, WinHeight );
	}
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
defaultproperties
{
	m_CompleteColor=(R=64,G=255,B=64,A=255)
	m_FailedColor=(R=255,G=64,B=64,A=255)
}
