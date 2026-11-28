if not _G.DGAimAssist then
	dofile(ModPath .. "lua/core.lua")
end

local AA = _G.DGAimAssist
local mod_path = ModPath

Hooks:Add("LocalizationManagerPostInit", "DGAimAssist_Loc", function(loc)
	loc:load_localization_file(mod_path .. "loc/portuguese.txt")
	loc:load_localization_file(mod_path .. "loc/english.txt", false)
end)

Hooks:Add("MenuManagerSetupCustomMenus", "DGAimAssist_MenuSetup", function(menu_manager, nodes)
	MenuHelper:NewMenu("dg_aim_assist_menu")
end)

Hooks:Add("MenuManagerPopulateCustomMenus", "DGAimAssist_MenuPopulate", function(menu_manager, nodes)
	function MenuCallbackHandler:DGAAToggle(item)
		local key = item:name():gsub("^dg_aa_", "")
		AA.settings[key] = (item:value() == "on")
		AA:save_settings()
	end
	function MenuCallbackHandler:DGAASlider(item)
		local key = item:name():gsub("^dg_aa_", "")
		AA.settings[key] = item:value()
		AA:save_settings()
	end
	function MenuCallbackHandler:DGAAMulti(item)
		local key = item:name():gsub("^dg_aa_", "")
		AA.settings[key] = item:value()
		AA:save_settings()
	end

	MenuHelper:AddToggle({ id = "dg_aa_enabled", title = "dg_aa_enabled_title", desc = "dg_aa_enabled_desc", callback = "DGAAToggle", value = AA.settings.enabled, menu_id = "dg_aim_assist_menu", priority = 10 })
	MenuHelper:AddToggle({ id = "dg_aa_ads_only", title = "dg_aa_ads_only_title", desc = "dg_aa_ads_only_desc", callback = "DGAAToggle", value = AA.settings.ads_only, menu_id = "dg_aim_assist_menu", priority = 9 })
	MenuHelper:AddToggle({ id = "dg_aa_snap_only", title = "dg_aa_snap_only_title", desc = "dg_aa_snap_only_desc", callback = "DGAAToggle", value = AA.settings.snap_only, menu_id = "dg_aim_assist_menu", priority = 8 })
	MenuHelper:AddMultipleChoice({ id = "dg_aa_target_bone", title = "dg_aa_bone_title", desc = "dg_aa_bone_desc", callback = "DGAAMulti", items = { "dg_aa_bone_chest", "dg_aa_bone_head" }, value = AA.settings.target_bone, menu_id = "dg_aim_assist_menu", priority = 7 })
	MenuHelper:AddSlider({ id = "dg_aa_fov_deg", title = "dg_aa_fov_title", desc = "dg_aa_fov_desc", callback = "DGAASlider", value = AA.settings.fov_deg, min = 3, max = 20, step = 1, show_value = true, menu_id = "dg_aim_assist_menu", priority = 6 })
	MenuHelper:AddSlider({ id = "dg_aa_strength", title = "dg_aa_strength_title", desc = "dg_aa_strength_desc", callback = "DGAASlider", value = AA.settings.strength, min = 5, max = 35, step = 1, show_value = true, menu_id = "dg_aim_assist_menu", priority = 5 })
end)

Hooks:Add("MenuManagerBuildCustomMenus", "DGAimAssist_MenuBuild", function(menu_manager, nodes)
	nodes["dg_aim_assist_menu"] = MenuHelper:BuildMenu("dg_aim_assist_menu")
	MenuHelper:AddMenuItem(nodes["blt_options"], "dg_aim_assist_menu", "dg_aa_menu_title", "dg_aa_menu_desc")
end)
