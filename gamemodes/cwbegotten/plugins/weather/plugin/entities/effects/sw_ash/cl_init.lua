local fallTrace = {mask = MASK_SOLID_BRUSHONLY, output = {}};

function EFFECT:Init(data)
	local cwWeather = cwWeather;
	local emitter = cwWeather.Emitter2D;

	if (emitter) then
		for i = 1, 12 do
			local r = math.random(0, 1500);
			local t = math.Rand(-math.pi, math.pi);
			local pos = data:GetOrigin() + Vector(math.cos( t ) * r, math.sin( t ) * r, math.min(250, cwWeather.HeightMin or 250));
			
			if (cwWeather:IsOutside(pos)) then
				local p = emitter:Add("simpleweather/snow", pos);
				
				local velocity = Vector(20 + math.random(-10, 10), 20 + math.random(-10, 10), -55);
				
				fallTrace.start = pos;
				fallTrace.endpos = pos + velocity * 8;
				util.TraceLine(fallTrace);
				
				p:SetVelocity(velocity)
				p:SetRoll(math.random(-360, 360))
				p:SetDieTime(8 * fallTrace.output.Fraction)
				p:SetStartAlpha(255)
				p:SetEndAlpha(Lerp(fallTrace.output.Fraction, 255, p:GetEndAlpha()))
				p:SetStartSize(1)
				p:SetEndSize(1)
				p:SetColor(5, 5, 5)
			end
		end
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
	
end
