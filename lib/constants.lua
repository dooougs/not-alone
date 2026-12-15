local constants = {}

constants.UPDATE_INTERVAL = 10
constants.IDLE_JOB_SEARCH_INTERVAL = 60
constants.IDLE_DOCK_AFTER_FAILURES = 5
constants.HABITAT_DEPLOY_RETRY_INTERVAL = 120
constants.BUILDING_REQUESTER_UPDATE_INTERVAL = 60
constants.ORPHAN_RECONCILE_INTERVAL = 600
constants.ENGAGEMENT_RADIUS = 16
constants.COMMAND_REFRESH_DISTANCE = 2
constants.WAYPOINT_ARRIVAL_RADIUS = 2
constants.WAYPOINT_SELECTION_RADIUS = 1
constants.CHUNK_SIZE = 32
constants.SCOUT_WAYPOINT_DISTANCE = 64
constants.SCOUT_GENERATION_RADIUS = 2
constants.CAR_MINIMUM_DISTANCE = 60
constants.CAR_DEPLOYMENT_SEARCH_RADIUS = 60
constants.CAR_DEPLOYMENT_CLEARANCE = 12
constants.CAR_ARRIVAL_RADIUS = 36
constants.CAR_MINIMUM_TRIP_MARGIN = 24
constants.PATROL_VEHICLE_ARRIVAL_RADIUS = 8
constants.PATROL_VEHICLE_MINIMUM_DISTANCE = 12
-- Speed cap (tiles/tick) while coasting through a patrol waypoint waiting
-- for the next leg's path.
constants.PATROL_TRANSIT_MAX_SPEED = 0.2
-- Start slowing this far from a patrol waypoint so the corner is taken at
-- transit speed instead of flat out.
constants.PATROL_CORNER_APPROACH_DISTANCE = 16
-- Steer toward a node at least this far ahead; aiming at close nodes whips
-- the heading around and turns sharp corners into full circles.
constants.CAR_STEER_TARGET_MIN_DISTANCE = 6
-- Speed band held through sharp turns: fast enough to keep rotating (cars
-- cannot turn stationary), slow enough for a tight arc instead of a loop.
-- Must stay well under rotation_speed * 2pi * target distance or slow
-- turners (tanks) orbit their steering target forever.
constants.CAR_TURN_MAX_SPEED = 0.06
-- Cumulative sharp-turn rotation (in turns) that counts as an orbit; the
-- vehicle then stops once and restarts its arc from standstill.
constants.CAR_ORBIT_LIMIT = 1.0
constants.VEHICLE_PATH_SEGMENT_DISTANCE = 256
constants.VEHICLE_PATH_RETRY_TICKS = 120
constants.CAR_FAILED_DESTINATION_RETRY_TICKS = 7200
constants.CAR_AVOIDANCE_DISTANCE = 6
constants.CAR_AVOIDANCE_PROBE_ANGLE = 0.6
constants.CAR_AVOIDANCE_MAX_SPEED = 0.15
constants.CAR_BLOCKED_TICKS = 180
constants.CAR_PATH_CLEARANCE = 0.8
constants.CAR_MAX_COLLISIONS = 3
constants.CAR_STUCK_TICKS = 120
constants.CAR_PATH_LOOKAHEAD = 2
constants.CAR_ITEM_NAME = "car"
constants.CAR_ENTITY_NAME = "car"
constants.VEHICLE_PROFILES = {
  {
    item_name = "spidertron",
    entity_name = "spidertron",
    soldier_only = true,
    uses_ground_collision = false
  },
  {item_name = "tank", entity_name = "tank", soldier_only = true},
  {item_name = "car", entity_name = "car"}
}
constants.CAR_DRIVER_NAME = "not-alone-vehicle-driver"
constants.MINER_CAPACITY = 50
constants.MINER_ORE_STOPPING_DISTANCE = 0.2
constants.MINER_ORE_ARRIVAL_DISTANCE = 0.9
constants.MINER_STANDING_OFFSET = 0.5
constants.CARRIER_CAPACITY = 50
constants.RESOURCE_MINING_TIME = 1
constants.NORMAL_CHARACTER_MINING_SPEED = 0.5
constants.LOGISTICS_SEARCH_RADIUS = 128
constants.BUILDER_CARGO_SLOTS = 1
constants.MAX_BUILDER_CARGO_SLOTS = 65535
constants.FUEL_REQUEST_COUNT = 5
-- Radius in which soldiers salvage spilled ammo and vehicles off the ground.
constants.GROUND_PICKUP_RADIUS = 32
-- One shared threat scan serves every soldier; damage events invalidate it.
constants.THREAT_SCAN_INTERVAL = 120
constants.VEHICLE_COMBAT_HOLD_TICKS = 180
-- Idle gear scans re-search the whole network; remember misses briefly.
constants.ITEM_SOURCE_MISS_TICKS = 300
constants.VEHICLE_AMMO_PRIORITY = {
  "uranium-cannon-shell", "explosive-cannon-shell", "cannon-shell",
  "explosive-rocket", "rocket",
  "uranium-rounds-magazine", "piercing-rounds-magazine", "firearm-magazine"
}
constants.INGREDIENT_REQUEST_COUNT = 10
constants.BUILDING_REQUEST_SLOT_COUNT = 20
constants.BUILDER_ITEM_PICKUP_DISTANCE = 0.5
constants.BUILDER_TARGET_CLEARANCE = 0.4
constants.BUILDER_GHOST_ESCAPE_DISTANCE = 1
constants.BUILDER_TARGET_INTERACTION_DISTANCE = 0.7
-- Standing spots tried around one target before it counts as unreachable.
-- Dense builds (pipes, inserters, machines packed edge to edge) leave only a
-- few open tiles beside a ghost, so one blocked side must not end the job.
constants.BUILDER_APPROACH_ATTEMPTS = 4
-- Spots within this distance of a failed one are skipped with it.
constants.BUILDER_APPROACH_REJECT_RADIUS = 1
-- How far a builder's fishing line reaches over water from where it stands;
-- fish farther than this from any walkable tile cannot be caught.
constants.BUILDER_FISHING_DISTANCE = 15
constants.REPAIR_PACK_ITEM_NAME = "repair-pack"
constants.MINING_ANIMATION_FRAMES = 51
constants.MINING_ANIMATION_SPEED = 51 / 60
constants.HIDDEN_TEAM_MATE_NAME = "not-alone-team-mate-hidden"
constants.ROUTE_COLOR = {r = 0.2, g = 0.7, b = 1, a = 0.15}
constants.PATROL_ROUTE_COLOR = {r = 1, g = 0.75, b = 0.15, a = 0.15}
constants.MARK_COLOR = {r = 1, g = 0.6, b = 0, a = 0.3}
constants.INVENTORY_ICON_SCALE = 0.5
constants.INVENTORY_ICON_SPACING = 0.65
constants.TEAM_MATE_NAME = "not-alone-team-mate"
constants.TEAM_MATE_ENTITY_BY_KIND = {
  miner = "not-alone-team-mate-miner",
  builder = "not-alone-team-mate-builder",
  carrier = "not-alone-team-mate-carrier",
  soldier = "not-alone-team-mate-fists"
}
constants.KIND_BY_ENTITY_NAME = {
  ["not-alone-team-mate-miner"] = "miner",
  ["not-alone-team-mate-builder"] = "builder",
  ["not-alone-team-mate-carrier"] = "carrier",
  ["not-alone-team-mate-fists"] = "soldier",
  ["not-alone-team-mate-smg"] = "soldier",
  ["not-alone-team-mate-shotgun"] = "soldier",
  ["not-alone-team-mate-combat-shotgun"] = "soldier",
  ["not-alone-team-mate-flamethrower"] = "soldier",
  ["not-alone-team-mate-rocket"] = "soldier",
  ["not-alone-team-mate-fists-mech"] = "soldier",
  ["not-alone-team-mate-smg-mech"] = "soldier",
  ["not-alone-team-mate-shotgun-mech"] = "soldier",
  ["not-alone-team-mate-combat-shotgun-mech"] = "soldier",
  ["not-alone-team-mate-flamethrower-mech"] = "soldier",
  ["not-alone-team-mate-rocket-mech"] = "soldier"
}
constants.TEAM_MATE_NAMES = {constants.TEAM_MATE_NAME}
constants.COMMAND_TOOL_NAME = "not-alone-command-tool"
constants.LOGISTICS_HUB_NAME = "not-alone-logistics-hub"
-- Iron-built Habitat for starts without wood (such as Vulcanus). Behaves
-- exactly like the wooden Habitat; only its recipe and graphics differ.
constants.IRON_HABITAT_NAME = "not-alone-iron-habitat"
constants.OUTPOST_NAME = "not-alone-outpost"
constants.BUILDING_REQUESTER_NAME = "not-alone-building-logistics-requester"
constants.BUILDING_REQUESTER_PREFIX = constants.BUILDING_REQUESTER_NAME .. "-"
constants.ITEM_NAME_BY_KIND = {
  miner = "not-alone-miner",
  builder = "not-alone-builder",
  soldier = "not-alone-soldier",
  carrier = "not-alone-carrier"
}
constants.TEAM_MATE_KINDS = {"miner", "builder", "soldier", "carrier"}
constants.KIND_LABEL = {miner = "Miner", builder = "Builder", soldier = "Soldier", carrier = "Carrier"}
constants.KIND_BY_LABEL = {Miner = "miner", Builder = "builder", Soldier = "soldier", Carrier = "carrier"}
constants.KIND_COLOR = {
  miner = {r = 0.92, g = 0.42, b = 0.04},
  builder = {r = 0.87, g = 0.72, b = 0.2},
  soldier = {r = 0.72, g = 0.08, b = 0.08},
  carrier = {r = 0.2, g = 0.55, b = 0.85}
}
constants.SOLDIER_WEAPONS = {
  {
    kind = "smg",
    gun = "submachine-gun",
    entity = "not-alone-team-mate-smg",
    ammo = {"uranium-rounds-magazine", "piercing-rounds-magazine", "firearm-magazine"}
  },
  {
    kind = "shotgun",
    gun = "shotgun",
    entity = "not-alone-team-mate-shotgun",
    ammo = {"piercing-shotgun-shell", "shotgun-shell"}
  },
  {
    kind = "combat-shotgun",
    gun = "combat-shotgun",
    entity = "not-alone-team-mate-combat-shotgun",
    ammo = {"piercing-shotgun-shell", "shotgun-shell"}
  },
  {
    kind = "flamethrower",
    gun = "flamethrower",
    entity = "not-alone-team-mate-flamethrower",
    ammo = {"flamethrower-ammo"}
  },
  {
    kind = "rocket",
    gun = "rocket-launcher",
    entity = "not-alone-team-mate-rocket",
    ammo = {"explosive-rocket", "rocket"}
  }
}
constants.SOLDIER_FISTS_ENTITY = "not-alone-team-mate-fists"
constants.SOLDIER_AMMO_TICKS_PER_ROUND = 30
constants.SOLDIER_ARMORS = {
  {item = "light-armor", mitigation = 0.2},
  {item = "heavy-armor", mitigation = 0.4},
  {item = "modular-armor", mitigation = 0.5},
  {item = "power-armor", mitigation = 0.65},
  {item = "power-armor-mk2", mitigation = 0.8},
  {item = "mech-armor", mitigation = 0.9, flying = true}
}
constants.SOLDIER_ARMOR_ENTITY_SUFFIX = {
  [2] = "-armor-heavy",
  [3] = "-armor-heavy",
  [4] = "-armor-power",
  [5] = "-armor-power"
}
-- Armor equipment: how much a Soldier values each role when filling its
-- grid. Each extra piece in a role is worth `decay` times the previous one,
-- so suits come out balanced the way a player would build them.
constants.SOLDIER_EQUIPMENT_ROLES = {
  shield = {weight = 10, decay = 0.75},
  laser = {weight = 9, decay = 0.8},
  legs = {weight = 16, decay = 0.6},
  roboport = {weight = 5, decay = 0.25},
  battery = {weight = 3, decay = 0.5, sqrt = true},
  discharge = {weight = 3, decay = 0.2},
  generation = {weight = 2, decay = 0.5},
  misc = {weight = 0.4, decay = 0.3}
}
-- Vanilla reference strengths per role (a piece this strong scores 1).
constants.SOLDIER_BATTERY_REFERENCE = 20000000
constants.SOLDIER_SHIELD_REFERENCE = 50
constants.SOLDIER_LEGS_REFERENCE = 0.3
constants.SOLDIER_ROBOPORT_REFERENCE = 10
-- Planned average draw as a share of each consumer's peak, and solar's
-- average output across a day.
constants.SOLDIER_SOLAR_AVERAGE = 0.5
constants.SOLDIER_SHIELD_DEMAND_FACTOR = 0.3
constants.SOLDIER_LASER_DEMAND_FACTOR = 0.5
constants.SOLDIER_DISCHARGE_DEMAND_FACTOR = 0.1
constants.SOLDIER_ROBOPORT_DEMAND_FACTOR = 0.05
-- Batteries may cover a deficit for this long (ticks) when planning.
constants.SOLDIER_POWER_BUFFER_TICKS = 10800
-- Spare generation is only worth slotting until output beats draw by this.
constants.SOLDIER_GENERATION_HEADROOM = 1.25
constants.SOLDIER_LOADOUT_MAX_ITEMS = 60
-- Reactor counts tried as a starting point when planning a loadout.
constants.SOLDIER_LOADOUT_MAX_REACTORS = 3
constants.SOLDIER_LOADOUT_MIN_SCORE = 0.05
constants.SOLDIER_MAX_MOVEMENT_BONUS = 1.5
-- Personal roboport repair bots.
constants.SOLDIER_REPAIR_INTERVAL = 60
constants.SOLDIER_REPAIR_HEALTH_PER_SPEED = 30
constants.SOLDIER_REPAIR_ENERGY_PER_BOT = 50000
constants.SOLDIER_REPAIR_RESTOCK_THRESHOLD = 10
constants.SOLDIER_REPAIR_PACK_TARGET = 50
-- Combat robot capsules: carried stock, when to restock, and when to throw.
constants.SOLDIER_CAPSULE_RANK = {destroyer = 3, distractor = 2, defender = 1}
constants.SOLDIER_CAPSULE_TARGET = 10
constants.SOLDIER_CAPSULE_RESTOCK_THRESHOLD = 3
constants.SOLDIER_CAPSULE_COOLDOWN = 180
constants.SOLDIER_CAPSULE_MIN_ENEMIES = 3
constants.SOLDIER_CAPSULE_PACK_RADIUS = 12
-- Active defenses.
constants.SOLDIER_LASER_FALLBACK_DAMAGE = 20
constants.SOLDIER_DISCHARGE_BASE_DAMAGE = 10
constants.SOLDIER_DISCHARGE_MIN_ENEMIES = 3
constants.SOLDIER_DISCHARGE_HEALTH_RATIO = 0.5
constants.CRASH_SHIP_NAME = "crash-site-spaceship"
constants.CRASH_SHIP_MAX_CREW = 10
constants.CRASH_SHIP_VISIBLE_RADIUS_MULTIPLIER = 5
constants.CRASH_SHIP_LOCAL_TARGET = 3
constants.FURNACE_ENTITY_NAMES = {
  ["stone-furnace"] = true,
  ["steel-furnace"] = true,
  ["electric-furnace"] = true
}
constants.FURNACE_ENTITY_NAME_LIST = {"stone-furnace", "steel-furnace", "electric-furnace"}
constants.LOGISTICS_SOURCE_MODES = {
  ["active-provider"] = true,
  ["passive-provider"] = true,
  ["storage"] = true,
  ["buffer"] = true
}
constants.LOGISTICS_DESTINATION_TYPES = {
  "assembling-machine",
  "boiler",
  "burner-generator",
  "furnace",
  "lab",
  "rocket-silo"
}
constants.RECIPE_ENTITY_TYPES = {
  ["assembling-machine"] = true,
  ["furnace"] = true,
  ["rocket-silo"] = true
}

-- Rail safety: team mates step off, or hold clear of, track a moving train
-- will cover within the lookahead, plus the rails the train already spans.
constants.RAIL_DANGER_LOOKAHEAD_TICKS = 150
constants.RAIL_DANGER_MIN_DISTANCE = 20
constants.RAIL_DANGER_MAX_DISTANCE = 250
constants.RAIL_DANGER_MAX_RAILS = 300
-- Beyond a rail's own footprint: on-track margin, and how close a walking
-- team mate may come before it holds.
constants.RAIL_DANGER_TRACK_PADDING = 1.5
constants.RAIL_DANGER_APPROACH_DISTANCE = 4
constants.RAIL_ESCAPE_CLEARANCE = 1.5
-- Farthest a walking team mate looks for dangers, escape spots included.
constants.RAIL_DANGER_WALKER_REACH = 16
-- A driven vehicle brakes while its stopping run plus this approach would
-- bring its body (clearance) within the track padding. Stopping distance is
-- factor * weight / braking_force * speed^3, fitted to 2.1 cars and tanks.
constants.RAIL_DANGER_VEHICLE_APPROACH_DISTANCE = 8
constants.RAIL_DANGER_VEHICLE_CLEARANCE = 2
constants.RAIL_DANGER_VEHICLE_PROBE_STEP = 2
constants.RAIL_DANGER_BRAKING_FACTOR = 1050
constants.RAIL_DANGER_MAX_VEHICLE_STOPPING_DISTANCE = 64
-- A vehicle on the track drives straight off only when its heading crosses
-- the rails at least this much (sine of the angle, 0.5 = 30 degrees).
constants.RAIL_DANGER_VEHICLE_MIN_CROSSING = 0.5

-- Train gangs: a Crew wagon carries a crew that builds the player's rail
-- ghosts past the end of its own track, then rolls forward and repeats.
constants.CREW_WAGON_NAME = "not-alone-crew-wagon"
constants.GANG_KINDS = {"carrier", "builder", "soldier"}
constants.GANG_DEFAULT_REQUESTS = {carrier = 1, builder = 2, soldier = 2}
constants.GANG_RAIL_ITEM_NAME = "rail"
constants.GANG_UPDATE_INTERVAL = 60
-- Habitats this close to a stopped Crew wagon send requested crew over.
constants.GANG_RECRUIT_RADIUS = 150
-- How close to a wagon a team mate must be to board it or use its cargo.
constants.GANG_BOARD_DISTANCE = 3
-- Team mates walk to this far beside a wagon's centre line to board or load.
constants.GANG_WAGON_SIDE_OFFSET = 2
-- The train parks this far short of the end of the track, and builds without
-- moving when it is already within the slack of that spot.
constants.GANG_STOP_SHORT_DISTANCE = 10
constants.GANG_ARRIVE_SLACK = 8
constants.GANG_MAX_TRACK_RAILS = 4000
-- Ghosts this close to the end of the track are the gang's work.
constants.GANG_BUILD_RADIUS = 40
constants.GANG_BUILD_REACH = 3
constants.GANG_BUILD_ATTEMPTS = 30
constants.GANG_GUARD_RADIUS = 16
constants.GANG_STOP_WAIT_TICKS = 60 * 60 * 10
constants.GANG_ADVANCE_TIMEOUT_TICKS = 60 * 60 * 5
constants.GANG_BUILD_TIMEOUT_TICKS = 60 * 60 * 10
constants.GANG_RETRY_TICKS = 600
-- How long an idle gang waits for recruits still walking to the wagon.
constants.GANG_JOIN_WAIT_TICKS = 60 * 60

return constants
