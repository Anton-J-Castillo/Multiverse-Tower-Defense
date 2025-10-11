local ItemDrop = {}

function ItemDrop.GetItemChance(Player, Map, PlayerData, Material)
	if Map == "One Piece" then
		local chance = math.random(1, 100)
		local chosenMaterial = "None"

		if chance >= 1 and chance <= 30 then
			chosenMaterial = "Straw Hat"
		elseif chance > 30 and chance <= 100 then
			chosenMaterial = "Devil Fruit"
		end

		if PlayerData.Materials[chosenMaterial] then
			PlayerData.Materials[chosenMaterial].Amount += Material
		else
			PlayerData.Materials[chosenMaterial] ={
				["Name"] = chosenMaterial,
				["Amount"] = 0
			}
			PlayerData.Materials[chosenMaterial].Amount += Material
		end
	elseif Map == "Season Game" then
		local chance = math.random(1, 100)
		local chosenMaterial = "None"
		
		if chance >= 1 and chance <= 2 then
			chosenMaterial = "Monkey King's Crown"
		elseif chance > 2 and chance <= 10 then
			chosenMaterial = "Dickinson Energy"
		elseif chance > 10 and chance <= 20 then
			chosenMaterial = "Power Core"
		elseif chance > 20 and chance <= 30 then
			chosenMaterial = "Dark Crown"
		elseif chance > 30 and chance <= 45 then
			chosenMaterial = "The Robox"
		elseif chance > 45 and chance <= 60 then
			chosenMaterial = "Dragon Sword"
		elseif chance > 60 and chance <= 80 then
			chosenMaterial = "Dragon Heart"	
		elseif chance > 80 and chance <= 100 then
			chosenMaterial = "Thunder Fruit"
		end
		
		if PlayerData.Materials[chosenMaterial] then
			PlayerData.Materials[chosenMaterial].Amount += Material
		else
			PlayerData.Materials[chosenMaterial] ={
				["Name"] = chosenMaterial,
				["Amount"] = 0
			}
			PlayerData.Materials[chosenMaterial].Amount += Material
		end
	end
end

return ItemDrop
