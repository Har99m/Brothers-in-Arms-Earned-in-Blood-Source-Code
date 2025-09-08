class Weapon extends Inventory
    abstract
    native
    nativereplication;



const NUM_FIRE_MODES = 3;

var() class<WeaponFire> FireModeClass[NUM_FIRE_MODES];
var() editinline WeaponFire FireMode[NUM_FIRE_MODES];
var() Ammunition Ammo[NUM_FIRE_MODES];

// animation //
var() Name IdleAnim[3];
var() Name RestAnim;
var() Name AimAnim;
var() Name RunAnim;
var() Name SelectAnim;
var() Name PutDownAnim;
var() Name PutDownAnimQuick;
var() Name ZoomInAnim;
var() Name ZoomOutAnim;

var() float IdleAnimRate;
var() float RestAnimRate;
var() float AimAnimRate;
var() float RunAnimRate;
var() float SelectAnimRate;
var() float	SelectAnimReadyDelay;
var() float PutDownAnimRate;
var() float	PutDownAnimReadyDelay;
var() float PutDownAnimQuickRate;
var() float	PutDownAnimQuickReadyDelay;

// sounds //
var() Sound SelectSound;

// AI //
var()	int		BotMode; // the fire Mode currently being used for bots
var()	float	AIRating;
var		bool	bStationary;	// GBX:naj - added 7/30/03 - for turret weapons.
var()	bool	bMeleeWeapon;
var()	bool	bSniping;
var()	bool	bCanThrow;
var()	bool	bForceSwitch; // if true, this weapon will prevent any other weapon from delaying the switch to it (bomb launcher)
var		bool	bForceReload;
var		bool	m_fCanSprint; // GBX:PAD: Can the pawn sprint while carrying this weapon?
var		bool	m_fZoomed;		// GBX:PAD: Player is in zoomed in mode on this weapon.
var		bool	bMpKarmaWeaponDrops; // Use karma for weapon drops in multiplayer
var		bool	bAimingAtFriendly;	// The weapon is currently aiming at a friendly soldier, so don't allow the trigger to be pulled.
var		float	CurrentRating;	// rating result from most recent RateSelf()

// other useful stuff //
var() vector EffectOffset; // where muzzle flashes and smoke appear. replace by bone reference eventually
var() Localized string MessageNoAmmo;
var() float DisplayFOV;
var() enum EWeaponClientState
{
    WS_None,
    WS_Hidden,
    WS_BringUp,
    WS_PutDown,
    WS_ReadyToFire,
	WS_Reloading,
	WS_ZoomIn,
	WS_ZoomOut,
	WS_Disarmed,
	WS_ThrowGrenade,
	WS_Melee
} ClientState; // this will always be None on the server

var() config byte ExchangeFireModes;

var float hand;

// amb ---
var() config byte Priority;
// --- amb

// gam ---
var() int IconGroup; // 0 => Ungrouped. Allows for
// --- gam

var transient bool bPendingSwitch;
var() float   FireRateAtten;	// sjs

var	Weapon	OldWeapon;
var string	LeftHandedMesh;		// string of name of left-handed view mesh (if different)
var	texture	CrossHair;
var float	TraceDist;
var	int     DefaultAmmoCount[NUM_FIRE_MODES];		// Amount of ammo initially in pick-up item.

// messages
var   Localized string WeaponDescription;
var   Color NameColor;	// used when drawing name on HUD

// GBX:naj - added 10/15/03 - To prevent pawns from reloading until they're ready to.
var bool	bDelayReloading;

// ammo //
// GBX:PAD: I'm moving this stuff over from WeaponFire to Weapon because it's easier to maintain it here.
var() int AmmoClipSize;
var() int ClipAmt;
var() int DroppedAmmoCount[NUM_FIRE_MODES];

// GBX:PAD: Percent by which this weapon reduces the maximum speed of the character actively using it.
var float				m_flEncumberance;
// GBX:PAD: Percent by which this weapon reduces the maximum speed of the character when the weapon is sited.
var float				m_flSiteEncumberance;

var float				m_flDrawOffset;		// Used to offset the view model a certain amount if "bumping" against things
var float				m_flPctOffset;		// What percent of this offset should we apply?
var float				m_flMinOffset;		// Minimum offset by which to retract gun.

// GEARBOX: PSV 5/3/2004 Automatic weapons can fire on different slots
var ESoundSlot			m_eNextWeaponSoundSlot;
var bool				m_bIsAutomatic;

var bool				m_fDestroyWhenEmpty;	// When there are no more shots for this weapon, go ahead and remove it from inventory
var bool				m_fDestroyAfterSwitch;	// Destroy this weapon after it is switched out.

var int					m_nLastPitch;
var int					m_nDesiredPitch;		// Used for dropping the pitch of the weapon when looking at a friendly soldier

var AttachedPart		m_anExtendedActor;		// Used to store the model for the extended attachment of this view model

var int					localClipAmt; // used to fix a problem where lag can cause the client to think they are out of ammo to early.
native simulated event RenderOverlays( Canvas Canvas );


// Network replication
//
replication
{
    // Things the server should send to the client.
    reliable if(  bNetDirty && ( Role==ROLE_Authority ) )
        Ammo, FireRateAtten, ClientState, ClipAmt;

    // Functions called by server on client
    reliable if( Role==ROLE_Authority )
        ClientWeaponSet, ClientWeaponThrown, ClientForceReload;

    // functions called by client on server
    reliable if( Role<ROLE_Authority )
        ServerStartFire, ServerStopFire, ServerForceReload;
}

function PostBeginPlay()
{
	ClipAmt = AmmoClipSize;
	Super.PostBeginPlay();
	
	//SDJ 03/03/2004: With the below change it is to possible to create a ThirdPersonActor when the corresponding 
	//                Weapon does not have a valid Instigator.  This breaks impact and muzzle effects until the
	//                ThirdPersonActor is recreated after switching away and then back to this Weapon. If we enounter
	//                and verify what this change was supposed to fix then we can reconsider what the real problem is.
/*
	// GBX:PAD: I added this in since, previously, this was being spawned as part of the AttachToPawn function.
	// The problem there was that code that needs to be called on the client was immediatly being called after,
	// so it would fail since the attachment wasn't "spawned" yet.	
	if (Level.NetMode != NM_Client)
	{
		ThirdPersonActor = Spawn(AttachmentClass,Owner);
		
		InventoryAttachment(ThirdPersonActor).InitFor(self);
	}
*/
}

//=================================================================
// AI functions

function float RangedAttackTime()
{
	return 0;
}

function bool RecommendRangedAttack()
{
	return false;
}

function bool FocusOnLeader()
{
	return false;
}

function bool OKToFire()  //NAC: implement in subclasses
{
	return true;
}

function FireHack(byte Mode);

// return true if weapon effect has splash damage (if significant)
// use by bot to avoid hurting self
// should be based on current firing Mode if active
function bool SplashDamage()
{
    return FireMode[Max(0,BotMode)].bSplashDamage;
}

// return true if weapon should be fired to take advantage of splash damage
// For example, rockets should be fired at enemy feet
function bool RecommendSplashDamage()
{
    return FireMode[Max(0,BotMode)].bRecommendSplashDamage;
}

function float GetDamageRadius()
{
    if (FireMode[Max(0,BotMode)].ProjectileClass == None)
        return 0;
    else
        return FireMode[Max(0,BotMode)].ProjectileClass.default.DamageRadius;
}

// Repeater weapons like minigun should be 0.99, other weapons based on likelihood
// of firing again right away
function float RefireRate()
{
    return FireMode[Max(0,BotMode)].BotRefireRate * FireRateAtten;
}

simulated function bool IsAutomatic()
{
	return m_bIsAutomatic;
}

simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
    local int i;
    local string T;
    local name Anim;
    local float frame,rate;

    Canvas.SetDrawColor(0,255,0);
    Canvas.DrawText("WEAPON "$GetItemName(string(self)), false, 0.9, 0.9);
    YPos += YL;
    Canvas.SetPos(4,YPos);

    T = "     STATE: "$GetStateName()$" Timer: "$TimerCounter;

    Canvas.DrawText(T, false, 0.9, 0.9);
    YPos += YL;
    Canvas.SetPos(4,YPos);

    if ( DrawType == DT_StaticMesh )
        Canvas.DrawText("     StaticMesh "$GetItemName(string(StaticMesh))$" AmbientSound "$AmbientSound, false, 0.9, 0.9);
    else
        Canvas.DrawText("     Mesh "$GetItemName(string(Mesh))$" AmbientSound "$AmbientSound, false, 0.9, 0.9);
    YPos += YL;
    Canvas.SetPos(4,YPos);
    if ( Mesh != None )
    {
        // mesh animation
        GetAnimParams(0,Anim,frame,rate);
        T = "     AnimSequence "$Anim$" Frame "$frame$" Rate "$rate;
        if ( bAnimByOwner )
            T= T$" Anim by Owner";

        Canvas.DrawText(T, false, 0.9, 0.9);
        YPos += YL;
        Canvas.SetPos(4,YPos);
    }

    for ( i=0; i<NUM_FIRE_MODES; i++ )
    {
        if ( FireMode[i] == None )
        {
            Canvas.DrawText("NO FIREMODE "$i, false, 0.9, 0.9);
            YPos += YL;
            Canvas.SetPos(4,YPos);
        }
        else
            FireMode[i].DisplayDebug(Canvas,YL,YPos);

        if ( Ammo[i] == None )
        {
            Canvas.DrawText("NO AMMO "$i, false, 0.9, 0.9);
            YPos += YL;
            Canvas.SetPos(4,YPos);
        }
        else
            Ammo[i].DisplayDebug(Canvas,YL,YPos);
    }
}

simulated function Weapon RecommendWeapon( out float rating, optional bool bForceIfLast )
{
    local Weapon Recommended;
    local float oldRating;

    if( (Instigator == None) || (Instigator.Controller == None) )
        rating = -2;
    else
        rating = RateSelf() + Instigator.Controller.WeaponPreference(self);

    if ( inventory != None )
    {
        Recommended = inventory.RecommendWeapon(oldRating);
        if ( (Recommended != None) && (oldRating > rating) )
        {
            rating = oldRating;
            return Recommended;
        }
    }
    return self;
}

function SetAITarget(Actor T);

/* BestMode()
choose between regular or alt-fire
*/
function byte BestMode()
{
	if ( Instigator.Controller.bFire != 0 )
		return 0;
	else if ( Instigator.Controller.bAltFire != 0 )
		return 1;
	if ( FRand() < 0.5 )
		return 1;
	return 0;
}

/* BotFire()
called by NPC firing weapon. Weapon chooses appropriate firing Mode to use (typically no change)
bFinished should only be true if called from the Finished() function
FiringMode can be passed in to specify a firing Mode (used by scripted sequences)
*/
/*function bool BotFire(bool bFinished, optional name FiringMode)
{
    local int newmode;
    local Controller C;

    C = Instigator.Controller;
	newMode = BestMode();

    if ( newMode == BotMode && FireMode[newMode].bIsFiring )
        return true;

    if ( !ReadyToFire(newMode) || ClientState != WS_ReadyToFire )
		return false;

    if ( newMode == 0 )
    {
        C.bFire = 1;
        C.bAltFire = 0;
    }
    else
    {
        C.bFire = 0;
        C.bAltFire = 1;
    }

    if ( BotMode != -1 )
            StopFire(BotMode);

    StartFire(NewMode);

    BotMode = NewMode;

    return true;
}*/
function bool BotFire(bool bFinished, optional name FiringMode)
{
    local int newmode;
    local Controller C;

    C = Instigator.Controller;
	newMode = BestMode();

	if ( newMode == 0 )
	{
		C.bFire = 1;
		C.bAltFire = 0;
	}
	else
	{
		C.bFire = 0;
		C.bAltFire = 1;
	}

	if ( bFinished )
		return true;

    if ( FireMode[BotMode].bIsFiring )
		StopFire(BotMode);

    if ( !ReadyToFire(newMode) || ClientState != WS_ReadyToFire || ClientState == WS_Reloading )
		return false;

    StartFire(NewMode);
    BotMode = NewMode;
    return true;
}


// this returns the actual projectile spawn location or trace start
simulated function vector GetFireStart(vector X, vector Y, vector Z)
{
    return FireMode[Max(0,BotMode)].GetFireStart(X,Y,Z);
}

simulated function float AmmoStatus() // returns float value for ammo amount
{
    if (Ammo[0] == None)
        return 0.0;
    else
	    return float(Ammo[0].AmmoAmount) / float(Ammo[0].MaxAmmo);
}

// need to figure out modified rating based on enemy/tactical situation
simulated function float RateSelf()
{
    if ( !HasAmmo() )
        CurrentRating = -2;
	else
		CurrentRating = Instigator.RateWeapon(self);
	return CurrentRating;
}

function float GetAIRating()
{
	return AIRating;
}

// tells bot whether to charge or back off while using this weapon
function float SuggestAttackStyle()
{
    return 0.0;
}

// tells bot whether to charge or back off while defending against this weapon
function float SuggestDefenseStyle()
{
    return 0.0;
}

// return true if recommend jumping while firing to improve splash damage (by shooting at feet)
// true for R.L., for example
function bool SplashJump()
{
    return FireMode[Max(0,BotMode)].bSplashJump;
}

simulated function DrawCrossHair( canvas Canvas)
{
	local float XLength;

	if ( CrossHair == None )
		return;
	XLength = 32.0;
	Canvas.bNoSmooth = False;
	Canvas.SetPos(0.503 * (Canvas.ClipX - XLength), 0.504 * (Canvas.ClipY - XLength));
	Canvas.Style = ERenderStyle.STY_Translucent;
	Canvas.SetDrawColor(255,255,255);
	Canvas.DrawTile(CrossHair, XLength, XLength, 0, 0, 32, 32);
	Canvas.bNoSmooth = True;
	Canvas.Style = Style;
}

// return false if out of range, can't see target, etc.
function bool CanAttack(Actor Other)
{
    local float Dist, CheckDist;
    local vector HitLocation, HitNormal,X,Y,Z, projStart;
    local actor HitActor;
    local int m;
	local bool bInstantHit;

    if ( (Instigator == None) || (Instigator.Controller == None) )
        return false;

    // check that target is within range
    Dist = VSize(Instigator.Location - Other.Location);
    if ( (Dist > FireMode[0].MaxRange()) && (Dist > FireMode[1].MaxRange()) )
        return false;

    // check that can see target
    if ( !Instigator.Controller.LineOfSightTo(Other) )
        return false;

    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
		if ( FireMode[m].bInstantHit )
			bInstantHit = true;
		else
		{
			CheckDist = FMax(CheckDist, 0.5 * FireMode[m].ProjectileClass.Default.Speed);
	        CheckDist = FMax(CheckDist, 300);
	        CheckDist = FMin(CheckDist, VSize(Other.Location - Location));
		}
	}
    // check that would hit target, and not a friendly
    GetAxes(Instigator.Controller.Rotation, X,Y,Z);
    projStart = GetFireStart(X,Y,Z);
    if ( bInstantHit )
        HitActor = Trace(HitLocation, HitNormal, Other.Location + Other.CollisionHeight * vect(0,0,0.8), projStart, true);
    else
    {
        // for non-instant hit, only check partial path (since others may move out of the way)
        HitActor = Trace(HitLocation, HitNormal,
                projStart + CheckDist * Normal(Other.Location + Other.CollisionHeight * vect(0,0,0.8) - Location),
                projStart, true);
    }

    if ( (HitActor == None) || (HitActor == Other) || (Pawn(HitActor) == None)
		|| (Pawn(HitActor).Controller == None) || !Instigator.Controller.SameTeamAs(Pawn(HitActor).Controller) )
        return true;

    return false;
}


//=================================================================

simulated function PostNetBeginPlay()
{
    local int m;

    Super.PostNetBeginPlay();

    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
        if (FireModeClass[m] != None)
        {
            FireMode[m] = Spawn(FireModeClass[m], self);
            FireMode[m].ThisModeNum = m;
            FireMode[m].Weapon = self;
            FireMode[m].Instigator = Instigator;
        }
    }

	m_anExtendedActor = Spawn( class'AttachedPart', self );
	if (Level.NetMode == NM_StandAlone)
	{
		if (((Instigator != None) && (Instigator.m_fFingerMissing)) || Level.bHartsockWounded)
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_bandage' );
		}
		else
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands' );
		}
	}
	else
	{
		ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_MP' );
	}
}

simulated event Destroyed()
{
    local int m;

    AmbientSound = None;

    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
        if (FireMode[m] != None)
        {
            FireMode[m].Weapon = None;
            FireMode[m].Destroy();
            FireMode[m] = None;
        }
        if (Ammo[m] != None)
        {
            Ammo[m].Destroy();
            Ammo[m] = None;
        }
    }

	Instigator = None;  // prevent references to/in destroyed objects

    super.Destroyed();
}

simulated function Reselect()
{
}

simulated function SetHand(float InHand)
{
    Hand = InHand;
}

// GBX:naj - removed 8/6/03 - useless function.
simulated function GetViewAxes( out vector xaxis, out vector yaxis, out vector zaxis )
{
    if ( Instigator.Controller == None )
        GetAxes( Instigator.Rotation, xaxis, yaxis, zaxis );
    else
        GetAxes( Instigator.Controller.Rotation, xaxis, yaxis, zaxis );
}

simulated function vector GetEffectStart()
{
    local Vector X,Y,Z;

    // jjs - this function should actually never be called in third person views
    // any effect that needs a 3rdp weapon offset should figure it out itself

    // 1st person
    if (Instigator.IsFirstPerson())
    {
        //GetViewAxes(X, Y, Z);
		GetAxes( Instigator.GetViewRotation(), X, Y, Z );
        return (Instigator.Location +
            Instigator.CalcDrawOffset(self) +
            EffectOffset.X * X +
            EffectOffset.Y * Y +
            EffectOffset.Z * Z);
    }
    // 3rd person
    else
    {
		log("Attempt to call GetEffectStart() with a 3rd person Pawn.", 'ScriptWarning');
        /*
		GetViewAxes(X, Y, Z);
        return (Instigator.Location +
            Instigator.EyeHeight*Vect(0,0,0.5) +
            Vector(Instigator.Rotation) * 40.0);
		*/
    }
}

simulated function IncrementFlashCount(int Mode)
{
	local WeaponAttachment WA;
    if ( ThirdPersonActor.IsA('WeaponAttachment') )
    {
		WA = WeaponAttachment(ThirdPersonActor);
        WA.FiringMode = Mode;
        ThirdPersonActor.NetUpdateTime = Level.TimeSeconds - 1;
        WA.FlashCount++;
        WA.ThirdPersonEffects();
    }
}

simulated function ZeroFlashCount(int Mode)
{
	local WeaponAttachment WA;
    if ( ThirdPersonActor != None && ThirdPersonActor.IsA('WeaponAttachment') )
    {
		WA = WeaponAttachment(ThirdPersonActor);
        WA.FiringMode = Mode;
        ThirdPersonActor.NetUpdateTime = Level.TimeSeconds - 1;
        WA.FlashCount = 0;
        WA.ThirdPersonEffects();
    }
}

simulated function Weapon WeaponChange( byte F, bool bSilent, optional Inventory LastCheck )
{
    local Weapon newWeapon;

    if ( InventoryGroup == F )
    {
        if ( !HasAmmo() )
        {
            if ( Inventory == None )
                newWeapon = None;
            else
                newWeapon = Inventory.WeaponChange(F, bSilent, LastCheck);

            if ( !bSilent && (newWeapon == None) && Instigator.IsHumanControlled() )
            {
                Instigator.ClientMessage( ItemName$MessageNoAmmo );
            }

            return newWeapon;
        }
        else
            return self;
    }
    else if ( Inventory == None )
        return None;
    else
        return Inventory.WeaponChange(F, bSilent, LastCheck);
}

simulated function Weapon PrevWeapon(Weapon CurrentChoice, Weapon CurrentWeapon)
{
    if ( HasAmmo() )
    {
        if ( (CurrentChoice == None) )
        {
            if ( CurrentWeapon != self )
                CurrentChoice = self;
        }
        else if ( InventoryGroup == CurrentChoice.InventoryGroup )
        {
            if ( InventoryGroup == CurrentWeapon.InventoryGroup )
            {
                if ( (GroupOffset < CurrentWeapon.GroupOffset)
                    && (GroupOffset > CurrentChoice.GroupOffset) )
                    CurrentChoice = self;
            }
            else if ( GroupOffset > CurrentChoice.GroupOffset )
                CurrentChoice = self;
        }
        else if ( InventoryGroup > CurrentChoice.InventoryGroup )
        {
            if ( (InventoryGroup < CurrentWeapon.InventoryGroup)
                || (CurrentChoice.InventoryGroup > CurrentWeapon.InventoryGroup) )
                CurrentChoice = self;
        }
        else if ( (CurrentChoice.InventoryGroup > CurrentWeapon.InventoryGroup)
                && (InventoryGroup < CurrentWeapon.InventoryGroup) )
            CurrentChoice = self;
    }
    if ( Inventory == None )
        return CurrentChoice;
    else
        return Inventory.PrevWeapon(CurrentChoice,CurrentWeapon);
}

simulated function Weapon NextWeapon(Weapon CurrentChoice, Weapon CurrentWeapon)
{
    if ( HasAmmo() )
    {
        if ( (CurrentChoice == None) )
        {
            if ( CurrentWeapon != self )
                CurrentChoice = self;
        }
        else if ( InventoryGroup == CurrentChoice.InventoryGroup )
        {
            if ( InventoryGroup == CurrentWeapon.InventoryGroup )
            {
                if ( (GroupOffset > CurrentWeapon.GroupOffset)
                    && (GroupOffset < CurrentChoice.GroupOffset) )
                    CurrentChoice = self;
            }
            else if ( GroupOffset < CurrentChoice.GroupOffset )
                CurrentChoice = self;
        }

        else if ( InventoryGroup < CurrentChoice.InventoryGroup )
        {
            if ( (InventoryGroup > CurrentWeapon.InventoryGroup)
                || (CurrentChoice.InventoryGroup < CurrentWeapon.InventoryGroup) )
                CurrentChoice = self;
        }
        else if ( (CurrentChoice.InventoryGroup < CurrentWeapon.InventoryGroup)
                && (InventoryGroup > CurrentWeapon.InventoryGroup) )
            CurrentChoice = self;
    }
    if ( Inventory == None )
        return CurrentChoice;
    else
        return Inventory.NextWeapon(CurrentChoice,CurrentWeapon);
}


function HolderDied()
{
    local int m;

    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
        if (FireMode[m].bIsFiring)
        {
            StopFire(m);
            if (FireMode[m].bFireOnRelease)
                FireMode[m].ModeDoFire();
        }
    }
}

simulated function bool CanThrow()
{
    return (bCanThrow && (ClientState == WS_ReadyToFire || Level.NetMode == NM_DedicatedServer) && (ClientState != WS_Reloading));
}

function DropFrom( vector StartLocation )
{
    local int m;
	local Pickup Pickup;
	local vector impulseVector;

// GBX:PAD: Removing the HasAmmo check because, if there is no ammo in this weapon, we should be able to throw it down
// Since we probably don't want it.
//    if (!bCanThrow || !HasAmmo())
    if (!bCanThrow)
        return;

    ClientWeaponThrown();

    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
        if (FireMode[m].bIsFiring)
            StopFire(m);
    }

	if ( Instigator != None )
	{
		DetachFromPawn(Instigator);
	}

	Log( "****SJP: Dropped weapon: Spawning pickup class "$PickupClass, 'SJP' );

	Pickup = Spawn(PickupClass,,,StartLocation, Pawn(Owner).Rotation );

	// If this did not spawn, then lets try again, but we will move it up some.
	if (Pickup == None)
	{
		log ("Dropped weapon: Failed to spawn pickup class " $PickupClass$ ".  Respawning", 'CRG');
		Pickup = Spawn(PickupClass,,,StartLocation + vect(0,0,200), Pawn(Owner).Rotation );
		if (Pickup == None)
			log("Dropped weapon: 2nd attempt to spawn " $PickupClass$ " failed.  Not Spawing",'CRG');
	}

	if ( Pickup != None )
	{
    	Pickup.InitDroppedPickupFor(self);

		// Turn on physics in single player
		if ( Level.NetMode == NM_StandAlone || bMpKarmaWeaponDrops )
		{
			if( Pawn(Owner).IsFirstPerson() )
			{
				impulseVector = Velocity;
			}
			else
			{
				impulseVector = vect(0,0,0);
			}

			Pickup.AddPhysics( Pawn(Owner), impulseVector );
		}

        if (WeaponPickup(Pickup) != None)
        {
			if (Instigator.Health > 0)
				WeaponPickup(Pickup).bThrown = true;

			WeaponPickup(Pickup).AmmoAmount[0] = Ammo[0].AmmoAmount;
			WeaponPickup(Pickup).ClipAmount[0] = ClipAmt;
        }
    }

    Destroy();
}

simulated function ClientWeaponThrown()
{
    local int m;

    AmbientSound = None;

    if( Level.NetMode != NM_Client )
        return;

    Instigator.DeleteInventory(self);
    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
        if (Ammo[m] != None)
        {
            Instigator.DeleteInventory(Ammo[m]);
        }
    }
}

function bool GiveTo(Pawn Other, optional Pickup Pickup)
{
    local int m;
    local weapon w;
    local bool bPossiblySwitch, bGiveDefaultAmmo;
	local int nGive;
	local bool bLoaded;

    Instigator = Other;

    w = Weapon(Instigator.FindInventoryType(class));
    if (w == None)
    {
        Super.GiveTo(Other);
        bPossiblySwitch = true;
    }
    else
    {
        if (!W.HasAmmo())
            bPossiblySwitch = true;
    }

    if ( PlayerController(Instigator.Controller) != None && PlayerController(Instigator.Controller).bNeverSwitchOnPickup )
        bPossiblySwitch = false;

    if ( Pickup == None )
        bPossiblySwitch = true;

    for (m = 0; m < NUM_FIRE_MODES; m++)
    {
		bGiveDefaultAmmo = false;
		bLoaded = true;
        if (FireMode[m] != None)
        {
            FireMode[m].Instigator = Instigator;

            if (Pickup != None)
            {
                DroppedAmmoCount[m] = WeaponPickup(Pickup).AmmoAmount[m];
                if ((m == 0) && (WeaponPickup(Pickup).ClipAmount[m] > 0))
					ClipAmt = WeaponPickup(Pickup).ClipAmount[m];
				if ((m == 0) && (DroppedAmmoCount[m] == 0) && (WeaponPickup(Pickup).ClipAmount[m] == 0))
					bLoaded = false;
            }

			if (DroppedAmmoCount[m] == 0)
				bGiveDefaultAmmo = true;
			GiveAmmo(m);
			if (bGiveDefaultAmmo)
			{
				if (DefaultAmmoCount[m] > 0)
				{
					nGive = min( Ammo[m].MaxAmmo - Ammo[m].AmmoAmount, DefaultAmmoCount[m] );
					Ammo[m].AmmoAmount = Ammo[m].AmmoAmount + nGive;
					DefaultAmmoCount[m] = DefaultAmmoCount[m] - nGive;
				}
			}
			if (!bLoaded)
			{
				Ammo[m].AmmoAmount = 0;
				ClipAmt = 0;
			}
        }
    }
/*
	for (m = 0; m < NUM_FIRE_MODES; m++)
	{
		if ((DefaultAmmoCount[m] > 0) && (DroppedAmmoCount[m] == 0))
		{
			nGive = min( Ammo[m].MaxAmmo - Ammo[m].AmmoAmount, DefaultAmmoCount[m] );
			Ammo[m].AmmoAmount = Ammo[m].AmmoAmount + nGive;
			DefaultAmmoCount[m] = DefaultAmmoCount[m] - nGive;
		}
	}
*/
    ClientWeaponSet(bPossiblySwitch);
    
    //SDJ 06/08/2004: The server needs to a bit more management of this state for a client's weapons.
    if ((Role == ROLE_Authority) && (ClientState == WS_None) && (Instigator != None))
	{
		if (Instigator.IsLocallyControlled() == false)
		{
			ClientState = WS_Hidden;
		}
	}
	
	return true;
}

function GiveAmmo(int m)
{
    local bool bJustSpawnedAmmo;
    local int addAmount;

    if ( FireMode[m] != None && FireMode[m].AmmoClass != None )
    {
		if ( Instigator != None )
			Ammo[m] = Ammunition(Instigator.FindInventoryType(FireMode[m].AmmoClass));

        if ( Ammo[m] == None )
        {
            Ammo[m] = Spawn(FireMode[m].AmmoClass, FireMode[m]);
			if ( Instigator != None )
				Instigator.AddInventory(Ammo[m]);
            bJustSpawnedAmmo = true;
        }

        if (bJustSpawnedAmmo || m == 0)
        {
            if (DroppedAmmoCount[m] > 0)
            {
                addAmount = DroppedAmmoCount[m];
                DroppedAmmoCount[m] = 0;
            }
            else
            {
                addAmount = Ammo[m].InitialAmount;
            }

            Ammo[m].AddAmmo(addAmount);
            Ammo[m].GotoState('');
        }
    }
}

simulated function ClientWeaponSet(bool bPossiblySwitch)
{
    local int Mode;

    Instigator = Pawn(Owner);

    bPendingSwitch = bPossiblySwitch;

    if( Instigator == None )
    {
        GotoState('PendingClientWeaponSet');
        return;
    }

    for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
    {
        if( FireModeClass[Mode] != None )
        {
            if( ( FireMode[Mode] == None ) || ( FireMode[Mode].AmmoClass != None ) && ( Ammo[Mode] == None ) )
            {
                GotoState('PendingClientWeaponSet');
                return;
            }
        }

		if (FireMode[Mode] != None)
			FireMode[Mode].Instigator = Instigator;
    }

    ClientState = WS_Hidden;
    GotoState('Hidden');

    if( Level.NetMode == NM_DedicatedServer || !Instigator.IsHumanControlled() )
        return;

    if( Instigator.Weapon == self || Instigator.PendingWeapon == self ) // this weapon was switched to while waiting for replication, switch to it now
    {
        if (Instigator.PendingWeapon != None)
		{
            Instigator.ChangedWeapon();
		}
        else
        {
            BringUp();
        }
        return;
    }

	if( Instigator.PendingWeapon != None && Instigator.PendingWeapon.bForceSwitch ){    
		return;
	}

    if( Instigator.Weapon == None )
    {
        Instigator.PendingWeapon = self;
        Instigator.ChangedWeapon();
    }
    else if ( bPossiblySwitch )
    {
        if ( Instigator.PendingWeapon != None )
        {
            if ( RateSelf() > Instigator.PendingWeapon.RateSelf() )
            {
                Instigator.PendingWeapon = self;
                Instigator.Weapon.PutDown();
            }
        }
        else if ( RateSelf() > Instigator.Weapon.RateSelf() )
        {
            Instigator.PendingWeapon = self;
            Instigator.Weapon.PutDown();
        }
    }
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    if (ClientState == WS_Hidden)
    {
        PlayOwnedSound(SelectSound, SLOT_Interact, 0.5,,,, false);

        if (Instigator.IsLocallyControlled())
        {
            if (HasAnim(SelectAnim))
			{
                PlayAnim(SelectAnim, SelectAnimRate, 0.0);
			}
        }
        if (Level.NetMode == NM_StandAlone)
        {
			if (((Instigator != None) && (Instigator.m_fFingerMissing)) || Level.bHartsockWounded)
			{
				ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_bandage' );
			}
			else
			{
				ExtendedAttachment( m_anExtendedActor, 'hands', 'hands' );
			}
		}
		else
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_MP' );
		}
        
//        if (WeaponAttachment(ThirdPersonActor) != None)
//			IncrementFlashCount(WeaponAttachment(ThirdPersonActor).WEAP_StateDeploy);
        ClientState = WS_BringUp;
        
        SetTimer(SelectAnimReadyDelay, false);
    }
    if (WeaponAttachment(ThirdPersonActor) != None)
		WeaponAttachment( ThirdPersonActor ).SetupInstigatorProperties();
}

simulated function bool PutDown()
{
    local int Mode;

    if (ClientState == WS_BringUp || ClientState == WS_ReadyToFire)
    {
        if (Instigator.PendingWeapon == None || !Instigator.PendingWeapon.bForceSwitch)
        {
            for (Mode = 0; Mode < NUM_FIRE_MODES; Mode++)
            {
                if (FireMode[Mode].bFireOnRelease && FireMode[Mode].bIsFiring)
                    return false;
            }
        }

        if (Instigator.IsLocallyControlled())
        {
            for (Mode = 0; Mode < NUM_FIRE_MODES; Mode++)
            {
                if (FireMode[Mode].bIsFiring)
                    ClientStopFire(Mode);
            }

			if (Instigator.Controller.IsA('PlayerController') && (PlayerController(Instigator.Controller).GameReplicationInfo.GameType == GT_Multiplayer))
			{
				if (ClientState != WS_BringUp && HasAnim(PutDownAnimQuick))
				{
					PlayAnim(PutDownAnimQuick, PutDownAnimQuickRate, 0.0);
				}
				else
				{
					if (ClientState != WS_BringUp && HasAnim(PutDownAnim))
					{
						PlayAnim(PutDownAnim, PutDownAnimRate, 0.0);
					}
				}
			}
			else
			{
				if (ClientState != WS_BringUp && HasAnim(PutDownAnim))
				{
					PlayAnim(PutDownAnim, PutDownAnimRate, 0.0);
				}
			}
        }

//        if (WeaponAttachment(ThirdPersonActor) != None)
//			IncrementFlashCount(WeaponAttachment(ThirdPersonActor).WEAP_StateHolster);
			
        ClientState = WS_PutDown;

		if (Instigator.Controller.IsA('PlayerController') && (PlayerController(Instigator.Controller).GameReplicationInfo.GameType == GT_Multiplayer))
		{
			if (HasAnim(PutDownAnimQuick))
			{
				SetTimer(PutDownAnimQuickReadyDelay, false);
			}
			else
			{
				SetTimer(PutDownAnimReadyDelay, false);
			}
		}
		else
		{
			SetTimer(PutDownAnimReadyDelay, false);
		}
    }
    return true; // return false if preventing weapon switch
}

simulated function bool DisarmWeapon( name BoneName )
{
    return false; // return false if preventing weapon switch
}

simulated function bool RearmWeapon( name BoneName )
{
	return false;
}

/*
simulated function Tick(float dt)
{
    if ((FireMode[0].bIsFiring || FireMode[1].bIsFiring) && Instigator.Weapon != self)
    {
        log(self@"firing while not active");
    }
}*/

simulated function Fire(float F)
{
}

simulated function AltFire(float F)
{
}

simulated function MeleeFire(float F)
{
}

simulated function PlayMeleeStrikeSound( Pawn Attacker );
simulated function PlayMeleeSwooshSound( Pawn Attacker );

simulated event WeaponTick(float dt); // only called on currently held weapon

// amb ---
simulated function OutOfAmmo()
{
	// GBX:PAD: I've moved this up since the server needs to worry about this also, so this weapon isn't locally
	// controlled for them.
	if (m_fDestroyWhenEmpty)
	{
		m_fDestroyAfterSwitch = true;
	}
	
    if (!Instigator.IsLocallyControlled())
        return;

    if (HasAmmo())
        return;

	DoAutoSwitch();
}

simulated function DoAutoSwitch()
{
    Instigator.Controller.SwitchToBestWeapon();
}
// --- amb

//// client only ////
simulated event ClientStartFire(int Mode)
{
    if (!Pawn(Owner).Controller.CanFire())
        return;

    if (Role < ROLE_Authority)
    {
        if (StartFire(Mode))
        {
            //Log("ClientStartFire"@Level.TimeSeconds);
            ServerStartFire(Mode);
        }
    }
    else
    {
        StartFire(Mode);
    }
}

simulated event ClientStopFire(int Mode)
{
    if (Role < ROLE_Authority)
    {
        //Log("ClientStopFire"@Level.TimeSeconds);
        StopFire(Mode);
    }
    ServerStopFire(Mode);
}

//// server only ////
event ServerStartFire(byte Mode)
{
    if (FireMode[Mode].NextFireTime > Level.TimeSeconds + FireMode[Mode].PreFireTime)
    {
        if (!FireMode[Mode].bIsFiring)
        {
            //log("Start Delayed");
            FireMode[Mode].bServerDelayStartFire = true;
        }
    }
    else if (StartFire(Mode))
    {
        //Log("ServerStartFire"@Level.TimeSeconds);
        FireMode[Mode].ServerStartFireTime = Level.TimeSeconds;
    }
}

function ServerStopFire(byte Mode)
{
    // if a stop was received on the same frame as a start then we need to delay the stop for one frame
    if (FireMode[Mode].bServerDelayStartFire || FireMode[Mode].ServerStartFireTime == Level.TimeSeconds)
    {
        //log("Stop Delayed");
        FireMode[Mode].bServerDelayStopFire = true;
    }
    else
    {
        //Log("ServerStopFire"@Level.TimeSeconds);
        StopFire(Mode);
    }
}

simulated function bool ReadyToFire(int Mode)
{
    local int alt;

    if (Mode == 0)
        alt = 1;
    else
        alt = 0;


       	if ( Level.bUseLegacyReadyToFire )
		{
		// GBX:naj - original code path
		if ( (FireMode[alt].bModeExclusive && FireMode[alt].bIsFiring)		
			|| (FireMode[Mode].NextFireTime > Level.TimeSeconds + FireMode[Mode].PreFireTime) 
			|| !FireMode[Mode].AllowFire() )
		{
			return false;
		}
		}
		else
		{
		// GBX:naj - new code path
		if ( (FireMode[alt].bModeExclusive && FireMode[alt].bIsFiring)		
			|| (FireMode[Mode].NextFireTime > Level.TimeSeconds + FireMode[Mode].PreFireTime) 
			|| !FireMode[Mode].ReadyToFire() )
		{
			return false;
		}
    }

	return true;
}

simulated function bool CanPlaySignalAnim()
{
    if ( ( (FireMode[1].bModeExclusive && FireMode[1].bIsFiring) ||
		   (FireMode[2].bModeExclusive && FireMode[2].bIsFiring) ||
		   (FireMode[0].NextFireTime < Level.TimeSeconds + FireMode[0].PreFireTime) ) &&
		   (m_flDrawOffset < 70)		// -BB If we are to close to a wall we don't play hand signals
       )
	{
		if (ClientState == WS_ReadyToFire)
		{
			return true;
		}
	}
	
	return false;
}

//// client & server ////
simulated function bool StartFire(int Mode)
{
    local int alt;

    //if (FireMode[Mode].bIsFiring)
    //    return true;

    if (!ReadyToFire(Mode))
        return false;

    if (Mode == 0)
        alt = 1;
    else
        alt = 0;

	if ((Mode == 0) && !AlwaysAutoReload())
	{
		if (NeedsToReload() && !bDelayReloading)
		{
			if ( !AlwaysAutoReload() && !(Instigator.Controller.ReloadAfterWeaponFire()))
			{
				FireMode[Mode].PlayDryFire();
			}
			else if (ClientState != WS_Reloading)
			{
				ClientForceReload();
//				FireMode[Mode].PlayReloading();
			}
			return false;
		}
	}
	
    FireMode[Mode].bIsFiring = true;
    FireMode[Mode].NextFireTime = Level.TimeSeconds + FireMode[Mode].PreFireTime;

    if (FireMode[alt].bModeExclusive)
    {
        // prevents rapidly alternating fire modes
        FireMode[Mode].NextFireTime = FMax(FireMode[Mode].NextFireTime, FireMode[alt].NextFireTime);
    }

    if (Instigator.IsLocallyControlled())
    {
        if (FireMode[Mode].PreFireTime > 0.0 || FireMode[Mode].bFireOnRelease)
        {
            FireMode[Mode].PlayPreFire();
        }
        FireMode[Mode].FireCount = 0;
    }

    return true;
}

simulated event StopFire(int Mode)
{

    //if (!FireMode[Mode].bIsFiring)
    //    return;

    if (Instigator.IsLocallyControlled() && !FireMode[Mode].bFireOnRelease)
    {
        FireMode[Mode].PlayFireEnd();
    }
    FireMode[Mode].bIsFiring = false;
    FireMode[Mode].StopFiring();
	if (!FireMode[Mode].bFireOnRelease && ClientState == WS_ReadyToFire){  //NAC: added check of clientstate to make sure we are ready to fire before we go off and zero out everything!

			ZeroFlashCount(Mode);
	}
}



simulated function Timer()
{
	local int Mode;

    if (ClientState == WS_BringUp)
    {
		for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
	       FireMode[Mode].InitEffects();

		WeaponAttachment( ThirdPersonActor ).SetupInstigatorProperties();
        ClientState = WS_ReadyToFire;
		PlayIdle(); // This must be after setting the client state!
	}
    else if (ClientState == WS_PutDown)
    {
		/*	GBX:naj - removed 10/30/03 - This code was preventing pawns from
		// putting down their weapons unless they had another weapon waiting.
		// MG42 assistants need to put down their weapons with no pending weapon.
		//
		if ( Instigator.PendingWeapon == None )
		{
			PlayIdle();
			ClientState = WS_ReadyToFire;
			PlayIdle(); // This must be after setting the client state!
		}
		else
		{
		*/
			ClientState = WS_Hidden;
			Instigator.ChangedWeapon();
			for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
				FireMode[Mode].DestroyEffects();
		//}
    }
}


simulated function bool IsFiring() // called by Pawn animation, mostly
{
    return  ( ClientState == WS_ReadyToFire && (FireMode[0].IsFiring() || FireMode[1].IsFiring() || FireMode[2].IsFiring()) );
}

simulated function bool IsReloading() // called by Pawn animation, mostly
{
    return  ( ClientState == WS_Reloading );
}

//NAC: added accessor function
function bool IsThrowingGrenade()
{
	return (ClientState == WS_ThrowGrenade );
}
  	 
function bool IsRapidFire() // called by Pawn animation
{
    if (FireMode[1] != None && FireMode[1].bIsFiring)
        return FireMode[1].bPawnRapidFireAnim;
    else if (FireMode[0] != None)
        return FireMode[0].bPawnRapidFireAnim;
    else
        return false;
}

function bool IsAimed() // called by Pawn animation
{
    return true;
}

function ConsumeAmmo(int Mode, float load)
{
	if (Ammo[Mode] != None)
        Ammo[Mode].UseAmmo(int(load));
	ClipAmt -= min(ClipAmt, load);
}

function ReloadClip()
{
	if ((Ammo[0] != None) && (FireMode[0] != None))
	{
		if( Instigator.bUnloaded )	// RSC: if unlimited ammo cheat enabled, add back the used clip amount
			Ammo[0].AmmoAmount = Ammo[0].MaxAmmo;

		ClipAmt = min(AmmoClipSize, Ammo[0].AmmoAmount);
	}

	FireMode[0].bIsReloading = false;
}

simulated function bool NeedsToReload()
{
//	log(self$".NeedsToReload() - "$Ammo[0]$" - "$FireMode[0]$" - "$Ammo[0].AmmoAmount$" - "$FireMode[0].AmmoPerFire$" - "$bForceReload$" - "$AmmoClipSize$" - "$ClipAmt, 'pad');
	return ( ((Ammo[0] != None) && (FireMode[0] != None) && (Ammo[0].AmmoAmount >= FireMode[0].AmmoPerFire)) && (bForceReload || ((AmmoClipSize > 0) && (ClipAmt == 0))) );
}

// amb ---
simulated function bool HasAmmo()
{
    return ( (Ammo[0] != None && FireMode[0] != None && Ammo[0].AmmoAmount >= FireMode[0].AmmoPerFire)
          || (Ammo[1] != None && FireMode[0] != None && Ammo[1].AmmoAmount >= FireMode[0].AmmoPerFire) );

    /*return (FireMode[Mode] != None &&
            Ammo[Mode] != None &&
            Ammo[Mode].AmmoAmount >= FireMode[Mode].AmmoPerFire);*/
}
// --- amb


// called every time owner takes damage while holding this weapon - used by link gun and shield gun
function AdjustPlayerDamage( out int Damage, Pawn InstigatedBy, Vector HitLocation,
                             out Vector Momentum, class<DamageType> DamageType)
{
}

// Implemented in gbxWeapon.
simulated function NotifyThirdPersonReloadFinished() {}	

simulated function AnimEnd(int channel)
{
    local name anim;
    local float frame, rate;

    GetAnimParams(0, anim, frame, rate);

	if (ClientState == WS_ReadyToFire)
	{
		if ((FireMode[0] != None) && (anim == FireMode[0].FireAnim) && HasAnim(FireMode[0].FireEndAnim)) // rocket hack
		{
			PlayAnim(FireMode[0].FireEndAnim, FireMode[0].FireEndAnimRate, 0.0);
		}
		else if ((FireMode[1] != None) && (anim==FireMode[1].FireAnim) && HasAnim(FireMode[1].FireEndAnim))
		{
			PlayAnim(FireMode[1].FireEndAnim, FireMode[1].FireEndAnimRate, 0.0);
		}
		else if ((FireMode[0] == None || !FireMode[0].bIsFiring) && (FireMode[1] == None || !FireMode[1].bIsFiring))
		{
//			if (Instigator.Controller.ReloadAfterWeaponFire() && NeedsToReload() && !bDelayReloading)
//			{
//				FireMode[0].PlayReloading();
//			}
//			else
//			{
				PlayIdle();
//			}
		}
	}
	else if (ClientState == WS_Reloading)
	{
		ClientState = WS_ReadyToFire;
		PlayIdle();
		ReloadClip();
	}
	else
	{
		PlayIdle();
	}
	FireMode[0].bWaitForAnim = false;
	FireMode[1].bWaitForAnim = false;
	FireMode[2].bWaitForAnim = false;
}

simulated function PlayIdle()
{
    PlayAnim(IdleAnim[Rand(9)%3], IdleAnimRate, 0.2);
}

// GBX:naj - added 11/20/03.  Override me.
function InvalidateBurst() {}

state PendingClientWeaponSet
{
    simulated function Timer()
    {
        if ( Pawn(Owner) != None )
            ClientWeaponSet(bPendingSwitch);
    }

    simulated function BeginState()
    {
        SetTimer(0.05, true);
    }

    simulated function EndState()
    {
        SetTimer(0.0, false);
    }
}

state Hidden
{
}

function Actor GetHitEffectOwner()
{
    return None;
}

function bool CheckReflect( Vector HitLocation, out Vector RefNormal, int AmmoDrain )
{
    return false;
}

function DoReflectEffect(int Drain)
{

}

static function bool CollectStats()
{
    return true;
}

// amb ---
function bool HandlePickupQuery( pickup Item )
{
    local WeaponPickup wpu;

	if (class == Item.InventoryType)
    {
        wpu = WeaponPickup(Item);
        if (wpu != None)
            return !wpu.AllowRepeatPickup();
        else
            return false;
    }

    if ( Inventory == None )
		return false;

	return Inventory.HandlePickupQuery(Item);
}
/*
static simulated function StaticPreLoadData()
{
	Super.StaticPreLoadData();
    PreLoad(default.IconMaterial);
}
*/
// --- amb

/* Force reloading even though clip isn't empty.  Called by player controller exec function,
and implemented in idle state */
simulated function ForceReload()
{
	FireMode[0].PlayReloading();
}

function ServerForceReload()
{
	FireMode[0].PlayReloading();
}

simulated function ClientForceReload()
{
	if ((ClientState == WS_ReadyToFire) && (Ammo[0].AmmoAmount > 0))
	{
		if (Level.NetMode == NM_Client)
		{
			ServerForceReload();
		}
		FireMode[0].PlayReloading();
	}
}

simulated function PlayZoomIn()
{
	PlayAnim(ZoomInAnim, 1.0, 0.0);
	ClientState = WS_ZoomIn;
}

simulated function PlayZoomOut()
{
	PlayAnim(ZoomOutAnim, 1.0, 0.0);
	ClientState = WS_ZoomOut;
}

// GBX:naj - added 8/12/03
simulated function Vector GetMuzzleLocationWorld()
{
	if ( ThirdPersonActor.IsA('WeaponAttachment') )
	{
		return WeaponAttachment( ThirdPersonActor ).GetMuzzleLocationWorld();
	}
	else if ( Instigator != None )
	{
		return Instigator.Location + Instigator.EyePosition();
	}
	else
	{
		return Vect(0,0,0);
	}
}

// GBX:sjp - added 12/7/04
simulated function Vector GetChamberLocationWorld()
{
	if ( ThirdPersonActor.IsA('WeaponAttachment') )
	{
		return WeaponAttachment( ThirdPersonActor ).GetChamberLocationWorld();
	}
	else if ( Instigator != None )
	{
		return Instigator.Location + Instigator.EyePosition();
	}
	else
	{
		return Vect(0,0,0);
	}
}


// GBX:sjp - added 10/23/03
// Overrides Actor implementation
simulated function Coords GetAttachmentTagWorldCoords( Name TagName )
{
	local Coords TagCoords;

	if ( BoneTagExists( TagName ) )
	{
 		TagCoords = GetTagCoords( TagName );
 	}
 	else if ((m_anExtendedActor != None) && m_anExtendedActor.BoneTagExists( TagName ))
 	{
 		TagCoords = m_anExtendedActor.GetTagCoords( TagName );
 	}

	// Sine the weapon is rendered in an overlay at a different FOV than the world, we have to project the coordinates
	// to the DisplayFOV and back again to the 3d world FOV of the player
	if( Instigator.IsFirstPerson() && PlayerController(Instigator.Controller) != None )
	{
		TagCoords.Origin = InventoryAttachment(ThirdPersonActor).GetFOVLocation( TagCoords.Origin, DisplayFOV );
		//ScreenLoc = WorldToScreen( TagCoords.Origin, PlayerController(Instigator.Controller).Player, DisplayFOV );
		//TagCoords.Origin = InventoryAttachment(ThirdPersonActor).ScreenToWorld( ScreenLoc, PlayerController(Instigator.Controller).Player );
	}

	return TagCoords;
}


// GBX:naj - added 10/15/03
function DisableReload()
{
	bDelayReloading = true;
}

function EnableReload()
{
	bDelayReloading = false;
	if ( NeedsToReload() && !FireMode[0].bIsReloading )
	{
		FireMode[0].PlayReloading();
	}
}

// GBX:naj - added 1/13/04
simulated function DoMeleeAttack() {}

// GBX:PAD - This is a hook for the controller to use when setting fatigue on the weapon itself.
simulated native function SetFatigue( float flFatigue );

function StartOpBurst()
{
	if ( FireMode[0] != None )
		FireMode[0].StartOpBurst();
}

function StartBerserk()
{
	if ( FireMode[0] != None )
		FireMode[0].StartBerserk();
}

function StopBerserk()
{
	if ( FireMode[0] != None )
		FireMode[0].StopBerserk();
}

// This function should return true for weapons that auto-reload even if the players' preferences normally dictate otherwise.
function bool AlwaysAutoReload()
{
	return false;
}

function ActivateOracle()
{
}

function bool IsAmmoFull()
{
    if (Ammo[0].AmmoAmount < Ammo[0].MaxAmmo)
		return false;
	else
		return true;
}

function TopOffAmmo()
{
	GiveAmmo(Ammo[0].MaxAmmo - Ammo[0].AmmoAmount);
}

function bool AmmoMatches( Weapon aWeapon )
{
	return true;
}

defaultproperties
{
    DrawType=DT_Mesh
    Style=STY_Normal
    PlayerViewOffset=(X=0,Y=0,Z=0)
    InventoryGroup=1

    FireModeClass(0)=None
    FireModeClass(1)=None

    // animation //
    IdleAnim=Idle
    RestAnim=Rest
    AimAnim=Aim
    RunAnim=Run
    SelectAnim=Select
    PutDownAnim=Down

    IdleAnimRate=1.0
    RestAnimRate=1.0
    AimAnimRate=1.0
    RunAnimRate=1.0
    SelectAnimRate=1.0
    PutDownAnimRate=1.0
    PutDownAnimQuickRate=1.0

    // other useful stuff //
    MessageNoAmmo=" has no ammo"
    DisplayFOV=90.0
    bCanThrow=true

    AIRating=0.5
    CurrentRating=0.5

    AttachmentClass=class'WeaponAttachment';

    NetPriority=3.0
    ScaleGlow=1.5
    AmbientGlow=20
    MaxLights=6
    FireRateAtten=1.0

	bStationary=false
	m_eNextWeaponSoundSlot=SLOT_WeaponFire1
	m_bIsAutomatic=false

	m_flEncumberance=1.0
	m_flSiteEncumberance=0.4
	SelectAnimReadyDelay=0.5
	PutDownAnimReadyDelay=0.5
	PutDownAnimQuickReadyDelay=0.5

	bMpKarmaWeaponDrops=false
}
