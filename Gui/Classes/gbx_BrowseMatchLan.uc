
class gbx_BrowseMatchLan extends gbx_BrowseMatchBase
	abstract;

var gbx_BrowseMatchQuery		ServerListQuery;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnYButtonEvent = OnYButton;

	ServerListQuery = PlayerOwner().Spawn(class'gbx_BrowseMatchQuery');
	ServerListQuery.OnListChanged = ListChanged;

	ListChanged();
}

event Free()
{
	if (ServerListQuery != None)
	{
		ServerListQuery.Destroy();
		ServerListQuery = None;
	}

	Super.Free();
}

event Opened(GUIComponent Sender)
{
	Super.Opened(Sender);

	ServerListQuery.EnableBroadcast(true);
}

event OpenedChild(GUIPage child)
{
	Super.OpenedChild(child);

	ServerListQuery.EnableBroadcast(false);
}

function AddServerForBeacon(int index, string text)
{
	local ServerInfo server;

	ParseToken(text);	// ###
	server.HostName = ParseToken(text);
	server.GameType = ParseToken(text);
	server.MapFilename = ParseToken(text);
	server.NumPlayers = int(ParseToken(text));
	server.MaxPlayers = int(ParseToken(text));
	server.IsPasswordProtected = false;
	server.ContextID = index;

	if (!ShouldFilterServer(server))
	{
		server.MapName = class'Gameplay.gbxMPMissionList'.Static.FindMissionName(server.MapFilename);
		BrowserList.AddServer( server );
	}
}

function ListChanged()
{
	local int i, c, newIndex;
	local InternetLink.IpAddr CurrentAddr;

	GUILog("gbx_BrowseMatchLan::ListChanged");

	// get the current list selection
	newIndex = 0;
	if (BrowserList.Index != -1)
	{
		CurrentAddr = ServerListQuery.GetBeaconAddr(BrowserList.ServerList[BrowserList.Index].ContextID);
	}

	// rebuild the list
	Clear();

	c = ServerListQuery.GetUsedBeaconCount();
	for (i=0; i<c; i++)
	{
		AddServerForBeacon(i, ServerListQuery.GetBeaconText(i));
		if (CurrentAddr == ServerListQuery.GetBeaconAddr(i))
			newIndex = i;
	}

	// select the old selection
	if (BrowserList.SetIndex(newIndex) == -1)
		BrowserList.SetIndex(0);

	if (BrowserList.ItemCount > 0)
		SetupAButton(stringJoin);
	else
		SetupAButton();
}

function OnYButton();

function OnJoinGame(ServerInfo server);


defaultproperties
{
	YCaption="Create"
}
