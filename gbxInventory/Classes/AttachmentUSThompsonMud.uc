class AttachmentUSThompsonMud extends AttachmentUSThompson;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	Skins[0] = Texture( DynamicLoadObject( "t_npc_weapon_us.us_thompson_muddy", class'Texture' ) );
}
