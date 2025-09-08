class gbx_BrowserMultiColumnListBase extends GUIMultiColumnList;

var()	array<gbx_ScreenABXY.ServerInfo>	ServerList;
var		GUIStyles							SelStyle;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	OnDrawItem	= DrawMatchItem;

	Super.Initcomponent(MyController, MyOwner);
	SelStyle = Controller.GetStyle("SquareBar");
}

function AddServer(out gbx_ScreenABXY.ServerInfo server)
{
	local int j;

	j = ServerList.Length;
    ServerList.Length = j+1;

	ServerList[j] = server;

	AddedItem();
	if (ServerList.Length == 1)
		SetIndex(0);
}

function UpdateServer(out gbx_ScreenABXY.ServerInfo server)
{
	local int i;

	for (i=0; i<ServerList.Length; i++)
	{
		if (ServerList[i].ContextID == server.ContextID)
		{
			ServerList[i] = server;
			return;
		}
	}

	AddServer(server);
}

function Clear()
{
	ServerList.Length = 0;
	ItemCount = 0;
	Super.Clear();
}

function DrawMatchItem(Canvas Canvas, int i, float X, float Y, float W, float H, bool bSelected);
function EnableQualityColumn(bool bEnable);


defaultproperties
{
	StyleName="MenuOptionLabel"
}