class FontInfo extends Object
	native;



// simple default font, so various stuff doesn't crash

#exec new TrueTypeFontFactory PACKAGE="Engine" Name=MonoFont        FontName="Courier New Bold"   USize=1024 Height=8         AntiAlias=0 CharactersPerPage=256 Wildcard="FontChars_EN_US.txt" Path="."
#exec new TrueTypeFontFactory PACKAGE="Engine" Name=ConsoleFont     FontName="Courier New Bold"   USize=1024 Height=10        AntiAlias=0 CharactersPerPage=256 Wildcard="FontChars_EN_US.txt" Path="."
#exec new TrueTypeFontFactory PACKAGE="Engine" Name=DefaultFont     FontName="Franklin Gothic Medium"   USize=1024 Height=14   AntiAlias=0 CharactersPerPage=256 Wildcard="FontChars_EN_US.txt" Path="."
//#exec new TrueTypeFontFactory PACKAGE="Engine" Name=WargameFont     FontName="Typical Writer"   USize=1024 Height=16 	AntiAlias=1 CharactersPerPage=256 Wildcard="FontChars_EN_US.txt" Path="."
//#exec new TrueTypeFontFactory PACKAGE="Engine" Name=WargameFont2     FontName="Franklin Gothic Medium"   USize=1024 Height=16 Style=700  AntiAlias=1 CharactersPerPage=256 Wildcard="FontChars_EN_US.txt" Path="."
//#exec new TrueTypeFontFactory PACKAGE="Engine" Name=WargameFontNumbers     FontName="Distress"   USize=128 Height=18  AntiAlias=1 CharactersPerPage=256 Wildcard="FontChars_Num.txt" Path="."

//#exec new TrueTypeFontFactory PACKAGE="Engine" Name=TahomaNormal		FontName="Tahoma" USize=1024 Height=8             AntiAlias=0 CharactersPerPage=256 Wildcard="FontChars_EN_US.txt" Path="."
//#exec new TrueTypeFontFactory PACKAGE="Engine" Name=TahomaNormalBold	FontName="Tahoma" USize=1024 Height=8 Style=700   AntiAlias=0 CharactersPerPage=256 Wildcard="FontChars_EN_US.txt" Path="."

defaultproperties
{
}

