local Webhooks = {}

Webhooks.ServicePoint = {
    ["Police"] = "",
    ["Tokyocafe"] = "https://discord.com/api/webhooks/1445123245144801300/15GagvL6H_rdzQTfXYXOaxTJXMkhn9lbXkzgUWjcVIYz20Qgq8Atgi_xHwA4QljHKmm5",
    ["Bahamas"] = "https://discord.com/api/webhooks/1483991024077635627/rGnpciARqD9jehG7eaHOiemvxa2f_7MMXFxThTwgfcTtzQZE8epHzdsxlL6V_uNJl4H1",
    ["Paramedic01"] = "https://discord.com/api/webhooks/1444855491086778518/-e7vJZ2L6qJyzkHLTKmRiC8r32ZTTtb9HWdnlxq2t5RBWxtS78TdGoJdUekrIJ53jW-8",
    ["Paramedic02"] = "https://discord.com/api/webhooks/1444854008756961312/XIikW4h_5WFqqXQNJD9X0sqFybuxjCiO_v8M8R6hoZjybM8uzbO23RNtldfDCVdaMHAU",
    ["Mechanic01"] = "https://discord.com/api/webhooks/1444852740089184287/LVp6JkfmX5M8usBpOOoju-UdcydJhhEgZmAiqXZDizQHoxZxhyKKBiaih-JmhCqOWuIL",
    ["Mechanic02"] = "https://canary.discord.com/api/webhooks/1444854575637987348/ULin4wjZfepEMlEh2h0Lh-c3zLyVh415LahdGMD3Fxys1X2wtxiSprgeZDXCnb8mN1xi",
    ["Jornal"] = "",
    ["Juridico"] = "",
    ["Coffeeshop"] = "https://discord.com/api/webhooks/1465471608914186424/BL8H2x1qAD1gok6IXpa3pV71IxZUVOTd6KAqHifdfk-TBcUJxkx1rqdK4gJt_Ly_1Vjl",
    ["Uwucafe"] = "https://discord.com/api/webhooks/1445123245144801300/15GagvL6H_rdzQTfXYXOaxTJXMkhn9lbXkzgUWjcVIYz20Qgq8Atgi_xHwA4QljHKmm5",
    ["Vanilla"] = "https://discord.com/api/webhooks/1445122191552286850/p-g1ddfDJSvQrcJbuZ9zsPFc2ogHW-cNn5DDJizelTYkIz29xEE1O7-Ly4qqpmI-Fc4w",
    ["Paradise"] = "https://discord.com/api/webhooks/1445123625228177510/D_ms3AlOH-5noBmczWgVFfQ2MWW29F3elxk-kwKUrjgrmHji7wsDeFR52kPkjWxzk_UY",
    ["Minichefs"] = "https://discord.com/api/webhooks/1445124789181218866/n6fZNMQLi3_NdbXDoDZ0i7kIoq6XfxRfTxpK8B63KDU1PwvO0RT_l0sEBsC-CfxGxbS-",
    ["Hookies"] = "https://discord.com/api/webhooks/1477076243831717951/4ZHZPEIJBzvBU_pYI9g5dHE2vUsL3o5xC8PESfZiEVkpYow2g2MvQMOUd0BPVfFrOaDg",
    ["Clubinho"] = "https://discordapp.com/api/webhooks/1506497477342138590/glwk-B9-rRu-mQg0Z0XtyVSErAbygYd87hV6fyPx9unNIyRxgWO_Tg9asqRPQicYIqkz",
    ["Escolinha"] = "",
    ["Bombeiro"] = "https://discord.com/api/webhooks/1444858275265904721/jd8dptbDTqp3p-9QBP-i_rAjrLGDfGwWZgEHQv35984G7KraHEPK5U8MYwkahY3N1PQI",
    ["Kids"] = "https://discordapp.com/api/webhooks/1473470597831856222/AEZgwcaNA_wgAA2aZUCalDnWZyv95cDDYREZafkcPLbx3zMPwc-HBc7QGoRFJNPgy_gK",
    ["Blesseds"] = "https://discord.com/api/webhooks/1445123625228177510/D_ms3AlOH-5noBmczWgVFfQ2MWW29F3elxk-kwKUrjgrmHji7wsDeFR52kPkjWxzk_UY",
    ["Yummy"] = "https://discord.com/api/webhooks/1445122930160963605/EtsfX9rGNdmIPvxOdO8vIKRsE3HRf_MurAlrfA2k5TC38-Gw6_l8AoSA7-NFsJTE4LXS",
}

function Webhooks.Send(webhook, message)
    if webhook and webhook ~= "" then
        PerformHttpRequest(webhook,
            function() end,
            "POST",
            json.encode({ content = message }),
            { ["Content-Type"] = "application/json" }
        )
    end
end

return Webhooks
