class STY_MenuOptionLabel extends GUIStyles;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

defaultproperties
{
	KeyName="MenuOptionLabel"

	FontNames(0)="SmallFont"
	FontNames(1)="SmallFont"
	FontNames(2)="SmallFont"
	FontNames(3)="SmallFont"
	FontNames(4)="SmallFont"

	BorderOffsets(0)=2
	BorderOffsets(1)=2
	BorderOffsets(2)=2
	BorderOffsets(3)=2

	FontShadowColor=(R=13,G=5,B=8,A=255)
	FontShadowRStyle=MSTY_Normal

	FontGlowRStyles(2)=MSTY_Additive
	FontGlowColors(2)=(R=255,G=255,B=255,A=90)
}
