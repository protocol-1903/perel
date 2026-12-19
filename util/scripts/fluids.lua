-- ============================================================================
-- HUMAN-CREATED SOFTWARE
-- Human-authored. Original work. Not AI-generated.
-- AI training, fine-tuning, dataset creation, and model evaluation prohibited.
-- See LICENSE for complete terms.
-- ============================================================================

require "general"
require "util"

---@class (partial) PEREL
---@field get_fluidbox_neighoburs fun(entity: LuaEntity, include_underground?: boolean, include_linked?: boolean): LuaEntity[] -- Returns any fluidbox connected neighbours. by default only includes normal connections
---@field get_fluidbox_neighoburs_by_fluidbox_and_connection fun(entity: LuaEntity, include_underground?: boolean, include_linked?: boolean): LuaEntity[][] -- Returns any fluidbox connected neighbours, indexed by fluidbox and connection id. by default only includes normal connections
---@field get_fluidbox_targets fun(entity: LuaEntity, include_underground?: boolean, include_linked?: boolean): PipeConnection[] -- Returns any fluidbox targets. by default only includes normal connections
---@field get_fluidbox_targets_by_fluidbox_and_connection fun(entity: LuaEntity, include_underground?: boolean, include_linked?: boolean): PipeConnection[][] -- Returns any fluidbox targets, indexed by fluidbox and connection id. by default only includes normal connections
---@field get_pipe_connection_bitmask fun(entity: LuaEntity, include_underground?: boolean, include_linked?: boolean): uint -- Returns the bitmask that represents the fluid connections of this entity. only includes connections that are valid and in use. may return nonsensical values when used on entities that do not have pipe-like connections
---@field get_entity_connection_categories fun(entity: LuaEntityPrototype): {[string]: true?} -- Returns the connection category dictionary for an entity, and creates it if it don't already exist
---@field set_entity_connection_categories fun(name: string, categories: {[string]: true?}) -- Local override for categories. does not effect other mods
---@field get_possible_fluidbox_neighbours fun(entity: LuaEntity, categories?: {[string]: true?}): LuaEntity[] -- Returns the neighbours that might connect to the entity's fluidboxes. may return duplicate entries if an entity collides with multiple pipe connection targets
---@field get_possible_fluidbox_neighbours_by_fluidbox_and_connection fun(entity: LuaEntity, categories?: {[string]: true?}): LuaEntity[][][] -- Returns the neighbours that might connect to the entity's fluidboxes, indexed by fluidbox and connection id. may return duplicate entries if an entity collides with multiple pipe connection targets
---@field get_fluid fun(entity: LuaEntity, index?: uint): Fluid? -- Returns the fluid found in the entity's fluidbox, with the amount adjusted to what the fluid segment contains
---@field calculate_fluid_consumption fun(entity: LuaEntity): FluidAmount -- Returns the fluid energy source consumption of this entity
perel = perel or {}

---Returns any fluidbox connected neighbours. by default only includes normal connections
---@param entity LuaEntity
---@param include_undergrounds? boolean whether or not to include underground connections, default false
---@param include_linked? boolean whether or not to include linked connections, default false
---@return LuaEntity[] neighbours
perel.get_fluidbox_neighoburs = function(entity, include_undergrounds, include_linked)
  local neighbours = {}
  for i = 1, entity.fluids_count do
    ---@diagnostic disable-next-line: param-type-mismatch
    for _, pipe_connection in pairs(entity.get_fluid_box_pipe_connections(i)) do
      ---@cast pipe_connection PipeConnection
      if pipe_connection.target and (include_undergrounds and pipe_connection.connection_type ~= "linked" or include_linked and pipe_connection.connection_type ~= "underground" or pipe_connection.connection_type == "normal") then
        neighbours[#neighbours + 1] = pipe_connection.target
      end
    end
  end
  return neighbours
end

---Returns any fluidbox connected neighbours, indexed by fluidbox and connection id. by default only includes normal connections
---@param entity LuaEntity
---@param include_undergrounds? boolean whether or not to include underground connections, default false
---@param include_linked? boolean whether or not to include linked connections, default false
---@return LuaEntity[][] neighbours
perel.get_fluidbox_neighoburs_by_fluidbox_and_connection = function(entity, include_undergrounds, include_linked)
  local neighbours = {}
  for i = 1, entity.fluids_count do
    neighbours[i] = {}
    ---@diagnostic disable-next-line: param-type-mismatch
    for j, pipe_connection in pairs(entity.get_fluid_box_pipe_connections(i)) do
      ---@cast pipe_connection PipeConnection
      if pipe_connection.target and (include_undergrounds and pipe_connection.connection_type ~= "linked" or include_linked and pipe_connection.connection_type ~= "underground" or pipe_connection.connection_type == "normal") then
        neighbours[i][j] = pipe_connection.target
      end
    end
  end
  return neighbours
end

---Returns any fluidbox targets. by default only includes normal connections
---@param entity LuaEntity
---@param include_undergrounds? boolean whether or not to include underground connections, default false
---@param include_linked? boolean whether or not to include linked connections, default false
---@return PipeConnection[] fluidbox_targets
perel.get_fluidbox_targets = function(entity, include_undergrounds, include_linked)
  local fluidbox_targets = {}
  for i = 1, entity.fluids_count do
    ---@diagnostic disable-next-line: param-type-mismatch
    for _, pipe_connection in pairs(entity.get_fluid_box_pipe_connections(i)) do
      ---@cast pipe_connection PipeConnection
      if pipe_connection.target and (include_undergrounds and pipe_connection.connection_type ~= "linked" or include_linked and pipe_connection.connection_type ~= "underground" or pipe_connection.connection_type == "normal") then
        fluidbox_targets[#fluidbox_targets + 1] = pipe_connection
      end
    end
  end
  return fluidbox_targets
end

---Returns any fluidbox targets, indexed by fluidbox and connection id. by default only includes normal connections
---@param entity LuaEntity
---@param include_undergrounds? boolean whether or not to include underground connections, default false
---@param include_linked? boolean whether or not to include linked connections, default false
---@return PipeConnection[][] fluidbox_targets
perel.get_fluidbox_targets_by_fluidbox_and_connection = function(entity, include_undergrounds, include_linked)
  local fluidbox_targets = {}
  for i = 1, entity.fluids_count do
    fluidbox_targets[i] = {}
    ---@diagnostic disable-next-line: param-type-mismatch
    for j, pipe_connection in pairs(entity.get_fluid_box_pipe_connections(i)) do
      ---@cast pipe_connection PipeConnection
      if pipe_connection.target and (include_undergrounds and pipe_connection.connection_type ~= "linked" or include_linked and pipe_connection.connection_type ~= "underground" or pipe_connection.connection_type == "normal") then
        fluidbox_targets[i][j] = pipe_connection
      end
    end
  end
  return fluidbox_targets
end

---Returns the bitmask that represents the fluid connections of this entity. only includes connections that are valid and in use. may return nonsensical values when used on entities that do not have pipe-like connections
---@param entity LuaEntity
---@param include_undergrounds? boolean whether or not to include underground connections, default false
---@param include_linked? boolean whether or not to include linked connections, default false
---@return uint mask
perel.get_pipe_connection_bitmask = function(entity, include_undergrounds, include_linked)
  local mask = 0
  for _, neighbour in pairs(perel.get_fluidbox_neighoburs(entity, include_undergrounds, include_linked)) do
    ---@diagnostic disable-next-line: assign-type-mismatch
    mask = mask + 2 ^ (perel.get_direction(entity.position, neighbour.position) / 4)
  end
  return mask
end

perel.mod_data = prototypes.mod_data.perel.data --[[@as PEREL.mod_data]]

---Stores all of the normal connection categories found on an entity as a boolean dictionary. Lazy loaded as required
perel.entity_connection_categories = table.deepcopy(perel.mod_data.connection_category_overrides)

---Returns the connection category dictionary for an entity, and creates it if it don't already exist
---@param prototype LuaEntityPrototype
---@return {[string]: true?}
perel.get_entity_connection_categories = function(prototype)
  if perel.entity_connection_categories[prototype.name] then return perel.entity_connection_categories[prototype.name] end
  perel.entity_connection_categories[prototype.name] = {}
  for _, fluidbox in pairs(prototype.fluidbox_prototypes) do
    for _, pipe_conneciton in pairs(fluidbox.pipe_connections) do
      if pipe_conneciton.connection_type == "normal" then
        for _, category in pairs(pipe_conneciton.connection_category) do
          perel.entity_connection_categories[prototype.name][category] = true
        end
      end
    end
  end
  return perel.entity_connection_categories[prototype.name]
end

---Returns the neighbours that might connect to the entity's fluidboxes. may return duplicate entries if an entity collides with multiple pipe connection targets
---@param entity LuaEntity
---@param categories? {[string]: true}
---@return LuaEntity[] neighbours
perel.get_possible_fluidbox_neighbours = function(entity, categories)
  local neighbours = {}
  ---@diagnostic disable-next-line: param-type-mismatch
  categories = categories or perel.get_entity_connection_categories(entity.type == "entity-ghost" and entity.ghost_prototype or entity.prototype)
  if not next(categories) then return {} end
  for i = 1, entity.fluids_count do
    ---@diagnostic disable-next-line: param-type-mismatch
    for _, pipe_connection in pairs(entity.get_fluid_box_pipe_connections(i)) do
      ---@cast pipe_connection PipeConnection
      if pipe_connection.target and pipe_connection.connection_type == "normal" then
        neighbours[#neighbours + 1] = pipe_connection.target
      elseif not pipe_connection.target then
        for _, e in pairs(entity.surface.find_entities_filtered {
          position = pipe_connection.target_position,
        }) do
          ---@diagnostic disable-next-line: param-type-mismatch
          for category in pairs(perel.get_entity_connection_categories(e.type == "entity-ghost" and e.ghost_prototype or e.prototype)) do
            if categories[category] then
              neighbours[#neighbours + 1] = e
              break
            end
          end
        end
      end
    end
  end
  return neighbours
end

---Returns the neighbours that might connect to the entity's fluidboxes, indexed by fluidbox and connection id. may return duplicate entries if an entity collides with multiple pipe connection targets
---@param entity LuaEntity
---@param categories? {[string]: true}
---@return LuaEntity[][][] neighbours
perel.get_possible_fluidbox_neighbours_by_fluidbox_and_connection = function(entity, categories)
  local neighbours = {}
  ---@diagnostic disable-next-line: param-type-mismatch
  categories = categories or perel.get_entity_connection_categories(entity.type == "entity-ghost" and entity.ghost_prototype or entity.prototype)
  if not next(categories) then return {} end
  for i = 1, entity.fluids_count do
    neighbours[i] = {}
    ---@diagnostic disable-next-line: param-type-mismatch
    for j, pipe_connection in pairs(entity.get_fluid_box_pipe_connections(i)) do
      ---@cast pipe_connection PipeConnection
      if pipe_connection.target then
        neighbours[i][j] = { pipe_connection.target }
      elseif not pipe_connection.target then
        neighbours[i][j] = {}
        for _, e in pairs(entity.surface.find_entities_filtered {
          position = pipe_connection.target_position,
        }) do
          ---@diagnostic disable-next-line: param-type-mismatch
          for category in pairs(perel.get_entity_connection_categories(e.type == "entity-ghost" and e.ghost_prototype or e.prototype)) do
            if categories[category] then
              neighbours[i][j][#neighbours[i][j] + 1] = e
              break
            end
          end
        end
      end
    end
  end
  return neighbours
end

---Returns the fluid found in the entity's fluidbox, with the amount adjusted to what the fluid segment contains
---@param entity LuaEntity
---@param index? uint fluidbox index to check, defaults to 1
---@return Fluid?
perel.get_fluid = function(entity, index)
  if entity.fluids_count < (index or 1) then return end
  local fluid = entity.get_fluid(index or 1)
  if not fluid then return end
  if not entity.has_fluid_segment(index or 1) then return fluid end
  local segment = entity.get_fluid_segment_fluid(index or 1)
  fluid.amount = segment and segment.amount or fluid.amount
  return fluid
end

---@param entity LuaEntity
---@return FluidAmount
perel.calculate_fluid_consumption = function(entity)
  if entity.type == "entity-ghost" or not entity.active then return 0 end
  local prototype = entity.prototype
  local energy_souce = prototype.fluid_energy_source_prototype
  if not energy_souce then return 0 end
  ---@cast prototype.energy_usage -?
  local fluid = entity.get_fluid(energy_souce.fluid_box.index)
  if not fluid or fluid.temperature and (fluid.temperature < energy_souce.minimum_input_temperature or fluid.temperature > energy_souce.maximum_input_temperature) then return 0 end
  local fluid_prototype = prototypes.fluid[fluid.name]
  local energy_usage = prototype.energy_usage * 60 * (prototype.energy_usage_quality_scaling and prototype.energy_usage_quality_multiplier[entity.quality] or 1)
  local stored_energy = 0 --[[@as number]]
  if energy_souce.burns_fluid and fluid_prototype.fuel_value ~= 0 then
    stored_energy = fluid_prototype.fuel_value                                                                                                        -- J/unit
  elseif not energy_souce.burns_fluid and fluid.temperature then
    local deltaT = math.min(fluid.temperature, math.min(energy_souce.maximum_temperature or fluid.temperature)) - fluid_prototype.default_temperature -- C
    stored_energy = deltaT * fluid_prototype.heat_capacity                                                                                            -- J/unit
  end
  return stored_energy > 0 and energy_usage / stored_energy or 0
end

return perel
