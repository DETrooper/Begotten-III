local fallTrace = {mask = MASK_SOLID_BRUSHONLY, output = {}};

function EFFECT:Init( data )
	local cwWeather = cwWeather;
	local emitter = cwWeather.Emitter2D;

	if (emitter) then
		local currentWeather = cwWeather.weather;
	
		if currentWeather == "thunderstorm" then
			for i = 1, 30 do
				local r = math.random(0, 800);
				local t = math.Rand(-math.pi, math.pi);
				local pos = data:GetOrigin() + Vector(math.cos(t) * r, math.sin(t) * r, 400);
				
				if (cwWeather:IsOutside(pos)) then
					local p = emitter:Add("simpleweather/water_drop", pos);
					
					local velocity = Vector(-20, -20, -900);
					
					fallTrace.start = pos;
					fallTrace.endpos = pos + velocity * 5;
					util.TraceLine(fallTrace);
					
					p:SetVelocity(velocity)
					p:SetDieTime(5 * fallTrace.output.Fraction)
					p:SetStartAlpha(255)
					p:SetEndAlpha(Lerp(fallTrace.output.Fraction, 255, p:GetEndAlpha()))
					p:SetStartSize(1.5)
					p:SetEndSize(1.5)
					p:SetColor(255, 255, 255)
				end
			end
		elseif currentWeather == "bloodstorm" then
			for i = 1, 30 do
				local r = math.random(0, 800);
				local t = math.Rand(-math.pi, math.pi);
				local pos = data:GetOrigin() + Vector(math.cos(t) * r, math.sin(t) * r, 400);
				
				if (cwWeather:IsOutside(pos)) then
					local p = emitter:Add("simpleweather/water_drop", pos);
					
					local velocity = Vector(0, 0, -700);
					
					fallTrace.start = pos;
					fallTrace.endpos = pos + velocity * 6;
					util.TraceLine(fallTrace);
					
					p:SetVelocity(velocity)
					p:SetDieTime(6 * fallTrace.output.Fraction)
					p:SetStartAlpha(255)
					p:SetEndAlpha(Lerp(fallTrace.output.Fraction, 255, p:GetEndAlpha()))
					p:SetStartSize(2)
					p:SetEndSize(2)
					p:SetColor(200, 0, 0)
				end
			end
		else
			for i = 1, 15 do
				local r = math.random(0, 1000);
				local t = math.Rand(-math.pi, math.pi);
				local pos = data:GetOrigin() + Vector(math.cos(t) * r, math.sin(t) * r, 400);
				
				if (cwWeather:IsOutside(pos)) then
					local p = emitter:Add("simpleweather/water_drop", pos);
					
					local velocity = Vector(0, 0, -700);
					
					fallTrace.start = pos;
					fallTrace.endpos = pos + velocity * 6;
					util.TraceLine(fallTrace);
					
					p:SetVelocity(velocity)
					p:SetDieTime(6 * fallTrace.output.Fraction)
					p:SetStartAlpha(255)
					p:SetEndAlpha(Lerp(fallTrace.output.Fraction, 255, p:GetEndAlpha()))
					p:SetStartSize(1.25)
					p:SetEndSize(1.25)
					p:SetColor(255, 255, 255)
				end
			end
		end
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()

end