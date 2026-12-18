-----------------------------------------------------------------------------------------------------------------------------------------
-- CHARACTERS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("characters/Person","SELECT * FROM characters WHERE id = @id")
vRP.Prepare("characters/getPhone","SELECT id FROM characters WHERE phone = @phone")
vRP.Prepare("characters/updatePhone","UPDATE characters SET phone = @phone WHERE id = @id")
vRP.Prepare("characters/removeCharacter","UPDATE characters SET deleted = 1 WHERE id = @id")
vRP.Prepare("characters/addFines","UPDATE characters SET fines = fines + @fines WHERE id = @id")
vRP.Prepare("characters/addTaxs","UPDATE characters SET taxs = taxs + @taxs WHERE id = @id")
vRP.Prepare("characters/removeFines","UPDATE characters SET fines = fines - @fines WHERE id = @id")
vRP.Prepare("characters/removeTaxs","UPDATE characters SET taxs = taxs - @taxs WHERE id = @id")
vRP.Prepare("characters/addBank","UPDATE characters SET bank = bank + @amount WHERE id = @Passport")
vRP.Prepare("characters/remBank","UPDATE characters SET bank = bank - @amount WHERE id = @Passport")
vRP.Prepare("characters/UserLicense","SELECT * FROM characters WHERE id = @id and license = @license")
vRP.Prepare("characters/Characters","SELECT * FROM characters WHERE license = @license and deleted = 0")
vRP.Prepare("characters/setPrison","UPDATE characters SET prison = prison + @prison WHERE id = @id")
vRP.Prepare("characters/removePrison","UPDATE characters SET prison = prison - @prison WHERE id = @id")
vRP.Prepare("characters/clearPrison","UPDATE characters SET prison = 0 WHERE id = @id")
vRP.Prepare("characters/updateName","UPDATE characters SET name = @name, name2 = @name2 WHERE id = @Passport")
vRP.Prepare("characters/updateGunlicense","UPDATE characters SET gunlicense = @gunlicense WHERE id = @Passport")
vRP.Prepare("characters/Tracking","UPDATE characters SET tracking = tracking + @tracking WHERE id = @Passport")
vRP.Prepare("characters/UpgradeSpending","UPDATE characters SET spending = spending + @spending WHERE id = @Passport")
vRP.Prepare("characters/UpgradeGarages","UPDATE characters SET garages = garages + @amount WHERE id = @Passport")
vRP.Prepare("characters/DowngradeSpending","UPDATE characters SET spending = spending - @spending WHERE id = @Passport")
vRP.Prepare("characters/lastCharacters","SELECT id FROM characters WHERE license = @license ORDER BY id DESC LIMIT 1")
vRP.Prepare("characters/countPersons","SELECT COUNT(license) as qtd FROM characters WHERE license = @license and deleted = 0")
vRP.Prepare("characters/updateMedicPlan","UPDATE characters SET medicplan = medicplan + 2592000 WHERE license = @license")
vRP.Prepare("characters/SetMedicPlan","UPDATE characters SET medicplan = @medicplan WHERE license = @license")
vRP.Prepare("characters/addLikes","UPDATE characters SET likes = likes + @likes WHERE id = @id")
vRP.Prepare("characters/remLikes","UPDATE characters SET likes = likes - @likes WHERE id = @id")
vRP.Prepare("characters/addUnLikes","UPDATE characters SET unlikes = unlikes + @unlikes WHERE id = @id")
vRP.Prepare("characters/remUnLikes","UPDATE characters SET unlikes = unlikes - @unlikes WHERE id = @id")
vRP.Prepare("characters/newCharacter","INSERT INTO characters(license,name,name2,sex,phone,blood) VALUES(@license,@name,@name2,@sex,@phone,@blood)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- ACCOUNTS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("accounts/Account","SELECT * FROM accounts WHERE license = @license")
vRP.Prepare("accounts/newAccount","INSERT INTO accounts(license) VALUES(@license)")
vRP.Prepare("accounts/AddGems","UPDATE accounts SET gems = gems + @gems WHERE license = @license")
vRP.Prepare("accounts/Rolepass","UPDATE accounts SET rolepass = @rolepass WHERE license = @license")
vRP.Prepare("accounts/setPremium","UPDATE accounts SET premium = @premium WHERE license = @license")
vRP.Prepare("accounts/RemoveGems","UPDATE accounts SET gems = gems - @gems WHERE license = @license")
vRP.Prepare("accounts/infosUpdatechars","UPDATE accounts SET chars = chars + 1 WHERE license = @license")
vRP.Prepare("accounts/updatePremium","UPDATE accounts SET premium = premium + 2592000 WHERE license = @license")
vRP.Prepare("accounts/WhitelistEdit","UPDATE accounts SET whitelist = @whitelist WHERE id = @id")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERDATA
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("playerdata/GetData","SELECT * FROM playerdata WHERE Passport = @Passport AND dkey = @dkey")
vRP.Prepare("playerdata/SetData","REPLACE INTO playerdata(Passport,dkey,dvalue) VALUES(@Passport,@dkey,@dvalue)")
vRP.Prepare("playerdata/ResetPoliceCoins","UPDATE playerdata SET dvalue = '0' WHERE dkey = @dkey")
-----------------------------------------------------------------------------------------------------------------------------------------
-- RACE COINS 
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("racecoins/get","SELECT dvalue FROM playerdata WHERE Passport = @Passport AND dkey = 'RaceCoins'")
vRP.Prepare("racecoins/set","REPLACE INTO playerdata(Passport,dkey,dvalue) VALUES(@Passport,'RaceCoins',@dvalue)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- ENTITYDATA
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("entitydata/GetData","SELECT * FROM entitydata WHERE dkey = @dkey")
vRP.Prepare("entitydata/RemoveData","DELETE FROM entitydata WHERE dkey = @dkey")
vRP.Prepare("entitydata/SetData","REPLACE INTO entitydata(dkey,dvalue) VALUES(@dkey,@dvalue)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHICLES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("vehicles/All","SELECT * FROM vehicles")
vRP.Prepare("vehicles/Drift","UPDATE vehicles SET drift = 1 WHERE Plate = @Plate")
vRP.Prepare("vehicles/plateVehicles","SELECT * FROM vehicles WHERE plate = @plate")
vRP.Prepare("vehicles/UserVehicles","SELECT * FROM vehicles WHERE Passport = @Passport")
vRP.Prepare("vehicles/removeVehicles","DELETE FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/selectVehicles","SELECT * FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/paymentArrest","UPDATE vehicles SET arrest = 0 WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/moveVehicles","UPDATE vehicles SET Passport = @OtherPassport WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/plateVehiclesUpdate","UPDATE vehicles SET plate = @plate WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/rentalVehiclesDays","UPDATE vehicles SET rental = rental + 2592000 WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/arrestVehicles","UPDATE vehicles SET arrest = UNIX_TIMESTAMP() + 2592000 WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/updateVehiclesTax","UPDATE vehicles SET tax = UNIX_TIMESTAMP() + 1296000 WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/rentalVehiclesUpdate","UPDATE vehicles SET rental = UNIX_TIMESTAMP() + 2592000 WHERE Passport = @Passport AND vehicle = @vehicle")
vRP.Prepare("vehicles/addVehicles","INSERT IGNORE INTO vehicles(Passport,vehicle,plate,work,tax) VALUES(@Passport,@vehicle,@plate,@work,UNIX_TIMESTAMP() + 604800)")
vRP.Prepare("vehicles/addVehiclesRental","INSERT IGNORE INTO vehicles(Passport,vehicle,plate,work,tax,rental) VALUES(@Passport,@vehicle,@plate,@work,UNIX_TIMESTAMP() + 604800,@rental)")
vRP.Prepare("vehicles/rentalVehicles","INSERT IGNORE INTO vehicles(Passport,vehicle,plate,work,rental,tax) VALUES(@Passport,@vehicle,@plate,@work,UNIX_TIMESTAMP() + 2592000,UNIX_TIMESTAMP() + 604800)")
vRP.Prepare("vehicles/initialVehicles","INSERT IGNORE INTO vehicles(Passport,vehicle,plate,work,rental,tax) VALUES(@Passport,@vehicle,@plate,@work,UNIX_TIMESTAMP() + 259200,UNIX_TIMESTAMP() + 259200)")
vRP.Prepare("vehicles/dismantleVehicles","INSERT IGNORE INTO vehicles(Passport,vehicle,plate,work,mode,dismantle,rental,tax) VALUES(@Passport,@vehicle,@plate,@work,'dismantle',UNIX_TIMESTAMP() + 86400,UNIX_TIMESTAMP() + 86400,UNIX_TIMESTAMP() + 86400)")
vRP.Prepare("vehicles/updateVehicles","UPDATE vehicles SET engine = @engine, body = @body, health = @health, fuel = @fuel, doors = @doors, windows = @windows, tyres = @tyres, brakes = @brakes, nitro = @nitro WHERE Passport = @Passport AND vehicle = @vehicle")
-----------------------------------------------------------------------------------------------------------------------------------------
-- BANNEDS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("banneds/GetBanned","SELECT * FROM banneds WHERE license = @license")
vRP.Prepare("banneds/RemoveBanned","DELETE FROM banneds WHERE license = @license")
vRP.Prepare("banneds/InsertBanned","INSERT INTO banneds(license,time) VALUES(@license,UNIX_TIMESTAMP() + 86400 * @time)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHESTS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("chests/GetChests","SELECT * FROM chests WHERE Name = @Name")
vRP.Prepare("chests/RemBank","UPDATE chests SET Bank = Bank - @Bank WHERE Name = @Name")
vRP.Prepare("chests/AddBank","UPDATE chests SET Bank = Bank + @Bank WHERE Name = @Name")
vRP.Prepare("chests/UpdateChests","UPDATE chests SET Weight = Weight + 10 WHERE Name = @Name")
vRP.Prepare("chests/AddChests","INSERT IGNORE INTO chests(Name,Permission) VALUES(@Name,@Name)")
vRP.Prepare("chests/DowngradeChests","UPDATE chests SET Weight = Weight / 2 WHERE Name = @Name")
vRP.Prepare("chests/UpgradeChests","UPDATE chests SET Weight = Weight + Weight WHERE Name = @Name")
vRP.Prepare("chests/Premium","UPDATE chests SET Premium = UNIX_TIMESTAMP() + 2592000 WHERE Name = @Name")
vRP.Prepare("chests/UpdateWeight","UPDATE chests SET Weight = Weight + (10 * @Multiplier), Slots = Slots + (5 * @Multiplier) WHERE Name = @Name")
vRP.Prepare("chests/UpdateLeaderChest", [[
    UPDATE chests
    SET 
        LeaderPermission = @LeaderPermission,
        LeaderWeight = @LeaderWeight,
        LeaderSlots = @LeaderSlots,
        LeaderLogs = @LeaderLogs
    WHERE Name = @Name
]])
-----------------------------------------------------------------------------------------------------------------------------------------
-- RACES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("races/Result","SELECT * FROM races WHERE Race = @Race AND Passport = @Passport")
vRP.Prepare("races/Ranking","SELECT * FROM races WHERE Race = @Race ORDER BY Points ASC LIMIT 5")
vRP.Prepare("races/TopFive","SELECT * FROM races WHERE Race = @Race ORDER BY Points ASC LIMIT 1 OFFSET 4")
vRP.Prepare("races/Records","UPDATE races SET Points = @Points, Vehicle = @Vehicle WHERE Race = @Race AND Passport = @Passport")
vRP.Prepare("races/Insert","INSERT INTO races(Race,Passport,Name,Vehicle,Points) VALUES(@Race,@Passport,@Name,@Vehicle,@Points)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- FINDENTITY
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("fidentity/Result","SELECT * FROM fidentity WHERE id = @id")
vRP.Prepare("fidentity/GetIdentity","SELECT id FROM fidentity ORDER BY id DESC LIMIT 1")
vRP.Prepare("fidentity/NewIdentity","INSERT INTO fidentity(name,name2,blood) VALUES(@name,@name2,@blood)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARTABLES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("Soul/Playerdata","DELETE FROM playerdata WHERE dvalue = '[]' OR dvalue = '{}'")
vRP.Prepare("Soul/Entitydata","DELETE FROM entitydata WHERE dvalue = '[]' OR dvalue = '{}'")
-----------------------------------------------------------------------------------------------------------------------------------------
-- WAREHOUSE
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("warehouse/All","SELECT * FROM warehouse")
vRP.Prepare("warehouse/Sell","DELETE FROM warehouse WHERE Name = @Name")
vRP.Prepare("warehouse/Informations","SELECT * FROM warehouse WHERE Name = @Name")
vRP.Prepare("warehouse/Password","UPDATE warehouse SET Password = @Password WHERE Name = @Name")
vRP.Prepare("warehouse/Transfer","UPDATE warehouse SET Passport = @Passport WHERE Name = @Name")
vRP.Prepare("warehouse/Acess","SELECT * FROM warehouse WHERE Name = @Name AND Password = @Password")
vRP.Prepare("warehouse/Tax","UPDATE warehouse SET Tax = UNIX_TIMESTAMP() + 2592000 WHERE Name = @Name")
vRP.Prepare("warehouse/Upgrade","UPDATE warehouse SET Weight = Weight + (10 * @Multiplier) WHERE Name = @Name")
vRP.Prepare("warehouse/Buy","INSERT INTO warehouse(Name,Password,Passport,Tax) VALUES(@Name,@Password,@Passport,UNIX_TIMESTAMP() + 2592000)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PROPERTYS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("propertys/All","SELECT * FROM propertys")
vRP.Prepare("propertys/Sell","DELETE FROM propertys WHERE Name = @Name")
vRP.Prepare("propertys/Exist","SELECT * FROM propertys WHERE Name = @Name")
vRP.Prepare("propertys/Serial","SELECT * FROM propertys WHERE Serial = @Serial")
vRP.Prepare("propertys/Garages","SELECT * FROM propertys WHERE Garage IS NOT NULL")
vRP.Prepare("propertys/AllUser","SELECT * FROM propertys WHERE Passport = @Passport")
vRP.Prepare("propertys/Item","UPDATE propertys SET Item = Item + 1 WHERE Name = @Name")
vRP.Prepare("propertys/Garage","UPDATE propertys SET Garage = @Garage WHERE Name = @Name")
vRP.Prepare("propertys/Credentials","UPDATE propertys SET Serial = @Serial WHERE Name = @Name")
vRP.Prepare("propertys/Vault","UPDATE propertys SET Vault = Vault + @Weight WHERE Name = @Name")
vRP.Prepare("propertys/Transfer","UPDATE propertys SET Passport = @Passport WHERE Name = @Name")
vRP.Prepare("propertys/Fridge","UPDATE propertys SET Fridge = Fridge + @Weight WHERE Name = @Name")
vRP.Prepare("propertys/Check","SELECT * FROM propertys WHERE Name = @Name AND Passport = @Passport")
vRP.Prepare("propertys/Tax","UPDATE propertys SET Tax = UNIX_TIMESTAMP() + 2592000 WHERE Name = @Name")
vRP.Prepare("propertys/Buy","INSERT INTO propertys(Name,Interior,Passport,Serial,Vault,Fridge,Tax) VALUES(@Name,@Interior,@Passport,@Serial,@Vault,@Fridge,@Tax)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PRISON
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("prison/CleanRecords","DELETE FROM prison WHERE received = @received")
vRP.Prepare("prison/GetRecords","SELECT * FROM prison WHERE received = @received ORDER BY id DESC")
vRP.Prepare("prison/InsertPrison","INSERT INTO prison(police,received,services,fines,text,date) VALUES(@police,@received,@services,@fines,@text,@date)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- FINES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("fines/List","SELECT * FROM fines WHERE Passport = @Passport")
vRP.Prepare("fines/Remove","DELETE FROM fines WHERE Passport = @Passport AND id = @id")
vRP.Prepare("fines/Check","SELECT * FROM fines WHERE Passport = @Passport AND id = @id")
vRP.Prepare("fines/Add","INSERT INTO fines(Passport,Name,Date,Hour,Value,Message) VALUES(@Passport,@Name,@Date,@Hour,@Value,@Message)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- TAXS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("taxs/List","SELECT * FROM taxs WHERE Passport = @Passport")
vRP.Prepare("taxs/Remove","DELETE FROM taxs WHERE Passport = @Passport AND id = @id")
vRP.Prepare("taxs/Check","SELECT * FROM taxs WHERE Passport = @Passport AND id = @id")
vRP.Prepare("taxs/Add","INSERT INTO taxs(Passport,Name,Date,Hour,Value,Message) VALUES(@Passport,@Name,@Date,@Hour,@Value,@Message)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRANSACTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("transactions/List","SELECT * FROM transactions WHERE Passport = @Passport ORDER BY id DESC LIMIT @Limit")
vRP.Prepare("transactions/Add","INSERT INTO transactions(Passport,Type,Date,Value,Balance) VALUES(@Passport,@Type,@Date,@Value,@Balance)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEPENDENTS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("dependents/List","SELECT * FROM dependents WHERE Passport = @Passport")
vRP.Prepare("dependents/Remove","DELETE FROM dependents WHERE Passport = @Passport AND Dependent = @Dependent")
vRP.Prepare("dependents/Check","SELECT * FROM dependents WHERE Passport = @Passport AND Dependent = @Dependent")
vRP.Prepare("dependents/Add","INSERT INTO dependents(Passport,Dependent,Name) VALUES(@Passport,@Dependent,@Name)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVOICES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("invoices/Remove","DELETE FROM invoices WHERE id = @id")
vRP.Prepare("invoices/Check","SELECT * FROM invoices WHERE id = @id")
vRP.Prepare("invoices/List","SELECT * FROM invoices WHERE Passport = @Passport")
vRP.Prepare("invoices/Add","INSERT INTO invoices(Passport,Received,Type,Reason,Holder,Value) VALUES(@Passport,@Received,@Type,@Reason,@Holder,@Value)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVESTMENTS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("investments/Remove","DELETE FROM investments WHERE Passport = @Passport")
vRP.Prepare("investments/Check","SELECT * FROM investments WHERE Passport = @Passport")
vRP.Prepare("investments/Add","INSERT INTO investments(Passport,Deposit,Last) VALUES(@Passport,@Deposit,UNIX_TIMESTAMP() + 86400)")
vRP.Prepare("investments/Invest","UPDATE investments SET Deposit = Deposit + @Value, Last = UNIX_TIMESTAMP() + 86400 WHERE Passport = @Passport")
vRP.Prepare("investments/Actives","UPDATE investments SET Monthly = Monthly + FLOOR((Deposit + Liquid) * 0.10), Liquid = Liquid + FLOOR((Deposit + Liquid) * 0.025), Last = UNIX_TIMESTAMP() + 86400 WHERE Last < UNIX_TIMESTAMP()")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PANEL
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("panel/GetInformations","SELECT * FROM panel WHERE name = @name")
vRP.Prepare("panel/DowngradeBank","UPDATE panel SET bank = bank - @Value WHERE name = @name")
vRP.Prepare("panel/UpgradeBank","UPDATE panel SET bank = bank + @Value WHERE name = @name")
vRP.Prepare("panel/GetTransactions","SELECT * FROM paneltransactions WHERE name = @name ORDER BY id DESC LIMIT 12")
vRP.Prepare("panel/InsertTransaction","INSERT INTO paneltransactions (name, Type, Value) VALUES (@name, @Type, @Value)")
vRP.Prepare("panel/UpdateBuff","UPDATE panel SET buff = @Buff WHERE name = @name")
vRP.Prepare("panel/SetPremium","UPDATE panel SET premium = @Seconds WHERE name = @name")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARE TOKENS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("vRP/add_tokens","INSERT INTO tokens(license,tokens) VALUES(@license,@tokens)")
vRP.Prepare("vRP/get_tokens","SELECT * FROM tokens")
vRP.Prepare("vRP/get_tokens_license","SELECT * FROM tokens WHERE license = @license")
vRP.Prepare("vRP/del_tokens","DELETE FROM tokens WHERE license = @license")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARE TOKENS BANNED
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("vRP/add_banned","INSERT INTO banneds(license,reason,time,tokens) VALUES(@license,@reason,@time,@tokens)")
vRP.Prepare("vRP/get_banned","SELECT * FROM banneds")
vRP.Prepare("vRP/get_banned_license","SELECT * FROM banneds WHERE license = @license")
vRP.Prepare("vRP/get_banned_id","SELECT * FROM banneds WHERE id = @id")
vRP.Prepare("vRP/del_banned","DELETE FROM banneds WHERE license = @license")
-----------------------------------------------------------------------------------------------------------------------------------------
-- DN_COLLECTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("dnc_collections/GetOwnership","SELECT item_key, qty FROM dnc_collections_ownership WHERE user_id = @user_id")
vRP.Prepare("dnc_collections/GetBadge","SELECT item_key FROM dnc_collections_badge WHERE user_id = @user_id")
vRP.Prepare("dnc_collections/SetBadge","INSERT INTO dnc_collections_badge (user_id, item_key) VALUES(@user_id, @item_key) ON DUPLICATE KEY UPDATE item_key = VALUES(item_key)")
vRP.Prepare("dnc_collections/RemoveBadge","DELETE FROM dnc_collections_badge WHERE user_id = @user_id")
vRP.Prepare("dnc_collections/AddItem","INSERT INTO dnc_collections_ownership (user_id, item_key, qty) VALUES(@user_id, @item_key, @qty) ON DUPLICATE KEY UPDATE qty = qty + VALUES(qty)")
vRP.Prepare("dnc_collections/GetItemQty","SELECT qty FROM dnc_collections_ownership WHERE user_id = @user_id AND item_key = @item_key")
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSTART
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	vRP.Query("Soul/Playerdata")
	vRP.Query("Soul/Entitydata")
end)