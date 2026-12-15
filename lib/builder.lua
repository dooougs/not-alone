-- Functional area extracted from not-alone.lua.

function builder_is_at_target(record, target)
  if target.type == "item-entity" then
    return distance_squared(record.entity.position, target.position)
      <= BUILDER_ITEM_PICKUP_DISTANCE * BUILDER_ITEM_PICKUP_DISTANCE
  end
  if target.type == "fish" then
    return distance_squared(record.entity.position, target.position)
      <= BUILDER_FISHING_DISTANCE * BUILDER_FISHING_DISTANCE
  end
  return distance_squared_to_box(record.entity.position, target.bounding_box)
    <= BUILDER_TARGET_INTERACTION_DISTANCE * BUILDER_TARGET_INTERACTION_DISTANCE
end

function builder_target_destination(record, target)
  if target.type == "item-entity" or target.type == "fish" then
    return position_table(target.position)
  end
  local box = target.bounding_box
  local position = record.entity.position
  local destination = {
    x = math.max(
      box.left_top.x - BUILDER_TARGET_CLEARANCE,
      math.min(position.x, box.right_bottom.x + BUILDER_TARGET_CLEARANCE)
    ),
    y = math.max(
      box.left_top.y - BUILDER_TARGET_CLEARANCE,
      math.min(position.y, box.right_bottom.y + BUILDER_TARGET_CLEARANCE)
    )
  }
  -- Units walk through ghosts, so a builder already inside the footprint
  -- would otherwise get its own position back and stand where the entity
  -- must be placed; push the destination out through the nearest edge.
  if destination.x > box.left_top.x and destination.x < box.right_bottom.x
    and destination.y > box.left_top.y and destination.y < box.right_bottom.y then
    local to_left = destination.x - box.left_top.x
    local to_right = box.right_bottom.x - destination.x
    local to_top = destination.y - box.left_top.y
    local to_bottom = box.right_bottom.y - destination.y
    local nearest = math.min(to_left, to_right, to_top, to_bottom)
    if nearest == to_left then
      destination.x = box.left_top.x - BUILDER_TARGET_CLEARANCE
    elseif nearest == to_right then
      destination.x = box.right_bottom.x + BUILDER_TARGET_CLEARANCE
    elseif nearest == to_top then
      destination.y = box.left_top.y - BUILDER_TARGET_CLEARANCE
    else
      destination.y = box.right_bottom.y + BUILDER_TARGET_CLEARANCE
    end
  end
  return destination
end

-- Candidate standing spots hug the target's edges at the usual clearance,
-- sampled along every side. Each must be somewhere a team mate can actually
-- stand: in a dense build the side facing the builder is often a solid pipe
-- or machine, and walking toward it never arrives.
function find_builder_approach_point(record, target, rejected)
  local entity = record.entity
  local surface = entity.surface
  local box = target.bounding_box
  local position = entity.position
  local step = 0.25
  local best, best_distance
  local function consider(x, y)
    for _, point in pairs(rejected) do
      local dx = point.x - x
      local dy = point.y - y
      if dx * dx + dy * dy < BUILDER_APPROACH_REJECT_RADIUS * BUILDER_APPROACH_REJECT_RADIUS then
        return
      end
    end
    local candidate = {x = x, y = y}
    local candidate_distance = distance_squared(position, candidate)
    if (not best_distance or candidate_distance < best_distance)
      and surface.can_place_entity({name = entity.name, position = candidate, force = entity.force}) then
      best = candidate
      best_distance = candidate_distance
    end
  end
  -- Tight clearances reach the half-tile slots between rows of pipes and
  -- machines; at 0.25 the team mate still stands clear of the footprint, so
  -- it never blocks the entity it is about to place.
  for _, clearance in pairs({BUILDER_TARGET_CLEARANCE, 0.5, 0.3, 0.25}) do
    local left = box.left_top.x - clearance
    local right = box.right_bottom.x + clearance
    local top = box.left_top.y - clearance
    local bottom = box.right_bottom.y + clearance
    local x = left
    while x <= right + 0.001 do
      consider(x, top)
      consider(x, bottom)
      x = x + step
    end
    local y = top + step
    while y < bottom - 0.001 do
      consider(left, y)
      consider(right, y)
      y = y + step
    end
  end
  return best
end

-- The approach spot is chosen once per target and kept until it fails, so
-- the walk has a fixed goal and stall detection measures real progress.
function builder_approach_destination(record, target)
  if target.type == "item-entity" or target.type == "fish" then
    return builder_target_destination(record, target)
  end
  local approach = record.builder_approach
  if not approach or not approach.target or not approach.target.valid
    or approach.target ~= target then
    approach = {target = target, rejected = {}}
    record.builder_approach = approach
    approach.point = find_builder_approach_point(record, target, approach.rejected)
  end
  return approach.point or builder_target_destination(record, target)
end

-- Called when the walk to the current spot stalls. Returns true when another
-- open spot remains to try, false when the target should be given up on.
function reject_builder_approach(record, target)
  local approach = record.builder_approach
  if not approach or approach.target ~= target or not approach.point then
    return false
  end
  approach.rejected[#approach.rejected + 1] = approach.point
  approach.point = nil
  if #approach.rejected >= BUILDER_APPROACH_ATTEMPTS then
    return false
  end
  approach.point = find_builder_approach_point(record, target, approach.rejected)
  return approach.point ~= nil
end

-- Tracks the walk toward a target's standing spot. Judges stalls by progress
-- toward that spot, not a frozen position: a unit whose path fails falls back
-- to wandering, so its position keeps changing while it gets nowhere. A
-- stalled walk moves on to another open spot first; returns true only once
-- every spot has failed and the target should be given up on.
function builder_approach_stalled(record, target, destination)
  local progress = distance_squared(record.entity.position, destination)
  if record.builder_approach_progress
    and progress >= record.builder_approach_progress then
    record.builder_approach_stalls = (record.builder_approach_stalls or 0) + 1
    if record.builder_approach_stalls >= 30 then
      record.builder_approach_progress = nil
      record.builder_approach_stalls = nil
      if reject_builder_approach(record, target) then
        return false
      end
      record.builder_approach = nil
      return true
    end
  else
    record.builder_approach_progress = progress
    record.builder_approach_stalls = 0
  end
  return false
end

function builder_ghost_standing_position(record, target)
  local box = target.bounding_box
  local position = record.entity.position
  local exits = {
    {x = box.left_top.x - BUILDER_GHOST_ESCAPE_DISTANCE, y = position.y},
    {x = box.right_bottom.x + BUILDER_GHOST_ESCAPE_DISTANCE, y = position.y},
    {x = position.x, y = box.left_top.y - BUILDER_GHOST_ESCAPE_DISTANCE},
    {x = position.x, y = box.right_bottom.y + BUILDER_GHOST_ESCAPE_DISTANCE}
  }
  local best, best_distance
  for _, exit in pairs(exits) do
    local exit_distance = distance_squared(position, exit)
    if not best_distance or exit_distance < best_distance then
      best = exit
      best_distance = exit_distance
    end
  end
  return best
end

-- Any items left in cargo afterwards (removed modules, a slot already
-- taken) are returned by the cargo check at the top of update_builder.
function finish_builder_request(record)
  record.builder_item = nil
  record.builder_carried_count = 0
  record.builder_source = nil
  record.builder_plan = nil
  record.builder_plan_index = nil
  record.builder_target = nil
  record.builder_state = nil
  record.builder_approach_progress = nil
  record.builder_approach_stalls = nil
end

function insert_requested_item(inventory, slot_index, item, count)
  if slot_index <= #inventory then
    local stack = inventory[slot_index]
    if not stack.valid_for_read then
      if stack.set_stack({name = item.name, quality = item.quality, count = count}) then
        return stack.count
      end
    elseif stack.name == item.name and stack.quality.name == item.quality then
      local added = math.min(count, stack.prototype.stack_size - stack.count)
      stack.count = stack.count + added
      return added
    end
  end
  -- The planned slot is taken or rejects the item: any free slot will do.
  return inventory.insert({name = item.name, quality = item.quality, count = count})
end

-- Blueprinted equipment arrives as equipment ghosts in the target's grid.
function revive_requested_equipment(grid, item, count, cargo)
  local item_prototype = prototypes.item[item.name]
  local placed = item_prototype and item_prototype.place_as_equipment_result
  local revived = 0
  for _, equipment in pairs(placed and grid.equipment or {}) do
    if revived >= count or cargo.get_item_count(item) == 0 then
      break
    end
    if equipment.type == "equipment-ghost"
      and equipment.ghost_name == placed.name
      and equipment.quality.name == item.quality
      and grid.revive(equipment) then
      cargo.remove({name = item.name, quality = item.quality, count = 1})
      revived = revived + 1
    end
  end
  return revived
end

function fulfil_builder_item_request(record, proxy)
  local target = proxy.proxy_target
  local item = record.builder_item
  local cargo = get_builder_cargo(record)
  local carried = cargo.get_item_count(item)
  local remaining_plan = {}
  for _, plan in pairs(proxy.insert_plan or {}) do
    if plan.items and plan.id.name == item.name
      and get_item_request_quality(plan.id) == item.quality then
      local kept = {}
      for _, position in pairs(plan.items.in_inventory or {}) do
        local wanted = position.count or 1
        local count = math.min(wanted, cargo.get_item_count(item))
        local inventory = count > 0 and target.get_inventory(position.inventory)
        local inserted = inventory
          and insert_requested_item(inventory, position.stack + 1, item, count) or 0
        if inserted > 0 then
          cargo.remove({name = item.name, quality = item.quality, count = inserted})
        end
        if inserted < wanted then
          kept[#kept + 1] = {
            inventory = position.inventory,
            stack = position.stack,
            count = wanted - inserted
          }
        end
      end
      local grid_count = plan.items.grid_count
      if grid_count and target.grid then
        grid_count = grid_count - revive_requested_equipment(target.grid, item, grid_count, cargo)
      end
      if kept[1] or (grid_count or 0) > 0 then
        remaining_plan[#remaining_plan + 1] = {
          id = plan.id,
          items = {
            in_inventory = kept[1] and kept or nil,
            grid_count = (grid_count or 0) > 0 and grid_count or nil
          }
        }
      end
    else
      remaining_plan[#remaining_plan + 1] = plan
    end
  end
  proxy.insert_plan = remaining_plan
  return carried - cargo.get_item_count(item)
end

function remove_builder_requested_items(record, proxy)
  local target = proxy.proxy_target
  local slots = count_item_request_removals(proxy)
  local cargo = get_builder_cargo(record)
  if cargo.is_empty() and #cargo < slots then
    cargo.destroy()
    record.builder_cargo = game.create_inventory(math.min(slots, MAX_BUILDER_CARGO_SLOTS))
    cargo = record.builder_cargo
  end
  local removed_total = 0
  local remaining_plan = {}
  for _, plan in pairs(proxy.removal_plan or {}) do
    local item = {name = plan.id.name, quality = get_item_request_quality(plan.id)}
    local kept = {}
    for _, position in pairs(plan.items and plan.items.in_inventory or {}) do
      local wanted = position.count or 1
      local inventory = target.get_inventory(position.inventory)
      local stack = inventory and position.stack + 1 <= #inventory
        and inventory[position.stack + 1]
      -- A slot no longer holding the item has nothing left to remove.
      if stack and stack.valid_for_read and stack.name == item.name
        and stack.quality.name == item.quality then
        local count = math.min(wanted, stack.count, cargo.get_insertable_count(item))
        local removed = count > 0
          and cargo.insert({name = item.name, quality = item.quality, count = count}) or 0
        if removed >= stack.count then
          stack.clear()
        elseif removed > 0 then
          stack.count = stack.count - removed
        end
        removed_total = removed_total + removed
        if removed < wanted and stack.valid_for_read then
          kept[#kept + 1] = {
            inventory = position.inventory,
            stack = position.stack,
            count = wanted - removed
          }
        end
      end
    end
    if kept[1] then
      remaining_plan[#remaining_plan + 1] = {id = plan.id, items = {in_inventory = kept}}
    end
  end
  proxy.removal_plan = remaining_plan
  return removed_total
end

-- Removals run first so planned slots (module swaps) are free to fill.
-- Returns how many items moved in or out.
function work_builder_item_request(record, proxy)
  local moved = remove_builder_requested_items(record, proxy)
  if record.builder_item then
    moved = moved + fulfil_builder_item_request(record, proxy)
  end
  if not (proxy.insert_plan or {})[1] and not (proxy.removal_plan or {})[1] then
    proxy.destroy()
  end
  return moved
end

function update_builder(record)
  -- Never let cargo go undelivered: whatever the state machine was doing,
  -- unspent deconstruction cargo always takes priority over new jobs or
  -- docking, so it can never be silently lost or abandoned mid-route.
  if not record.builder_plan
    and record.builder_state ~= "return-deconstruction"
    and record.builder_cargo and record.builder_cargo.valid
    and not record.builder_cargo.is_empty() then
    record.builder_state = "return-deconstruction"
  end

  if record.builder_state == "return-deconstruction" then
    return_builder_cargo(record)
    return true
  end
  if record.builder_state == "return-material" then
    return_builder_material(record)
    return true
  end
  if record.builder_state == "crafting" then
    if game.tick < (record.builder_craft_ready_tick or 0) then
      stop_team_mate(record)
      return true
    end
    local action = record.builder_plan and record.builder_plan[record.builder_plan_index]
    local cargo = action and get_builder_cargo(record)
    if not action or action.type ~= "craft" then
      record.builder_state = nil
      return true
    end
    for _, ingredient in pairs(action.ingredients or {}) do
      local count = math.ceil((ingredient.amount or 1) * action.batches)
      if ingredient.type and ingredient.type ~= "item"
        or cargo.get_item_count({name = ingredient.name, quality = "normal"}) < count then
        record.builder_state = nil
        record.builder_plan = nil
        return true
      end
    end
    for _, ingredient in pairs(action.ingredients or {}) do
      local count = math.ceil((ingredient.amount or 1) * action.batches)
      cargo.remove({name = ingredient.name, quality = "normal", count = count})
    end
    cargo.insert({
      name = action.product.name,
      quality = action.product.quality,
      count = action.count
    })
    progress_trigger_research(record.entity.force, "craft-item", action.product.name, action.count)
    record.builder_craft_ready_tick = nil
    record.builder_plan_index = record.builder_plan_index + 1
    record.builder_state = "execute-plan"
    return true
  end
  if record.builder_state == "execute-plan" then
    local action = record.builder_plan and record.builder_plan[record.builder_plan_index]
    if not action then
      local cargo = get_builder_cargo(record)
      local product = record.builder_item
      if product and cargo.get_item_count(product) > 0
        and record.builder_target and record.builder_target.valid
        and record.builder_target.type == "item-request-proxy" then
        -- Requested items stay in cargo; leftovers go back with the cargo.
        record.builder_state = "move-to-request"
      elseif product and cargo.get_item_count(product) > 0 then
        cargo.remove({name = product.name, quality = product.quality, count = 1})
        record.builder_carried_count = 1
        if record.builder_target and record.builder_target.valid
          and record.builder_target.type == "entity-ghost" then
          record.builder_state = "move-to-ghost"
        else
          record.builder_state = "move-to-repair"
        end
      else
        record.builder_state = nil
        record.builder_plan = nil
      end
      return true
    end
    local cargo = size_builder_cargo_for_plan(record, record.builder_plan)
    if action.type == "craft" then
      record.builder_craft_ready_tick = game.tick + action.craft_ticks
      record.builder_state = "crafting"
      stop_team_mate(record)
      return true
    end
    local source = record.builder_source
    local item_name = type(action.item) == "table" and action.item.name or action.item
    local inventory = get_logistics_or_deconstruction_source_inventory(source, item_name)
    if not source or not source.valid or not inventory
      or inventory.get_item_count(item_name) < action.count then
      source = find_builder_source(
        record.entity.surface.find_closest_logistic_network_by_position(
          position_table(record.entity.position), record.entity.force
        ),
        action.item,
        position_table(record.entity.position)
      )
      record.builder_source = source
      inventory = get_logistics_or_deconstruction_source_inventory(source, item_name)
    end
    if not source or not inventory then
      record.builder_state = nil
      record.builder_plan = nil
    elseif distance_squared(record.entity.position, source.position) <= 4 then
      local removed = inventory.remove({
        name = action.item.name,
        quality = action.item.quality,
        count = action.count
      })
      if removed > 0 then
        cargo.insert({
          name = action.item.name,
          quality = action.item.quality,
          count = removed
        })
        -- Partial withdrawals continue at the next source for the remainder.
        action.count = action.count - removed
      end
      record.builder_source = nil
      if action.count <= 0 then
        record.builder_plan_index = record.builder_plan_index + 1
      end
    else
      move_team_mate(record, source.position, 2)
    end
    return true
  end
  if record.builder_state == "move-to-source" then
    local inventory = get_logistics_source_inventory(record.builder_source)
    if not record.builder_target or not record.builder_target.valid
      or not inventory or inventory.get_item_count(record.builder_item) == 0 then
      record.builder_state = nil
      record.builder_target = nil
      record.builder_source = nil
      record.builder_item = nil
      record.builder_carried_count = 0
    elseif distance_squared(record.entity.position, record.builder_source.position) <= 4 then
      if inventory.remove({
        name = record.builder_item.name,
        quality = record.builder_item.quality,
        count = 1
      }) == 1 then
        record.builder_carried_count = 1
        record.builder_state = "move-to-ghost"
      else
        record.builder_state = nil
        record.builder_target = nil
        record.builder_source = nil
        record.builder_item = nil
      end
    else
      move_team_mate(record, record.builder_source.position, 2)
    end
    return true
  end
  if record.builder_state == "move-to-ghost" then
    local target = record.builder_target
    if not target or not target.valid then
      record.builder_state = "return-material"
    elseif builder_is_at_target(record, target) then
      record.builder_approach_progress = nil
      record.builder_approach_stalls = nil
      local _, revived_entity = target.revive({raise_revive = true})
      if revived_entity then
        free_team_mates_inside(revived_entity)
        local cargo = get_builder_cargo(record)
        cargo.remove({
          name = record.builder_item.name,
          quality = record.builder_item.quality,
          count = 1
        })
        progress_trigger_research(record.entity.force, "build-entity", revived_entity.name, 1)
        record.builder_item = nil
        record.builder_carried_count = 0
        record.builder_source = nil
        record.builder_plan = nil
        record.builder_plan_index = nil
        record.builder_target = nil
        record.builder_state = nil
        record.builder_ghost_attempts = nil
        stop_team_mate(record)
      else
        -- Blocked, usually by a unit standing in the footprint (often this
        -- builder itself); step clear and retry before giving up.
        record.builder_ghost_attempts = (record.builder_ghost_attempts or 0) + 1
        if record.builder_ghost_attempts > 120 then
          record.builder_ghost_attempts = nil
          record.builder_state = "return-material"
          stop_team_mate(record)
        else
          move_team_mate(record, builder_ghost_standing_position(record, target), 0.2)
        end
      end
    else
      -- A ghost the pathfinder cannot reach otherwise pins this builder
      -- forever; give up like the deconstruction path does and let another
      -- job (or a later retry) have a turn.
      local destination = builder_approach_destination(record, target)
      if builder_approach_stalled(record, target, destination) then
        record.builder_unreachable = record.builder_unreachable or {}
        record.builder_unreachable[#record.builder_unreachable + 1] = {
          entity = target,
          tick = game.tick
        }
        record.builder_ghost_attempts = nil
        record.builder_state = "return-material"
        stop_team_mate(record)
        return true
      end
      move_team_mate(record, destination, 0.2)
    end
    return true
  end
  if record.builder_state == "move-to-request" then
    local proxy = record.builder_target
    local target = proxy and proxy.valid and proxy.proxy_target
    if not target or not target.valid then
      finish_builder_request(record)
    elseif builder_is_at_target(record, target) then
      record.builder_approach_progress = nil
      record.builder_approach_stalls = nil
      if work_builder_item_request(record, proxy) == 0 then
        -- Every requested slot is blocked; don't keep fetching for it.
        record.builder_unreachable = record.builder_unreachable or {}
        record.builder_unreachable[#record.builder_unreachable + 1] = {
          entity = proxy,
          tick = game.tick
        }
      end
      finish_builder_request(record)
      stop_team_mate(record)
    else
      local destination = builder_approach_destination(record, target)
      if builder_approach_stalled(record, target, destination) then
        record.builder_unreachable = record.builder_unreachable or {}
        record.builder_unreachable[#record.builder_unreachable + 1] = {
          entity = proxy,
          tick = game.tick
        }
        finish_builder_request(record)
        stop_team_mate(record)
        return true
      end
      move_team_mate(record, destination, 0.2)
    end
    return true
  end
  if record.builder_state == "move-to-repair" then
    local target = record.builder_target
    if not target or not target.valid
      or (target.get_health_ratio and target.get_health_ratio() >= 1) then
      -- Already fixed (by someone else, or destroyed): the pack in hand
      -- still needs to go back into logistics storage.
      record.builder_target = nil
      record.builder_plan = nil
      record.builder_plan_index = nil
      record.builder_state = "return-material"
    elseif builder_is_at_target(record, target) then
      -- Factorio clamps an out-of-range write to the entity's real max
      -- health; prototype.max_health isn't exposed for every entity type
      -- that still reports get_health_ratio, so this avoids reading it.
      target.health = target.health + 1e9
      record.builder_item = nil
      record.builder_carried_count = 0
      record.builder_source = nil
      record.builder_plan = nil
      record.builder_plan_index = nil
      record.builder_target = nil
      record.builder_state = nil
      stop_team_mate(record)
    else
      move_team_mate(record, builder_approach_destination(record, target), 0.2)
    end
    return true
  end
  if record.builder_state == "move-to-deconstruction" then
    local target = record.builder_target
    if not target or not target.valid
      or not target.to_be_deconstructed()
      or (not record.builder_deconstruction_started
        and not target.is_registered_for_deconstruction(record.entity.force)) then
      record.builder_deconstruction_started = nil
      record.builder_target = nil
      record.builder_state = nil
      record.builder_approach_progress = nil
      record.builder_approach_stalls = nil
    elseif builder_is_at_target(record, target) then
      record.builder_approach_progress = nil
      record.builder_approach_stalls = nil
      if target.type == "item-entity" then
        local cargo = get_builder_cargo(record)
        local transferred = cargo[1].transfer_stack(target.stack)
        if transferred and target.valid then
          target.destroy()
        end
        stop_team_mate(record)
        if transferred then
          record.builder_deconstruction_started = nil
          record.builder_target = nil
          record.builder_state = "return-deconstruction"
        end
      else
        local cargo = size_builder_cargo_for_target(record, target)
        local mined = target.mine({inventory = cargo, force = false})
        stop_team_mate(record)
        if not cargo.is_empty() then
          record.builder_deconstruction_started = target.valid or nil
          record.builder_state = "return-deconstruction"
        elseif mined then
          record.builder_deconstruction_started = nil
          record.builder_target = nil
          record.builder_state = nil
        else
          grow_builder_cargo(record)
        end
      end
    else
      local destination = builder_approach_destination(record, target)
      if builder_approach_stalled(record, target, destination) then
        -- This builder cannot path to the target; release the claim so
        -- other builders may take it, and skip it for a while ourselves.
        record.builder_unreachable = record.builder_unreachable or {}
        record.builder_unreachable[#record.builder_unreachable + 1] = {
          entity = target,
          tick = game.tick
        }
        record.builder_deconstruction_started = nil
        record.builder_target = nil
        record.builder_state = nil
        stop_team_mate(record)
        return true
      end
      -- Fish live on unwalkable water: a wide radius lets the pathfinder
      -- stop at the nearest shore tile still within fishing reach.
      local stopping_distance = target.type == "fish"
        and BUILDER_FISHING_DISTANCE - 0.5 or 0.2
      move_team_mate(record, destination, stopping_distance)
    end
    return true
  end

  if game.tick >= (record.next_job_search_tick or 0) then
    if assign_builder_job(record) then
      record.next_job_search_tick = nil
      record.idle_search_failures = nil
      return true
    end
    record.next_job_search_tick = game.tick + IDLE_JOB_SEARCH_INTERVAL
    record.idle_search_failures = (record.idle_search_failures or 0) + 1
  end
  if (record.idle_search_failures or 0) < IDLE_DOCK_AFTER_FAILURES then
    stop_team_mate(record)
    return true
  end
  return dock_at_habitat(record)
end

