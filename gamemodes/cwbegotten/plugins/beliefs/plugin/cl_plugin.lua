--[[
	Begotten 3
	Created by cash wednesday, gabs, DETrooper and alyousha35
--]]

config.AddToSystem("Faith Modifier", "xp_modifier", "The amount to faith (XP) gain by.", 0.5, 10, 2);
config.AddToSystem("Minimum Character Lifetime for Damage & Kill XP", "min_xp_charplaytime", "The minimum playtime (in seconds) a character has to achieve for others to get damage and kill XP off of them.", 0, 6000)

if !cwBeliefs.beliefs then
	cwBeliefs.beliefs = {};
end

-- A function to draw a rounded gradient.
function cwBeliefs:DrawTreeBackground(x, y, width, height, panel)
	if (!panel.alpha) then
		panel.alpha = 255;
	end;
	
	if (panel.alpha != 255) then
		panel.alpha = math.Approach(panel.alpha, 255, FrameTime() * 512);
	end;
	
	if (!panel.material) then
		if (panel.texture) then
			panel.material = Material("begotten/ui/menu/"..panel.texture..".png");
		else
			panel.material = Material("begotten/ui/bgttex3xl.png");
		end;
	end;

	surface.SetDrawColor(255, 255, 255, panel.alpha);
	surface.SetMaterial(panel.material);
	surface.DrawTexturedRect(x, y, width, height);
end;

function cwBeliefs:CreateTreePanel(parent, beliefTree, scale)
	local width, height = beliefTree.size.w * scale, beliefTree.size.h * scale;
	local treePanel = vgui.Create("Panel", parent);
	
	treePanel:SetSize(width, height);
	treePanel.texture = beliefTree.textures[1];
	treePanel.buttons = {};
	treePanel.uniqueID = beliefTree.uniqueID;
	treePanel.color = beliefTree.color;
	
	treePanel.arrows = vgui.Create("DImage", treePanel);
	treePanel.arrows:SetSize(width, height);
	treePanel.arrows:SetImage("begotten/ui/menu/"..beliefTree.textures[2]..".png");
	
	function treePanel:Paint(w, h)
		cwBeliefs:DrawTreeBackground(0, 0, width, height, self);
	end
	
	local font = beliefTree.headerFontOverride or "nov_IntroTextSmallaaaaa";
	local textWidth = GetFontWidth(font, beliefTree.name);
	local textX = (width * 0.5) - (textWidth / 2);
	local textY = 12;
	
	local header = Clockwork.kernel:CreateDermaToolTip(vgui.Create("Panel", treePanel));
	
	header:SetPos(textX - 8, 10);
	header:SetSize(textWidth + 16, GetFontHeight(font, beliefTree.name) + 4);
	header:SetToolTipCallback(function(frame)
		for i, v in ipairs(beliefTree.tooltip) do
			frame:AddText(v[1], v[2], v[3]);
		end
	end);
	
	if beliefTree.headerFontOverride then
		textY = 16;
	end
	
	local headerText = vgui.Create("DLabel", treePanel);
	
	headerText:SetText(beliefTree.name);
	headerText:SetFont(font);
	headerText:SetPos(textX, textY);
	headerText:SetTextColor(beliefTree.color);
	headerText:SizeToContents();
	
	if !beliefTree.headerFontOverride then
		local shadowText = vgui.Create("DLabel", treePanel);
		
		shadowText:SetText(beliefTree.name);
		shadowText:SetFont(font);
		shadowText:SetPos(textX + 2, textY + 2);
		shadowText:SetTextColor(Color(0, 0, 0, 150));
		shadowText:SizeToContents();
	end
	
	return treePanel;
end

function cwBeliefs:CreateDirectoryTree(parent, beliefTree, scale, pageName)
	local treePanel = self:CreateTreePanel(parent, beliefTree, scale);
	
	for i, column in ipairs(beliefTree.beliefs) do
		for uniqueID, belief in pairs(column) do
			local icon = vgui.Create("DImageButton", treePanel);
			
			icon:SetPos((beliefTree.columnPositions[i] - 22) * scale, (beliefTree.rowPositions[belief.row] - 22) * scale);
			icon:SetSize(48 * scale, 48 * scale);
			icon:SetImage(belief.iconOverride or "begotten/ui/belieficons/"..uniqueID..".png");
			
			if beliefTree.disabled or belief.disabled then
				icon:SetColor(Color(100, 100, 100, 150));
			end
			
			function icon:DoClick()
				Clockwork.directory.panel:OpenPage(pageName, belief.name, beliefTree.name, uniqueID);
			end
			
			Clockwork.kernel:CreateDermaToolTip(icon);
			
			icon:SetToolTipCallback(function(frame)
				frame:AddText(belief.name, beliefTree.color, "Civ5ToolTip4");
				frame:AddText(belief.description.."\n", Color(225, 200, 200));
				
				if belief.quote then
					frame:AddText(belief.quote.."\n", Color(128, 90, 90, 240));
				end
				
				if belief.requirements and #belief.requirements > 0 then
					local requirements = {};
					
					for i2, v in ipairs(belief.requirements) do
						table.insert(requirements, cwBeliefs:GetBeliefName(v, beliefTree.uniqueID));
					end
					
					frame:AddText("Requirements: "..table.concat(requirements, ", "), Color(225, 200, 200));
				end
				
				if beliefTree.disabled then
					frame:AddText("This belief tree is temporarily disabled until it can be implemented!", Color(255, 50, 50, 255));
				elseif belief.disabled then
					frame:AddText("This belief is temporarily disabled until it can be implemented!", Color(255, 50, 50, 255));
				end
			end);
		end
	end
	
	return treePanel;
end

-- A function to open the belief tree.
function cwBeliefs:OpenTree(player, level, experience, beliefs, points, faith, highlightBelief)
	if !player then
		player = Clockwork.Client;
	end

	if (IsValid(Clockwork.Client.cwBeliefPanel)) then
		local oldMenu = Clockwork.Client.cwBeliefPanel;
		
		Clockwork.Client.cwBeliefPanel = vgui.Create("cwBeliefTree")
		Clockwork.Client.cwBeliefPanel:Rebuild(player, level, experience, beliefs, points, faith, highlightBelief)
		Clockwork.Client.cwBeliefPanel:MakePopup()
	
		timer.Simple(FrameTime() * 2, function()
			if (IsValid(oldMenu)) then
				oldMenu:Close()
				oldMenu:Remove()
			end;
		end);
	else
		Clockwork.Client.cwBeliefPanel = vgui.Create("cwBeliefTree")
		Clockwork.Client.cwBeliefPanel:Rebuild(player, level, experience, beliefs, points, faith, highlightBelief)
		Clockwork.Client.cwBeliefPanel:MakePopup()
	end
	
	Clockwork.Client:EmitSound("ui/pickup_secret01.wav", 70, 80);
end

function cwBeliefs:HasBelief(uniqueID, bHasAny)
	if (!uniqueID) then
		return
	end;
	
	if istable(uniqueID) then
		if bHasAny then
			for i, v in ipairs(uniqueID) do
				if self.beliefs[v] then
					return true;
				end
			end
		else
			for i, v in ipairs(uniqueID) do
				if !self.beliefs[v] then
					return false;
				end
			end
			
			return true;
		end
	else
		if (self.beliefs[uniqueID]) then
			return true
		end
	end
	
	return false
end

local playerMeta = FindMetaTable("Player");

function playerMeta:GetBeliefs()
	if self == Clockwork.Client then
		return cwBeliefs.beliefs;
	end
end

function playerMeta:HasBelief(uniqueID, bHasAny)
	if self == Clockwork.Client then
		return cwBeliefs:HasBelief(uniqueID, bHasAny);
	end
end

netstream.Hook("BeliefSync", function(data)
	cwBeliefs.beliefs = data;
	
	-- Refresh da beliefs.
	local beliefPanel = Clockwork.Client.cwBeliefPanel;
	
	if (IsValid(beliefPanel)) then
		if beliefPanel:IsVisible() then
			if IsValid(beliefPanel.panelList) then
				local panels = beliefPanel.panelList:GetItems();
				
				for i, v in ipairs(panels) do
					if v.buttons then
						for k, v2 in pairs(v.buttons) do
							v2.nextThink = 0;
						end
					end
				end
			end
		end
	end
end);

netstream.Hook("OpenLevelTreeOtherPlayer", function(data)
	if data[1] and data[2] and data[3] and data[4] and data[5] and data[6] then
		cwBeliefs:OpenTree(data[1], data[2], data[3], data[4], data[5], data[6]);
	end
end);

Clockwork.chatBox:RegisterClass("prayerreply", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(255, 255, 153, 255), "A powerful voice reverberates through your mind "..info.text);
end);

Clockwork.chatBox:RegisterClass("darkwhisper", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(150, 20, 20, 255), info.speaker:Name().." speaks to you with the voice of the dead, whispering "..info.text);
end);

Clockwork.chatBox:RegisterClass("darkwhisperglobal", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(150, 20, 20, 255), info.speaker:Name().." speaks to you and other Children with the voice of the dead, whispering "..info.text);
end);

Clockwork.chatBox:RegisterClass("darkwhisperglobalkinisger", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(150, 20, 20, 255), "["..info.speaker:GetFaction().."] "..info.speaker:Name().." speaks to you and other Children with the voice of the dead, whispering "..info.text);
end);

Clockwork.chatBox:RegisterClass("darkwhisperevent", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(150, 20, 20, 255), "A whispering voice pierces your mind, accompanied by shrieking: "..info.text);
end);

Clockwork.chatBox:RegisterClass("darkwhispernondark", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(150, 20, 20, 255), "A terrifying unholy whisper can be heard, conferring "..info.text..". You may reply using /darkreply, but this will undoubtedly infer corruption.");
end);

Clockwork.chatBox:RegisterClass("darkwhisperreply", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(150, 20, 20, 255), info.speaker:Name().." speaks back through the void, whispering "..info.text);
end);

Clockwork.chatBox:RegisterClass("darkwhispernoprefix", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(150, 20, 20, 255), info.text);
end);

Clockwork.chatBox:RegisterClass("relay", "ic", function(info)
	Clockwork.chatBox:Add(info.filtered, nil, Color(125, 249, 255, 255), info.speaker:Name().." speaks to your mind through electrical signals, "..info.text, info.font);
end);

config.AddToSystem("Maximum Sacrament Level", "max_sac_level", "The maximum level that a character can level up to via the Beliefs system.", 30, 80);