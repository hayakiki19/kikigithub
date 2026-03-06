--[[
    Project iRace - Intro Cinematic Configuration
    
    HOW TO USE:
    1. Use the Admin Panel web app to configure locations
    2. Export the Lua config from the admin panel
    3. Replace the contents of this file with the exported config
    
    OR manually edit the locations below with GTA V world coordinates.
    Use the in-game command /coords to get your current position.
]]--

Config = {}

Config.ServerName = "Project iRace"
Config.FadeDuration = 1500 -- ms for fade transitions between locations

-- Cinematic intro locations
-- Each location has:
--   name       = Display name (for admin reference)
--   coords     = vector3(x, y, z) - World position for camera
--   camRot     = vector3(rx, ry, rz) - Camera rotation angles
--   duration   = Time in ms to show this location
--   subtitle   = Text shown at the bottom of the screen
--   voiceover  = Path to audio file (nil for no voiceover)

Config.Locations = {
    {
        name = "Welcome",
        coords = vector3(284.29, -1114.47, 63.25),
        camRot = vector3(-10.0, 0.0, 8.50),
        duration = 40000, -- 38 seconds audio + 2s buffer
        subtitle = "Welcome to Project iRace — a semi roleplay racing world where every move matters. Here, you don't just race… you build your life. Learn the city, earn your money, explore new spots, and rise from beginner to legend. From street races to high-stakes heists… this city is full of opportunities. Get ready — because many things are waiting for you.",
        voiceover = "vo_welcome.mp3",
    },
    {
        name = "Car Dealers",
        coords = vector3(-972.01, -217.96, 51.47),
        camRot = vector3(-8.0, 0.0, 96.38),
        duration = 27000, -- 25 seconds audio + 2s buffer
        subtitle = "First step: your ride. Car dealers are spread all across the map — from budget starters to premium beasts. Choose what matches your style… speed, control, or pure power. And if you want something truly rare, grab exclusive imported cars from our store starting at just ₹100. In Project iRace, your car isn't just a vehicle… it's your identity.",
        voiceover = "vo_dealers.mp3",
    },
    {
        name = "Mechanic Shops",
        coords = vector3(-867.03, -2077.83, 28.35),
        camRot = vector3(-5.0, 0.0, 76.54),
        duration = 34000, -- 32 seconds audio + 2s buffer
        subtitle = "Before you hit the track, you need to be prepared. Visit the mechanic shops to upgrade your car, tune performance, and get race-ready. Boost your acceleration, improve handling, and make sure your build can survive the streets. Because here… winning starts before the race begins.",
        voiceover = "vo_mechanic.mp3",
    },
    {
        name = "Police HQ",
        coords = vector3(353.02, -1020.57, 48.67),
        camRot = vector3(-12.0, 0.0, 294.80),
        duration = 33000, -- 31 seconds audio + 2s buffer
        subtitle = "But remember… the city is always watching. The Police Headquarters is where law and order begins — and where trouble ends. If you push too far, expect consequences… In Project iRace, every action has a reaction — so play smart.",
        voiceover = "vo_police.mp3",
    },
    {
        name = "Hospital",
        coords = vector3(-889.13, -1157.04, 22.17),
        camRot = vector3(-8.0, 0.0, 221.10),
        duration = 31000, -- 29 seconds audio + 2s buffer
        subtitle = "Sometimes things don't go as planned. Crashes, fights, bad luck — it happens. The Hospital is your safety point to recover and get back on your feet. Stay sharp… because the city doesn't slow down for anyone.",
        voiceover = "vo_hospital.mp3",
    },
    {
        name = "Mall",
        coords = vector3(-152.39, -507.09, 88.61),
        camRot = vector3(-15.0, 0.0, 19.84),
        duration = 31000, -- 29 seconds audio + 2s buffer
        subtitle = "And it's not just about racing. Hit the Mall to shop, gear up, and flex your style. Outfits, items, essentials — everything you need to match your vibe. Because in Project iRace… your reputation is built on how you drive — and how you live.",
        voiceover = "vo_mall.mp3",
    },
}

return Config
