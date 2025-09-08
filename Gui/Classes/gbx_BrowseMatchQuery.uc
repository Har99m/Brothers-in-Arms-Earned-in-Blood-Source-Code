class gbx_BrowseMatchQuery extends ClientBeaconReceiver
	notplaceable;

var bool			bBroadcastDisabled;

delegate OnListChanged();

function Destroyed()
{
	Super.Destroyed();
	
	OnListChanged = None;
}

function Timer()
{
	if (bBroadcastDisabled)
		return;

	Super.Timer();

	if (bListIsDirty)
	{
		OnListChanged();
	}

	bListIsDirty = false;
}

function EnableBroadcast(bool bEnable)
{
	bBroadcastDisabled = !bEnable;
	log("gbx_BrowseMatchQuery: bBroadcastDisabled=" $bBroadcastDisabled, 'guilog');
}

function int GetUsedBeaconCount()
{
	local int x;
	local int usedCount;
	
	usedCount = 0;
	for (x = 0;x < GetBeaconCount();x++)
	{
		if (GetBeaconText(x) == "")
		{
			break;
		}
		
		usedCount++;
	}
    
    return usedCount;
}

function IpAddr GetBeaconAddr(int index)
{
	return Beacons[index].Addr;
}

defaultproperties
{
}
