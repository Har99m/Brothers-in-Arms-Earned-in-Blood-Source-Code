//=============================================================================
// Canvas: A drawing canvas.
// This is a built-in Unreal class and it shouldn't be modified.
//
// Notes.
//   To determine size of a drawable object, set Style to STY_None,
//   remember CurX, draw the thing, then inspect CurX and CurYL.
//=============================================================================
class Canvas extends Object
	native
	noexport;


struct native CanvasIcon
{
	var Material					Icon;
	var int							U,V,UL,VL;
	var Color						DrawColor;
	var float						ScaleX, ScaleY;
	var float						PivotU, PivotV;
};


// Modifiable properties.
var font    Font;            // Font for DrawText.
var float   SpaceX, SpaceY;  // Spacing for after Draw*.
var float   OrgX, OrgY;      // Origin for drawing.
var float   ClipX, ClipY;    // Bottom right clipping region.
var float   CurX, CurY;      // Current position for drawing.
var float   Z;               // Z location. 1=no screenflash, 2=yes screenflash.
var byte    Style;           // Drawing style STY_None means don't draw.
var float   CurYL;           // Largest Y size since DrawText.
var color   DrawColor;       // Color for drawing.
var bool    bCenter;         // Whether to center the text.
var bool    bNoSmooth;       // Don't bilinear filter.
var const int SizeX, SizeY;  // Zero-based actual dimensions.
var const int SafeOffX, SafeOffY;
var const int SafeSizeX, SafeSizeY;

// Stock fonts.
var font TinyFont, SmallFont, MedFont;
var string TinyFontName, SmallFontName, MedFontName;

// Internal.
var const viewport Viewport; // Viewport that owns the canvas.
var const byte     LastStyle;
var const int	   LastMaterial;
var const int      MyFinalBlend;
var const int      nViewportIdx;
var const int      pCanvasUtil;

// native functions.
native(464) final function StrLen( coerce string String, out float XL, out float YL, optional float ScaleX, optional float ScaleY ); // Wrapped!
native(465) final function DrawText( coerce string Text, optional bool CR, optional float ScaleX, optional float ScaleY, optional bool bCheckHotKey );
native(466) final function DrawTile( material Mat, float XL, float YL, float U, float V, float UL, float VL );

// GBX:naj - added 8/26/03 - Allows caller to draw a HUD bitmap positioned over a worldspace location.
native final function DrawTile3D(
	material Mat,
	vector worldSpaceLocation,
	float XL, float YL,
	float U, float V,
	float UL, float VL,
	optional float TexCenterU, optional float TexCenterV );
// GBX:naj - end added 8/26/03

native(467) final function DrawActor( Actor A, optional float DisplayFOV );
native(468) final function DrawTileClipped( Material Mat, float XL, float YL, float U, float V, float UL, float VL );
native(469) final function DrawTextClipped( coerce string Text, optional bool bCheckHotKey, optional float ScaleX, optional float ScaleY );
native(470) final function TextSize( coerce string String, out float XL, out float YL ); // Clipped!
native(480) final function DrawPortal( int X, int Y, int Width, int Height, actor CamActor, vector CamLocation, rotator CamRotation, optional int FOV, optional bool ClearZ );

native final function WrapStringToArray(string Text, out array<string> OutArray, float dx, string EOL);

// jmw - These are two helper functions.  The use the whole texture only.  If you need better support, use DrawTile
native final function DrawTileStretched(material Mat, float XL, float YL);
native final function DrawTileJustified(material Mat, byte Justification, float XL, float YL);
native final function DrawTileScaled(material Mat, float XScale, float YScale);
native final function DrawTextJustified(coerce string String, byte Justification, float x1, float y1, float x2, float y2, optional float ScaleX, optional float ScaleY);
// gbx:pad: Added this for rotating hud art.
native final function DrawTileRotated( material Mat , float XL, float YL, float U, float V, float UL, float VL, float XC, float YC, Rotator R );
native final function DrawTextRotated(  coerce string Text, float XL, float YL, float XC, float YC, Rotator R );

native final function DrawTileStretchedClip(material Mat, float XL, float YL, float U, float V, float UL, float VL);
native final function DrawTileTiledClip(material Mat, float XL, float YL, float U, float V, float UL, float VL, optional float BU, optional float BV, optional float sX, optional float sY, optional bool bHollow);
native final function vector ScreenProject( vector worldSpaceLocation );	// gbx:cek : Factored out screen projection code from DrawTile3D

// draw text bounded within the rect (x1,y1), (x2, y2)
// 0 for x2 or y2 means unbounded on that axis
// justify codes: 0 = left, 1 = center, 2 = right
native final function DrawTextBounded(coerce string String, byte JustX, byte JustY, out float x1, out float y1, out float x2, out float y2, optional float ScaleX, optional float ScaleY, optional bool bTestOnly);

native final function SetDrawColor(byte R, byte G, byte B, optional byte A);
native final function SetPos( float X, float Y );

// LCD Functions
native final function DrawLCDIcon(int ScreenNumber, texture Texture, int ScreenX, int ScreenY);
native final function DrawLCDNumber(int ScreenNumber, int Number, int ScreenX, int ScreenY);
native final function DrawLCDText(int ScreenNumber, coerce string Text, int ScreenX, int ScreenY);
native final function SetLCDFontSize(int FontSize);
native final function ResetLCDFontSize();

// UnrealScript functions.
event Reset()
{
	Font        = Default.Font;
	SpaceX      = Default.SpaceX;
	SpaceY      = Default.SpaceY;
	OrgX        = Default.OrgX;
	OrgY        = Default.OrgY;
	CurX        = Default.CurX;
	CurY        = Default.CurY;
	Style       = Default.Style;
	DrawColor   = Default.DrawColor;
	CurYL       = Default.CurYL;
	bCenter     = false;
	bNoSmooth   = false;
	Z           = 1.0;
}
final function SetOrigin( float X, float Y )
{
	OrgX = X;
	OrgY = Y;
}
final function SetClip( float X, float Y )
{
	ClipX = X;
	ClipY = Y;
}
final function DrawPattern( material Tex, float XL, float YL, float Scale )
{
	DrawTile( Tex, XL, YL, (CurX-OrgX)*Scale, (CurY-OrgY)*Scale, XL*Scale, YL*Scale );
}
final function DrawIcon( texture Tex, float Scale )
{
	if ( Tex != None )
		DrawTile( Tex, Tex.USize*Scale, Tex.VSize*Scale, 0, 0, Tex.USize, Tex.VSize );
}
final function DrawRect( texture Tex, float RectX, float RectY )
{
	DrawTile( Tex, RectX, RectY, 0, 0, Tex.USize, Tex.VSize );
}

static final function Color MakeColor(byte R, byte G, byte B, optional byte A)
{
	local Color C;

	C.R = R;
	C.G = G;
	C.B = B;
	if ( A == 0 )
		A = 255;
	C.A = A;
	return C;
}

// Draw a vertical line
final function DrawVertical(float X, float height)
{
    SetPos( X, CurY);
    DrawRect(Texture'engine.WhiteSquareTexture', 2, height);
}

// Draw a horizontal line
final function DrawHorizontal(float Y, float width)
{
    SetPos(CurX, Y);
    DrawRect(Texture'engine.WhiteSquareTexture', width, 2);
}

// Draw Line is special as it saves it's original position

final function DrawLine(int direction, float size)
{
    local float X, Y;

    // Save current position
    X = CurX;
    Y = CurY;

    switch (direction)
    {
      case 0:
		  SetPos(X, Y - size);
		  DrawRect(Texture'engine.WhiteSquareTexture', 2, size);
		  break;

      case 1:
		  DrawRect(Texture'engine.WhiteSquareTexture', 2, size);
		  break;

      case 2:
		  SetPos(X - size, Y);
		  DrawRect(Texture'engine.WhiteSquareTexture', size, 2);
		  break;

	  case 3:
		  DrawRect(Texture'engine.WhiteSquareTexture', size, 2);
		  break;
    }
    // Restore position
    SetPos(X, Y);
}

final simulated function DrawBracket(float width, float height, float bracket_size)
{
    local float X, Y;
    X = CurX;
    Y = CurY;

	Width  = max(width,5);
	Height = max(height,5);

    DrawLine(3, bracket_size);
    DrawLine(1, bracket_size);
    SetPos(X + width, Y);
    DrawLine(2, bracket_size);
    DrawLine(1, bracket_size);
    SetPos(X + width, Y + height);
    DrawLine(0, bracket_size);
    DrawLine(2, bracket_size);
    SetPos(X, Y + height);
    DrawLine(3, bracket_size);
    DrawLine( 0, bracket_size);

    SetPos(X, Y);
}

final simulated function DrawBox(canvas canvas, float width, float height)
{
	local float X, Y;
	X = canvas.CurX;
	Y = canvas.CurY;
	canvas.DrawRect(Texture'engine.WhiteSquareTexture', 2, height);
	canvas.DrawRect(Texture'engine.WhiteSquareTexture', width, 2);
	canvas.SetPos(X + width, Y);
	canvas.DrawRect(Texture'engine.WhiteSquareTexture', 2, height);
	canvas.SetPos(X, Y + height);
	canvas.DrawRect(Texture'engine.WhiteSquareTexture', width+1, 2);
	canvas.SetPos(X, Y);
}

final simulated function DrawCanvasIcon( out float Xc, out float Yc, float ScaleX, float ScaleY, out CanvasIcon IconFront, optional rotator rotation )
{
	local float W, H;
	if (IconFront.Icon != None)
	{
		W = IconFront.UL * IconFront.ScaleX * ScaleX;
		H = IconFront.VL * IconFront.ScaleY * ScaleY;

		Xc -= (W * IconFront.PivotU);
		Yc -= (H * IconFront.PivotV);

		SetPos(Xc, Yc);
		DrawColor = IconFront.DrawColor;
		if( rotation.Yaw != 0 || rotation.Pitch != 0 || rotation.Roll != 0 )
		{
			DrawTileRotated(IconFront.Icon, W, H, IconFront.U, IconFront.V, IconFront.UL, IconFront.VL,
				Xc + (W * IconFront.PivotU),
				Yc + (H * IconFront.PivotV),
				rotation);
		}
		else
		{
			DrawTile(IconFront.Icon, W, H,
						IconFront.U, IconFront.V, IconFront.UL, IconFront.VL );
		}

		Xc += 0.5*W;
		Yc += 0.5*H;
	}
}

final simulated function DrawCanvasIconComposite( float Xc, float Yc, float ScaleX, float ScaleY, out CanvasIcon IconFront, out CanvasIcon IconBack, optional rotator iconRotation, optional rotator backRotation )
{
	DrawCanvasIcon(Xc, Yc, ScaleX, ScaleY, IconBack,iconRotation);
	DrawCanvasIcon(Xc, Yc, ScaleX, ScaleY, IconFront,backRotation);
}

final simulated static function CanvasIconSize(out Canvas.CanvasIcon icon, out float XL, out float YL, float ScaleX, float ScaleY)
{
	XL = icon.UL * icon.ScaleX * ScaleX;
	YL = icon.VL * icon.ScaleY * ScaleY;
}


final simulated static function CanvasIconSetColor( out CanvasIcon icon, byte R, byte G, byte B, byte A)
{
	icon.DrawColor.R = R;
	icon.DrawColor.G = G;
	icon.DrawColor.B = B;
	icon.DrawColor.A = A;
}


defaultproperties
{
     Style=1
	 Z=1
     DrawColor=(R=127,G=127,B=127,A=255)
	 TinyFontName="Engine.MonoFont"
     SmallFontName="Engine.MonoFont"
     MedFontName="Engine.MonoFont"
	 Font=Font'Engine.DefaultFont'
}
