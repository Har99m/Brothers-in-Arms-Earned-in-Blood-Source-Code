// ====================================================================
//  Class:  gbxCratesBeacon
//
//  <Enter a description here>
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class gbxCratesBeacon extends gbxBeacons;

var()	Material		CrateTexture; // Will use a custom image for the bar in the Oracle camera.
var()	float			CrateTextureSize;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	if (CrateTexture != None)
	{
		CustomTexture.Icon = CrateTexture;	
		CustomTexture.UL=Texture(CrateTexture).USize;
		CustomTexture.VL=Texture(CrateTexture).VSize;
		CustomTexture.PivotU=0.5;
		CustomTexture.PivotV=0.5;
		CustomTexture.ScaleX=CrateTextureSize;
		CustomTexture.ScaleY=CrateTextureSize;
	}	
}

defaultproperties
{
	CustomTexture = (DrawColor=(R=255,G=255,B=255,A=255))
	bNotInSAView = false
	bNoDirectionArrow = true
	bNoDistanceArc = true
	CrateTextureSize = 1.0
}

