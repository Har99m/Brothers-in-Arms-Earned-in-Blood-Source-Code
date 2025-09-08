class gbx_UbiCreateAccount extends gbx_UbiLoginScreen;

var moEditBox						EditFirstName;
var moEditBox						EditLastName;
var moEditBox						EditEmail;
var moComboBox						ComboCountry;
var moPasswordBox					EditPasswordConfirm;

var localized string				StringCreateAccountCountry;
var localized string				StringStatusCreate;
var localized string				StringErrorCreate;

var const  localized string         Countries[239];
var const  array<string>			CountryCodes;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnCreateAccount;

	EditUserName = moEditBox(MyComponents[0]);
	EditUserName.MyEditBox.MaxWidth = UserNameMaxLen;
	EditUserName.MyEditBox.VerifyInput = VI_UserName;

	EditFirstName = moEditBox(MyComponents[1]);
	EditFirstName.MyEditBox.MaxWidth = 32;
	EditFirstName.MyEditBox.VerifyInput = VI_Name;

	EditLastName = moEditBox(MyComponents[2]);
	EditLastName.MyEditBox.MaxWidth = 32;
	EditLastName.MyEditBox.VerifyInput = VI_Name;

	EditEmail = moEditBox(MyComponents[3]);
	EditEmail.MyEditBox.VerifyInput = VI_Email;

	ComboCountry = moComboBox(MyComponents[4]);
	
	for (i=0; i<239; i++)
	{
		if (Countries[i] != "")
		{
			ComboCountry.AddItem(Countries[i]);
		}
	}
	ComboCountry.SetIndex(221); // US
	ComboCountry.ReadOnly(true);

	EditPassword = moPasswordBox(MyComponents[5]);
	EditPassword.MaskText(true);
	EditPassword.MyEditBox.MaxWidth = PasswordMaxLen;
	//EditPassword.MyEditBox.VerifyInput = VI_Password;

	EditPasswordConfirm = moPasswordBox(MyComponents[6]);
	EditPasswordConfirm.MaskText(true);
	EditPasswordConfirm.MyEditBox.MaxWidth = PasswordMaxLen;
	//EditPasswordConfirm.MyEditBox.VerifyInput = VI_Password;

	GotoState('Init');
}

function string GetPasswordConfirm() {return EditPasswordConfirm.GetText();}

function OnComponentChanged(int button, GUIComponent Sender)
{
	if (GetUserName() != "" && GetPassword() != "" && GetPasswordConfirm() != "" && EditFirstName.GetText() != "" && EditLastName.GetText() != "" && EditEmail.GetText() != "")
		SetupAButton(ACaption);
	else
		SetupAButton();
}

function bool DoCreate()
{
	if (!class'GameService.GameService'.static.EiBCreateAccount(
		GetUserName(), 
		GetPassword(), 
		EditFirstName.GetText(), 
		EditLastName.GetText(), 
		EditEmail.GetText(), 
		CountryCodes[ComboCountry.GetIndex()]))
//		ComboCountry.GetItem( ComboCountry.GetIndex() )))
	{
		LaunchErrorDialog(Controller, StringErrorCreate, "OK NONE");
		return false;
	}
	
	GotoState('CreateAcct');
	return true;
}

function OnCreateAccount()
{
	local string err;

	if (!IsValidUserName(GetUserName(), err))
	{
		LaunchErrorDialog(Controller, err, "OK NONE");
		return;
	}
	else if (!IsValidPassword(GetUserName(), EditPassword.MyEditBox, err))
	{
		LaunchErrorDialog(Controller, err, "OK NONE");
		return;
	}
	else if (!IsValidEmail(EditEmail.GetText(), err))
	{
		LaunchErrorDialog(Controller, err, "OK NONE");
		return;
	}
	else if (GetPassword() != GetPasswordConfirm())
	{
		LaunchErrorDialog(Controller, StringPwdConfirm, "OK NONE");
		return;
	}

	DoCreate();
}

function SetReadOnly(bool bReadOnly)
{
	EditUserName.ReadOnly(bReadOnly);
	EditFirstName.ReadOnly(bReadOnly);
	EditLastName.ReadOnly(bReadOnly);
	EditEmail.ReadOnly(bReadOnly);
	ComboCountry.ReadOnly(true);
	EditPassword.ReadOnly(bReadOnly);
	EditPasswordConfirm.ReadOnly(bReadOnly);
}

state Init
{
	function BeginState()
    {
		SetReadOnly(false);
		SetupBButton(StringBack);

		OnComponentChanged(0,self);
		lblStatusLine.SetCaption("");
		KillTimer();
	}

	function EndState()
    {
    }
}


state CreateAcct
{
	function BeginState()
    {
		SetTimer(0.25, true);

		lblStatusLine.SetCaption(StringStatusCreate);
		SetReadOnly(true);
		SetupAButton();
		SetupBButton(StringBack);
	}

	function EndState()
    {
		KillTimer();
    }

	function Timer()
	{
		local bool test;
		local int error;
		local int errorType;
		local string errorMessage;

		test = class'GameService.GameService'.static.CreateAccountIsFinished();
		if (test)
		{
			test = class'GameService.GameService'.static.CreateAccountGetResult(errorType, error);
			if (test)
			{
				class'GUI.gbx_GUIProfile'.static.SetLoginName(GetUserName());
				class'GUI.gbx_GUIProfile'.static.SetRememberPassword(false);
				class'GUI.gbx_GUIProfile'.static.SetPassword(GetPassword());

				Controller.CloseMenu(false);
			}
			else
			{
				errorMessage = class'GameService.GameServiceError'.static.GetErrorMessage(errorType, error);
				LaunchErrorDialog(Controller, errorMessage, "OK NONE");
				GotoState('Init');
			}
		}
	}
}

defaultproperties
{
	Begin Object Class=moComboBox Name=cComboMenuOption
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.50
		ComponentWidth=0.45
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
	End Object

	ScreenTitle="Create Ubi.com Account"

	MyComponents(0)=cEditMenuOption
	MyComponents(1)=cEditMenuOption
	MyComponents(2)=cEditMenuOption
	MyComponents(3)=cEditMenuOption
	MyComponents(4)=cComboMenuOption
	MyComponents(5)=cEditPasswordMenuOption
	MyComponents(6)=cEditPasswordMenuOption

	MyCaptions(0)="User Name"
	MyCaptions(1)="First Name"
	MyCaptions(2)="Last Name"
	MyCaptions(3)="Email Address"
	MyCaptions(4)="Country"
	MyCaptions(5)="Password"
	MyCaptions(6)="Confirm Password"

	ACaption="Create"
	StringCreateAccountCountry="US"
	StringStatusCreate="Registering new account with Ubi.com service.  Please wait..."
	StringErrorCreate="Unable to register new account with Ubi.com service.  Please try again."
	
	CountryCodes=("AD","AE","AF","AG","AI","AL","AM","AN","AO","AQ","AR","AS","AT","AU","AW","AZ","BA","BB","BD","BE","BF","BG","BH","BI","BJ","BM","BN","BO","BR","BS","BT","BV","BW","BY","BZ","CA","CC","CF","CG","CH","CI","CK","CL","CM","CN","CO","CR","CU","CV","CX","CY","CZ","DE","DJ","DK","DM","DO","DZ","EC","EE","EG","EH","ER","ES","ET","FI","FJ","FK","FM","FO","FR","FX","GA","GB","GD","GE","GF","GH","GI","GL","GM","GN","GP","GQ","GR","GS","GT","GU","GW","GY","HK","HM","HN","HR","HT","HU","ID","IE","IL","IN","IO","IQ","IR","IS","IT","JM","JO","JP","KE","KG","KH","KI","KM","KN","KP","KR","KW","KY","KZ","LA","LB","LC","LI","LK","LR","LS","LT","LU","LV","LY","MA","MC","MD","MG","MH","MK","ML","MM","MN","MO","MP","MQ","MR","MS","MT","MU","MV","MW","MX","MY","MZ","N/","NA","NC","NE","NF","NG","NI","NL","NO","NP","NR","NU","NZ","OM","PA","PE","PF","PG","PH","PK","PL","PM","PN","PR","PT","PW","PY","QA","RE","RO","RU","RW","SA","SB","SC","SD","SE","SG","SH","SI","SJ","SK","SL","SM","SN","SO","SR","ST","SV","SY","SZ","TC","TD","TF","TG","TH","TJ","TK","TM","TN","TO","TP","TR","TT","TV","TW","TZ","UA","UG","UM","US","UY","UZ","VA","VC","VE","VG","VI","VN","VU","WF","WS","YE","YT","YU","ZA","ZM","ZR","ZW")

	bShowProfileLabels=false

    Countries(0)="Andorra"
    Countries(1)="United Arab Emirates"
    Countries(2)="Afghanistan"
    Countries(3)="Antigua and Barbuda"
    Countries(4)="Anguilla"
    Countries(5)="Albania"
    Countries(6)="Armenia"
    Countries(7)="Netherlands Antilles"
    Countries(8)="Angola"
    Countries(9)="Antarctica"
    Countries(10)="Argentina"
    Countries(11)="American Samoa"
    Countries(12)="Austria"
    Countries(13)="Australia"
    Countries(14)="Aruba"
    Countries(15)="Azerbaijan"
    Countries(16)="Bosnia-Herzegovina"
    Countries(17)="Barbados"
    Countries(18)="Bangladesh"
    Countries(19)="Belgium"
    Countries(20)="Burkina Faso"
    Countries(21)="Bulgaria"
    Countries(22)="Bahrain"
    Countries(23)="Burundi"
    Countries(24)="Benin"
    Countries(25)="Bermuda"
    Countries(26)="Brunei Darussalam"
    Countries(27)="Bolivia"
    Countries(28)="Brazil"
    Countries(29)="Bahamas"
    Countries(30)="Bhutan"
    Countries(31)="Bouvet Island"
    Countries(32)="Botswana"
    Countries(33)="Belarus"
    Countries(34)="Belize"
    Countries(35)="Canada"
    Countries(36)="Cocos (Keeling) Islands"
    Countries(37)="Central African Republic"
    Countries(38)="Congo"
    Countries(39)="Switzerland"
    Countries(40)="Ivory Coast (Cote D'Ivoire)"
    Countries(41)="Cook Islands"
    Countries(42)="Chile"
    Countries(43)="Cameroon"
    Countries(44)="China"
    Countries(45)="Colombia"
    Countries(46)="Costa Rica"
    Countries(47)="Cuba"
    Countries(48)="Cape Verde"
    Countries(49)="Christmas Island"
    Countries(50)="Cyprus"
    Countries(51)="Czech Republic"
    Countries(52)="Germany"
    Countries(53)="Djibouti"
    Countries(54)="Denmark"
    Countries(55)="Dominica"
    Countries(56)="Dominican Republic"
    Countries(57)="Algeria"
    Countries(58)="Ecuador"
    Countries(59)="Estonia"
    Countries(60)="Egypt"
    Countries(61)="Western Sahara"
    Countries(62)="Eritrea"
    Countries(63)="Spain"
    Countries(64)="Ethiopia"
    Countries(65)="Finland"
    Countries(66)="Fiji"
    Countries(67)="Falkland Islands"
    Countries(68)="Micronesia"
    Countries(69)="Faroe Islands"
    Countries(70)="France"
    Countries(71)="France (European Territory)"
    Countries(72)="Gabon"
    Countries(73)="United Kingdom"
    Countries(74)="Grenada"
    Countries(75)="Georgia"
    Countries(76)="French Guyana"
    Countries(77)="Ghana"
    Countries(78)="Gibraltar"
    Countries(79)="Greenland"
    Countries(80)="Gambia"
    Countries(81)="Guinea"
    Countries(82)="Guadeloupe (French)"
    Countries(83)="Equatorial Guinea"
    Countries(84)="Greece"
    Countries(85)="S. Georgia & S. Sandwich Isls."
    Countries(86)="Guatemala"
    Countries(87)="Guam (USA)"
    Countries(88)="Guinea Bissau"
    Countries(89)="Guyana"
    Countries(90)="Hong Kong"
    Countries(91)="Heard and McDonald Islands"
    Countries(92)="Honduras"
    Countries(93)="Croatia"
    Countries(94)="Haiti"
    Countries(95)="Hungary"
    Countries(96)="Indonesia"
    Countries(97)="Ireland"
    Countries(98)="Israel"
    Countries(99)="India"
    Countries(100)="British Indian Ocean Territory"
    Countries(101)="Iraq"
    Countries(102)="Iran"
    Countries(103)="Iceland"
    Countries(104)="Italy"
    Countries(105)="Jamaica"
    Countries(106)="Jordan"
    Countries(107)="Japan"
    Countries(108)="Kenya"
    Countries(109)="Kyrgyzstan"
    Countries(110)="Cambodia"
    Countries(111)="Kiribati"
    Countries(112)="Comoros"
    Countries(113)="Saint Kitts & Nevis Anguilla"
    Countries(114)="North Korea"
    Countries(115)="South Korea"
    Countries(116)="Kuwait"
    Countries(117)="Cayman Islands"
    Countries(118)="Kazakhstan"
    Countries(119)="Laos"
    Countries(120)="Lebanon"
    Countries(121)="Saint Lucia"
    Countries(122)="Liechtenstein"
    Countries(123)="Sri Lanka"
    Countries(124)="Liberia"
    Countries(125)="Lesotho"
    Countries(126)="Lithuania"
    Countries(127)="Luxembourg"
    Countries(128)="Latvia"
    Countries(129)="Libya"
    Countries(130)="Morocco"
    Countries(131)="Monaco"
    Countries(132)="Moldavia"
    Countries(133)="Madagascar"
    Countries(134)="Marshall Islands"
    Countries(135)="Macedonia"
    Countries(136)="Mali"
    Countries(137)="Myanmar"
    Countries(138)="Mongolia"
    Countries(139)="Macau"
    Countries(140)="Northern Mariana Islands"
    Countries(141)="Martinique (French)"
    Countries(142)="Mauritania"
    Countries(143)="Montserrat"
    Countries(144)="Malta"
    Countries(145)="Mauritius"
    Countries(146)="Maldives"
    Countries(147)="Malawi"
    Countries(148)="Mexico"
    Countries(149)="Malaysia"
    Countries(150)="Mozambique"
    Countries(151)="Other"
    Countries(152)="Namibia"
    Countries(153)="New Caledonia (French)"
    Countries(154)="Niger"
    Countries(155)="Norfolk Island"
    Countries(156)="Nigeria"
    Countries(157)="Nicaragua"
    Countries(158)="Netherlands"
    Countries(159)="Norway"
    Countries(160)="Nepal"
    Countries(161)="Nauru"
    Countries(162)="Niue"
    Countries(163)="New Zealand"
    Countries(164)="Oman"
    Countries(165)="Panama"
    Countries(166)="Peru"
    Countries(167)="Polynesia (French)"
    Countries(168)="Papua New Guinea"
    Countries(169)="Philippines"
    Countries(170)="Pakistan"
    Countries(171)="Poland"
    Countries(172)="Saint Pierre and Miquelon"
    Countries(173)="Pitcairn Island"
    Countries(174)="Puerto Rico"
    Countries(175)="Portugal"
    Countries(176)="Palau"
    Countries(177)="Paraguay"
    Countries(178)="Qatar"
    Countries(179)="Reunion (French)"
    Countries(180)="Romania"
    Countries(181)="Russian Federation"
    Countries(182)="Rwanda"
    Countries(183)="Saudi Arabia"
    Countries(184)="Solomon Islands"
    Countries(185)="Seychelles"
    Countries(186)="Sudan"
    Countries(187)="Sweden"
    Countries(188)="Singapore"
    Countries(189)="Saint Helena"
    Countries(190)="Slovenia"
    Countries(191)="Svalbard and Jan Mayen Islands"
    Countries(192)="Slovak Republic"
    Countries(193)="Sierra Leone"
    Countries(194)="San Marino"
    Countries(195)="Senegal"
    Countries(196)="Somalia"
    Countries(197)="Suriname"
    Countries(198)="Saint Tome (Sao Tome) and Principe"
    Countries(199)="El Salvador"
    Countries(200)="Syria"
    Countries(201)="Swaziland"
    Countries(202)="Turks and Caicos Islands"
    Countries(203)="Chad"
    Countries(204)="French Southern Territories"
    Countries(205)="Togo"
    Countries(206)="Thailand"
    Countries(207)="Tajikistan"
    Countries(208)="Tokelau"
    Countries(209)="Turkmenistan"
    Countries(210)="Tunisia"
    Countries(211)="Tonga"
    Countries(212)="East Timor"
    Countries(213)="Turkey"
    Countries(214)="Trinidad and Tobago"
    Countries(215)="Tuvalu"
    Countries(216)="Taiwan"
    Countries(217)="Tanzania"
    Countries(218)="Ukraine"
    Countries(219)="Uganda"
    Countries(220)="United States Minor Outlying Islands"
    Countries(221)="United States"
    Countries(222)="Uruguay"
    Countries(223)="Uzbekistan"
    Countries(224)="Vatican City State"
    Countries(225)="St. Vincent and the Grenadines"
    Countries(226)="Venezuela"
    Countries(227)="Virgin Islands (British)"
    Countries(228)="Virgin Islands (USA)"
    Countries(229)="Vietnam"
    Countries(230)="Vanuatu"
    Countries(231)="Wallis and Futuna Islands"
    Countries(232)="Samoa"
    Countries(233)="Yemen"
    Countries(234)="Mayotte"
    Countries(235)="Yugoslavia"
    Countries(236)="South Africa"
    Countries(237)="Zambia"
    Countries(238)="Zaire"
}
