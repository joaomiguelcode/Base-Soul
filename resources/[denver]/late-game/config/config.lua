GameSettings = {
  INITIAL_COOLDOWN = 30 * 60 * 1000,
  AUTO_SCHEDULE = false,

  GAME_COOLDOWN = 2 * 60 * 60 * 1000,

  POSITION_UPDATE_INTERVAL = 4000,

  NAME_UPDATE_INTERVAL = 6000,

  TELEPORT_DELAY = 2000,

  DISCORD_WEBHOOK_URL =
  "https://discord.com/api/webhooks/1483973249409880175/BDNL5h9pfjP-5ukyEvSo6Writ41zWn0mazeSdcAOOq7IoypvlMldYsT8cnljBFFBelxM",

  Death = {
    AUTO_RESPAWN = true,
    DEATH_TIME = 2000,
    REVIVE_WITH_FULL_HEALTH = true,
    KILL_GOD_ON_RESPAWN = true,
    TELEPORT_TO_ORIGINAL_POSITION = true,
    RETURN_TO_BUCKET_0 = true,
  },
}

ClientSettings = {
  SafeZone = {
    NUM_PHASES = 8,
    MIN_RADIUS = 20,
    WAIT_TIME = 120000,
    MOVE_TIME = 10000,
    WARNING_TIME = 30000,
    SAFETY_MARGIN = 0.0,
    DAMAGE_AMOUNT = 3,
    DAMAGE_INTERVAL = 1500,
  },

  Parachute = {
    FORCE_OPEN_HEIGHT = 60.0,
    CHECK_INTERVAL = 1000,
    JUMP_DELAY = 200,
    VISIBILITY_DELAY = 1000,
  },

  Plane = {
    USE_CINEMATIC_CAMERA = false,
    LOCK_VEHICLE_VIEW = true,
    FIXED_VIEW_MODE = 1,
    MANUAL_JUMP_ONLY = true,
    FORWARD_SPEED = 50.0,
    MAX_FLIGHT_TIME = 120000,
    STOP_DISTANCE = 50.0,
    AUTO_EJECT_DISTANCE = 60.0,
    CLEANUP_DISTANCE = 20.0,
    CAMERA_OFFSET = {
      x = -50.0,
      y = -60.0,
      z = 15.0
    },
  },

  BlackScreen = {
    DURATION = 3000,
  },

  Allies = {
    POSITION_UPDATE_INTERVAL = 3000,
    MAX_DISPLAY_DISTANCE = 100.0,
    BLIP_UPDATE_INTERVAL = 1000,
  },

  TeamColors = {
    { blip = 1, text = "~r~" },
    { blip = 3, text = "~b~" },
    { blip = 25, text = "~p~" },
    { blip = 46, text = "~y~" },
    { blip = 52, text = "~g~" },
    { blip = 17, text = "~o~" },
  },

  Markers = {
    SHOW_TIME = 10,
    PLAY_SOUND = true,
    MAX_MARKERS = 1,
    MAX_DISTANCE = 1000.0,
    COOLDOWN_TIME = 2000,
  },

  Landing = {
    MAX_HEIGHT = 2.0,
    MIN_HEIGHT = 0.5,
    GROUND_OFFSET = 1.0,
  },
}

Config = {
  ['Armas'] = {
    maxMembers = 20,

    coords = {
      vector3(-1119.66, -929.4, 2.7),
    },

    dynamicPlane = true,

    dynamicOptions = {
      margin = 200.0,
      jitterDeg = 20
    },

    planePoints = {
      { start = { 709.6, 36.85, 788.72, 93.55 }, final = { -1961.3, 196.77, 287.15, 93.55 } }
    },

    radius = 600,
  },
}

CommandPermissions = {
  Admin = {
    'Admin'
  }
}
