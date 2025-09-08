class STY_HelpButton extends GUIStyles;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

defaultproperties
{
	KeyName="HelpButton"

	FontNames(0)="gbx_HelpButtonFont"
	FontNames(1)="gbx_HelpButtonFont"
	FontNames(2)="gbx_HelpButtonFont"
	FontNames(3)="gbx_HelpButtonFont"
	FontNames(4)="gbx_HelpButtonFont"
	FontColors(0)=(R=128,G=128,B=128,A=255)
	FontColors(1)=(R=128,G=128,B=128,A=255)
	FontColors(2)=(R=128,G=128,B=128,A=255)
	FontColors(3)=(R=128,G=128,B=128,A=255)
	FontColors(4)=(R=32,G=32,B=32,A=0)

	BorderOffsets(0)=0
	BorderOffsets(1)=0
	BorderOffsets(2)=0
	BorderOffsets(3)=0

	FontShadowColor=(R=0,G=0,B=0,A=255)
	FontShadowRStyle=MSTY_Normal

//	FontGlowRStyles(2)=MSTY_Additive
//	FontGlowColors(2)=(R=255,G=255,B=255,A=255)
}
