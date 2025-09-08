class AnimNotify_FireWeaponEffect extends AnimNotify_Scripted;

enum EWeapEffect
{
	WeapEffect_M1,
	WeapEffect_30Cal,
	WeapEffect_Thompson,
	WeapEffect_Colt1911,
	WeapEffect_M1Carbine,
	WeapEffect_Bazooka,
	WeapEffect_M3A1
};


var() EWeapEffect	eWeaponEffect;

var MuzzleFlashM1_			M1MuzFlash;
var MuzzleFlashM1_			Cal30MuzFlash;
var MuzzleFlashThompson		ThompsonMuzFlash;
var MuzzleFlashThompson		M3A1MuzFlash;
var MuzzleFlashColt1911_	ColtMuzFlash;
var MuzzleFlashBazooka		BazookaMuzFlash;
var ShellUSM1Lite			M1Shells;
var ShellDEFG42Lite			Cal30Shells;
var ShellUSThompsonLite		ThompsonShells;
var ShellUSThompsonLite		M3A1Shells;
var ShellUSColt1911Lite		ColtShells;
var Cue						FireSoundCue;

event Notify( Actor Owner )
{
	local Coords					FlashLoc, ShellLoc;
	local Rotator					FlashRot, ShellRot;	
	local gbxMuzzleFlash			FlashEmitter;
	local gbxWeaponShells			ShellEmitter;

	switch (eWeaponEffect)
	{
		case WeapEffect_M1:
			if ( Default.M1MuzFlash == None )
			{
				Default.M1MuzFlash = Owner.Spawn(class'MuzzleFlashM1_', Owner);
				Default.M1MuzFlash.InitializeMuzzleFlash();
			}
			if ( Default.M1Shells == None )
				Default.M1Shells = Owner.Spawn(class'ShellUSM1Lite', Owner);

			FlashEmitter = Default.M1MuzFlash;
			ShellEmitter = Default.M1Shells;

			FlashLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_muzzle' );
			FlashRot = Owner.GetBoneRotation( 'rifle_muzzle' );			
			ShellLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_chamber' );
			ShellRot = Owner.GetBoneRotation( 'rifle_chamber' );
			if (FireSoundCue == None)
			{
				FireSoundCue = Owner.LoadSound( "W_M1GARAND.FIRE" );
			}
			break;
		case WeapEffect_30Cal:
			if ( Default.Cal30MuzFlash == None )
			{
				Default.Cal30MuzFlash = Owner.Spawn(class'MuzzleFlashM1_', Owner);
				Default.Cal30MuzFlash.InitializeMuzzleFlash();
			}
			if ( Default.Cal30Shells == None )
				Default.Cal30Shells = Owner.Spawn(class'ShellDEFG42Lite', Owner);

			FlashEmitter = Default.Cal30MuzFlash;
			ShellEmitter = Default.Cal30Shells;

			FlashLoc = Owner.GetAttachmentTagWorldCoords( 'muzzle' );
			FlashRot = Owner.GetBoneRotation( 'muzzle' );
			ShellLoc = Owner.GetAttachmentTagWorldCoords( 'shells' );
			ShellRot = Owner.GetBoneRotation( 'shells' );
			break;
		case WeapEffect_Thompson:
			if ( Default.ThompsonMuzFlash == None )
			{
				Default.ThompsonMuzFlash = Owner.Spawn(class'MuzzleFlashThompson', Owner);
				Default.ThompsonMuzFlash.InitializeMuzzleFlash();
			}
			if ( Default.ThompsonShells == None )
				Default.ThompsonShells = Owner.Spawn(class'ShellUSThompsonLite', Owner);

			FlashEmitter = Default.ThompsonMuzFlash;
			ShellEmitter = Default.ThompsonShells;

			FlashLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_muzzle_thompson' );
			FlashRot = Owner.GetBoneRotation( 'rifle_muzzle_thompson' );
			ShellLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_chamber' );
			ShellRot = Owner.GetBoneRotation( 'rifle_chamber' );
			if (FireSoundCue == None)
			{
				FireSoundCue = Owner.LoadSound( "W_THOMPSON.FIRE" );
			}
			break;
		case WeapEffect_Colt1911:
			if ( Default.ColtMuzFlash == None )
			{
				Default.ColtMuzFlash = Owner.Spawn(class'MuzzleFlashColt1911_', Owner);
				Default.ColtMuzFlash.InitializeMuzzleFlash();
			}
			if ( Default.ColtShells == None )
				Default.ColtShells = Owner.Spawn(class'ShellUSColt1911Lite', Owner);

			FlashEmitter = Default.ColtMuzFlash;
			ShellEmitter = Default.ColtShells;

			FlashLoc = Owner.GetAttachmentTagWorldCoords( 'pistol_muzzle' );
			FlashRot = Owner.GetBoneRotation( 'pistol_muzzle' );
			ShellLoc = Owner.GetAttachmentTagWorldCoords( 'pistol_chamber' );
			ShellRot = Owner.GetBoneRotation( 'pistol_chamber' );
			if (FireSoundCue == None)
			{
				FireSoundCue = Owner.LoadSound( "W_COLT.FIRE" );
			}
			break;
		case WeapEffect_M1Carbine:
			if ( Default.M1MuzFlash == None )
			{
				Default.M1MuzFlash = Owner.Spawn(class'MuzzleFlashM1_', Owner);
				Default.M1MuzFlash.InitializeMuzzleFlash();
			}
			if ( Default.M1Shells == None )
				Default.M1Shells = Owner.Spawn(class'ShellUSM1Lite', Owner);

			FlashEmitter = Default.M1MuzFlash;
			ShellEmitter = Default.M1Shells;

			FlashLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_muzzle' );
			FlashRot = Owner.GetBoneRotation( 'rifle_muzzle' );
			ShellLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_chamber' );
			ShellRot = Owner.GetBoneRotation( 'rifle_chamber' );
			if (FireSoundCue == None)
			{
				FireSoundCue = Owner.LoadSound( "W_M1GARAND.FIRE" );
			}
			break;
		case WeapEffect_Bazooka:
			if ( Default.BazookaMuzFlash == None )
			{
				Default.BazookaMuzFlash = Owner.Spawn(class'MuzzleFlashBazooka', Owner);
				Default.BazookaMuzFlash.InitializeMuzzleFlash();
			}

			FlashEmitter = Default.BazookaMuzFlash;

			FlashLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_muzzle' );
			FlashRot = Owner.GetBoneRotation( 'rifle_muzzle' );
			if (FireSoundCue == None)
			{
				FireSoundCue = Owner.LoadSound( "W_USBAZOOKA.FIRE" );
			}
			break;
		case WeapEffect_M3A1:
			if ( Default.M3A1MuzFlash == None )
			{
				Default.M3A1MuzFlash = Owner.Spawn(class'MuzzleFlashThompson', Owner);
				Default.M3A1MuzFlash.InitializeMuzzleFlash();
			}
			if ( Default.M3A1Shells == None )
				Default.M3A1Shells = Owner.Spawn(class'ShellUSThompsonLite', Owner);

			FlashEmitter = Default.M3A1MuzFlash;
			ShellEmitter = Default.M3A1Shells;

			FlashLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_muzzle_thompson' );
			FlashRot = Owner.GetBoneRotation( 'rifle_muzzle_thompson' );
			ShellLoc = Owner.GetAttachmentTagWorldCoords( 'rifle_chamber' );
			ShellRot = Owner.GetBoneRotation( 'rifle_chamber' );
			if (FireSoundCue == None)
			{
				FireSoundCue = Owner.LoadSound( "W_M3A1.FIRE" );
			}
			break;
	}
	
	if( FlashEmitter != None )
	{
		FlashEmitter.SetLocation( FlashLoc.Origin );
		FlashEmitter.SetRotation( FlashRot );
		FlashEmitter.Flash();
	}
	if( ShellEmitter != None )
	{
		ShellEmitter.TriggerEmitters( ShellLoc.Origin, ShellRot );
	}
	if (FireSoundCue != None)
		Owner.PlayOwnedSoundCue(FireSoundCue, SLOT_Interact,,,,,true);	
}
