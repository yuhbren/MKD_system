
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local function getFormattedTime()
    return os.date("%H:%M:%S")
end

local function makeRobloxAPIRequest(url)
    local success, result = pcall(function()
        return HttpService:GetAsync(url)
    end)
    
    if success then
        return true, result
    else
        return false, "API error: " .. tostring(result)
    end
end

local function getBadgesCount(playerId)
    local url = "https://badges.roblox.com/v1/users/" .. playerId .. "/badges/count"
    local success, response = makeRobloxAPIRequest(url)
    
    if success then
        local data = HttpService:JSONDecode(response)
        return data.count or 0
    else
        return "error"
    end
end

local function getFriendsCount(playerId)
    local url = "https://friends.roblox.com/v1/users/" .. playerId .. "/friends/count"
    local success, response = makeRobloxAPIRequest(url)
    
    if success then
        local data = HttpService:JSONDecode(response)
        return data.count or 0
    else
        return "error"
    end
end

local function getAccountAge(player)
    local success, result = pcall(function()
        return player.AccountAge
    end)
    
    if success then
        return result
    else
        return "error"
    end
end

local function formatAccountAge(accountAgeDays)
    if type(accountAgeDays) ~= "number" then
        return accountAgeDays
    end
    
    local years = math.floor(accountAgeDays / 365)
    local days = accountAgeDays % 365
    
    if years > 0 then
        return string.format("%d years, %d days", years, days)
    else
        return string.format("%d days", days)
    end
end

local function onPlayerAdded(player)
    local joinTime = getFormattedTime()
    local accountAgeDays = getAccountAge(player)
    local formattedAge = formatAccountAge(accountAgeDays)
    

    spawn(function()
        local badgesCount = getBadgesCount(player.UserId)
        local friendsCount = getFriendsCount(player.UserId)
        
        local message = string.format(
            "[%s] %s (ID: %d) | account age: %s | badges: %s | friends: %s",
            joinTime, player.Name, player.UserId, formattedAge, 
            tostring(badgesCount), tostring(friendsCount)
        )
        
        print(message)
    end)
end

local function onPlayerRemoving(player)
    local leaveTime = getFormattedTime()
    local accountAgeDays = getAccountAge(player)
    local formattedAge = formatAccountAge(accountAgeDays)
    
    local message = string.format(
        "[%s] %s (ID: %d) left the game | account age: %s",
        leaveTime, player.Name, player.UserId, formattedAge
    )
    
    print(message)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

print("==========================================")
print("MKD systen")
print("Active")
print("==========================================")

for _, player in ipairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end