--[[
	Begotten III: Jesus Wept
--]]

local drop = EffectData();
local map = game.GetMap();

if cwWeather.Emitter2D then
	cwWeather.Emitter2D:Finish()
	cwWeather.Emitter2D = nil;
end

function cwWeather:Think()
	local curTime = CurTime();
	local weather;
	
	if zones then
		local zoneTable = zones.currentZoneTable or zones.cwDefaultZone;
		
		if zoneTable then
			if zoneTable.weatherOverride then
				weather = zoneTable.weatherOverride;
				self.weatherFadeTime = nil;
			elseif !zoneTable.hasWeather then
				if self.loopingAmbience then
					if !self.weatherFadeTime then
						self.weatherFadeTime = curTime + 0.5;
					elseif curTime >= self.weatherFadeTime then
						self.loopingAmbience:FadeOut(2);
						self.loopingAmbience = nil;
						self.currentLoopingTrack = nil;
						self.weatherFadeTime = nil;
					end
				end
			
				return;
			else
				self.weatherFadeTime = nil;
			end
		else
			self.weatherFadeTime = nil;
		end
	end
	
	if Clockwork.kernel:IsChoosingCharacter() then
		if map == "rp_district21" then
			-- Always snow for title screen & char creation.
			weather = "snow";
		else
			return;
		end
	elseif !weather then
		weather = self.weather;
	end

	if weather then
		local weatherTable = self.weatherTypes[weather];

		if weatherTable then
			local viewPos = EyePos();
			
			if weatherTable.precipitation then
				if !self.Emitter2D then
					self.Emitter2D = ParticleEmitter(viewPos);
				end
				
				self.Emitter2D:SetPos(viewPos);
			
				drop:SetOrigin(viewPos);
				util.Effect(weatherTable.precipitation, drop);
			else
				if self.Emitter2D then
					self.Emitter2D:Finish()
					self.Emitter2D = nil;
				end
			end
			
			local outside = self:IsOutside(viewPos);
		
			if weatherTable.ambience then
				if !self.nextWeatherAmbience or self.nextWeatherAmbience < curTime then
					self.nextWeatherAmbience = curTime + math.random(5, 10);
				
					if outside then
						Clockwork.Client:EmitSound(weatherTable.ambience[math.random(1, #weatherTable.ambience)] or "", 75, math.random(98, 102), 0.5);
					else
						if Clockwork.Client:InTower() then
							Clockwork.Client:EmitSound(weatherTable.ambience[math.random(1, #weatherTable.ambience)] or "", 75, math.random(98, 102), 0.05);
						else
							Clockwork.Client:EmitSound(weatherTable.ambience[math.random(1, #weatherTable.ambience)] or "", 75, math.random(98, 102), 0.25);
						end
					end
				end
			end
			
			if weatherTable.loopingAmbience then
				if self.loopingAmbience and self.currentLoopingTrack ~= weatherTable.loopingAmbience then
					self.loopingAmbience:FadeOut(2);
					self.loopingAmbience = nil;
					self.currentLoopingTrack = nil;
				end

				if !self.loopingAmbience then
					self.loopingAmbience = CreateSound(Clockwork.Client, weatherTable.loopingAmbience);
					self.currentLoopingTrack = weatherTable.loopingAmbience;
					
					if outside then
						self.loopingAmbience:PlayEx(0.4, 100);
					else
						if Clockwork.Client:InTower() then
							self.loopingAmbience:PlayEx(0.05, 100);
						else
							self.loopingAmbience:PlayEx(0.2, 100);
						end
					end
				end
				
				if outside and self.loopingAmbience:GetVolume() < 0.5 then
					self.loopingAmbience:ChangeVolume(0.5, 0.5);
				elseif !outside then
					if Clockwork.Client:InTower() and self.loopingAmbience:GetVolume() > 0.05 then
						self.loopingAmbience:ChangeVolume(0.05, 0.5);
					elseif self.loopingAmbience:GetVolume() > 0.25 then
						self.loopingAmbience:ChangeVolume(0.25, 0.5);
					end
				end
				
				return;
			end
		end
	end
	
	if self.Emitter2D then
		self.Emitter2D:Finish()
		self.Emitter2D = nil;
	end
	
	if self.loopingAmbience then
		self.loopingAmbience:FadeOut(2);
		self.loopingAmbience = nil;
		self.currentLoopingTrack = nil;
		self.weatherFadeTime = nil;
	end
end

function cwWeather:OverrideZoneFogColors(zoneTable)
	if Clockwork.Client.dueling or Clockwork.kernel:IsChoosingCharacter() then return end;

	if self.weather and zoneTable.hasWeather then
		local weatherTable = self.weatherTypes[self.weather];
		
		if weatherTable then
			if cwDayNight and cwDayNight.nightWeight and zoneTable.hasNight then
				if weatherTable.fogColorsNight then
					local fogColors = weatherTable.fogColors;
					local fogColorsNight = weatherTable.fogColorsNight;
					
					return {r = Lerp(cwDayNight.nightWeight, fogColors.r, fogColorsNight.r), g = Lerp(cwDayNight.nightWeight, fogColors.g, fogColorsNight.g), b = Lerp(cwDayNight.nightWeight, fogColors.b, fogColorsNight.b)};
				end
			elseif weatherTable.fogColors then
				return weatherTable.fogColors;
			end
		end
	end
end

function cwWeather:OverrideZoneFogDistance(zoneTable, fogStart, fogEnd)
	local map = game.GetMap();

	if Clockwork.kernel:IsChoosingCharacter() then
		if cwMapScene and Clockwork.Client.MenuVector and cwMapScene.curStored and cwMapScene.curStored.position and cwMapScene.curStored.position:IsEqualTol(Clockwork.Client.MenuVector, 5) then
			if map == "rp_district21" then
				return 128, 1024;
			else
				return 4000, 4028;
			end
		else
			return;
		end
	end

	if Clockwork.Client.dueling then return end;

	if self.weather and zoneTable.hasWeather then
		local weatherTable = self.weatherTypes[self.weather];
		
		if weatherTable then
			local targetStart, targetEnd;
			
			if map == "rp_district21" then
				if (!self:IsOutside(Clockwork.Client:GetPos()) and Clockwork.Client:InTower()) then
					targetStart = (self.weatherTypes["normal"].fogStart or zoneTable.fogStart) * 1.5;
					targetEnd = (self.weatherTypes["normal"].fogEnd or zoneTable.fogEnd) * 1.5;
				end
			elseif map == "rp_begotten3" and Clockwork.Client:InTower() then
				return fogStart, fogEnd;
			end
			
			if cwDayNight and cwDayNight.nightWeight then
				if zoneTable.hasNight then
					if (zoneTable.fogStartNight and zoneTable.fogEndNight) then
						targetStart = Lerp(cwDayNight.nightWeight, weatherTable.fogStart or fogStart, weatherTable.fogStartNight or zoneTable.fogStartNight);
						targetEnd = Lerp(cwDayNight.nightWeight, weatherTable.fogEnd or fogEnd, weatherTable.fogEndNight or zoneTable.fogEndNight);
					end
				end
			end

			if !targetStart or !targetEnd then
				targetStart = weatherTable.fogStart or fogStart;
				targetEnd = weatherTable.fogEnd or fogEnd;
			end

			return targetStart, targetEnd;
		end
	end
end

netstream.Hook("SetWeather", function(weather)
	cwWeather.weather = weather;
	
	local weatherTable = cwWeather.weatherTypes[weather];
	
	if cwWeather.loopingAmbience then
		if zones then
			local zoneTable = zones.currentZoneTable or zones.cwDefaultZone;
			if zoneTable and zoneTable.weatherOverride then
				return;
			end
		end

		if weatherTable and weatherTable.loopingAmbience and cwWeather.currentLoopingTrack == weatherTable.loopingAmbience then
			return;
		end
		
		cwWeather.loopingAmbience:FadeOut(2);
		cwWeather.loopingAmbience = nil;
		cwWeather.currentLoopingTrack = nil;
		cwWeather.weatherFadeTime = nil;
	end
end);