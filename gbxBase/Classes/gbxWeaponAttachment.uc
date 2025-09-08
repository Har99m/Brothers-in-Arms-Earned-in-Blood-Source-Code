// ====================================================================
//  Class:  gbxWeaponAttachment
//
//  <Enter a description here>
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class gbxWeaponAttachment extends WeaponAttachment;

var vector			HitLoc;

// muzzle flash
var transient gbxMuzzleFlash			MuzFlash;
var class<ItemPawnAnimInfo>	PawnAnimInfoClass;
var class<gbxAmmo>			MyAmmoTypeClass;
var class<gbxMuzzleFlash>	MuzFlashClass;

// Ejected shells
var transient gbxWeaponShells			ShellEmitter;			// Instance of shell emitter object
var transient gbxBulletTracer			TracerEmitter;			// Instace of tracer emitter object
var int						TracerFrequency;

var bool					bUseTracers;
var bool					bNoShellCasings;
var bool					bFirstPersonTracers;

var float					LastFlashTime;
var float					MinFlashInterval;


const SHELL_CULL_DIST = 1000.0;			// Past a certain distance, don't bother firing shell emitters since they are too costly to be using when they can't be seen

replication
{
	// Things the server should send to the client.
	reliable if( bNetDirty && (Role==ROLE_Authority) )
		MyAmmoTypeClass, MuzFlashClass;
}

function DestroyEffectEmitters()
{
	if( ShellEmitter != None )
	{
		ShellEmitter.Destroy();
		ShellEmitter = None;
	}

	if( TracerEmitter != None )
	{
		TracerEmitter.Destroy();
		TracerEmitter = None;
	}

	if( MuzFlash != None )
	{
		MuzFlash.Destroy();
		MuzFlash = None;
	}
}

simulated event ThirdPersonEffects()
{
	local Vector MuzzleVec;
	//Log( " gbxWeaponAttachment::ThirdPersonEffects() FlashCount="$FlashCount$" FiringMode="$FiringMode$" MyAmmoTypeClass="$MyAmmoTypeClass, 'MP' );

	if (FlashCount==0)
		return;

	// have pawn play firing anim
	if ( Instigator != None )
	{

		switch( FiringMode )
		{
		case WEAP_StateFiring:
			Instigator.PlayFiring(1.0,FiringMode);
			break;
		case WEAP_StateMelee:
			Instigator.PlayMelee(FiringMode);
			break;
		case WEAP_StateReload:
			Instigator.PlayReload(FiringMode);
			break;
		case WEAP_StateThrow:
			Instigator.PlayThrow(FiringMode);
			break;
		case WEAP_StateDeploy:
			Instigator.PlayDeploy(FiringMode);
			break;
		case WEAP_StateHolster:
			Instigator.PlayHolster(FiringMode);
			break;
		default:
			Instigator.PlayFiring(1.0,FiringMode);
			break;
		}
	}

	if ((MyAmmoTypeClass != None) && (FiringMode == WEAP_StateFiring))
	{
		MuzzleVec = GetMuzzleLocationWorld();

		FlashMuzzleFlash( MuzzleVec );

		DoImpactEffects();

		if( (Instigator == None) || !Instigator.IsFirstPerson() )
		{
			// Third Person only effects

			if ((Instigator != None) && (Instigator.DrawType != DT_StaticMesh))
				EjectShell( GetChamberLocationWorld(), MyAmmoTypeClass.Default.AmmoShellClass );

			if( bUseTracers )
			{
				SendTracer( MuzzleVec, MyAmmoTypeClass.Default.BulletTracerClass );
			}
		}
		else
		{
			// First Person only effects

			if( bFirstPersonTracers )
			{
				SendTracer( MuzzleVec, MyAmmoTypeClass.Default.BulletTracerClass );
			}
			if (gbxAmmo(Instigator.Weapon.Ammo[0]) != None)
				gbxAmmo(Instigator.Weapon.Ammo[0]).ApplyKick();
		}
	}
}

// For debugging: tracer fire on every bullet.
function TracersOff()
{
	bUseTracers = false;
}
function TracersOn()
{
	bUseTracers = true;
}

simulated function FlashMuzzleFlash( Vector MuzzleLocation )
{
	//log( self$ " gbxWeaponAttachment::FlashMuzzleFlash() MuzzleTagName="$MuzzleTagName$" MuzFlashClass="$MuzFlashClass$" MuzFlash="$MuzFlash$" Instigator="$Instigator$" Instigator.Weapon="$Instigator.Weapon , 'MP' );
	
	if (MuzFlash == None)
	{
		if (Instigator.IsFirstPerson())
		{
			if (gbxWeapon(Instigator.Weapon) != None)
			{
				MuzFlash = gbxWeapon(Instigator.Weapon).GetMuzzleFlash();
                MuzFlash.DisableZTest();
                Instigator.Weapon.bRenderAttachmentsFirst = true;
			    Instigator.Weapon.AttachToBone( MuzFlash, ViewMuzzleTagName );
			}
		}
		else
		{
			MuzFlash = Spawn( MuzFlashClass );
			Instigator.AttachToBone( MuzFlash, MuzzleTagName );
		}
	}

	if (MuzFlash != None)
	{
		if( Level.TimeSeconds - LastFlashTime > MinFlashInterval )
		{
			MuzFlash.Flash();
			LastFlashTime = Level.TimeSeconds;
		}
	}
}

simulated function SendTracer( Vector Location, class<gbxBulletTracer> TracerClass )
{
	//Log( self$" gbxWeaponAttachment::SendTracer() Instigator="$Instigator$" Instigator.Weapon="$Instigator.Weapon$" Location="$Location$" TracerClass="$TracerClass$" FlashCount="$FlashCount$" TracerFrequency="$TracerFrequency$" TracerEmitter="$TracerEmitter, 'MP' );

	if ( FlashCount > 0 && (FlashCount % TracerFrequency ) == 0 )
	{
		// Create a tracer emitter object if need be, otherwise use the existing one
		if( TracerEmitter == None || TracerEmitter.Class != TracerClass )
		{
			// Changing tracer types
			if( TracerEmitter != None )
			{
				TracerEmitter.Destroy();
				TracerEmitter = None;
			}

			if ( Instigator.Weapon != None )
			{
				//Log( self$" gbxWeaponAttachment::SendTracer() Instigator.Weapn != None so spawning trace emitter with weapon as owner.", 'MP' );
			TracerEmitter = Spawn(TracerClass, Instigator.Weapon);
		}
			else
			{
				//Log( self$" gbxWeaponAttachment::SendTracer() Instigator.Weapn == NONE so spawning trace emitter with instigator as owner!!!!! Instigator.Location="$Instigator.Location, 'MP' );
				TracerEmitter = Spawn(TracerClass, Instigator);
				
			}
		}

		// Emit a tracer
		if( (TracerEmitter != None) && (gbxPawn(Instigator) != None) )
		{
			//Log( self$" gbxWeaponAttachment::SendTracer() 4 Calling TriggerEmitters() Location="$Location$" gbxPawn(Instigator).LastAimRotator="$gbxPawn(Instigator).LastAimRotator, 'MP' );
			TracerEmitter.TriggerEmitters( Location, gbxPawn(Instigator).LastAimRotator );
	}
}
}

simulated function bool EjectShell( Vector Location, class<gbxWeaponShells> ShellClass )
{
	local	PlayerController	aPlayer;
	local	float			flDist;
	local	int				nNum;
	
	if ( bNoShellCasings )
		return false;

	// GBX:PAD: No player is looking at the owner of this gun anyway, so don't bother ejecting shells.
	if ( (Instigator != None) && !Instigator.IsFirstPerson() && !Instigator.PlayerCanSeeMe() )
	{
		return false;
	}
	
	if (Level.PlayerControllerList != None)
	{
		nNum = 0;
		for( aPlayer = Level.PlayerControllerList; aPlayer != None; aPlayer = aPlayer.nextPlayerController )
		{
			flDist = VSize(aPlayer.Pawn.Location - Location);
			if (flDist < SHELL_CULL_DIST)
			{
				nNum++;
				break;
			}
		}
	}
	
	// There is no local player close enough to reasonably see this shell, so don't bother ejecting it.
	if (nNum == 0)
	{
		return false;
	}
	
	// Create the shell emitter object if need be, otherwise use the existing one
	if( ShellEmitter == None || ShellEmitter.Class != ShellClass )
	{
		// Changing shell types
		if( ShellEmitter != None )
		{
			ShellEmitter.Destroy();
			ShellEmitter=None;
		}

//		ShellEmitter = Spawn(ShellClass, Instigator.Weapon);
		// GBX:PAD: Since Weapon does not exist on clients in a network game, see if this will work as the owner.
		ShellEmitter = Spawn(ShellClass, Instigator);
	}

	// Eject a shell
	if( ShellEmitter != None )
	{
		ShellEmitter.TriggerEmitters( Location, Instigator.Rotation );
	}
	
	return true;
}

// GBX:naj - added 4/27/03 - Dirty hack to avoid dangling pointer that occurs with Emitters when they autodestroy.
simulated function ShellsDestroyed() {}
simulated function ClipDestroyed() {}
// GBX:naj - end added 4/27/03

//*********************************************************
// InitFor
//*********************************************************
function InitFor(Inventory I)
{
	Instigator = I.Instigator;
}


//*********************************************************
//	SetGun
//*********************************************************
simulated function SetAmmoType(class<Ammunition> NewAmmoTypeClass, class<Emitter> NewMuzzleFlashClass)
{
	MyAmmoTypeClass = class<gbxAmmo>(NewAmmoTypeClass);
	MuzFlashClass = class<gbxMuzzleFlash>(NewMuzzleFlashClass);
}

//*********************************************************
//	SetupInstigatorProperties
//*********************************************************
simulated function SetupInstigatorProperties()
{
	local gbxPawn gbxP;
	if ( Instigator.IsA( 'gbxPawn' ) )
	{
		gbxP = gbxPawn(Instigator);
		gbxP.SetWeaponAnims( PawnAnimInfoClass, gbxP.IsOkayToUnlink() );
	}
}

defaultproperties
{
	bFirstPersonTracers=false
	bUseTracers=false
	TracerFrequency=1
	MinFlashInterval=0.2
}
