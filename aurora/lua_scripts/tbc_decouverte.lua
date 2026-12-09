--[[
    tbc_decouverte.lua - Premier script Eluna sur CMaNGOS TBC

    1) A la connexion : message de bienvenue avec les infos du core.
    2) Commande .tbc         : liste des destinations d'Outreterre.
       Commande .tbc <numero>: teleportation vers la destination choisie.
       Commande .tbc menu    : meme liste en menu gossip ouvert sur le joueur.

    Coordonnees reprises de la table game_tele de tbc-db.
]]

local DESTINATIONS = {
    { nom = "Shattrath",                        map = 530, x = -1838.16, y = 5301.79,  z = -12.428,  o = 5.9517   },
    { nom = "Péninsule des Flammes infernales", map = 530, x = -211.237, y = 4278.54,  z = 86.5678,  o = 4.59776  },
    { nom = "Nagrand",                          map = 530, x = -1145.95, y = 8182.35,  z = 3.60249,  o = 6.13478  },
    { nom = "Raz-de-Néant",                     map = 530, x = 3830.23,  y = 3426.5,   z = 88.6145,  o = 5.16677  },
    { nom = "Temple noir",                      map = 530, x = -3649.92, y = 317.469,  z = 35.2827,  o = 2.94285  },
    { nom = "Karazhan",                         map = 0,   x = -11118.9, y = -2010.33, z = 47.0819,  o = 0.649895 },
    { nom = "Hurlevent",                        map = 0,   x = -8833.38, y = 628.628,  z = 94.0066,  o = 1.06535  },
    { nom = "Orgrimmar",                        map = 1,   x = 1629.36,  y = -4373.39, z = 31.2564,  o = 3.54839  },
}

local PREFIX   = "|cff00ccff[Eluna TBC]|r "
local MENU_ID  = 90001  -- identifiant libre pour notre menu gossip joueur
local NPC_TEXT = 1      -- texte par defaut du core ("Bonjour $N")

local function OnLogin(event, player)
    player:SendBroadcastMessage(PREFIX .. "Bienvenue |cffffff00" .. player:GetName() .. "|r !")
    player:SendBroadcastMessage(PREFIX .. "Core : " .. GetCoreName() .. " " .. GetCoreVersion()
        .. " (extension " .. GetCoreExpansion() .. ")")
    player:SendBroadcastMessage(PREFIX .. "Tape |cffffff00.tbc|r pour voyager en Outreterre.")
end

local function ListDestinations(player)
    player:SendBroadcastMessage(PREFIX .. "Destinations disponibles :")
    for i, d in ipairs(DESTINATIONS) do
        player:SendBroadcastMessage("   |cffffff00" .. i .. "|r - " .. d.nom)
    end
    player:SendBroadcastMessage(PREFIX .. "Exemple : |cffffff00.tbc 1|r pour Shattrath, ou |cffffff00.tbc menu|r pour le menu.")
end

local function TeleportTo(player, d)
    if player:IsInCombat() then
        player:SendBroadcastMessage(PREFIX .. "|cffff4040Impossible en combat.|r")
        return
    end
    player:SendBroadcastMessage(PREFIX .. "Direction |cffffff00" .. d.nom .. "|r !")
    player:Teleport(d.map, d.x, d.y, d.z, d.o)
end

local function ShowMenu(player)
    player:GossipClearMenu()
    for i, d in ipairs(DESTINATIONS) do
        player:GossipMenuAddItem(2, d.nom, 0, i)   -- icone 2 = taxi, intid = index de la destination
    end
    player:GossipMenuAddItem(0, "Fermer", 0, 0)
    player:GossipSendMenu(NPC_TEXT, player, MENU_ID) -- sender = le joueur lui-meme
end

local function OnGossipSelect(event, player, object, sender, intid, code)
    player:GossipComplete()
    local d = DESTINATIONS[intid]
    if d then TeleportTo(player, d) end
end

local function OnCommand(event, player, command)
    if not player then return end                 -- commande tapee dans la console : on ignore

    local cmd, arg = command:lower():match("^(%S+)%s*(.-)%s*$")
    if cmd ~= "tbc" then return end               -- pas notre commande : on laisse le core la gerer

    if arg == "" then
        ListDestinations(player)
        return false                              -- false = commande traitee, le core ne l'affiche pas comme inconnue
    end

    if arg == "menu" then
        ShowMenu(player)
        return false
    end

    local d = DESTINATIONS[tonumber(arg)]
    if not d then
        player:SendBroadcastMessage(PREFIX .. "|cffff4040Numéro invalide.|r Tape .tbc pour la liste.")
        return false
    end

    TeleportTo(player, d)
    return false
end

RegisterPlayerEvent(3,  OnLogin)    -- PLAYER_EVENT_ON_LOGIN
RegisterPlayerEvent(42, OnCommand)  -- PLAYER_EVENT_ON_COMMAND
RegisterPlayerGossipEvent(MENU_ID, 2, OnGossipSelect)  -- GOSSIP_EVENT_ON_SELECT (corrige dans NPCHandler.cpp)
