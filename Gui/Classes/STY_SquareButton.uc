// ====================================================================
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
//
//	Edit boxes...base class for all other boxes / buttons
// ====================================================================

class STY_SquareButton extends GUIStyles;

defaultproperties
{
	KeyName="SquareButton"
	ImageIcons(0)=(Icon=Material't_interface_mb.hud.interface_comp',U=284,V=128,UL=128,VL=128,DrawColor=(R=13,G=5,B=8,A=220),ScaleX=1.0,ScaleY=1.0,PivotU=32.0,PivotV=32.0)
	ImageIcons(1)=(Icon=Material't_interface_mb.hud.interface_comp',U=284,V=128,UL=128,VL=128,DrawColor=(R=13,G=5,B=8,A=220),ScaleX=1.0,ScaleY=1.0,PivotU=32.0,PivotV=32.0)
	ImageIcons(2)=(Icon=Material't_interface_mb.hud.interface_comp',U=284,V=128,UL=128,VL=128,DrawColor=(R=13,G=5,B=8,A=220),ScaleX=1.0,ScaleY=1.0,PivotU=32.0,PivotV=32.0)
	ImageIcons(3)=(Icon=Material't_interface_mb.hud.interface_comp',U=284,V=128,UL=128,VL=128,DrawColor=(R=13,G=5,B=8,A=220),ScaleX=1.0,ScaleY=1.0,PivotU=32.0,PivotV=32.0)
	ImageIcons(4)=(Icon=Material't_interface_mb.hud.interface_comp',U=284,V=128,UL=128,VL=128,DrawColor=(R=13,G=5,B=8,A=220),ScaleX=1.0,ScaleY=1.0,PivotU=32.0,PivotV=32.0)
	ImgStyle(0)=ISTY_TileTiled
	ImgStyle(1)=ISTY_TileTiled
	ImgStyle(2)=ISTY_TileTiled
	ImgStyle(3)=ISTY_TileTiled
	ImgStyle(4)=ISTY_TileTiled

	FontNames(0)="gbx_CaptionFont"
	FontNames(1)="gbx_CaptionFont"
	FontNames(2)="gbx_CaptionFont"
	FontNames(3)="gbx_CaptionFont"
	FontNames(4)="gbx_CaptionFont"

	FontShadowColor=(R=13,G=5,B=8,A=255)
	FontShadowRStyle=MSTY_Normal

	FontGlowRStyles(2)=MSTY_Additive
	FontGlowColors(2)=(R=255,G=255,B=255,A=90)
}
