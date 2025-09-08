//=============================================================================
// Base class for all grenades
//=============================================================================
class gbxProjectile extends gbxExplosive;

const GUIDE_DELAY_TIME = 0.1f;
var Actor	m_aGuideTarget;
var float	m_flNextGuideTime;
