// ====================================================================
//  Class:  GUI.GUIFont
// 
//  GUIFont is used to give a single pipeline for handling fonts at
//	multiple resolutions while at the same time supporting resolution
//	independant fonts (for browsers, etc). 
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIFont extends GUI
	Native;

var(Menu) string		KeyName;
var(Menu) bool			bFixedSize;		// If true, only FontArray[0] is used
var(Menu) localized array<String>	FontArrayNames;	// Holds all of the names of the fonts 		
var(Menu) array<Font>	FontArrayFonts;	// Holds all of the fonts
var(Menu) float			ScaleX, ScaleY;

var(Menu) localized String			FontBlurName;	// A font that may be used as a glow/shadow for this font
var(Menu) Font						FontBlur;

var(Menu) float						ShadowOfsX, ShadowOfsY;	// offset to use if drawing the blur as a shadow


native event Font GetFont(int XRes);			// Returns the font for the current resolution
native event Font GetBlurFont(int XRes);		// Returns the blur font for the current resolution

// Dynamically load font.
static function Font LoadFontStatic(int i)
{
	if( i>=default.FontArrayFonts.Length || default.FontArrayFonts[i] == None )
	{
		default.FontArrayFonts[i] = Font(DynamicLoadObject(default.FontArrayNames[i], class'Font'));
		if( default.FontArrayFonts[i] == None )
			Log("Warning: "$default.Class$" Couldn't dynamically load font "$default.FontArrayNames[i]);
	}

	return default.FontArrayFonts[i];
}

function Font LoadFont(int i)
{
	if( i>=FontArrayFonts.Length || FontArrayFonts[i] == None )
	{
		FontArrayFonts[i] = Font(DynamicLoadObject(FontArrayNames[i], class'Font'));
		if( FontArrayFonts[i] == None )
			Log("Warning: "$Self$" Couldn't dynamically load font "$FontArrayNames[i]);
	}
	return FontArrayFonts[i];
}

defaultproperties
{
	ScaleX=1.0
	ScaleY=1.0

	FontBlurName=""
	ShadowOfsX=0.0
	ShadowOfsY=0.0
}
