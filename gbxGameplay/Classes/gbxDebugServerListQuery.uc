class gbxDebugServerListQuery extends ClientBeaconReceiver
	notplaceable;



var gbxDebugServerListBox ServerList;
var gbxDebugServerListCW ServerListCW;
var bool bInitialResponse;
var int server_count;

// Initialize.
function PreBeginPlay()
{
	//LinkMode = MODE_Text;
	//ReceiveMode = RMODE_Event;

	bInitialResponse = true;
	server_count = 0;
	
	SetTimer(5.0, false);
}

function BeginPlay()
{	
	Super.BeginPlay();
	
	BroadcastQuery();
}

// Received a response
event ReceivedText( IpAddr Addr, string Text )
{    
	local gbxDebugServerEntry L;
	local int usedCount;
	
	log(self $ " gbxDebugServerListQuery::ReceivedText(): Addr = " $ IpAddrToString(Addr) $ ", text = " $ text);
	
	Super.ReceivedText(Addr, Text);
	
	usedCount = GetUsedBeaconCount();
	
	if (usedCount > server_count)
	{
		if (bInitialResponse)
		{
			ServerList.VertSB.Scroll(-200);
			ServerList.ClearList();
		}

		L = gbxDebugServerEntry(ServerList.Items.Append(class'gbxDebugServerEntry'));
		L.BeaconIndex = usedCount - 1;
		L.DisplayName = GetBeaconText(usedCount - 1);
		
		log(self $ " gbxDebugServerListQuery::ReceivedText(): Adding index = " $ L.BeaconIndex $ ", text = " $ L.DisplayName);

		if (bInitialResponse)
		{
			ServerList.SetSelectedItem( L );
			ServerListCW.m_nSelectedIdx = 0;
			bInitialResponse = false;
		}

		server_count++;
	}
}

function Timer()
{
	local gbxDebugServerEntry L;

	if (server_count == 0)
	{
		ServerList.VertSB.Scroll(-200);
		ServerList.ClearList();

		L = gbxDebugServerEntry(ServerList.Items.Append(class'gbxDebugServerEntry'));
		L.BeaconIndex = -1;
		L.DisplayName = "No Listen Servers Found";
	}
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