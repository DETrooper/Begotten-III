--[[
	Begotten III: Jesus Wept
--]]

-- Called at an interval while a player is connected.
function cwLantern:PlayerThink(player, curTime, infoTable, alive, initialized, plyTab)
	local bRagdolled = player:IsRagdolled();
	-- Ragdolling strips weapons temporarily; check inventory ownership while unconscious so hip lanterns aren't turned off on knockdown.
	local hasLantern = bRagdolled and (player.HasItemByID and player:HasItemByID("cw_lantern")) or player:HasWeapon("cw_lantern");
	local lanternOnHip = player:GetNetVar("lanternOnHip");
	if not hasLantern then
		plyTab.nextLanternBurn = nil;
		plyTab.nextOilDrop = nil;
		if lanternOnHip then
			player:SetNetVar("lanternOnHip", false);
		end;
		if player:GetNetVar("oil") ~= nil then
			player:SetNetVar("oil", nil);
		end;
		return;
	end;

	if bRagdolled and not lanternOnHip then return end;

	local activeWeapon = not bRagdolled and player:GetActiveWeapon() or nil;
	local isHoldingLantern = IsValid(activeWeapon) and (activeWeapon:GetClass() == "cw_lantern");

	if lanternOnHip and isHoldingLantern then
		player:SetNetVar("lanternOnHip", false);
		lanternOnHip = false;
	end;

	if (!lanternOnHip and !isHoldingLantern) then
		return;
	end;

	local lanternWeapon = player:GetWeapon("cw_lantern");
	local weaponItemTable = IsValid(lanternWeapon) and item.GetByWeapon(lanternWeapon) or nil;
	if (!weaponItemTable and bRagdolled and player.FindItemByID) then
		weaponItemTable = player:FindItemByID("cw_lantern");
	end;
	if (weaponItemTable) then
		local itemOil = math.Round(math.Clamp(tonumber(weaponItemTable:GetData("oil")) or 0, 0, 100), 0);
		if (player:GetNetVar("oil") ~= itemOil) then
			player:SetNetVar("oil", itemOil);
		end;
	end;

	if lanternOnHip then
		if not bRagdolled then
			if !plyTab.nextLanternBurn then plyTab.nextLanternBurn = curTime + math.random(60, 120); end

			if (plyTab.nextLanternBurn <= curTime and player:GetNetVar("oil", 0) > 20 and !player:GetVelocity():IsZero()) then
				plyTab.nextLanternBurn = curTime + math.random(60, 120);

				if (math.random(0, (player:HasTrait("marked") and 50 or 150)) == 0) then
					local pronoun = (player:GetGender() == GENDER_FEMALE and "her" or "him");

					Clockwork.chatBox:AddInTargetRadius(player, "me", "'s lantern spills some oil onto "..pronoun.."self, igniting and setting "..pronoun.." on fire!", player:GetPos(), Clockwork.config:Get("talk_radius"):Get() * 2);
					player:Ignite(5);
				end
			end
		end

		if (!plyTab.nextOilDrop or curTime > plyTab.nextOilDrop) then
			if (weaponItemTable) then
				local currentOil = tonumber(weaponItemTable:GetData("oil")) or 0;
				if (currentOil > 0) then
					local nextOil = math.Clamp(currentOil - 1, 0, 100);
					weaponItemTable:SetData("oil", nextOil);
					player:SetNetVar("oil", math.Round(nextOil, 0));
				elseif (player:GetNetVar("oil", 0) ~= 0) then
					player:SetNetVar("oil", 0);
				end;
			end

			plyTab.nextOilDrop = curTime + 30;
		end;
		
		return;
	end

	if isHoldingLantern then
		weaponItemTable = weaponItemTable or item.GetByWeapon(activeWeapon);
		
		if weaponItemTable then
			local currentOil = tonumber(weaponItemTable:GetData("oil")) or 0;
			
			if (currentOil > 0) then
				local bWeaponRaised = player:IsWeaponRaised(activeWeapon);

				if (bWeaponRaised) then
					if (!plyTab.lanternSound) then
						player:EmitSound("lantern/lantern_on.wav", 60, math.random(95, 105));
						plyTab.lanternSound = true;
					end;
					
					if (!plyTab.nextOilDrop or curTime > plyTab.nextOilDrop) then
						weaponItemTable:SetData("oil", math.Clamp(currentOil - 1, 0, 100));
						player:SetNetVar("oil", math.Round(weaponItemTable:GetData("oil"), 0));

						plyTab.nextOilDrop = curTime + 30;
					end;
				else
					if (plyTab.lanternSound) then
						player:EmitSound("lantern/lantern_off.wav", 60, math.random(95, 105));
						plyTab.lanternSound = false;
					end;
				end;
				
				if !player:GetNetVar("oil") then
					player:SetNetVar("oil", math.Round(weaponItemTable:GetData("oil"), 0));
				end
				
				return;
			end;
		end;
	end
	
	if player:GetNetVar("oil") then
		player:SetNetVar("oil", nil);
	end;
end;

function cwLantern:PlayerCharacterLoaded(player)
	if player:GetNetVar("oil") then
		player:SetNetVar("oil", nil);
	end
	
	if player:GetNetVar("lanternOnHip") then
		player:SetNetVar("lanternOnHip", false);
	end
end

-- Called when a player is killed.
function cwLantern:PlayerDeath(player)
	if !player.opponent then
		if player:GetNetVar("oil") then
			player:SetNetVar("oil", nil);
		end
		
		if player:GetNetVar("lanternOnHip") then
			player:SetNetVar("lanternOnHip", false);
		end
	end
end;

function cwLantern:PrePlayerLowerWeapon(player, oldWeapon, newWeapon)
	if (!IsValid(oldWeapon) or !IsValid(player)) then return; end

	if (oldWeapon:GetClass() == "cw_lantern" and player:IsWeaponRaised() and player:HasBelief("ingenious")) then
		if !player:GetNetVar("lanternOnHip") then
			player:SetNetVar("lanternOnHip", true);
		end
	elseif (newWeapon == "cw_lantern") then
		if player:GetNetVar("lanternOnHip") then
			player:SetNetVar("lanternOnHip", false);
		end
	end
end