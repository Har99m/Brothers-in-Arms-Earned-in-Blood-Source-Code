//=============================================================================
// PawnAnimInfoFinal88Loader - This has animations for the 88 Loader pawn.
//
//=============================================================================
class PawnAnimInfoFinal88Loader extends ItemPawnAnimInfo;




defaultproperties
{
	TurnLeftRelaxed=standing_turn_left_relaxed
	TurnRightRelaxed=standing_turn_right_relaxed
	TurnLeftCombatRelaxed=standing_turn_left_combat
	TurnRightCombatRelaxed=standing_turn_right_combat
	TurnLeftSighted=standing_turn_left
	TurnRightSighted=standing_turn_right

	WalkingForwardRelaxed=standing_walk
	WalkingForwardSighted=standing_walk_aimed_sighted
	WalkingForwardLimpLeft=standing_walk_limp_left_leg
	WalkingForwardLimpRight=standing_walk_limp_left_leg
	WalkingLeftRelaxed=standing_strafe_left_walk_relaxed
	WalkingLeftSighted=standing_strafe_left_walk_sighted
	WalkingRightRelaxed=standing_strafe_right_walk_relaxed
	WalkingRightSighted=standing_strafe_right_walk_sighted
	WalkingBackRelaxed=standing_walk_back
	WalkingBackSighted=standing_walk_back_aimed_sighted

	RunningForwardRelaxed=standing_run
	RunningForwardSighted=standing_run_aimed
	RunningForwardLimpLeft=standing_run_limp_left_leg
	RunningForwardLimpRight=standing_run_limp_left_leg
	RunningLeftRelaxed=standing_strafe_left_fast
	RunningLeftSighted=standing_strafe_left_fast
	RunningRightRelaxed=standing_strafe_right_fast
	RunningRightSighted=standing_strafe_right_fast
	RunningBackRelaxed=standing_run_back
	RunningBackSighted=standing_run_back_aimed
	//
	//StandingSprint=de_88_spotter_standing_idle
	//
	//IdleStandingNoCombat(0)=crouched_idle_relaxed_1
	//IdleStandingNoCombat(1)=crouched_idle_relaxed_2
	//IdleStandingNoCombat(2)=crouched_idle_relaxed_3
	//IdleStandingNoCombat(3)=crouched_idle_relaxed_4
	//IdleStandingNoCombat(4)=crouched_idle_relaxed_5
	//IdleStandingNoCombat(5)=crouched_idle_relaxed_1
	//IdleStandingNoCombat(6)=crouched_idle_relaxed_2

	//IdleStandingAlert(0)=crouched_idle_relaxed_1
	//IdleStandingAlert(1)=crouched_idle_relaxed_2
	//IdleStandingAlert(2)=crouched_idle_relaxed_3
	//IdleStandingAlert(3)=crouched_idle_relaxed_4
	//IdleStandingAlert(4)=crouched_idle_relaxed_5
	//IdleStandingAlert(5)=crouched_idle_relaxed_1
	//IdleStandingAlert(6)=crouched_idle_relaxed_2
	//
	//IdleStandingSighted(0)=crouched_idle_relaxed_1
	//IdleStandingSighted(1)=crouched_idle_relaxed_2
	//IdleStandingSighted(2)=crouched_idle_relaxed_3
	//IdleStandingSighted(3)=crouched_idle_relaxed_4
	//IdleStandingSighted(4)=crouched_idle_relaxed_5
	//IdleStandingSighted(5)=crouched_idle_relaxed_1
	//IdleStandingSighted(6)=crouched_idle_relaxed_2

	IdleStandingNoCombat(0)=standing_idle_relaxed_1
	IdleStandingNoCombat(1)=standing_idle_relaxed_2
	IdleStandingNoCombat(2)=standing_idle_relaxed_3
	IdleStandingNoCombat(3)=standing_idle_relaxed_4
	IdleStandingNoCombat(4)=standing_idle_relaxed_5
	IdleStandingNoCombat(5)=standing_idle_relaxed_6
	IdleStandingNoCombat(6)=standing_idle_relaxed_7

	IdleStandingAlert(0)=standing_idle_combat_1
	IdleStandingAlert(1)=standing_idle_combat_2
	IdleStandingAlert(2)=standing_idle_combat_3
	IdleStandingAlert(3)=standing_idle_combat_4
	IdleStandingAlert(4)=standing_idle_combat_1//standing_idle_combat_5
	IdleStandingAlert(5)=standing_idle_combat_2//standing_idle_combat_6
	IdleStandingAlert(6)=standing_idle_combat_3//standing_idle_combat_7
	
	IdleStandingSighted(0)=standing_idle_combat_1
	IdleStandingSighted(1)=standing_idle_combat_2
	IdleStandingSighted(2)=standing_idle_combat_3
	IdleStandingSighted(3)=standing_idle_combat_4
	IdleStandingSighted(4)=standing_idle_combat_1
	IdleStandingSighted(5)=standing_idle_combat_2
	IdleStandingSighted(6)=standing_idle_combat_3
	
	IdleCrouchedNoCombat(0)=crouched_idle_relaxed_1
	IdleCrouchedNoCombat(1)=crouched_idle_relaxed_2
	IdleCrouchedNoCombat(2)=crouched_idle_relaxed_3
	IdleCrouchedNoCombat(3)=crouched_idle_relaxed_4
	IdleCrouchedNoCombat(4)=crouched_idle_relaxed_5
	IdleCrouchedNoCombat(5)=crouched_idle_relaxed_5
	IdleCrouchedNoCombat(6)=crouched_idle_relaxed_5
	IdleCrouchedRelaxed(0)=crouched_idle_relaxed_1
	IdleCrouchedRelaxed(1)=crouched_idle_relaxed_2
	IdleCrouchedRelaxed(2)=crouched_idle_relaxed_3
	IdleCrouchedRelaxed(3)=crouched_idle_relaxed_4
	IdleCrouchedRelaxed(4)=crouched_idle_relaxed_5
	IdleCrouchedRelaxed(5)=crouched_idle_relaxed_5
	IdleCrouchedRelaxed(6)=crouched_idle_relaxed_5
	IdleCrouchedSighted(0)=crouched_idle_relaxed_1
	IdleCrouchedSighted(1)=crouched_idle_relaxed_2
	IdleCrouchedSighted(2)=crouched_idle_relaxed_3
	IdleCrouchedSighted(3)=crouched_idle_relaxed_4
	IdleCrouchedSighted(4)=crouched_idle_relaxed_5
	IdleCrouchedSighted(5)=crouched_idle_relaxed_5
	IdleCrouchedSighted(6)=crouched_idle_relaxed_5
	//WeaponAnimSet="a_hold_misc.88"
}
