// ====================================================================
//  Class:  Engine.BaseGUIController
//
//  This is just a stub class that should be subclassed to support menus.
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class BaseGUIController extends Interaction
		Native;



#exec TEXTURE IMPORT NAME=MenuWhite FILE=Textures\White.tga     MIPS=OFF COMPRESS=DXT1
#exec TEXTURE IMPORT NAME=MenuBlack FILE=Textures\Black.tga     MIPS=OFF COMPRESS=DXT1
#exec TEXTURE IMPORT NAME=MenuGray  FILE=Textures\Gray.tga      MIPS=OFF COMPRESS=DXT1

cpptext
{
		virtual void InitializeController();
}


var	Material	DefaultPens[3]; 	// Contain to hold some default pens for drawing purposes

// Delegates
Delegate OnAdminReply(string Reply);	// Called By PlayerController

// ================================================
// OpenMenu - Opens a new menu and places it on top of the stack


event bool OpenMenu(string NewMenuName, optional string Param1, optional string Param2, optional bool bAvoidDuplicates)
{
	return false;
}

// ================================================
// Create a bunch of menus at start up

event AutoLoadMenus();	// Subclass me

// ================================================
// Replaces a menu in the stack.  returns true if success

event bool ReplaceMenu(string NewMenuName, optional string Param1, optional string Param2, optional bool bAvoidDuplicates)
{
	return false;
}

event bool CloseMenu(optional bool bCanceled)	// Close the top menu.  returns true if success.
{
	return true;
}
event CloseAll(bool bCancel, optional bool bLeaveTopMost);

event bool MenuIsOpen(string MenuClassName)
{
	return false;
}

simulated function PreloadMenu(string Menu);

function SetControllerStatus(bool On)
{
	bActive = On;
	bVisible = On;
	bRequiresTick=On;

	// Add code to pause/unpause/hide/etc the game here.

}

event InitializeController();	// Should be subclassed.

event bool NeedsMenuResolution(); // Big Hack that should be subclassed
event SetRequiredGameResolution(string GameRes);

function ChatMessageReceived(PlayerReplicationInfo ChattingPRI, string Message);

defaultproperties
{
	bNativeEvents=True
	bActive=False
	bRequiresTick=False
	bVisible=False
	DefaultPens(0)=MenuWhite
	DefaultPens(1)=MenuBlack
	DefaultPens(2)=MenuGray
}

