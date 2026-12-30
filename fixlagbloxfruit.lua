--!strict
-- ============================================================================
-- FULL-WIPE FPS MODE (SINGLE-FILE: Main.lua)
-- Direct :Destroy() on VFX, lights, textures, sea/weather & cosmetics
-- ============================================================================

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Terrain = Workspace:FindFirstChildOfClass("Terrain")

local pcall = pcall
local string_lower = string.lower
local string_find = string.find

local KILL: { [string]: boolean } = {
	ParticleEmitter = true,
	Trail = true,
	Beam = true,
	Fire = true,
	Smoke = true,
	Sparkles = true,
	Explosion = true,
	PointLight = true,
	SpotLight = true,
	SurfaceLight = true,
	Highlight = true,
	SelectionBox = true,
	Handles = true,
	ArcHandles = true,
	BoxHandleAdornment = true,
	CylinderHandleAdornment = true,
	SphereHandleAdornment = true,
	Decal = true,
	Texture = true,
	SurfaceAppearance = true,
	Clouds = true,
	Atmosphere = true,
	Sky = true,
	BloomEffect = true,
	BlurEffect = true,
	ColorCorrectionEffect = true,
	DepthOfFieldEffect = true,
	SunRaysEffect = true,
	Shirt = true,
	Pants = true,
	ShirtGraphic = true,
	Accessory = true,
}

local SEA_KEYWORDS = {
	"water", "wave", "sea", "ocean", "foam", "splash",
	"ripple", "wake", "bubble", "fog", "mist", "rain",
	"storm", "thunder", "lightning", "spray", "tsunami",
}

local function isSeaName(name: string): boolean
	local low = string_lower(name)
	for i = 1, #SEA_KEYWORDS do
		if string_find(low, SEA_KEYWORDS[i], 1, true) then
			return true
		end
	end
	return false
end

local function wipeGlobals()
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.ShadowSoftness = 0
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0
		Lighting.FogStart = 0
		Lighting.FogEnd = 65
		for _, c in ipairs(Lighting:GetChildren()) do
			if KILL[c.ClassName] or c:IsA("PostEffect") or isSeaName(c.Name) then
				c:Destroy()
			end
		end
	end)

	if Terrain then
		pcall(function()
			Terrain.Decoration = false
			Terrain.WaterWaveSize = 0
			Terrain.WaterWaveSpeed = 0
			Terrain.WaterReflectance = 0
			Terrain.WaterTransparency = 1
			local clouds = Terrain:FindFirstChildOfClass("Clouds")
			if clouds then
				clouds:Destroy()
			end
		end)
	end

	pcall(function()
		UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
	end)
end

local function wipeInst(inst: Instance)
	if inst.Parent == nil then
		return
	end

	local cn = inst.ClassName
	if KILL[cn] then
		pcall(function() inst:Destroy() end)
		return
	end

	if cn == "Sound" then
		pcall(function()
			local s = inst :: Sound
			s.Volume = 0
			s:Stop()
		end)
		return
	end

	if (inst:IsA("BasePart") or inst:IsA("Folder") or inst:IsA("Model")) and isSeaName(inst.Name) then
		pcall(function() inst:Destroy() end)
		return
	end

	if inst:IsA("BasePart") then
		inst.CastShadow = false
		inst.Reflectance = 0
		if inst.Material ~= Enum.Material.SmoothPlastic then
			pcall(function() inst.Material = Enum.Material.SmoothPlastic end)
		end
	end
end

wipeGlobals()

Lighting.ChildAdded:Connect(function(c: Instance)
	if KILL[c.ClassName] or c:IsA("PostEffect") or isSeaName(c.Name) then
		pcall(function() c:Destroy() end)
	end
end)

Workspace.DescendantAdded:Connect(wipeInst)

task.spawn(function()
	local ok, desc = pcall(function() return Workspace:GetDescendants() end)
	if not ok or not desc then
		return
	end
	for i = 1, #desc do
		wipeInst(desc[i])
		if i % 1500 == 0 then
			task.wait()
		end
	end
end)
