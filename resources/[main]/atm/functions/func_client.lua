function notify(tipo,text,time)
    if config.framework == 'creativev5' or config.framework == "creativev6" then
        if tipo == "success" then tipo = "success"
        elseif tipo == "negado" then tipo = "alert"
        elseif tipo == "important" then tipo = "important"
        end
    end
    TriggerEvent("Notify",tipo,text,time)
end