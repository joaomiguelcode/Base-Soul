local Restaurants = {}

function Restaurants.GetById(restaurantId)
    for _, r in ipairs(Config.Restaurants) do
        if r.id == restaurantId then
            return {
                id = r.id,
                name = r.name,
                products = r.products,
                ownerGroup = r.ownerGroup,
                allowedGroups = r.allowedGroups
            }
        end
    end
    return nil
end

function Restaurants.IsOwner(source, restaurantId)
    local user_id = vRP.getUserId(source)
    if user_id then
        local restaurant = Restaurants.GetById(restaurantId)
        if restaurant then
            if restaurant.ownerGroup and vRP.HasPermission(user_id, restaurant.ownerGroup, 3) then
                return true
            end
            if restaurant.allowedGroups then
                for _, group in ipairs(restaurant.allowedGroups) do
                    if vRP.HasPermission(user_id, group, 3) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

_G.iFoodRestaurants = Restaurants