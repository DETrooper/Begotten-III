--[[
	Begotten III: Jesus Wept
	By: DETrooper, cash wednesday, gabs, alyousha35

	Other credits: kurozael, Alex Grist, Mr. Meow, zigbomb
--]]

Clockwork.kernel:IncludePrefixed("shared.lua")

game.AddParticles("particles/fire_01.pcf");
PrecacheParticleSystem("fire_large_02");

-- Called when the target ID HUD should be painted.
function ENT:HUDPaintTargetID(x, y, alpha)
	local name = self:GetNWString("name");
	
	if !name or name:len() == 0 then
		y = Clockwork.kernel:DrawInfo("A large and formidable Goreic warship.", x, y, Clockwork.option:GetColor("white"), alpha);
	else
		y = Clockwork.kernel:DrawInfo("A large and formidable Goreic warship. The name '"..name.."' is chiselled onto its side in Goreic script.", x, y, Clockwork.option:GetColor("white"), alpha);
	end
end;

function ENT:Think()
	if self:GetNWBool("Ignited") then
		local curTime = CurTime();
		
		if !self.nextBurnCheck or self.nextBurnCheck < curTime then
			if !self:IsDormant() then
				-- The engine destroys the effect when the ship goes dormant, leaving a NULL handle behind,
				-- so recreate it whenever the old one is no longer valid.
				if not IsValid(self.Particles) then
					self.Particles = CreateParticleSystem(self, "fire_large_02", 1, 0, Vector(0, 0, 16));
				end

				if not self.Sound then
					self.Sound = CreateSound(self, "ambient/fire/fire_med_loop1.wav");
				end
				if self.Sound and not self.Sound:IsPlaying() then
					self.Sound:PlayEx(0.2, 100);
				end
			else 
				if self.Particles then
					if IsValid(self.Particles) then self.Particles:StopEmissionAndDestroyImmediately(); end
					self.Particles = nil;
				end
			
				if self.Sound then
					self.Sound:Stop();
					self.Sound = nil;
				end
			end
			
			self.nextBurnCheck = curTime + 0.5;
		end
	else
		if self.Particles then
			if IsValid(self.Particles) then self.Particles:StopEmissionAndDestroyImmediately(); end
			self.Particles = nil;
		end
	
		if self.Sound then
			self.Sound:Stop();
			self.Sound = nil;
		end
	end
end

function ENT:OnRemove()
	if self.Particles then
		if IsValid(self.Particles) then self.Particles:StopEmissionAndDestroyImmediately(); end
		self.Particles = nil;
	end
	
	if self.Sound then
		self.Sound:Stop();
		self.Sound = nil;
	end
end