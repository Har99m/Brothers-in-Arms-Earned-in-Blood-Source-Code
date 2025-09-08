class STY_DefButton extends GUIStyles;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

defaultproperties
{
	KeyName="DefButton"
	ImageIcons(0)=(Icon=Material't_interface_mb.gui.small_white_border',DrawColor=(R=128,G=128,B=128,A=255))
	ImageIcons(1)=(Icon=Material't_interface_mb.gui.small_white_border',DrawColor=(R=192,G=192,B=192,A=255))
	ImageIcons(2)=(Icon=Material't_interface_mb.gui.small_white_border',DrawColor=(R=192,G=192,B=192,A=255))
	ImageIcons(3)=(Icon=Material't_interface_mb.gui.small_white_border',DrawColor=(R=255,G=255,B=255,A=255))
	ImageIcons(4)=(Icon=Material't_interface_mb.gui.small_white_border',DrawColor=(R=64,G=64,B=64,A=255))
	
	ImgStyle(0)=ISTY_Stretched
	ImgStyle(1)=ISTY_Stretched
	ImgStyle(2)=ISTY_Stretched
	ImgStyle(3)=ISTY_Stretched
	ImgStyle(4)=ISTY_Stretched

	FontNames(0)="SmallHeaderFont"
	FontNames(1)="SmallHeaderFont"
	FontNames(2)="SmallHeaderFont"
	FontNames(3)="SmallHeaderFont"
	FontNames(4)="SmallHeaderFont"
	FontColors(0)=(R=128,G=128,B=128,A=255)
	FontColors(1)=(R=192,G=192,B=192,A=255)
	FontColors(2)=(R=255,G=255,B=255,A=255)
	FontColors(3)=(R=255,G=255,B=255,A=255)
	FontColors(4)=(R=32,G=32,B=32,A=255)

	BorderOffsets(0)=4
	BorderOffsets(1)=4
	BorderOffsets(2)=4
	BorderOffsets(3)=4
}
