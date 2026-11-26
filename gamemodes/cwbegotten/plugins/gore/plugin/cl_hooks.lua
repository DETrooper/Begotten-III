--[[
	Begotten III: Jesus Wept
	By: DETrooper, cash wednesday, gabs, alyousha35

	Other credits: kurozael, Alex Grist, Mr. Meow, zigbomb
--]]

if CLIENT then
	game.AddParticles("particles/fire_01.pcf");
	PrecacheParticleSystem("fire_small_01");
end;

-- Called when an entity's target ID HUD should be painted.
function cwGore:HUDPaintEntityTargetID(entity, info)
	local class = entity:GetClass();
	
	if (class == "prop_physics") then
		if (entity:GetModel() == "models/gibs/hgibs.mdl") then
			info.y = Clockwork.kernel:DrawInfo("A human skull.", info.x, info.y, Clockwork.option:GetColor("target_id"), info.alpha);
		end;
	elseif (class == "prop_ragdoll") then
		local model = entity:GetModel();
		
		if (model == "models/undead/charple01.mdl") then
			info.y = Clockwork.kernel:DrawInfo("A rotting body.", info.x, info.y, Clockwork.option:GetColor("target_id"), info.alpha);
		elseif (model == "models/skeleton/skeleton_torso2.mdl") then
			info.y = Clockwork.kernel:DrawInfo("A human ribcage.", info.x, info.y, Clockwork.option:GetColor("target_id"), info.alpha);
		elseif (model == "models/skeleton/skeleton_leg_l.mdl" or entity:GetModel() == "models/skeleton/skeleton_leg.mdl") then
			info.y = Clockwork.kernel:DrawInfo("A human leg bone.", info.x, info.y, Clockwork.option:GetColor("target_id"), info.alpha);
		elseif (model == "models/skeleton/skeleton_arm.mdl" or entity:GetModel() == "models/skeleton/skeleton_arm_l.mdl") then
			info.y = Clockwork.kernel:DrawInfo("A human arm bone.", info.x, info.y, Clockwork.option:GetColor("target_id"), info.alpha);
		end;
		
		if (entity:GetSkin() == 2) then
			info.y = Clockwork.kernel:DrawInfo("It is still fresh with blood.", info.x, info.y, Clockwork.option:GetColor("white"), info.alpha);
		end;
	end;
end;

local fliesDist = (1024 * 1024);

local function FliesThink(entity)
	local withinDist = LocalPlayer():GetPos():DistToSqr(entity:GetPos()) < fliesDist;

	if !entity.rottingSound and entity:WaterLevel() < 3 and withinDist then
		entity.rottingSound = true;
	
		entity:EmitSound("ambient/creatures/housefly_loop_0"..tostring(math.random(1, 2))..".wav", 60, math.random(95, 105));
	elseif entity.rottingSound and !withinDist then
		entity:StopSound("ambient/creatures/housefly_loop_01.wav");
		entity:StopSound("ambient/creatures/housefly_loop_02.wav");
		
		entity.rottingSound = false;
	end
end

function cwGore:OnEntityCreated(entity)
	if entity:GetModel() == "models/undead/charple01.mdl" then
		FliesThink(entity);
	end
end

function cwGore:EntityRemoved(entity)
	if IsValid(entity) then
		if entity.rottingSound then
			entity:StopSound("ambient/creatures/housefly_loop_01.wav");
			entity:StopSound("ambient/creatures/housefly_loop_02.wav");
		end
	end
end

function cwGore:OnEntityWaterLevelChanged(entity, oldLevel, newLevel)
	if entity:GetModel() == "models/undead/charple01.mdl" then
		if newLevel == 3 and entity.rottingSound then
			entity:StopSound("ambient/creatures/housefly_loop_01.wav");
			entity:StopSound("ambient/creatures/housefly_loop_02.wav");
			
			entity.rottingSound = false;
		end
	end
end

function cwGore:Think()
	local curTime = CurTime();

	if !self.nextFliesCheck or self.nextFliesCheck < curTime then
		self.nextFliesCheck = curTime + math.Rand(0.5, 1.5);
		
		for i, v in ipairs(ents.FindByModel("models/undead/charple01.mdl")) do
			FliesThink(v);
		end
	end
end

cwGore.ClientGibs = cwGore.ClientGibs or {};
cwGore.ClientGibIndex = cwGore.ClientGibIndex or 0;

local defaultGibModels = {
	"models/props_junk/watermelon01_chunk02a.mdl",
	"models/props_junk/watermelon01_chunk02b.mdl",
	"models/props_junk/watermelon01_chunk02c.mdl",
	"models/gibs/antlion_gib_medium_1.mdl",
	"models/gibs/antlion_gib_small_1.mdl",
	"models/gibs/antlion_gib_small_2.mdl"
};

local function EmitClientGibBlood(pos)
	local effect = EffectData();
		effect:SetOrigin(pos);
		effect:SetScale(8);
	util.Effect("BloodImpact", effect, true, true);
	util.Decal("Blood", pos + Vector(0, 0, 8), pos - Vector(0, 0, 32));
end;

net.Receive("cwCreateClientGibs", function()
	local pos = net.ReadVector();
	local count = net.ReadUInt(5);
	local modelCount = net.ReadUInt(4);
	local models;
	if (modelCount > 0) then
		models = {};
		for i = 1, modelCount do
			models[i] = net.ReadString();
		end;
	else
		models = defaultGibModels;
	end;
	local fadeDelay = net.ReadUInt(9);
	local dmgForce = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat());
	local bExplode = net.ReadBool();
	local bOnFire = net.ReadBool();

	local spawnedGibs;
	for i = 1, count do
		local model = models[math.random(1, #models)];
		local isSkull = (model == "models/gibs/hgibs.mdl");
		local gib = ents.CreateClientProp(model);

		if (IsValid(gib)) then
			if (isSkull or count == 1) then
				gib:SetPos(pos);
			else
				gib:SetPos(pos + Vector(math.random(-10, 10), math.random(-10, 10), math.random(0, 15)));
			end;
			gib:SetAngles(AngleRand());
			gib:Spawn();
			
			if (!isSkull) then
				gib:SetMaterial("models/flesh");
			else
				EmitClientGibBlood(gib:GetPos());
				if (bOnFire) then
					ParticleEffectAttach("fire_small_01", PATTACH_ABSORIGIN_FOLLOW, gib, 0);
				end;
			end;
			
			gib:SetCollisionGroup(COLLISION_GROUP_DEBRIS);

			local phys = gib:GetPhysicsObject();
			if (IsValid(phys)) then
				phys:Wake();
				if (dmgForce and dmgForce:LengthSqr() > 100) then
					phys:ApplyForceCenter(dmgForce);
					phys:AddAngleVelocity(VectorRand() * 300);
				elseif (bExplode) then
					phys:SetVelocity(Vector(
						math.random(-180, 180),
						math.random(-180, 180),
						math.random(200, 450)
					));
					phys:AddAngleVelocity(VectorRand() * 500);
				end;
			end;

			-- Ring buffer management (max 64 active gibs)
			cwGore.ClientGibIndex = (cwGore.ClientGibIndex % 64) + 1;
			local oldGib = cwGore.ClientGibs[cwGore.ClientGibIndex];
			if (IsValid(oldGib)) then
				oldGib:StopParticles();
				oldGib:Remove();
			end;
			cwGore.ClientGibs[cwGore.ClientGibIndex] = gib;
			spawnedGibs = spawnedGibs or {};
			spawnedGibs[#spawnedGibs + 1] = gib;
		end;
	end;
	if spawnedGibs then
		timer.Simple(2, function()
			local maxBlood = math.min(#spawnedGibs, 5);
			for i = 1, maxBlood do
				local g = spawnedGibs[i];
				if (IsValid(g)) then
					EmitClientGibBlood(g:GetPos());
				end;
			end;
		end);
		timer.Simple(fadeDelay, function()
			for i = 1, #spawnedGibs do
				local g = spawnedGibs[i];
				if (IsValid(g)) then
					g:StopParticles();
					g:Remove();
				end;
			end;
		end);
	end;
end);

net.Receive("cwClearClientGibs", function()
	if (cwGore.ClientGibs) then
		for i = 1, 64 do
			local gib = cwGore.ClientGibs[i];
			if (IsValid(gib)) then
				gib:StopParticles();
				gib:Remove();
			end;
		end;
		cwGore.ClientGibs = {};
		cwGore.ClientGibIndex = 0;
	end;
end);

--[[

	plugin.Remove("LIMBS")
		LIMBS = {}
		LIMBS.Groups = {
			["left hand"] = {
				"ValveBiped.Bip01_L_Hand",
				"ValveBiped.Bip01_L_Wrist",
				"ValveBiped.Bip01_L_Finger0",
				"ValveBiped.Bip01_L_Finger1",
				"ValveBiped.Bip01_L_Finger2",
				"ValveBiped.Bip01_L_Finger3",
				"ValveBiped.Bip01_L_Finger4",
				"ValveBiped.Bip01_L_Finger01",
				"ValveBiped.Bip01_L_Finger02",
				"ValveBiped.Bip01_L_Finger11",
				"ValveBiped.Bip01_L_Finger12",
				"ValveBiped.Bip01_L_Finger21",
				"ValveBiped.Bip01_L_Finger22",
				"ValveBiped.Bip01_L_Finger31",
				"ValveBiped.Bip01_L_Finger32",
				"ValveBiped.Bip01_L_Finger41",
				"ValveBiped.Bip01_L_Finger42",
			},
			
			["right hand"] = {
				"ValveBiped.Bip01_R_Hand",
				"ValveBiped.Bip01_R_Wrist",
				"ValveBiped.Bip01_R_Finger0",
				"ValveBiped.Bip01_R_Finger1",
				"ValveBiped.Bip01_R_Finger2",
				"ValveBiped.Bip01_R_Finger3",
				"ValveBiped.Bip01_R_Finger4",
				"ValveBiped.Bip01_R_Finger01",
				"ValveBiped.Bip01_R_Finger02",
				"ValveBiped.Bip01_R_Finger11",
				"ValveBiped.Bip01_R_Finger12",
				"ValveBiped.Bip01_R_Finger21",
				"ValveBiped.Bip01_R_Finger22",
				"ValveBiped.Bip01_R_Finger31",
				"ValveBiped.Bip01_R_Finger32",
				"ValveBiped.Bip01_R_Finger41",
				"ValveBiped.Bip01_R_Finger42",
			},
			
			["left arm"] = {
				"ValveBiped.Bip01_Spine3",
				"ValveBiped.Bip01_L_UpperArm",
				"ValveBiped.Bip01_L_Forearm",
				"ValveBiped.Bip01_L_Hand",
				"ValveBiped.Bip01_L_Finger0",
				"ValveBiped.Bip01_L_Finger1",
				"ValveBiped.Bip01_L_Finger2",
				"ValveBiped.Bip01_L_Finger3",
				"ValveBiped.Bip01_L_Finger4",
				"ValveBiped.Bip01_L_Finger01",
				"ValveBiped.Bip01_L_Finger02",
				"ValveBiped.Bip01_L_Finger11",
				"ValveBiped.Bip01_L_Finger12",
				"ValveBiped.Bip01_L_Finger21",
				"ValveBiped.Bip01_L_Finger22",
				"ValveBiped.Bip01_L_Finger31",
				"ValveBiped.Bip01_L_Finger32",
				"ValveBiped.Bip01_L_Finger41",
				"ValveBiped.Bip01_L_Finger42",
			},
			
			["right arm"] = {
				"ValveBiped.Bip01_Spine3",
				"ValveBiped.Bip01_R_Shoulder",
				"ValveBiped.Bip01_R_UpperArm",
				"ValveBiped.Bip01_R_Forearm",
				"ValveBiped.Bip01_R_Hand",
				"ValveBiped.Bip01_R_Finger0",
				"ValveBiped.Bip01_R_Finger1",
				"ValveBiped.Bip01_R_Finger2",
				"ValveBiped.Bip01_R_Finger3",
				"ValveBiped.Bip01_R_Finger4",
				"ValveBiped.Bip01_R_Finger01",
				"ValveBiped.Bip01_R_Finger02",
				"ValveBiped.Bip01_R_Finger11",
				"ValveBiped.Bip01_R_Finger12",
				"ValveBiped.Bip01_R_Finger21",
				"ValveBiped.Bip01_R_Finger22",
				"ValveBiped.Bip01_R_Finger31",
				"ValveBiped.Bip01_R_Finger32",
				"ValveBiped.Bip01_R_Finger41",
				"ValveBiped.Bip01_R_Finger42",
			},
			
			["left leg"] = {
				"ValveBiped.Bip01_L_Calf",
				"ValveBiped.Bip01_L_Foot",
				"ValveBiped.Bip01_L_Toe0",
			},
			
			["right leg"] = {
				"ValveBiped.Bip01_R_Calf",
				"ValveBiped.Bip01_R_Foot",
				"ValveBiped.Bip01_R_Toe0",
			},
			
			["leftarm"] = {
				"ValveBiped.Bip01_Spine3",
				"ValveBiped.Bip01_L_UpperArm",
				"ValveBiped.Bip01_L_Forearm",
				"ValveBiped.Bip01_L_Hand",
				"ValveBiped.Bip01_L_Finger0",
				"ValveBiped.Bip01_L_Finger1",
				"ValveBiped.Bip01_L_Finger2",
				"ValveBiped.Bip01_L_Finger3",
				"ValveBiped.Bip01_L_Finger4",
				"ValveBiped.Bip01_L_Finger01",
				"ValveBiped.Bip01_L_Finger02",
				"ValveBiped.Bip01_L_Finger11",
				"ValveBiped.Bip01_L_Finger12",
				"ValveBiped.Bip01_L_Finger21",
				"ValveBiped.Bip01_L_Finger22",
				"ValveBiped.Bip01_L_Finger31",
				"ValveBiped.Bip01_L_Finger32",
				"ValveBiped.Bip01_L_Finger41",
				"ValveBiped.Bip01_L_Finger42",
			},
			
			["rightarm"] = {
				"ValveBiped.Bip01_Spine3",
				"ValveBiped.Bip01_R_Shoulder",
				"ValveBiped.Bip01_R_UpperArm",
				"ValveBiped.Bip01_R_Forearm",
				"ValveBiped.Bip01_R_Hand",
				"ValveBiped.Bip01_R_Finger0",
				"ValveBiped.Bip01_R_Finger1",
				"ValveBiped.Bip01_R_Finger2",
				"ValveBiped.Bip01_R_Finger3",
				"ValveBiped.Bip01_R_Finger4",
				"ValveBiped.Bip01_R_Finger01",
				"ValveBiped.Bip01_R_Finger02",
				"ValveBiped.Bip01_R_Finger11",
				"ValveBiped.Bip01_R_Finger12",
				"ValveBiped.Bip01_R_Finger21",
				"ValveBiped.Bip01_R_Finger22",
				"ValveBiped.Bip01_R_Finger31",
				"ValveBiped.Bip01_R_Finger32",
				"ValveBiped.Bip01_R_Finger41",
				"ValveBiped.Bip01_R_Finger42",
			},
			
			["leftleg"] = {
				"ValveBiped.Bip01_L_Calf",
				"ValveBiped.Bip01_L_Foot",
				"ValveBiped.Bip01_L_Toe0",
			},
			
			["rightleg"] = {
				"ValveBiped.Bip01_R_Calf",
				"ValveBiped.Bip01_R_Foot",
				"ValveBiped.Bip01_R_Toe0",
			},
			
			["left foot"] = {
				"ValveBiped.Bip01_L_Foot",
				"ValveBiped.Bip01_L_Toe0",
			},
			
			["right foot"] = {
				"ValveBiped.Bip01_R_Foot",
				"ValveBiped.Bip01_R_Toe0",
			},
			
			["left calf"] = {
				"ValveBiped.Bip01_L_Calf",
				"ValveBiped.Bip01_L_Foot",
				"ValveBiped.Bip01_L_Toe0",
			},
			
			["right calf"] = {
				"ValveBiped.Bip01_R_Calf",
				"ValveBiped.Bip01_R_Foot",
				"ValveBiped.Bip01_R_Toe0",
			},
			
			["head"] = {
				"ValveBiped.Bip01_Neck1",
				"ValveBiped.Bip01_Head1",
			},
		}

		-- A function to resize a bone.
		function LIMBS:ResizeBone(data) -- begin anew
			local entity = data.entity;
			local boneID = data.boneID;
			local scale = data.scale;

			local entity = data.entity or nil
			local boneID = data.boneID or nil
			local scale = data.scale or Vector(1, 1, 1)

			if (!IsValid(entity) or !boneID) then
				return
			end
			
			local index = entity:EntIndex()
			
			if (!Clockwork.Client.BoneRescales) then
				Clockwork.Client.BoneRescales = {}
			end
			
			if (!Clockwork.Client.BoneRescales[index]) then
				Clockwork.Client.BoneRescales[index] = {}
			end
			
			Clockwork.Client.BoneRescales[index][boneID] = scale
			entity:ManipulateBoneScale(boneID, scale)
		end
		
		-- A function to reset all of an entity's bone scales.
		function LIMBS:ResetBoneScale(entity)
			if (!Clockwork.Client.BoneRescales) then
				Clockwork.Client.BoneRescales = {}
			end
			
			local index = entity:EntIndex()
			
			if (Clockwork.Client.BoneRescales[index]) then
				for k, v in pairs (Clockwork.Client.BoneRescales[index]) do
					entity:ManipulateBoneScale(k, Vector(1, 1, 1))
				end
			end
		end
		
		netstream.Hook("ResetBoneScale", function(data)
			if (type(data) == "Player" or type(data) == "Entity" and IsValid(data)) then
				LIMBS:ResetBoneScale(data)
			end
		end)
		
		for _, v in _player.Iterator() do
			LIMBS:ResetBoneScale(v)
		end
		
		netstream.Hook("ResizeBone", function(data)
			if (IsValid(data.entity)) then
				if (data.removeGroup and LIMBS.Groups[data.removeGroup]) then
					for k, v in pairs (LIMBS.Groups[data.removeGroup]) do
						data.boneID = data.entity:LookupBone(v)
						LIMBS:ResizeBone(data)
					end
				
					return
				end
				
				LIMBS:ResizeBone(data)
			end
		end)

		plugin.Add("LIMBS", LIMBS)
--]]