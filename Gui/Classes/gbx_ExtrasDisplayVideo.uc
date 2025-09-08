class gbx_ExtrasDisplayVideo extends gbx_ScreenABXY;

struct ExtraVideo_s
{
	var string	VideoName;
	var BOOL	IsCaptioned;
};

var ExtraVideo_s		Video;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

//
// RSC: load the video from a variable
//
function string LoadVideo( string keyString )
{
	local string s;
	if( keyString == "" )
		return "";

	s = Localize( "Videos", keyString, "Extras" );
	//s = GetConfigString( keyString, "Descriptions", "Extras" );
	if( s == "" ) {
		s = "<" @ keyString @ ">";
	}

	// look for a caption file if it exists

	return s;
}

//
// RSC: added to parse video entry in extras menu
//
function string ParseVideoEntry( string strIn )
{
	local string strOut;

	if( ParseCommand( strIn, "VID=" ) ) {
		strOut = LoadVideo( strIn );
		return strOut;
	}

	return strIn;	// just return the string we were given if the VID= keystring was not in it.
}

event HandleParameters( string Param1, string Param2 )
{
	local string s;

	Super.HandleParameters(Param1, Param2);

	GUILog( "-------------------------------------------------------------" );
	GUILog( "gbx_ExtrasDisplayVideo" );

	s = ParseVideoEntry( Param1 );
	if( s == "" ) {
		return;
	}

	Video.VideoName = s;

	GUILog( "-------------------------------------------------------------" );

	SetTimer(0.25, true);
}

function Timer()
{
        //DLEVY 1/9/04 --change so will check for PlayerController.bDisableSubtitles option
	local PlayerController PC;
	PC = PlayerOwner().Level.GetLocalPlayerController();
	Controller.StopMusic();
	if( PC.bDisableSubtitles && PlayerOwner().GetLanguage() ~= "int" )	// RSC: only allow disable of subtitles for english version
	{
		ConsoleCommand("PLAYMOVIE" @Video.VideoName @"0 1 0 0 0 640 480" );

		// note you can use the built-in HUD movie player to play a scaled movie using the command below
		// but movie must be power of two in size or it wont play
		//    PC.myHud.PlayMovieScaledDirect("E3BiADemo512.bik", 0, 0, 1, 1, false, false, false);

	}
	else
	{
		ConsoleCommand("PLAYMOVIECAPTIONED" @Video.VideoName @"0 1 0 0 0 640 480" );
	}	
	Controller.StartMusic();

	Controller.CloseMenu(false);
}

function bool ScreenOnDrawPre(Canvas C)
{
	return false;	// short-circuit abxy behavior
}

function bool ShouldShowControllerInfo(int index)
{
	return false;
}

defaultproperties
{
	Background=Texture'WhiteTexture'
	BackgroundColor=(R=0,G=0,B=0,A=255)
	BCaption=""
}
