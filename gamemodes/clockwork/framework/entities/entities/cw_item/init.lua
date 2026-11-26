--[[
	Begotten III: Jesus Wept
	By: DETrooper, cash wednesday, gabs, alyousha35

	Other credits: kurozael, Alex Grist, Mr. Meow, zigbomb
--]]

include("shared.lua");

AddCSLuaFile("cl_init.lua");
AddCSLuaFile("shared.lua");

-- Called when the entity initializes.
function ENT:Initialize()
	self:SetMoveType(MOVETYPE_VPHYSICS);
	self:PhysicsInit(SOLID_VPHYSICS);
	self:SetUseType(SIMPLE_USE);
	self:SetHealth(25);
	self:SetSolid(SOLID_VPHYSICS);
	self:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE_DEBRIS);
	self.instantPickupOverride = true;
	
	if !self.cullLifetime then
		self.cullLifetime = 0;
	end
	
	local physicsObject = self:GetPhysicsObject();
	
	if (IsValid(physicsObject)) then
		if physicsObject:GetMass() > 100 then
			physicsObject:SetMass(100);
		end
	
		physicsObject:Wake();
		physicsObject:EnableMotion(true);
	end;
end;

-- Called when the entity's transmit state should be updated.
function ENT:UpdateTransmitState()
	return TRANSMIT_PVS;
end;

-- A function to get the entity's item table.
function ENT:GetItemTable()
	return self.cwItemTable;
end;

-- A function to set the item of the entity.
function ENT:SetItemTable(itemTable)
	if (itemTable) then
		self:SetSkin(itemTable("skin", 1));
		self:SetModel(itemTable("model"));
		self:SetDTInt(0, itemTable("index"));
		
		if (itemTable.OnCreated) then
			itemTable:OnCreated(self);
		end;
		
		self:SetHealth(math.max(1, math.Round((itemTable:GetCondition() or 100) / 4)));
		
		self.cwItemTable = itemTable;
		
		Clockwork.item:RemoveItemEntity(self);
		Clockwork.item:AddItemEntity(self, itemTable);
	end;
end;

-- Called when the entity is removed.
function ENT:OnRemove()
	local itemTable = self.cwItemTable;
	
	if (itemTable) then
		if itemTable.OnEntityRemoved then
			itemTable:OnEntityRemoved(self);
		end
		
		if !self.bRetainInstance then
			item.RemoveInstance(itemTable.itemID, true);
		end
	end;
end;

-- A function to explode the entity.
function ENT:Explode()
	local effectData = EffectData();
		effectData:SetStart(self:GetPos());
		effectData:SetOrigin(self:GetPos());
		effectData:SetScale(8);
	util.Effect("GlassImpact", effectData, true, true);

	self:EmitSound("physics/body/body_medium_impact_soft"..math.random(1, 7)..".wav");
end;

-- Called when the entity takes damage.
function ENT:OnTakeDamage(damageInfo)
	local damage = damageInfo:GetDamage();
	
	if damage > 0 then
		local itemTable = self.cwItemTable;

		if (itemTable.OnEntityTakeDamage and itemTable:OnEntityTakeDamage(self, damageInfo) == false) then
			return;
		end;
		
		Clockwork.plugin:Call("ItemEntityTakeDamage", self, itemTable, damageInfo);
		
		--if (damage > 0) then
			self:SetHealth(math.max(self:Health() - damage, 0));
			
			if !itemTable.attributes or !table.HasValue(itemTable.attributes, "conditionless") then
				itemTable:TakeCondition(damageInfo:GetDamage() * 4);
			end
			
			if (self:Health() <= 0) then
				if (itemTable.OnEntityDestroyed) then
					itemTable:OnEntityDestroyed(self);
				end;
				
				Clockwork.plugin:Call("ItemEntityDestroyed", self, itemTable);
				
				self:Explode();
				self:Remove();
			end;
		--end;
	end
end;

-- Called each frame.
function ENT:Think()
	local itemTable = self.cwItemTable;
	
	if (!itemTable) then
		self:Remove();
		return;
	end;
	
	local curTime = CurTime();
	
	if !self.lastThink then
		self.lastThink = curTime;
		
		return;
	end
	
	if !self.lifeTime then -- If it already has a scripted lifetime just ignore it.
		if !self.cullLifetime then
			self.cullLifetime = 0;
		end
		
		local cullLifetime = self.cullLifetime + math.Round(curTime - (self.lastThink or (curTime - 1)));
		
		if cullLifetime >= config.Get("item_lifetime"):Get() then
			self:Remove();
			return;
		end
		
		self.cullLifetime = cullLifetime;
	end
	
	--[[if (!self:IsInWorld()) then
		if (!self.cwOutOfWorldTime or curTime >= self.cwOutOfWorldTime) then
			self.cwOutOfWorldTime = curTime + 5;

			self:Remove();
			return;
		end;
	else
		self.cwOutOfWorldTime = nil;
	end;]]--
	
	--[[if (itemTable) then
		if (itemTable.OnEntityThink) then
			local nextThink = itemTable:OnEntityThink(self);
			
			if (type(nextThink) == "number") then
				return self:NextThink(curTime + nextThink);
			end;
		end;
	end;]]--
	
	if (not self:IsPlayerHolding() and not util.IsInWorld(self:GetPos()) and not util.IsInWorld(self:WorldSpaceCenter())) then
		self._cwOutOfWorldSince = self._cwOutOfWorldSince or curTime;
		if (curTime - self._cwOutOfWorldSince >= 5) then
			self:Remove();
			return;
		end;
	else
		self._cwOutOfWorldSince = nil;
	end;

	hook.Run("ItemEntityThink", self, itemTable);

	self.lastThink = curTime;
	self:NextThink(curTime + math.random(2, 5));
	return true;
end;