local fallTrace = {mask = MASK_SOLID_BRUSHONLY, output = {}};

function EFFECT:Init(data)
	local cwWeather = cwWeather;
	local emitter = cwWeather.Emitter2D;

	if (emitter) then
		if cwWeather.weather == "blizzard" then
			for i = 1, 30 do
				local r = math.random(0, 1500);
				local t = math.Rand(-math.pi, math.pi);
				local pos = data:GetOrigin() + Vector(math.cos( t ) * r, math.sin( t ) * r, math.min(550, cwWeather.HeightMin or 550)) - Vector(400, 400, 0);
				
				if (cwWeather:IsOutside(pos)) then
					local p = emitter:Add("simpleweather/snow", pos);

					local velocity = Vector(200, 200, -400);
					
					fallTrace.start = pos;
					fallTrace.endpos = pos + velocity * 4;
					util.TraceLine(fallTrace);
					
					p:SetVelocity(velocity)
					p:SetRoll(math.random(-360, 360))
					p:SetDieTime(4 * fallTrace.output.Fraction)
					p:SetStartAlpha(200)
					p:SetEndAlpha(Lerp(fallTrace.output.Fraction, 200, p:GetEndAlpha()))
					p:SetStartSize(1.25)
					p:SetEndSize(1.25)
					p:SetColor(200, 200, 200)
				end
			end
		else
			for i = 1, 15 do
				local r = math.random(0, 1500);
				local t = math.Rand(-math.pi, math.pi);
				local pos = data:GetOrigin() + Vector(math.cos( t ) * r, math.sin( t ) * r, math.min(550, cwWeather.HeightMin or 550));
				
				if (cwWeather:IsOutside(pos)) then
					local p = emitter:Add("simpleweather/snow", pos);
					
					local velocity = Vector(20 + math.random(-5, 5), 20 + math.random(-5, 5), -80);
					
					fallTrace.start = pos;
					fallTrace.endpos = pos + velocity * 9;
					util.TraceLine(fallTrace);
					
					p:SetVelocity(velocity)
					p:SetRoll(math.random(-360, 360))
					p:SetDieTime(9 * fallTrace.output.Fraction)
					p:SetStartAlpha(200)
					p:SetEndAlpha(Lerp(fallTrace.output.Fraction, 200, p:GetEndAlpha()))
					p:SetStartSize(1)
					p:SetEndSize(1)
					p:SetColor(200, 200, 200)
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
