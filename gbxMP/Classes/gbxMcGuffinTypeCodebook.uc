// GEARBOX 2004-10-22 JWS created
//
// usage: the codebook for MP missions
class gbxMcGuffinTypeCodebook extends gbxMcGuffin;

defaultproperties
{
    ItemName="The Codebook"
    PickupClass=class'gbxMcGuffinTypeCodebookPickup'

	HUDIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=94,V=66,UL=34,VL=34,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=1.0,PivotV=1.0)

	VictoryGroupName=CodebookVictory
	NeedGroupName=CodebookNeeded
	DroppedGroupName=CodebookDropped
	OnGroundGroupName=CodebookOnGround
	EnemyDroppedGroupName=CodebookEnemyDropped
	EnemyHasGroupName=CodebookEnemyHas
}