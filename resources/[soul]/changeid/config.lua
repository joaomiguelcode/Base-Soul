config = {}

config.tables = {
    {
        nameTable = "characters",
        primaryIdentifier = "id"
    },

    {
        nameTable = "bank_accounts",
        primaryIdentifier = "user_id"
    },

    {
        nameTable = "booster",
        primaryIdentifier = "Passport"
    },

    {
        nameTable = "playerdata",
        primaryIdentifier = "Passport"
    },

    {
        nameTable = "skins_players",
        primaryIdentifier = "player_id"
    },

    {
        nameTable = "vehicles",
        primaryIdentifier = "Passport"
    },

    -- tablets

    {
        nameTable = "heyy_hospital_duty",
        primaryIdentifier = "user_id"
    },
    {
        nameTable = "heyy_mdt_duty",
        primaryIdentifier = "userID"
    },
    --celular
    {
        nameTable = "smartphone_instagram",
        primaryIdentifier = "user_id"
    },
    {
        nameTable = "smartphone_twitter_profiles",
        primaryIdentifier = "user_id"
    },
    {
        nameTable = "smartphone_tinder",
        primaryIdentifier = "user_id"
    },


    -- snt

    {
        nameTable = "snt_jobs",
        primaryIdentifier = "characterId"
    },

    -- pelucias / dn_collections

    {
        nameTable = "dnc_collections_ownership",
        primaryIdentifier = "user_id"
    },
    {
        nameTable = "dnc_collections_badge",
        primaryIdentifier = "user_id"
    },

}

config.webhooktrocarid = "https://discord.com/api/webhooks/1462115451290128546/U4kQi8aXnID21aoeSZbpuOC7fVqQTiybs-krzVASHgMUEWUUZ9zsANt8-__KZjsHx9Yr"