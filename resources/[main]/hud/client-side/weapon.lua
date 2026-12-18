local AmmoMax = -1
local AmmoMin = -1
local Active = false

AddEventHandler("hud:Weapon", function(Status, Hash)
	if Status then
		Active = true

		while Active do
			local Ped = PlayerPedId()
			local _, Min = GetAmmoInClip(Ped, GetHashKey(Hash))
			local Max = GetAmmoInPedWeapon(Ped, GetHashKey(Hash))

			if AmmoMax ~= Max or AmmoMin ~= Min then
				AmmoMax = Max
				AmmoMin = Min

				local Reserve = Max - Min
				if Reserve < 0 then
					Reserve = 0
				end

				SendHud("show:weaponHud", {
					index = string.lower(Hash),
					ammo = Min,
					inClip = Reserve
				})
			end

			Wait(100)
		end
	else
		SendHud("hide:weaponHud")
		Active = false
		AmmoMax = -1
		AmmoMin = -1
	end
end)
