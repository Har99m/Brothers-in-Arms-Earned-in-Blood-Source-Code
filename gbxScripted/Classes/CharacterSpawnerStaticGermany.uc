class CharacterSpawnerStaticGermany extends CharacterSpawnerGermany
	placeable;

#exec OBJ LOAD FILE=..\StaticMesh\s_military_de.usx

var (CharController) Name  MyNavPointName;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_de.static_pawn.static_pawn_de_standing_rifle", class'StaticMesh')));
}

function ConfigurePawn( Pawn newPawn )
{
	local gbxPawn gbxP;
	local ActorLite AL;
	local Name NodeTag;

	Super.ConfigurePawn( newPawn );

	if ( newPawn.IsA( 'gbxPawn' ) && MyNavPointName != '' )
	{
		gbxP = gbxPawn( newPawn );

		for (AL=Level.NavigationPointList; AL!=None; AL=AL.nextNavigationPoint)
		{
			if ( AL.bIsNavigationPointLite )
				NodeTag = NavigationPointLite( AL ).Tag;
			else
				NodeTag = NavigationPoint( AL ).Tag;

			if ( NodeTag == MyNavPointName )
			{
				gbxP.ClaimNavPoint( AL );
				break;
			}
		}
	}
}

defaultproperties
{
//	StaticMesh=StaticMesh's_military_de.static_pawn.static_pawn_de_standing_rifle'
	ControllerClass=class'gbxAI.StaticMind'
}
