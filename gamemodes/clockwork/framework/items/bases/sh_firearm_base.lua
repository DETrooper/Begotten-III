local Clockwork = Clockwork;

local ITEM = Clockwork.item:New(nil, true);
ITEM.name = "Firearm Base";
ITEM.useText = "Equip";
ITEM.useSound = false;
ITEM.category = "Firearms";
ITEM.useInVehicle = false;
ITEM.excludedFactions = {"Goreic Warrior"};
ITEM.includedSubfactions = {"Clan Shagalax"};
ITEM.breakable = true;
ITEM.breakMessage = " breaks into pieces!";
ITEM.conditionLossEvents = {
	{threshold = 25, message = " starts to crack and fissure!", sound = "physics/metal/metal_box_strain1.wav"},
};
ITEM.repairItem = "firearm_repair_kit";
ITEM.customFunctions = {"Engrave"};
ITEM.slots = {"Primary", "Secondary", "Tertiary"};
ITEM.equipmentSaveString = "weapons";

-- Firearm specific shit.
ITEM.usesMagazine = false;
ITEM.isRevolver = false;
ITEM.ammoCapacity = 1;
ITEM.ammoTypes = {};

--[[local defaultWeapons = {
	["weapon_357"] = {"357", nil, true},
	["weapon_ar2"] = {"ar2", "ar2altfire", 30},
	["weapon_rpg"] = {"rpg_round", nil, 3},
	["weapon_smg1"] = {"smg1", "smg1_grenade", true},
	["weapon_slam"] = {"slam", nil, 2},
	["weapon_frag"] = {"grenade", nil, 1},
	["weapon_pistol"] = {"pistol", nil, true},
	["weapon_shotgun"] = {"buckshot", nil, true},
	["weapon_crossbow"] = {"xbowbolt", nil, 4}
};]]--

ITEM:AddData("Ammo", {}, true);
ITEM:AddData("RoundConditions", {}, false);
ITEM:AddData("MagCondition", -1, false);
ITEM:AddData("engraving", "", true);
ITEM:AddData("kills", 0, true);

-- Called whent he item entity's menu options are needed.
function ITEM:GetEntityMenuOptions(entity, options)
	local ammo = self:GetData("Ammo");
	
	if ammo and #ammo > 0 then
		if self.ammoCapacity == 1 or (#ammo == 1 and !string.find(ammo[1], "Magazine")) then
			if self.usesMagazine then
				options["Unload Chamber"] = {
					isArgTable = true,
					arguments = "cwItemAmmo",
					toolTip = toolTip
				};
			else
				options["Unload Shot"] = {
					isArgTable = true,
					arguments = "cwItemAmmo",
					toolTip = toolTip
				};
			end
		elseif self.isRevolver then
			options["Unload All Shot"] = {
				isArgTable = true,
				arguments = "cwItemAmmo",
				toolTip = toolTip
			};
		elseif self.usesMagazine then
			options["Unload Magazine"] = {
				isArgTable = true,
				arguments = "cwItemAmmo",
				toolTip = toolTip
			};
		end;
	end;
end;

function ITEM:Engrave(player, text, engravingItemTable)
	local nospaces = string.gsub(text,"%s+","")
	
	if string.len(text) > 32 then
		Schema:EasyText(player, "chocolate", "This name is too long!");
	elseif #nospaces == 0 then
		Schema:EasyText(player, "peru", "You can't leave this blank!");
	else
		self:SetData("engraving", text);
		player:TakeItem(engravingItemTable, true);
		Schema:EasyText(player, "olivedrab", "You engrave \'"..text.."\' into the side of your weapon.");
		Clockwork.kernel:PrintLog(LOGTYPE_GENERIC, player:Name().." has engraved a "..self.name.." "..self.itemID.." to "..text)
		Clockwork.inventory:Rebuild(player);
	end;
end;

function ITEM:HasPlayerEquipped(player)
	return player:GetWeaponEquipped(self);
end

if (SERVER) then
	function ITEM:OnCustomFunction(player, name)
		if (name == "Engrave") then
			if self:GetData("engraving") != "" then
				Schema:EasyText(player, "peru", "This weapon has already been engraved!");
			elseif cwBeliefs and !player:HasBelief("literacy") then
				Schema:EasyText(player, "chocolate", "You are not literate!");
			else
				local itemList = Clockwork.inventory:GetItemsAsList(player:GetInventory());
				local engravingItemTable;

				for k, v in pairs (itemList) do
					if v.uniqueID == "engraving_tool" then
						engravingItemTable = v;
						break;
					end
				end
	
				if engravingItemTable then
					Clockwork.dermaRequest:RequestString(player, "Engrave Weapon", "What would you like to etch on this item?", "", function(result)
						self:Engrave(player, result, engravingItemTable);
					end);
				else
					Schema:EasyText(player, "chocolate", "You do not have an item you can engrave this item with!");
					return false;
				end
			end;
		end;
	end;
end;

function ITEM:GetEngraving()
	local engraving = self.name;
	
	if self:GetData("engraving") != "" then
		engraving = self:GetData("engraving");
	end;
	
	return engraving;
end;

ITEM:AddQueryProxy("name", ITEM.GetEngraving);

-- Called when a player attempts to holster the weapon.
function ITEM:CanHolsterWeapon(player, forceHolster, bNoMsg)
	return true;
end;

-- Called when the unequip should be handled.
--[[function ITEM:OnHandleUnequip(Callback)
	if (self.OnDrop) then
		local menu = DermaMenu();
			menu:SetMinimumWidth(100);
			menu:AddOption("Holster", function()
				Callback();
			end);
			menu:AddOption("Drop", function()
				Callback("drop");
			end);
		menu:Open();
	else
		Callback();
	end;
end;]]--

-- Called when an item is taken from a player.
function ITEM:OnTakeFromPlayer(player)
	if Clockwork.player:GetAction(player) == "reloading" then
		Clockwork.player:SetAction(player, nil);
	end
end

-- Called when a player has unequipped the item.
function ITEM:OnPlayerUnequipped(player, extraData)
	local weapon = player:GetWeapon(self.uniqueID);
	local itemTable;
	
	if IsValid(weapon) then
		itemTable = item.GetByWeapon(weapon);
		
		if (SERVER) then
			for k, v in pairs(player.equipmentSlots) do
				if v and v.category == "Shields" then
					if IsValid(weapon) and weapon:GetNW2String("activeShield"):len() > 0 and weapon:GetNW2String("activeShield") == v.uniqueID then
						Clockwork.kernel:ForceUnequipItem(player, v.uniqueID, v.itemID);
						
						break;
					end
				end
			end
		end
	end

	if !itemTable then
		itemTable = self;
	end

	if (itemTable and itemTable:IsTheSameAs(self)) then
		if (extraData == "unload") then
			if (SERVER) then
				item.UnloadWeaponAmmo(player, itemTable);
			end;
		elseif (extraData != "drop") then
			player:SelectWeapon("begotten_fists")
			player:StripWeapon(itemTable.weaponClass)

			if !player:IsNoClipping() and (!player.GetCharmEquipped or !player:GetCharmEquipped("urn_silence")) then
				local useSound = itemTable("useSound");
				
				if (useSound) then
					if (type(useSound) == "table") then
						player:EmitSound(useSound[math.random(1, #useSound)]);
					else
						player:EmitSound(useSound);
					end;
				elseif (useSound != false) then
					player:EmitSound("begotten/items/first_aid.wav");
				end;
			end

			Clockwork.equipment:UnequipItem(player, self);
		elseif (hook.Run("PlayerCanDropWeapon", player, self)) then
			local trace = player:GetEyeTraceNoCursor()

			if (player:GetShootPos():Distance(trace.HitPos) <= 192) then
				local entity = Clockwork.entity:CreateItem(player, self, trace.HitPos)

				if (IsValid(entity)) then		
					Clockwork.entity:MakeFlushToGround(entity, trace.HitPos, trace.HitNormal)
					hook.Run("PlayerDropWeapon", player, self, entity)

					player:TakeItem(self)
					player:SelectWeapon("begotten_fists")
					player:StripWeapon(itemTable.weaponClass);
					
					Clockwork.equipment:UnequipItem(player, self);
				end
			else
				Schema:EasyText(player, "peru", "You cannot drop this item that far away.")
			end
		end
	end
end;

-- Called when the item is given to a player as a weapon.
--[[function ITEM:OnWeaponGiven(player, weapon)
	Clockwork.player:StripDefaultAmmo(
		player, weapon, self
	);

	local clipOne = self:GetData("ClipOne");
	local clipTwo = self:GetData("ClipTwo");
	
	if (clipOne > 0) then
		weapon:SetClip1(clipOne);
		self:SetData("ClipOne", 0);
	end;
	
	if (clipTwo > 0) then
		weapon:SetClip2(clipTwo);
		self:SetData("ClipTwo", 0);
	end;
end;]]--

-- Called when a player uses the item.
function ITEM:OnUse(player, itemEntity)
	if (self:HasPlayerEquipped(player)) then
		if !player.spawning then
			Schema:EasyText(player, "peru", "You already have a firearm of this type equipped!")
		end
		
		return false
	end

	if !Clockwork.player:HasFlags(player, "S") then
		local faction = player:GetFaction();
		local subfaction = player:GetSubfaction();
		local kinisgerOverride = player:GetNetVar("kinisgerOverride");
		local kinisgerOverrideSubfaction = player:GetNetVar("kinisgerOverrideSubfaction");
		
		if self.excludedFactions and #self.excludedFactions > 0 then
			if (table.HasValue(self.excludedFactions, kinisgerOverride or faction)) then
				if !self.includedSubfactions or #self.includedSubfactions < 1 or !table.HasValue(self.includedSubfactions, kinisgerOverrideSubfaction or subfaction) then
					if !player.spawning then
						Schema:EasyText(player, "chocolate", "You are not the correct faction to equip this firearm!")
					end
					
					return false
				end
			end
		end
		
		if self.excludedSubfactions and #self.excludedSubfactions > 0 then
			if (table.HasValue(self.excludedSubfactions, kinisgerOverrideSubfaction or subfaction)) then
				if !player.spawning then
					Schema:EasyText(player, "chocolate", "You are not the correct subfaction to equip this firearm!")
				end
				
				return false
			end
		end
		
		if self.requiredFaiths and #self.requiredFaiths > 0 then
			if (!table.HasValue(self.requiredFaiths, player:GetFaith())) then
				if !self.kinisgerOverride or self.kinisgerOverride and !player:GetCharacterData("apostle_of_many_faces") then
					if !player.spawning then
						Schema:EasyText(player, "chocolate", "You are not the correct faith to equip this firearm!")
					end
					
					return false
				end
			end
		end
		
		if self.requiredSubfaiths and #self.requiredSubfaiths > 0 then
			if (!table.HasValue(self.requiredSubfaiths, player:GetSubfaith())) then
				if !self.kinisgerOverride or self.kinisgerOverride and !player:GetCharacterData("apostle_of_many_faces") then
					if !player.spawning then
						Schema:EasyText(player, "chocolate", "You are not the correct subfaith to equip this firearm!")
					end
					
					return false
				end
			end
		end
		
		if self.requiredFactions and #self.requiredFactions > 0 then
			if (!table.HasValue(self.requiredFactions, faction) and (!kinisgerOverride or !table.HasValue(self.requiredFactions, kinisgerOverride))) then
				if !player.spawning then
					Schema:EasyText(player, "chocolate", "You are not the correct faction to equip this firearm!")
				end
				
				return false
			end
		end
		
		if self.requiredSubfactions and #self.requiredSubfactions > 0 then
			if (!table.HasValue(self.requiredSubfactions, subfaction) and (!kinisgerOverrideSubfaction or !table.HasValue(self.requiredSubfactions, kinisgerOverrideSubfaction))) then
				if !player.spawning then
					Schema:EasyText(player, "peru", "You are not the correct subfaction to equip this firearm!")
				end
				
				return false
			end
		end
		
		if self.requiredRanks and #self.requiredRanks > 0 then
			local rank = player:GetCharacterData("rank", 1);
			
			if Schema.Ranks[faction] then
				local rankString = Schema.Ranks[faction][rank];
				
				if rankString then
					if (!table.HasValue(self.requiredRanks, rankString)) then
						if !player.spawning then
							Schema:EasyText(player, "peru", "You are not the correct rank to equip this firearm!")
						
							return false;
						end
					end
				end
			end
		end
	end
	
	local weaponClass = self("weaponClass");
	
	if (!player:HasWeapon(weaponClass)) then
		if (self.OnEquip) then
			if self:OnEquip(player) == false then
				return false;
			end
		end;
	
		player:Give(weaponClass, self);
		
		return true;
	else
		local weapon = player:GetWeapon(weaponClass);
		
		if (IsValid(weapon) and self.OnAlreadyHas) then
			if (Clockwork.item:GetByWeapon(weapon) == self) then
				self:OnAlreadyHas(player);
			end;
		end;
		
		Schema:EasyText(player, "peru", "You already have a weapon of this type equipped!")
		
		return false;
	end;
end;

function ITEM:OnConditionLoss(oldCondition, newCondition)
	for i, v in ipairs(self.conditionLossEvents) do
		if oldCondition > v.threshold and newCondition <= v.threshold then
			for _, player in _player.Iterator() do
				if (IsValid(player) and player:HasInitialized()) then
					for i2, firearmItem in ipairs(player:GetWeaponsEquipped()) do
						if firearmItem and firearmItem:IsTheSameAs(self) then
							Clockwork.chatBox:AddInTargetRadius(player, "me", "'s "..self.name..v.message, player:GetPos(), Clockwork.config:Get("talk_radius"):Get() * 2);
							
							if v.sound then
								player:EmitSound(v.sound);
							end
							
							return;
						end
					end
				end;
			end;
		end
	end
end

-- Called when a player repairs the item.
function ITEM:OnRepair(player, itemEntity)
	return true;
end

function ITEM:OnEquip(player)
	if self:IsBroken() then
		Schema:EasyText(player, "peru", "This weapon is broken and cannot be used!");
		return false;
	end

	for i, v in ipairs(self.slots) do
		if !player.equipmentSlots[v] then
			return Clockwork.equipment:EquipItem(player, self, v);
		end
	end
	
	Schema:EasyText(player, "peru", "You do not have an open slot to equip this weapon in!")
	return false;
end

-- Called when a player drops the item.
function ITEM:OnDrop(player, position) end;

-- Called when the item should be setup.
function ITEM:OnSetup()
	if (!self("weaponClass")) then
		self:Override("weaponClass", self("uniqueID"));
	end;
	
	self:Override("weaponClass", string.lower(self("weaponClass")));
	
	--[[timer.Simple(2, function()
		local weaponClass = self("weaponClass");
		local weaponTable = weapons.GetStored(weaponClass);
		
		if (weaponTable) then
			if (!self("primaryAmmoClass")) then
				if (weaponTable.Primary and weaponTable.Primary.Ammo) then
					self:Override("primaryAmmoClass", weaponTable.Primary.Ammo);
				end;
			end;
			
			if (!self("secondaryAmmoClass")) then
				if (weaponTable.Secondary and weaponTable.Secondary.Ammo) then
					self:Override("secondaryAmmoClass", weaponTable.Secondary.Ammo);
				end;
			end;
			
			if (!self("primaryDefaultAmmo")) then
				if (weaponTable.Primary and weaponTable.Primary.DefaultClip) then
					if (weaponTable.Primary.DefaultClip > 0) then
						if (weaponTable.Primary.ClipSize == -1) then
							self:Override("primaryDefaultAmmo", weaponTable.Primary.DefaultClip);
							self:Override("hasNoPrimaryClip", true);
						else
							self:Override("primaryDefaultAmmo", true);
						end;
					end;
				end;
			end;
			
			if (!self("secondaryDefaultAmmo")) then
				if (weaponTable.Secondary and weaponTable.Secondary.DefaultClip) then
					if (weaponTable.Secondary.DefaultClip > 0) then
						if (weaponTable.Secondary.ClipSize == -1) then
							self:Override("secondaryDefaultAmmo", weaponTable.Secondary.DefaultClip);
							self:Override("hasNoSecondaryClip", true);
						else
							self:Override("secondaryDefaultAmmo", true);
						end;
					end;
				end;
			end;
		elseif (defaultWeapons[weaponClass]) then
			if (!self("primaryAmmoClass")) then
				self:Override("primaryAmmoClass", defaultWeapons[weaponClass][1]);
			end;
			
			if (!self("secondaryAmmoClass")) then
				self:Override("secondaryAmmoClass", defaultWeapons[weaponClass][2]);
			end;
			
			if (!self("primaryDefaultAmmo")) then
				self:Override("primaryDefaultAmmo", defaultWeapons[weaponClass][3]);
			end;
			
			if (!self("secondaryDefaultAmmo")) then
				self:Override("secondaryDefaultAmmo", defaultWeapons[weaponClass][4]);
			end;
		end;
	end);]]--
end;

-- Called when a player holsters the item.
function ITEM:OnHolster(player, bForced) end;

Clockwork.item:Register(ITEM);

if (SERVER) then
	-- A function to unload a weapon's ammo/magazine while preserving round and magazine condition.
	function item.UnloadWeaponAmmo(player, itemTable)
		if not (IsValid(player) and itemTable and item.IsWeapon(itemTable)) then
			return false;
		end;

		local rawAmmo = itemTable:GetData("Ammo");
		if not (istable(rawAmmo) and #rawAmmo > 0) then
			return false;
		end;

		local ammo = table.Copy(rawAmmo);
		local rawRoundConditions = itemTable:GetData("RoundConditions");
		local roundConditions = istable(rawRoundConditions) and table.Copy(rawRoundConditions) or {};
		local magCond = itemTable:GetData("MagCondition");

		-- Clear weapon state before creating/giving items so re-entrant hooks cannot duplicate ammo.
		itemTable:SetData("Ammo", {});
		itemTable:SetData("RoundConditions", {});
		itemTable:SetData("MagCondition", -1);

		local unloadedAny = false;
		local dropIdx = 0;
		local function giveOrDrop(instance)
			if not instance then return false end;
			if player:GiveItem(instance) then
				unloadedAny = true;
				return true;
			end;
			dropIdx = dropIdx + 1;
			local angle = dropIdx * 1.05;
			local offset = Vector(math.cos(angle) * 6, math.sin(angle) * 6, 16 + math.min(dropIdx * 2, 16));
			local ent = Clockwork.entity:CreateItem(player, instance, player:GetPos() + offset);
			if IsValid(ent) then
				unloadedAny = true;
				return true;
			end;
			if instance.itemID and item.instances then
				item.instances[instance.itemID] = nil;
			end;
			return false;
		end;

		local normalizedFirstID = string.gsub(string.lower(ammo[1]), " ", "_");
		local firstAmmoDef = item.FindByID(ammo[1]) or item.FindByID(normalizedFirstID);
		local firstAmmoID = firstAmmoDef and firstAmmoDef.uniqueID or normalizedFirstID;

		if itemTable.usesMagazine and ((firstAmmoDef and firstAmmoDef.ammoMagazineSize) or #ammo > 1 or string.find(ammo[1], "Magazine")) then
			local magazineItem = item.CreateInstance(firstAmmoID, nil, nil, true);

			if magazineItem and magazineItem.SetAmmoMagazine then
				magazineItem:SetAmmoMagazine(#ammo);
				if isnumber(magCond) and magCond >= 0 and magazineItem.SetCondition then
					magazineItem:SetCondition(magCond);
				end;
				giveOrDrop(magazineItem);
			elseif magazineItem and magazineItem.itemID then
				item.instances[magazineItem.itemID] = nil;
			end;
		else
			for i = 1, #ammo do
				local round = ammo[i];

				if round then
					local roundDef = item.FindByID(round);
					local roundItemID = roundDef and roundDef.uniqueID or string.gsub(string.lower(round), " ", "_");
					local roundItemInstance = item.CreateInstance(roundItemID, nil, nil, true);

					if roundItemInstance then
						if roundConditions[i] and roundItemInstance.SetCondition then
							roundItemInstance:SetCondition(roundConditions[i]);
						end;
						giveOrDrop(roundItemInstance);
					end;
				end;
			end;
		end;

		if not unloadedAny then
			itemTable:SetData("Ammo", ammo);
			itemTable:SetData("RoundConditions", roundConditions);
			itemTable:SetData("MagCondition", magCond);
			return false;
		end;

		return true;
	end;
end;
