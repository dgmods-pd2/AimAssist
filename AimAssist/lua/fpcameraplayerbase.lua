if not _G.DGAimAssist then
	dofile(ModPath .. "lua/core.lua")
end

local orig_update_rot = FPCameraPlayerBase._update_rot
function FPCameraPlayerBase:_update_rot(axis, unscaled_axis)
	orig_update_rot(self, axis, unscaled_axis)
	local dt = TimerManager:game():delta_time()
	_G.DGAimAssist:apply_camera_assist(self, dt)
end
