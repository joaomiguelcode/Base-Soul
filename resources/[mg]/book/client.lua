RegisterNetEvent("book:open")
AddEventHandler("book:open", function(bookType)
  local bookConfig = Config.Books[bookType] or Config.Books[Config.DefaultBook]
  
  SetNuiFocus(true, true)
  SendNUIMessage({
    action = "open",
    bookType = bookType,
    bookConfig = bookConfig
  })
end)

RegisterNUICallback("close", function(data, cb)
  SetNuiFocus(false, false)
  cb('ok')
end)
