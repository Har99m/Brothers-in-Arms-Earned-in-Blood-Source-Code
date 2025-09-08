class UnitTypeInfo extends Actor;

var localized string			UnitTypeNameNone;
var localized string			UnitTypeNameAssault;
var localized string			UnitTypeNameBase;
var localized string			UnitTypeNameVehicle;

var localized string UnitTitleNone;
var localized string UnitTitle01;
var localized string UnitTitle02;
var localized string UnitTitle03;
var localized string UnitTitle04;
var localized string UnitTitle05;
var localized string UnitTitle06;
var localized string UnitTitle07;
var localized string UnitTitle08;
var localized string UnitTitle09;
var localized string UnitTitle10;
var localized string UnitTitle11;
var localized string UnitTitle12;
var localized string UnitTitle13;
var localized string UnitTitle14;
var localized string UnitTitle15;
var localized string UnitTitle16;
var localized string UnitTitle17;
var localized string UnitTitle18;
var localized string UnitTitle19;
var localized string UnitTitle20;
var localized string UnitTitle21;
var localized string UnitTitle22;
var localized string UnitTitle23;
var localized string UnitTitle24;
var localized string UnitTitle25;
var localized string MP_GERMANASSAULT;
var localized string MP_GERMANFIRE;
var localized string MP_GERMANSNIPER;
var localized string MP_USASSAULT;
var localized string MP_USFIRE;
var localized string MP_USSNIPER;
var localized string SKR_HARTSOCK;
var localized string SKR_BAKER;
var localized string UnitDoyle;

simulated static function string GetUnitTitle( Unit.EUnitTitle eTitle )
{
	switch (eTitle)
	{
		case UnitTitle01:
			return Default.UnitTitle01;
		case UnitTitle02:
			return Default.UnitTitle02;
		case UnitTitle03:
			return Default.UnitTitle03;
		case UnitTitle04:
			return Default.UnitTitle04;
		case UnitTitle05:
			return Default.UnitTitle05;
		case UnitTitle06:
			return Default.UnitTitle06;
		case UnitTitle07:
			return Default.UnitTitle07;
		case UnitTitle08:
			return Default.UnitTitle08;
		case UnitTitle09:
			return Default.UnitTitle09;
		case UnitTitle10:
			return Default.UnitTitle10;
		case UnitTitle11:
			return Default.UnitTitle11;
		case UnitTitle12:
			return Default.UnitTitle12;
		case UnitTitle13:
			return Default.UnitTitle13;
		case UnitTitle14:
			return Default.UnitTitle14;
		case UnitTitle15:
			return Default.UnitTitle15;
		case UnitTitle16:
			return Default.UnitTitle16;
		case UnitTitle17:
			return Default.UnitTitle17;
		case UnitTitle18:
			return Default.UnitTitle18;
		case UnitTitle19:
			return Default.UnitTitle19;
		case UnitTitle20:
			return Default.UnitTitle20;
		case UnitTitle21:
			return Default.UnitTitle21;
		case UnitTitle22:
			return Default.UnitTitle22;
		case UnitTitle23:
			return Default.UnitTitle23;
		case UnitTitle24:
			return Default.UnitTitle24;
		case UnitTitle25:
			return Default.UnitTitle25;
		case MP_GERMANASSAULT:
			return Default.MP_GERMANASSAULT;
		case MP_GERMANFIRE:
			return Default.MP_GERMANFIRE;
		case MP_GERMANSNIPER:
			return Default.MP_GERMANSNIPER;
		case MP_USASSAULT:
			return Default.MP_USASSAULT;
		case MP_USFIRE:
			return Default.MP_USFIRE;
		case MP_USSNIPER:
			return Default.MP_USSNIPER;
		case SKR_HARTSOCK:
			return Default.SKR_HARTSOCK;
		case SKR_BAKER:
			return Default.SKR_BAKER;
		case UnitDoyle:
			return Default.UnitDoyle;
	}

	return Default.UnitTitleNone;
}

simulated static function string GetUnitTypeName( EUnitType eType )
{
	switch (eType)
	{
		case EUnitType.UnitType_Assault:
			return Default.UnitTypeNameAssault;
		case EUnitType.UnitType_Base:
			return Default.UnitTypeNameBase;
		case EUnitType.UnitType_Vehicle:
			return Default.UnitTypeNameVehicle;
	}
	return Default.UnitTypeNameNone;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	UnitTypeNameNone=""
	UnitTypeNameAssault="Assault Team"
	UnitTypeNameBase="Fire Team"
	UnitTypeNameVehicle="Vehicle Team"

	UnitTitleNone=""
	UnitTitle01="Sgt. Joe Hartsock - 3rd Plt, Fox, 502 PIR"
	UnitTitle02="Assault Team - 3rd Plt, Fox, 502 PIR"
	UnitTitle03="Fire Team - 3rd Plt, Fox, 502 PIR"
	UnitTitle04="3rd Plt, Fox, 502 PIR"
	UnitTitle05="1st Battalion, 502 PIR"
	UnitTitle06="2nd Battalion, 502 PIR"
	UnitTitle07="3rd Battalion, 502 PIR"
	UnitTitle08="3rd Battalion, 506 PIR"
	UnitTitle09="1st Battalion, 508 PIR"
	UnitTitle10="327th Glider Infantry Regiment"
	UnitTitle11="M5A1 Stuart - 4th Infantry Division"
	UnitTitle12="M4A3 Sherman - 2nd Armored Division"
	UnitTitle13="M4A3 Sherman - 4th Infantry Division"
	UnitTitle14="709th Infanterie Division"
	UnitTitle15="91st Infanterie Division"
	UnitTitle16="6th Fallschirmjäger Regiment"
	UnitTitle17="17th SS-Panzer Grenadier Division"
	UnitTitle18="StuG III A - 100th Panzer Battalion"
	UnitTitle19="StuG III F - 100th Panzer Battalion"
	UnitTitle20="PzKpfw IV G - 100th Panzer Battalion"
	UnitTitle21="PzKpfw IV G - 17th SS-Panzer Grenadier Division"
	UnitTitle22="Cpl. Joe Hartsock - 3rd Plt, Fox, 502 PIR"
	UnitTitle23="M10 Wolverine TD 899th TD BN"
	UnitTitle24="2/2/C/205 PIR, 82d ABN"
	UnitTitle25="501st PIR, 101st ABN"
	MP_GERMANASSAULT="German Assault Team"
	MP_GERMANFIRE="German Fire Team"
	MP_GERMANSNIPER="German Sniper Team"
	MP_USASSAULT="US Assault Team"
	MP_USFIRE="US Fire Team"
	MP_USSNIPER="US Sniper Team"
	SKR_HARTSOCK="Hartsock"
	SKR_BAKER="Baker"
	UnitDoyle="Doyle"
}
