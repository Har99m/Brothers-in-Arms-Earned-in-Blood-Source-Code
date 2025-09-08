class STY_MainButton extends GUIStyles;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

defaultproperties
{
	KeyName="MainButton"

	FontNames(0)="gbx_MainButtonFont"
	FontNames(1)="gbx_MainButtonFont"
	FontNames(2)="gbx_MainButtonFont"
	FontNames(3)="gbx_MainButtonFont"
	FontNames(4)="gbx_MainButtonFont"

	BorderOffsets(0)=0
	BorderOffsets(1)=0
	BorderOffsets(2)=0
	BorderOffsets(3)=0

	FontShadowColor=(R=13,G=5,B=8,A=255)
	FontShadowRStyle=MSTY_Normal

	FontGlowRStyles(2)=MSTY_Additive
	FontGlowColors(2)=(R=255,G=255,B=255,A=90)
}
