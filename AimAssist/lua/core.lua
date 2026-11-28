if _G.DGAimAssist then
	return
end

_G.DGAimAssist = {
	save_path = SavePath .. "dg_aim_assist.txt",
	settings = {
		enabled = true,
		ads_only = true,
		snap_only = true,
		target_bone = 1, -- 1 = Chest (Spine2), 2 = Head
		fov_deg = 10,
		strength = 20,
		max_distance = 3500
	},
	_was_ads = false,
	_snap_until = 0,
	_locked_unit = nil
}

local AA = _G.DGAimAssist

function AA:load_settings()
	local f = io.open(self.save_path, "r")
	if f then
		local raw = f:read("*all")
		f:close()
		local ok, data = pcall(json.decode, raw)
		if ok and type(data) == "table" then
			for k, v in pairs(data) do
				if self.settings[k] ~= nil then
					self.settings[k] = v
				end
			end
		end
	end
end

function AA:save_settings()
	local f = io.open(self.save_path, "w+")
	if f then
		f:write(json.encode(self.settings))
		f:close()
	end
end

local function angle_diff(a, b)
	return ((a - b + 180) % 360) - 180
end

function AA:get_target_pos(unit)
	local bone_name = self.settings.target_bone == 2 and "Head" or "Spine2"
	local obj = unit:get_object(Idstring(bone_name)) or unit:get_object(Idstring("Head")) or unit:get_object(Idstring("Spine1"))
	if obj then
		return obj:position()
	end
	return unit:movement() and unit:movement():m_head_pos() or unit:position()
end

function AA:find_best_target(cam_pos, cam_fwd)
	local enemies = managers.enemy and managers.enemy:all_enemies()
	if not enemies then
		return nil, nil
	end

	local gstate = managers.groupai and managers.groupai:state()
	local max_dis = self.settings.max_distance or 3500
	local max_ang = self.settings.fov_deg or 10
	local slot_mask = managers.slot:get_mask("world_geometry")

	local best_unit, best_pos, best_ang
	for _, u_data in pairs(enemies) do
		local unit = u_data and u_data.unit
		if alive(unit) then
			local cd = unit:character_damage()
			local brain = unit:brain()
			local is_dead = cd and cd.dead and cd:dead()
			local is_hostage = brain and brain.is_hostage and brain:is_hostage()
			local is_converted = gstate and gstate.is_enemy_converted_to_criminal and gstate:is_enemy_converted_to_criminal(unit)

			if not is_dead and not is_hostage and not is_converted then
				local tpos = self:get_target_pos(unit)
				local diff = tpos - cam_pos
				local dis = diff:length()
				if dis > 50 and dis <= max_dis then
					local dir = diff / dis
					local ang = mvector3.angle(cam_fwd, dir)
					if ang <= max_ang and (not best_ang or ang < best_ang) then
						local ray = World:raycast("ray", cam_pos, tpos, "slot_mask", slot_mask)
						if not ray then
							best_ang = ang
							best_unit = unit
							best_pos = tpos
						end
					end
				end
			end
		end
	end

	return best_unit, best_pos
end

function AA:apply_camera_assist(cam_base, dt)
	if not self.settings.enabled or not cam_base or not cam_base._camera_properties then
		return
	end

	local player = managers.player and managers.player:player_unit()
	local mov = alive(player) and player:movement()
	local state = mov and mov:current_state()
	if not state or not state._state_data then
		self._was_ads = false
		self._locked_unit = nil
		return
	end

	local in_ads = state._state_data.in_steelsight and true or false
	local now = TimerManager:game():time()

	if in_ads and not self._was_ads then
		self._snap_until = now + 0.35
		self._locked_unit = nil
	elseif not in_ads then
		self._locked_unit = nil
	end
	self._was_ads = in_ads

	if self.settings.ads_only and not in_ads then
		return
	end
	if self.settings.snap_only and now > self._snap_until then
		return
	end

	local cam = player:camera()
	local cam_pos = cam and cam:position()
	local cam_fwd = cam and cam:forward()
	if not cam_pos or not cam_fwd then
		return
	end

	local target_pos
	if alive(self._locked_unit) then
		local cd = self._locked_unit:character_damage()
		if not (cd and cd.dead and cd:dead()) then
			target_pos = self:get_target_pos(self._locked_unit)
		else
			self._locked_unit = nil
		end
	end

	if not target_pos then
		local unit, pos = self:find_best_target(cam_pos, cam_fwd)
		if unit and pos then
			self._locked_unit = unit
			target_pos = pos
		end
	end

	if not target_pos then
		return
	end

	local dir = (target_pos - cam_pos):normalized()
	local desired_rot = Rotation(dir, math.UP)
	local desired_yaw = desired_rot:yaw()
	local desired_pitch = desired_rot:pitch()

	local cur_yaw = cam_base._camera_properties.spin
	local cur_pitch = cam_base._camera_properties.pitch

	local dy = angle_diff(desired_yaw, cur_yaw)
	local dp = angle_diff(desired_pitch, cur_pitch)
	local step = math.min(1.0, (self.settings.strength or 20) * (dt or 0.016))

	local new_yaw = cur_yaw + dy * step
	local new_pitch = math.clamp(cur_pitch + dp * step, -85, 85)
	cam_base._camera_properties.spin = new_yaw
	cam_base._camera_properties.pitch = new_pitch

	if cam_base._output_data then
		local new_rot = Rotation(new_yaw, new_pitch, 0)
		cam_base._output_data.rotation = new_rot
		if cam and cam.set_rotation then
			cam:set_rotation(new_rot)
		end
	end
end

AA:load_settings()
