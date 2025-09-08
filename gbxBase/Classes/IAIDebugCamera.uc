// abstract base class of gbxAI.AIDebugCamera.
//
class IAIDebugCamera extends Object
	native
	abstract
	transient;

cpptext
{
	virtual UBOOL IsActive();
}

simulated NotInShip function LoadResources();
simulated NotInShip function SetOwnerPlayerController( gbxPlayerController PC );
simulated function bool IsActive();
simulated NotInShip function ToggleActive();
simulated NotInShip function ToggleTeam();
simulated NotInShip function ToggleUnit();
simulated NotInShip function TogglePawn();
simulated NotInShip function ToggleEnemy();
simulated NotInShip function TogglePause();
simulated NotInShip function ToggleMode();
simulated NotInShip function ToggleZoom();
simulated NotInShip function PrevNodeOrEnemy();
simulated NotInShip function NextNodeOrEnemy();

simulated event Tick( float DeltaTime );

simulated function bool SpecialCalcView( out actor ViewActor, out vector CameraLocation, out rotator CameraRotation );
simulated NotInShip function DrawGBXHud( canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass );