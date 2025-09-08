

class GUISpinListControl extends GUIMultiComponent
	Native;

cpptext
{
		void PreDraw(UCanvas* Canvas);
}

var Automated GUILabel				MyLabel;
var Automated GUIHorzScrollButton	MyLeftButton;
var Automated GUIHorzScrollButton	MyRightButton;


var array<GUIListElem>				Elements;
var			int						nCurrentIndex;
var(Menu)	bool					bWrap;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	OnKeyEvent=InternalOnKeyEvent;
	OnXControllerEvent=InternalOnXControllerEvent;

	MyRightButton.OnClick = RightClick;
	MyRightButton.FocusInstead = MyLabel;
	MyLeftButton.OnClick = LeftClick;
	MyLeftButton.FocusInstead = MyLabel;

	MyLabel.bDrawToFit = true;

//    SetHint(Hint);
	SetIndex(-1);
}

// =======================================================================================================================================================
// List entry management
// =======================================================================================================================================================
function Add(string NewItem, optional Object obj, optional string Str)
{
	Elements.Length = Elements.Length+1;
	
	Elements[Elements.Length-1].Item=NewItem;
	Elements[Elements.Length-1].ExtraData=obj;
	Elements[Elements.Length-1].ExtraStrData=Str;

	if (Elements.Length == 1)
		SetIndex(0);
	else
		OnChange(self);
}

function Replace(int Index, string NewItem, optional Object obj, optional string Str)
{
	if ( (Index<0) || (Index>=Elements.Length) )
		Add(NewItem,Obj,Str);
	else
	{
		Elements[Index].Item = NewItem;
		Elements[Index].ExtraData = obj;
		Elements[Index].ExtraStrData = Str;
	}
}		

function Insert(int Index, string NewItem, optional Object obj, optional string Str)
{
	if ( (Index<0) || (Index>=Elements.Length) )
		Add(NewItem,Obj,Str);
	else
	{
		Elements.Insert(index,1);
		Elements[Index].Item=NewItem;
		Elements[Index].ExtraData=obj;
		Elements[Index].ExtraStrData=Str;

		OnChange(self);
	}
}	

function AddFromList(out array<string> newItems)
{
	local int i;

	for (i=0; i<newItems.Length; i++)
	{
		Add(newItems[i]);
	}
}

function AddFromLists(out array<string> newItems, out array<string> newStrs)
{
	local int i;
	local string newStr;

	for (i=0; i<newItems.Length; i++)
	{
		if (i < newStrs.Length)
			newStr = newStrs[i];
		else
			newStr = "";

		Add(newItems[i],, newStr);
	}
}

function Remove(int i, optional int Count)
{
	if (Count==0) Count=1;
	Elements.Remove(i, Count);
	SetIndex(0);
} 

function RemoveItem(string Item)
{
	local int i;

	// Work through array. If we find it, remove it (will reduce Elements.Length).
	// If we don't, move on to next one.
	i=0;
	while(i<Elements.Length)
	{
		if(Item ~= Elements[i].Item)
			Elements.Remove(i, 1);
		else
			i++;
	}

	SetIndex(0);
}

function Clear()
{
	Remove(0,Elements.Length);
}	

event Swap(int IndexA, int IndexB)
{
	local GUI.GUIListElem elem;

	if ( (IndexA<0) || (IndexA>=Elements.Length) || (IndexB<0) || (IndexB>=Elements.Length) )
		return;

	elem = Elements[IndexA];
	Elements[IndexA] = Elements[IndexB];
	Elements[IndexB] = elem;
	OnChange(self);
}
	
function int Find(string strFind, optional bool bInExtra)
{
	local int i, result;

	result = -1;
	if (bInExtra)
	{
		for (i=0; i<Elements.Length; i++)
		{
			if (Elements[i].ExtraStrData ~= strFind)
			{
				result = i;
				break;
			}
		}
	}
	else
	{
		for (i=0; i<Elements.Length; i++)
		{
			if (Elements[i].Item ~= strFind)
			{
				result = i;
				break;
			}
		}
	}

	return result;
}

// =======================================================================================================================================================
// Data/value access
// =======================================================================================================================================================
function int ItemCount()
{
	return Elements.Length;
}

function SetIndex(int newIndex)
{
	if (Elements.Length > 0)
	{
		nCurrentIndex = Clamp(newIndex, 0, Elements.Length-1);
		MyLabel.Caption = Elements[nCurrentIndex].Item;
	}
	else
	{
		nCurrentIndex = -1;
		MyLabel.Caption = "";
	}

	OnChange(self);
}

function int GetIndex()
{
	return nCurrentIndex;
}

function string Get()
{
	return GetAt(nCurrentIndex);
}

function string GetAt(int index)
{
	if ( (index<0) || (index>=Elements.Length) )
		return "";
	else
		return Elements[nCurrentIndex].Item;
}

function object GetObject()
{
	if ( (nCurrentIndex<0) || (nCurrentIndex>=Elements.Length) )
		return none;
	else
		return Elements[nCurrentIndex].ExtraData;
}	

function string GetExtra()
{
	if ( (nCurrentIndex<0) || (nCurrentIndex>=Elements.Length) )
		return "";
	else
		return Elements[nCurrentIndex].ExtraStrData;
}

function string GetExtraAtIndex(int index)
{
	if ( (index<0) || (index>=Elements.Length) )
		return "";
	else
		return Elements[index].ExtraStrData;
}

// =======================================================================================================================================================
// Input handling
// =======================================================================================================================================================
function SpinNext()
{
	local int index, max;

	index = nCurrentIndex;
	max = Elements.Length;

	index++;
	if (index >= max)
	{
		if (bWrap)
			index = 0;
		else
			index = max - 1;
	}

	Controller.PlayClickSound(EClickSound.CS_Change);
	SetIndex(index);
}

function SpinPrev()
{
	local int index;

	index = nCurrentIndex;

	index--;
	if (index < 0)
	{
		if (bWrap)
			index = Elements.Length - 1;
		else
			index = 0;
	}

	Controller.PlayClickSound(EClickSound.CS_Change);
	SetIndex(index);
}

function bool LeftClick(GUIComponent Sender)
{
	SpinPrev();
	return true;
}

function bool RightClick(GUIComponent Sender)
{
	SpinNext();
	return true;
}

function bool InternalOnKeyEvent(out byte Key, out byte State, float delta)
{
	if (Elements.Length ==0) return false;

	if ( (Key==0x25 || Key==0x64) && (State==1) )	// Left Arrow
	{
		SpinPrev();
		return true;
	}
	else if ( (Key==0x27 || Key==0x66) && (State==1) ) // Right Arrow
	{
		SpinNext();
		return true;
	}
	else if ( (Key==0x24 || Key==0x67) && (State==1) ) // Home
	{
		Controller.PlayClickSound(EClickSound.CS_Change);
		SetIndex(0);
		return true;
	}
	
	if ( (Key==0x23 || Key==0x61) && (State==1) ) // End
	{
		SetIndex(Elements.Length - 1);
		return true;
	}

	if ( (key==0xEC) && (State==3) )	// Wheel Up
	{
		SpinNext();
		return true;
	}

	if ( (key==0xED) && (State==3) )	// Wheel Down
	{
		SpinPrev();
		return true;
	}

	return false;
}

function bool InternalOnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (Elements.Length ==0) return false;

	if (iCode==XC_Left || iCode==XC_PadLeft)
    {
    	SpinPrev();
        return true;
    }
    else if (iCode==XC_Right || iCode==XC_PadRight)
    {
    	SpinNext();
        return true;
    }
    else if (iCode==XC_Black)
    {
		Controller.PlayClickSound(EClickSound.CS_Change);
		SetIndex(0);
        return true;
    }
    else if (iCode==XC_White)
    {
		Controller.PlayClickSound(EClickSound.CS_Change);
		SetIndex(Elements.Length - 1);
        return true;
    }

	return false;
}

function SetHint(string NewHint)
{
	local int i;
	Super.SetHint(NewHint);

    for (i=0;i<Controls.Length;i++)
    	Controls[i].SetHint(NewHint);
}

defaultproperties
{
	StyleName="SquareBar"

	Begin Object Class=GUILabel Name=cMySpinLabel
		TextAlign=TXTA_Center
		bTransparent=false
		StyleName="MenuOptionLabel"
		Caption=""
		bAcceptsInput=true
		bTabStop=true
	End Object
	Begin Object Class=GUIHorzScrollButton Name=cMyRight
		LeftButton=false
	End Object
	Begin Object Class=GUIHorzScrollButton Name=cMyLeft
		LeftButton=true
	End Object

	MyLabel=cMySpinLabel
	MyRightButton=cMyRight
	MyLeftButton=cMyLeft

	bAcceptsInput=true;
	WinHeight=0.06
	PropagateVisibility=true

	nCurrentIndex=-1
	bWrap=true
}