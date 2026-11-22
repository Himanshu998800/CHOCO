-- CHOCO CHAOS — lightweight client-side motion for authored ambient props.
-- Only parts explicitly tagged by the premium Studio pass are animated.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local animated = {}

local function register(instance)
	if not instance:IsA("BasePart") or animated[instance] then return end
	local motion = instance:GetAttribute("ChocoAmbientMotion")
	if motion ~= "Float" and motion ~= "Pulse" and motion ~= "Spin" and motion ~= "Sway" then return end
	if not instance.Anchored then return end

	local light = instance:FindFirstChildOfClass("PointLight")
	animated[instance] = {
		Motion = motion,
		BaseCFrame = instance.CFrame,
		BaseTransparency = instance.Transparency,
		BaseSize = instance.Size,
		Amplitude = math.clamp(tonumber(instance:GetAttribute("ChocoAmbientAmplitude")) or 0.06, 0, 0.2),
		Phase = math.random() * math.pi * 2,
		Light = light,
		BaseBrightness = light and light.Brightness or 0,
		BaseRange = light and light.Range or 0,
	}
	instance.Destroying:Connect(function()
		animated[instance] = nil
	end)
end

for _, item in ipairs(Workspace:GetDescendants()) do
	register(item)
end
Workspace.DescendantAdded:Connect(function(item)
	-- The Studio generator parents a prop before it assigns its motion tag.
	-- Deferring one scheduler turn lets the tag and optional light exist first.
	task.defer(register, item)
end)

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	for item, state in pairs(animated) do
		if not item.Parent then
			animated[item] = nil
			continue
		end

		local wave = math.sin(now * 1.35 + state.Phase)
		if state.Motion == "Float" then
			item.CFrame = state.BaseCFrame * CFrame.new(0, wave * state.Amplitude, 0)
		elseif state.Motion == "Spin" then
			item.CFrame = state.BaseCFrame * CFrame.Angles(0, now * 0.5 + state.Phase, 0)
		elseif state.Motion == "Sway" then
			item.CFrame = state.BaseCFrame * CFrame.Angles(0, 0, wave * state.Amplitude)
		elseif state.Motion == "Pulse" then
			item.Transparency = math.clamp(state.BaseTransparency + (wave + 1) * 0.025, 0, 0.85)
			if state.Light and state.Light.Parent then
				state.Light.Brightness = state.BaseBrightness * (0.8 + (wave + 1) * 0.1)
				state.Light.Range = state.BaseRange * (0.96 + (wave + 1) * 0.02)
			end
		end
	end
end)
