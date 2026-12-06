local function ns(n) local t = {} for _, k in n.Keypoints do table.insert(t, string.format("%.2g:%.3g", k.Time, k.Value)) end return table.concat(t, " ") end
local function cs(c) local t = {} for _, k in c.Keypoints do table.insert(t, string.format("%.2g:#%s", k.Time, k.Value:ToHex())) end return table.concat(t, " ") end
local out = {}
for _, key in { "WaterSplash", "GoldSparkle", "Confetti", "JackGlow", "DirtPuff" } do
	local a = game.ReplicatedStorage.Assets.Fx[key]
	local attrs = {}
	for k, v in a:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
	table.insert(out, key .. " (" .. a.ClassName .. ") [" .. table.concat(attrs, ",") .. "] CFrame " .. tostring(a.CFrame.Position))
	for _, e in a:GetChildren() do
		if e:IsA("ParticleEmitter") then
			local ea = {}
			for k, v in e:GetAttributes() do table.insert(ea, k .. "=" .. tostring(v)) end
			table.insert(out, string.format("  %s en=%s rate=%g life=%g-%g speed=%g-%g spread=%g,%g accel=%s drag=%g size=[%s] transp=[%s] color=[%s] lightE=%g lightI=%g tex=%s zoff=%g rot=%g-%g rotspd=%g-%g orient=%s shape=%s style=%s lock=%s timeScale=%g brightness=%g [%s]",
				e.Name, tostring(e.Enabled), e.Rate, e.Lifetime.Min, e.Lifetime.Max, e.Speed.Min, e.Speed.Max, e.SpreadAngle.X, e.SpreadAngle.Y, tostring(e.Acceleration), e.Drag,
				ns(e.Size), ns(e.Transparency), cs(e.Color), e.LightEmission, e.LightInfluence, e.Texture, e.ZOffset, e.Rotation.Min, e.Rotation.Max, e.RotSpeed.Min, e.RotSpeed.Max,
				e.Orientation.Name, e.Shape.Name, e.ShapeStyle.Name, tostring(e.LockedToPart), e.TimeScale, e.Brightness, table.concat(ea, ",")))
		end
	end
end
return table.concat(out, "\n")
