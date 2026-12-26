-- ========================================================================
-- 🎓 CAMPUS 4 CLASS AUTOMATION FRAMEWORK (V78 + BATON SWIM + FRIEND TRADE STATUS LOGIC)
-- Includes: 🌙 Nightly Locker + Tidy | ⛲ Auto-Wish (Fountain 4-5 AM Post-Tidy, 3h CD) | 🏷️ Auto RP Name + PFP | 👗 Auto Outfit | ✅ Swim Locker Checkmark | 🍳 Breakfast | 🏀 Basketball | 🔭 Star Gazing | 🧚 Fairy Flight | 💻 Computer | 🏊 Swim Spinner | 🏊 Baton Swim | 🧪 Potionology | 🏹 Archery | 🛒 Shopping | 📚 Homework | 🪑 Post-HW Spot Sit (9 Spots) | 📖 Study Hall | 📝 English | 🛡️ Staff Guard (Launcher Evict) | 🤖 API Captcha

-- ========================================================================
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")

-- ========================================================================
-- 🪶 MASS-INSTANCE PERFORMANCE MODE
-- ========================================================================
-- V75: optimized for very large tiled-client setups.
--
-- Main savings:
--   • cap each client to 5 FPS
--   • disable 3D scene rendering
--   • keep minimum Roblox graphics + no shadows
--
-- We deliberately DO NOT destroy workspace/map instances. Class modules can
-- still query and interact with the real objects while Roblox skips drawing
-- the 3D scene.
if _G.Campus4MassInstanceMode == nil then
    _G.Campus4MassInstanceMode = true
end
if _G.Campus4MassInstanceFPS == nil then
    _G.Campus4MassInstanceFPS = 8
end
if _G.Campus4Disable3DRendering == nil then
    _G.Campus4Disable3DRendering = false
end

if _G.Campus4MassInstanceMode then
    pcall(function()
        if type(setfpscap) == "function" then
            setfpscap(math.max(1, tonumber(_G.Campus4MassInstanceFPS) or 5))
        end
    end)

    if _G.Campus4Disable3DRendering then
        -- Some executors expose their own helper; Roblox RunService also has
        -- the native client render toggle. Try both safely.
        pcall(function()
            if type(set3drenderingenabled) == "function" then
                set3drenderingenabled(false)
            end
        end)

        pcall(function()
            RunService:Set3dRenderingEnabled(false)
        end)
    end
end

pcall(function()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

pcall(function()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
end)

while not Players.LocalPlayer do task.wait(0.1) end
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 9999)
local makeHttpRequest = request or http_request or (http and http.request) or fluxus or (syn and syn.request)

-- ========================================================================
-- ⚙️ CENTRALIZED CONFIGURATION
-- ========================================================================
if _G.AutoEnableBasketball == nil then _G.AutoEnableBasketball = true end
if _G.AutoEnablePotionologyClass == nil then _G.AutoEnablePotionologyClass = true end
if _G.AutoEnableArchery == nil then _G.AutoEnableArchery = true end
if _G.AutoEnableShopping == nil then _G.AutoEnableShopping = true end
if _G.AutoEnableHomework == nil then _G.AutoEnableHomework = true end
if _G.AutoEnableComputer == nil then _G.AutoEnableComputer = true end
if _G.AutoEnableFairyFlight == nil then _G.AutoEnableFairyFlight = true end
if _G.AutoEnableStarGazing == nil then _G.AutoEnableStarGazing = true end
if _G.AutoEnableBreakfast == nil then _G.AutoEnableBreakfast = true end
if _G.AutoStockCrystalIce == nil then _G.AutoStockCrystalIce = false end
if _G.AutoEnableAutoRPName == nil then _G.AutoEnableAutoRPName = true end
if _G.AutoEnableAutoPFP == nil then _G.AutoEnableAutoPFP = true end
if _G.AutoEnableAutoOutfit == nil then _G.AutoEnableAutoOutfit = true end
if _G.AutoCloseSwimLockerDressUp == nil then _G.AutoCloseSwimLockerDressUp = true end
if _G.AutoEnableStudyHall == nil then _G.AutoEnableStudyHall = true end
if _G.AutoEnableSwimSpinner == nil then _G.AutoEnableSwimSpinner = true end
if _G.AutoEnableBatonSwim == nil then _G.AutoEnableBatonSwim = true end
if _G.AutoEnablePostHomeworkSpotSit == nil then _G.AutoEnablePostHomeworkSpotSit = true end
if _G.AutoEnableEnglish == nil then _G.AutoEnableEnglish = true end
if _G.AutoEnableSwimwearFashionShow == nil then _G.AutoEnableSwimwearFashionShow = true end
if _G.AutoEnableAccountMonitor == nil then _G.AutoEnableAccountMonitor = true end
if _G.AutoEnableServerPopMonitor == nil then _G.AutoEnableServerPopMonitor = true end
if _G.AutoEnableNightLocker == nil then _G.AutoEnableNightLocker = true end
if _G.AutoEnableAutoWish == nil then _G.AutoEnableAutoWish = true end
if _G.AutoEnableStaffGuard == nil then _G.AutoEnableStaffGuard = true end
local Config = { Debug = false, -- true = show detailed class diagnostics
    Basketball = { Enabled = _G.AutoEnableBasketball, Power = 37.0, ArcY = 1.5, Timeouts = { Acquisition = 2.0, Equip = 0.80, Teleport = 1.0, PromptReady = 0.75, Result = 2.50 }, Delays = { RequestRetry = 0.15, Cooldown = 0.35, Failure = 0.05, ReturnGrace = 1.50, FaceStabilize = 0.10 }, Tolerances = { Teleport = 1.5, Position = 2.0, FacingMax = 3.0, FacingCorrection = 0.5 }, MultiInstance = { Slots = 24, SlotSpacing = 0.08, GroupSize = 3, ShotGroupDuration = 1.20, LaneSpacing = 2.75, HoldSpacing = 3.5 } }, Potionology = { Enabled = _G.AutoEnablePotionologyClass, ClickDelay = 0.3, ChangeTimeout = 2.50, PollRate = 0.03 }, Archery = { Enabled = _G.AutoEnableArchery, Delays = { ShotCooldown = 0.42, TargetReuse = 0.52, BlockedRetry = 0.20, IdlePoll = 0.025 }, Timeouts = { Result = 1.40 }, Tolerances = { Endpoint = 6.0 } }, Shopping = { Enabled = _G.AutoEnableShopping, ClickDelay = 0.7, UpdateTimeout = 1.20, IdlePoll = 0.05 }, Computer = { Enabled = _G.AutoEnableComputer,
        -- The client sends one character at a time through
        -- ComputerMinigameRemotes.LetterTyped.
        LetterDelay = 0.045, WordChangeTimeout = 1.50,
        -- Seating / UI readiness
        SeatRetryDelay = 0.20, SeatAttemptTimeout = 1.25, SeatTeleportHeight = 2.6, PollRate = 0.025 }, FairyFlight = { Enabled = _G.AutoEnableFairyFlight,
        -- V64: start from the first real UpdateRings payload instead of
        -- throwing away ~6 seconds on a fixed intro delay.
        ArenaIntroDelay = 0.12,
        PollRate = 0.015,

        -- The old MaxStep=1.75 at PollRate=.03 capped real movement near
        -- 58 studs/s even though MoveSpeed said 85. These values let the
        -- configured speed actually be reached while keeping short steps.
        MoveSpeed = 145.0,
        MaxStep = 2.40,

        -- Move THROUGH the ring center so the game's native Touched handler
        -- gets a real chance to fire GetRing immediately.
        FinalTouchDistance = 3.25,
        TouchSettle = 0.045,
        ConfirmTimeout = 0.18,
        RingDelay = 0.025,

        -- If Touched did not replicate quickly enough, use the exact same
        -- GetRing remote only while physically in-range.
        FallbackRetry = 0.10,
        FallbackDistance = 4.0,
        WallNoclip = true }, StarGazing = { Enabled = _G.AutoEnableStarGazing, PromptRetry = 0.75, PromptTeleportHeight = 2.5, PollRate = 0.05, ClickDelay = 0.40, ButtonRetry = 0.80, UIReadyTimeout = 2.50 }, Breakfast = {
        Enabled = _G.AutoEnableBreakfast,

        -- Breakfast is voting-only.
        MaxInitialSlots = 12,

        -- CostumeContestVotingRemote:FireServer(targetPlayer)
        MaxVotes = 3,
        VoteDelay = 0.70,
        VoteInitialSlotSpacing = 0.10,
        VoteReadyTimeout = 4.00,
        VoteStartDelay = 2.00,
        VotingRetryDelay = 0.50,

        PollRate = 0.05
    }, SwimwearFashionShow = {
        Enabled = _G.AutoEnableSwimwearFashionShow,

        -- Same CostumeContestVotingRemote flow already confirmed for Breakfast.
        MaxVotes = 3,
        VoteDelay = 0.70,
        VoteInitialSlotSpacing = 0.10,
        VoteReadyTimeout = 4.00,
        VoteStartDelay = 2.00,
        VotingRetryDelay = 0.50,
        PollRate = 0.05
    }, Homework = { Enabled = _G.AutoEnableHomework,
        -- The real minigame is a continuously sliding 4-card queue.
        -- Submit ONE current leftmost direction, wait for Progress to
        -- acknowledge it, then read the queue again.
        KeyHold = 0.05, InputDelay = 0.24, PollRate = 0.025, EquipTimeout = 2.50, OpenTimeout = 2.50, ProgressTimeout = 1.25, MaxInputsPerAssignment = 24 }, SwimSpinner = { Enabled = _G.AutoEnableSwimSpinner,
        -- Distance is measured to the ACTUAL surface of each Boop part,
        -- not to the center of the rotating bar.
        TriggerDistance = 6.0, ClearDistance = 8.0, MaxVerticalGap = 6.5, JumpCooldown = 0.65, MinTouchOff = 0.55, MaxTouchOff = 1.60, PollRate = 0.02 }, BatonSwim = {
        Enabled = _G.AutoEnableBatonSwim,
        GrabDelayMin = 30.0,                  -- Sleep at least 30s after Grab! appears before TPing to take the baton
        GrabDelayMax = 35.0,                  -- Slight per-account jitter so accounts do not all grab on the exact same tick
        ReturnDelayMin = 0.0,                 -- Optional sleep before returning the baton (0 = return normally after Grab)
        ReturnDelayMax = 0.0,
        TpOffset = Vector3.new(0, 2, 0),      -- Lift slightly above Main so the avatar does not get stuck
        SettleWait = 0.12,                    -- Delay after TP before firing the prompt
        PostFireWait = 0.25,                  -- Delay after firing before scanning again
        PollInterval = 0.20,                  -- Poll interval while waiting for the next enabled prompt
        PromptDisableTimeout = 0.50,          -- Wait for prompt to disable to prevent double-firing
        MinigameSearchCooldown = 1.50,        -- Throttle recursive Workspace fallback scans
        PromptGraceSeconds = 2.00             -- Keep session warm briefly between Grab and Return prompts
    }, PostHomeworkSpotSit = {
        Enabled = _G.AutoEnablePostHomeworkSpotSit,
        Mode = "all",                         -- "all" = visit all 9 spots (10s each) | "one" = pick 1 unoccupied spot
        HoldSeconds = 11.0,                   -- Hold duration per spot (yields immediately if a new class starts)
        SeatWaitTimeout = 2.0,
        PromptWaitTimeout = 1.5,
        TeleportOffsetY = 1.4,
        ClaimJitterMin = 0.15,
        ClaimJitterMax = 0.55,
        PeriodCooldownSeconds = 600.0,        -- Anti-loop window per period key (10m) so AFK never repeats in same period
        EnabledSpots = {
            SideOfPool = true,                -- MainMapBayBay.SideOfPoolSeats.SideOfPoolSeat (prompt)
            CafeteriaTable = true,            -- Cafeteria.OutsideSeatModels.Default.Seats (no prompt)
            PoolChair = true,                 -- MainMapBayBay...PoolChairModelV4.AdjustableLoungeChairSittingUp
            WaterChair = true,                -- MainMapBayBay.ShallowPoolSeats.waterchair (prompt)
            PoolStep = true,                  -- MainMapBayBay.ShallowPoolSeats.OnPoolStepSeat (prompt)
            Floaties = true,                  -- RefreshingObjects -> Inner Tube (donutfloatie) / Floaties (no prompt)
            InfinityEdge = true,              -- MainMapBayBay.InfinityEdgeSeats.InfinityEdgeEdgeSeat (prompt)
            Swing = true,                     -- RefreshingObjects -> SwingV2withforce.Model.SwingSit (no prompt)
            BalconyRailing = true             -- MainMapBayBay.BeachViewRailingSeats.RailingEdgeSeatBeachView (prompt)
        },
        ExitSpots = {
            Vector3.new(2518, -16, -261),
            Vector3.new(2530, -15, -249),
            Vector3.new(2499, -18, -351)
        },
        ExitJitterRadius = 2.0                -- Small XZ spread so multiple accounts don't stack on the exact same pixel
    }, StudyHall = { Enabled = _G.AutoEnableStudyHall,
        -- Study Hall sometimes does not activate its UI until the character
        -- actually moves after the Auto Schedule teleport. Two separate W taps
        -- are more reliable than one long held key during the spawn transition.
        SpawnMoveKey = Enum.KeyCode.W, SpawnMovePresses = 2, SpawnMovePressDuration = 0.18, SpawnMoveGap = 0.08, IntroDelay = 6.0,       -- Start intro wait AFTER the movement nudge
        KeyDelay = 0.35,        -- Delay between submitted flashcards
        KeyHold = 0.05,         -- How long each number key is held down
        ReadyTimeout = 1.50,    -- Wait for AnswerTime after pressing Enter
        RoundTimeout = 3.00,    -- Wait for next Studying round
        PollRate = 0.03 }, English = { Enabled = _G.AutoEnableEnglish, IntroDelay = 6.0,       -- Same Campus 4 teleport/class intro window
        AnswerDelay = 0.20,     -- Small fixed delay after a new question appears
        PollRate = 0.02 }, CrystalIceStock = {
        Enabled = _G.AutoStockCrystalIce,
        Item = "Crystal Ice",
        Category = "Wings",
        Currency = "Diamonds",
        Target = 2,
        InitialReadyTimeout = 8.0,
        InitialSlotSpacing = 0.12,
        MaxInitialSlots = 12,
        PurchaseDelay = 0.60,
        VerifyTimeout = 3.50,
        PollRate = 0.10
    }, AutoRPName = {
        Enabled = _G.AutoEnableAutoRPName,
        ProfilePictureEnabled = _G.AutoEnableAutoPFP,
        SkipPFPWhenRPNameExists = true, -- Set false to also assign a PFP to accounts that already have a custom RP name
        StartDelay = 3.0,
        ProfilePictureDelay = 1.0,
        UiTimeout = 8.0,
        PollRate = 0.10,
        DecorationChance = 0.75 -- 0.0 to 1.0 (set 1.0 to always add ♡, !, or ~)
    }, AutoOutfit = {
        Enabled = _G.AutoEnableAutoOutfit,
        SkipWhenRPNameExists = true, -- Matches original guard: skip dressing accounts that already have a custom RP name
        WaitBeforeFarming = true,    -- Block class farming, ClassJoinSettings.On, and profile scans until Auto RP/Outfit finishes or skips
        StartupGateTimeout = 0,      -- 0 = strictly wait until RP Name + PFP + Outfit + Face + Body + Hair + Done all complete (set >0 for a fallback cap)
        CategoryRetries = 3,         -- Retry clicking Outfit/Face/Hair tabs if entries haven't loaded yet
        SwarmPort = _G.SwarmPort or 18765, -- Notifies shadow_swarm_batch.py to shrink window back to 188x188 when dress-up finishes/skips
        StepDelay = 1.5,
        UiTimeout = 8.0,
        DoneAttempts = 5,
        DoneCloseTimeout = 1.25,
        PollRate = 0.10
    }, SwimLockerCheckmark = {
        Enabled = _G.AutoCloseSwimLockerDressUp,
        -- false = closes CharacterCreation checkmark even if it stayed open into Evening at Royale High.
        -- true  = only clicks Done while CurrentClass matches ClassKeywords (e.g. Swim Locker Room).
        OnlyDuringSwimLocker = false,
        ClassKeywords = { "swim", "locker", "pool", "dressed", "fashion" },
        ClickDelayMin = 0.45,
        ClickDelayMax = 0.90,
        SignalWait = 0.45,
        CloseTimeout = 1.25,
        PollRate = 1.25,
        UiTimeout = 10.0
    }, AccountMonitor = {
        Enabled = _G.AutoEnableAccountMonitor,
        ValueRefreshRate = 1.00,
        TradeCheckSettle = 0.35,
        TradeCheckTimeout = 3.00,
        TradeCheckPollRate = 0.10,

        -- General trade status checks run in servers with at least 3 players
        -- (including the local account).
        MinPlayersForTradeCheck = 3,

        -- Trade-ban confirmation still requires checking 5 distinct Lv75+ users
        -- with missing/hidden Trade buttons before marking BANNED.
        TradeBanRequiredUsers = 5,

        -- Only a target whose direct ProfilePreview.Level confirms Lv75+
        -- can be used to judge whether ProfilePreview.Trade is missing.
        MaxProfileTargets = 0,
        TradeProfileOpenWait = 2.40,
        TradeRetryDelay = 3600.00
    }, ServerPopMonitor = {
        Enabled = _G.AutoEnableServerPopMonitor,
        SwarmPort = _G.SwarmPort or 18765,
        HeartbeatInterval = 15.0,
        MinEventGap = 1.0
    }, Controller = { MinPlayersToStart = 0, PlayerCountPollRate = 0.50, FallbackPollRate = 1.00, MouseReleaseTimeout = 0.40, WaitSlice = 0.04 } }

-- In-game nightly window; real-time cash-out cooldown is handled by Tidy.
Config.LockerNight = {
    Enabled = _G.AutoEnableNightLocker,
    RecoveryVersion = "locker-loading-v9",
    StartMinute = 23 * 60 + 20,
    EndMinute = 6 * 60,
    MaxAttemptsPerNight = 3,
    RetryDelay = 15,
    ClockSearchInterval = 5,
    SessionPollRate = 0.25,
    ActiveFPS = 30,
    ExitAttempts = 2,
    ExitSettle = 0.35,
    ExitMouseHold = 0.10,
    ExitAckTimeout = 2.0,
}

-- Fountain of Dreams Auto-Wish: runs at 4:00-5:55 AM in-game ONLY after Tidy finishes,
-- on a 3-hour real-time cooldown, with safe noclip + anchor at fountain and Dorm remote return.
Config.AutoWish = {
    Enabled = _G.AutoEnableAutoWish,
    StartMinute = 4 * 60,                   -- 4:00 AM in-game
    EndMinute = 5 * 60 + 55,                -- 5:55 AM in-game (covers 4 AM & 5 AM before 6 AM classes)
    RequireTidyDone = true,                 -- Only run after NightLocker / Tidy cash-out completes for the night
    PostTidyDelay = 2.5,                    -- Brief settle after Tidy exits locker before teleporting
    CooldownSeconds = 3 * 3600,             -- 3-hour real-time cooldown after a completed wish
    ComeBackLaterCooldownSeconds = 30 * 60, -- Fallback cooldown (30m) if ComeBackLater dialog has no parseable time
    MaxAttemptsPerNight = 2,
    RetryDelay = 20.0,
    ClockSearchInterval = 5.0,
    FallbackFountainPos = Vector3.new(10658, 24, 2928),
    TeleportOffsetY = 3.0,
    ReturnToDormWait = 2.5,                 -- Wait after DormFolder.TeleportToDorm before restoring collision
    StageTimeout = 15.0,
    HaloWebhookUrl = "https://discord.com/api/webhooks/1553831356587319307/8ssZEPXgh0i4ZqpqwZvqGO92j_wzBCtQNXc5-zWkYksWkH_tY3MgopJZI1stBJvKRj6o",
    AnswerKey = {
        ["annakieran"] = 3, ["kirbysluckystar"] = 3, ["carolyndimond"] = 4, ["royale_oceaname"] = 4,
        ["cosmic_milki"] = 3, ["dxnedd"] = 3, ["karmfinity"] = 3, ["geminifeeds"] = 1,
        ["lovelyalerhpprincess"] = 1, ["pearlescency"] = 2, ["sir_vampz"] = 2, ["xcelestialkit"] = 2,
        ["adorsxfith"] = 2, ["etherealviper"] = 2, ["awesomekid97801"] = 1, ["ghmh21"] = 1,
        ["itscty_p11lr"] = 2, ["lqvly_onx"] = 4, ["dancingallison"] = 4, ["marci_bear"] = 1,
        ["never_manic"] = 1, ["jack89540"] = 1, ["trusfratedbreadgenie"] = 3
    }
}

-- Staff Guard (Manual UserIds Only): zero Roblox API calls.
-- When any UserId in WatchUserIds is in the server or joins, farming stops immediately and
-- Lua polls shadow_swarm_batch.py so the launcher closes the instance & hops after 1-2 mins (0 strikes).
Config.StaffGuard = {
    Enabled = _G.AutoEnableStaffGuard,
    SwarmPort = _G.SwarmPort or 18765,
    ReportRetryInterval = 2.0,             -- Keep polling the launcher every 2s until the launcher closes this client
    WatchUserIds = {
        [33234] = "Ice7",                  -- @Ice7 (Owner)
        [29622] = "callmehbob",            -- @callmehbob
        [1307316] = "Ironclaw33",          -- @Ironclaw33 (Admin)
        [6224790] = "Kittzilla",           -- @Kittzilla (Admin)
        [35814207] = "ReddieTheTeddy",     -- @ReddieTheTeddy (Admin)
        [59943819] = "Beeism",             -- @Beeism
        [60390657] = "calinpj04",          -- @calinpj04 (Admin)
        [80010659] = "Almaza",             -- @Almaza (Admin)
        [137125569] = "LauncelotHandsome", -- @LauncelotHandsome (Admin)
        [141469456] = "In_studio",         -- @In_studio
        [163000945] = "Its_CHEEPI",        -- @Its_CHEEPI (Admin)
        [417513107] = "Neopolitime",       -- @Neopolitime (Admin)
        [497720271] = "Sukimeki",          -- @Sukimeki (Admin)
        [634449478] = "PureSweetener",     -- @PureSweetener (Admin)
        [1340286658] = "Vioncii",          -- @Vioncii (Admin)
        [1693214344] = "JamJooJoo",        -- @JamJooJoo (Admin)
        [1806800956] = "Totally Notice",   -- Totally Notice
        [2758910072] = "Seizarii",         -- @Seizarii (Admin)
        [2776132132] = "AltinaOrion",      -- @AltinaOrion (Admin)
        [3742311071] = "Jammo_RBLX",       -- @Jammo_RBLX (Admin)
    }
}

-- ========================================================================
-- ♻️ RUNTIME MANAGER
-- ========================================================================
local function cleanupOldRuntimeRegistry(registry, operation)
    if type(registry) ~= "table" then return end

    for key, value in pairs(registry) do
        -- V63 and older stored objects as array values. V64 stores active
        -- connections as keys and threads as weak keys with value=true.
        local object = value == true and key or value
        if object ~= nil then
            pcall(operation, object)
        end
    end
end

if _G.Campus4Runtime and _G.Campus4Runtime.NightLockerStop then
    pcall(_G.Campus4Runtime.NightLockerStop, "Campus script reloaded.")
end
if _G.Campus4Runtime and _G.Campus4Runtime.AutoWishStop then
    pcall(_G.Campus4Runtime.AutoWishStop, "Campus script reloaded.")
end
if _G.StandaloneAutoWishRuntime and _G.StandaloneAutoWishRuntime.Stop then
    pcall(_G.StandaloneAutoWishRuntime.Stop)
end
if _G.Campus4LockerClickRuntime and _G.Campus4LockerClickRuntime.Stop then
    pcall(_G.Campus4LockerClickRuntime.Stop, "Campus scheduler is taking ownership.")
end
if _G.Campus4TidyRuntime and _G.Campus4TidyRuntime.Stop then
    pcall(_G.Campus4TidyRuntime.Stop, "Campus scheduler is taking ownership.")
end
if type(getgenv) == "function" and getgenv().BatonSwimStandalone then
    getgenv().BatonSwimStandalone = false
end
if _G.Campus4Runtime then
    cleanupOldRuntimeRegistry(
        _G.Campus4Runtime.Connections,
        function(connection) connection:Disconnect() end
    )
    cleanupOldRuntimeRegistry(
        _G.Campus4Runtime.Threads,
        function(thread) task.cancel(thread) end
    )
end

-- Compatibility cleanup: remove BBAim if an older Campus build left it bound.
pcall(function() RunService:UnbindFromRenderStep("BBAim") end)

_G.Campus4Runtime = {
    Connections = {},
    -- Weak keys mean completed task threads are not retained until the next
    -- reinjection. Running tasks remain alive through Roblox's scheduler.
    Threads = setmetatable({}, { __mode = "k" }),
    CaptchaActive = false,
    StaffGuardTriggered = false,
    AutoOutfitDressing = false,
    AutoOutfitDone = false,
    StartedAt = os.clock(),
    WakeController = nil
}

if type(_G.Campus4PostHomeworkSpotSitState) ~= "table"
    or _G.Campus4PostHomeworkSpotSitState.JobId ~= game.JobId
    or _G.Campus4PostHomeworkSpotSitState.UserId ~= LocalPlayer.UserId
then
    _G.Campus4PostHomeworkSpotSitState = {
        JobId = game.JobId,
        UserId = LocalPlayer.UserId,
        CompletedAt = {},
        LastRunAt = 0
    }
end

local Runtime = {}

function Runtime.Connect(signal, callback)
    local connection = signal:Connect(callback)
    _G.Campus4Runtime.Connections[connection] = true
    return connection
end

function Runtime.Disconnect(connection)
    if not connection then return end
    pcall(function() connection:Disconnect() end)
    _G.Campus4Runtime.Connections[connection] = nil
end

function Runtime.Spawn(func)
    local thread = task.spawn(func)
    _G.Campus4Runtime.Threads[thread] = true
    return thread
end

function Runtime.IsDressUpGateCleared()
    if not (Config.AutoOutfit and Config.AutoOutfit.WaitBeforeFarming) then
        return true
    end
    local rt = _G.Campus4Runtime
    if not rt or rt.AutoOutfitDone then
        return true
    end
    local timeout = tonumber(Config.AutoOutfit.StartupGateTimeout) or 75.0
    if timeout > 0 and (os.clock() - (rt.StartedAt or 0)) >= timeout then
        rt.AutoOutfitDressing = false
        rt.AutoOutfitDone = true
        return true
    end
    return false
end

-- Only farming workers wait for the player threshold; HUD setup stays live.
Runtime.FarmingReady = false

function Runtime.SpawnFarming(func)
    local owner = _G.Campus4Runtime
    return Runtime.Spawn(function()
        while _G.Campus4Runtime == owner and not Runtime.FarmingReady do
            task.wait(Config.Controller.PlayerCountPollRate)
        end
        if _G.Campus4Runtime ~= owner then return end
        func()
    end)
end

Runtime.Spawn(function()
    local owner = _G.Campus4Runtime
    local required = Config.Controller.MinPlayersToStart
    local lastCount = nil

    while _G.Campus4Runtime == owner do
        local count = #Players:GetPlayers()
        if count >= required then
            -- Latch once: departures after startup do not stop farming.
            Runtime.FarmingReady = true
            print(string.format("[Farming] Player requirement met (%d+); starting.", required))
            return
        end
        if count ~= lastCount then
            print(string.format("[Farming] Waiting for players: %d/%d", count, required))
            lastCount = count
        end
        task.wait(Config.Controller.PlayerCountPollRate)
    end
end)

-- ========================================================================
-- 🛠️ UTILITIES, LOGGING & HUMANIZER ENGINE
-- ========================================================================
local Logger = {}
local Utils = {}
-- Central log filtering.
-- This keeps the class modules themselves unchanged, which is safer for
-- executors/obfuscators than rewriting many individual Logger calls.
local QUIET_LOG_PATTERNS = { "[Anti-AFK] Prevented disconnection.", "AUTOMATION ACTIVE", "AUTOMATION STARTED", "[StudyHall] Pressed W", "[StudyHall] Waiting ", "[StudyHall] Round ", "[Basketball] Released control", }
local QUIET_WARN_PATTERNS = { "[Basketball] Prompt fired, but no Basketball Tool appeared", "[Basketball] Mouse remained pressed; ball request skipped.", }
local function messageMatchesAny(message, patterns)
    local textMessage = tostring( message or "" )
    for _, pattern in ipairs( patterns ) do
        if string.find( textMessage, pattern, 1, true ) then
            return true
        end
    end
    return false
end
function Logger.Log(message)
    if not Config.Debug and messageMatchesAny( message, QUIET_LOG_PATTERNS ) then
        return
    end
    print(message)
end
function Logger.Warn(message)
    if not Config.Debug and messageMatchesAny( message, QUIET_WARN_PATTERNS ) then
        return
    end
    warn(message)
end
function Logger.Debug(message)
    if Config.Debug then
        print(message)
    end
end
Logger.Debug( "[Compatibility] getconnections=" .. tostring(type(getconnections) == "function") .. " | fireproximityprompt=" .. tostring(type(fireproximityprompt) == "function") .. " | request=" .. tostring(type(makeHttpRequest) == "function") )

-- ========================================================================
-- 💎 CRYSTAL ICE AUTO-STOCK (DIRECT PURCHASE)
-- ========================================================================
-- Uses the same generic phone-purchase backend confirmed by Cobalt:
--   Network.Functions.Asset.Purchase:InvokeServer("Crystal Ice","Wings","Diamonds",nil)
-- Inventory is verified through Shop.InventoryQuantitiesLocalModule.
-- It never sends the next purchase until the local quantity increases.
do
local function getCrystalIceQuantityModule()
    local shop = PlayerGui:FindFirstChild("Shop") or PlayerGui:WaitForChild("Shop", Config.CrystalIceStock.InitialReadyTimeout)
    local moduleScript = shop and shop:FindFirstChild("InventoryQuantitiesLocalModule")
    if not moduleScript or not moduleScript:IsA("ModuleScript") then return nil end
    local ok, module = pcall(require, moduleScript)
    return ok and module or nil
end

local function getCrystalIcePurchaseRemote()
    local network = ReplicatedStorage:FindFirstChild("Network")
    local functions = network and network:FindFirstChild("Functions")
    local asset = functions and functions:FindFirstChild("Asset")
    local purchase = asset and asset:FindFirstChild("Purchase")
    return purchase and purchase:IsA("RemoteFunction") and purchase or nil
end

local function readCrystalIceCount(quantityModule)
    if not quantityModule or type(quantityModule.GetQuantityData) ~= "function" then return nil, false end
    local ok, data = pcall(function() return quantityModule:GetQuantityData() end)
    if not ok or type(data) ~= "table" then return nil, false end
    return tonumber(data[Config.CrystalIceStock.Item]) or 0, next(data) ~= nil
end

local function waitCrystalIceInventoryReady(quantityModule)
    local started = os.clock()
    while os.clock() - started < Config.CrystalIceStock.InitialReadyTimeout do
        local count, ready = readCrystalIceCount(quantityModule)
        if ready then return count end
        task.wait(Config.CrystalIceStock.PollRate)
    end
    return nil
end

local function waitCrystalIceIncrease(quantityModule, before)
    local started = os.clock()
    while os.clock() - started < Config.CrystalIceStock.VerifyTimeout do
        local count, ready = readCrystalIceCount(quantityModule)
        if ready and count > before then return count end
        task.wait(Config.CrystalIceStock.PollRate)
    end
    return nil
end

local function stockCrystalIceToTarget()
    if not Config.CrystalIceStock.Enabled then return end

    -- Small deterministic startup stagger for multi-instance farms.
    local slots = math.max(1, tonumber(Config.CrystalIceStock.MaxInitialSlots) or 12)
    local spacing = math.max(0, tonumber(Config.CrystalIceStock.InitialSlotSpacing) or 0.12)
    task.wait((math.abs(tonumber(LocalPlayer.UserId) or 0) % slots) * spacing)

    local quantityModule = getCrystalIceQuantityModule()
    local purchaseRemote = getCrystalIcePurchaseRemote()
    if not quantityModule then Logger.Warn("⚠️ [Crystal Ice] InventoryQuantitiesLocalModule unavailable."); return end
    if not purchaseRemote then Logger.Warn("⚠️ [Crystal Ice] Asset.Purchase RemoteFunction unavailable."); return end

    -- Do not guess that an empty quantity table means zero owned. Waiting for
    -- a populated inventory avoids accidentally buying a 16th copy on startup.
    local count = waitCrystalIceInventoryReady(quantityModule)
    if count == nil then
        Logger.Warn("⚠️ [Crystal Ice] Inventory never became ready; auto-stock skipped to protect the 15-item cap.")
        return
    end

    local target = math.max(0, tonumber(Config.CrystalIceStock.Target) or 15)
    Logger.Debug("💎 [Crystal Ice] Owned " .. tostring(count) .. " / target " .. tostring(target))
    if count >= target then return end

    while count < target do
        local before = count
        local ok, result = pcall(function()
            return purchaseRemote:InvokeServer(
                Config.CrystalIceStock.Item,
                Config.CrystalIceStock.Category,
                Config.CrystalIceStock.Currency,
                nil
            )
        end)

        -- Stop on an ambiguous/error result instead of retrying blindly. This
        -- prioritizes never overshooting the requested cap.
        if not ok then
            Logger.Warn("⚠️ [Crystal Ice] Purchase invoke failed; stopping: " .. tostring(result))
            return
        end

        local updated = waitCrystalIceIncrease(quantityModule, before)
        if not updated then
            Logger.Warn("⚠️ [Crystal Ice] Purchase was not reflected in inventory; stopping to avoid duplicate buys.")
            return
        end

        count = updated
        Logger.Debug("💎 [Crystal Ice] " .. tostring(count) .. " / " .. tostring(target))
        if count >= target then break end
        task.wait(Config.CrystalIceStock.PurchaseDelay)
    end

    Logger.Debug("✅ [Crystal Ice] Auto-stock complete at " .. tostring(count) .. ".")
end

Runtime.SpawnFarming(stockCrystalIceToTarget)
end
function Utils.deepWait(parent, timeout, ...)
    local current = parent
    local waitTime = tonumber(timeout)
    for _, name in ipairs({...}) do
        if not current then
            return nil
        end
        -- Roblox WaitForChild requires a timeout > 0 when a timeout
        -- argument is supplied. Several fast UI lookups intentionally call
        -- deepWait(..., 0, ...), so use FindFirstChild for those instead.
        if waitTime and waitTime > 0 then
            current = current:WaitForChild(name, waitTime)
        else
            current = current:FindFirstChild(name)
        end
    end
    return current
end
function Utils.fireClick(button)
    if not button or type(getconnections) ~= "function" then return false end
    local signal = nil
    pcall(function() signal = button.MouseButton1Click or button.Activated end)
    if not signal then return false end
    return pcall(function() for _, conn in ipairs(getconnections(signal)) do conn:Fire() end end)
end
function Utils.hideUI(guiObject)
    if not guiObject then return end
    pcall(function()
        if guiObject:IsA("GuiObject") then guiObject.Visible = false
        elseif guiObject:IsA("LayerCollector") then guiObject.Enabled = false end
    end)
end
function Utils.destroyUI(guiObject)
    if not guiObject then
        return false
    end
    return pcall(function()
        guiObject:Destroy()
    end)
end
function Utils.ensureTicked(checkbox)
    if not checkbox or not checkbox:IsA("TextButton") then return end
    if checkbox.Text == "" or checkbox.TextTransparency >= 0.5 then
        Utils.fireClick(checkbox)
        Logger.Log("[Settings] Box was empty. Ticking ON: " .. tostring(checkbox.Parent and checkbox.Parent.Name or checkbox.Name))
    end
end
-- Humanized Mouse Engine
function Utils.randomGaussian(mean, stdDev) local u1 = math.max(1e-7, math.random()); local u2 = math.random(); local z0 = math.sqrt(-2.0 * math.log(u1)) * math.cos(2.0 * math.pi * u2); return mean + z0 * (stdDev or (mean * 0.2)) end
function Utils.humanWait(meanSec, stdDevSec) local delay = math.max(0.015, Utils.randomGaussian(meanSec, stdDevSec)); task.wait(delay) end
function Utils.moveMouseSmooth(targetX, targetY)
    local startPos = UserInputService:GetMouseLocation()
    local startX, startY = startPos.X, startPos.Y
    local distance = math.sqrt((targetX - startX)^2 + (targetY - startY)^2)
    if distance < 2 then
        VirtualInputManager:SendMouseMoveEvent(targetX, targetY, game)
        return
    end
    local steps = math.clamp(math.floor(distance / 10), 6, 22)
    local ctrlX = (startX + targetX) / 2 + math.random(-15, 15)
    local ctrlY = (startY + targetY) / 2 + math.random(-15, 15)
    for i = 1, steps do
        local t = i / steps
        local easedT = 1 - math.pow(1 - t, 2)
        local currX = (1 - easedT)^2 * startX + 2 * (1 - easedT) * easedT * ctrlX + easedT^2 * targetX
        local currY = (1 - easedT)^2 * startY + 2 * (1 - easedT) * easedT * ctrlY + easedT^2 * targetY
        VirtualInputManager:SendMouseMoveEvent(currX, currY, game)
        task.wait(0.006 + math.random() * 0.004)
    end
    VirtualInputManager:SendMouseMoveEvent(targetX, targetY, game)
end
function Utils.humanClickAt(x, y) Utils.moveMouseSmooth(x, y); Utils.humanWait(0.04, 0.01); VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1); Utils.humanWait(0.05, 0.015); VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) end
function Utils.clickGuiObject(guiObject)
    if not guiObject then return false end
    return pcall(function()
        local absPos, absSize = guiObject.AbsolutePosition, guiObject.AbsoluteSize
        local s, inset = pcall(function() return GuiService:GetGuiInset() end)
        local insetY = s and inset.Y or 0
        local offsetX = Utils.randomGaussian(0, 3)
        local offsetY = Utils.randomGaussian(0, 3)
        local x = absPos.X + (absSize.X / 2) + offsetX
        local y = absPos.Y + (absSize.Y / 2) + insetY + offsetY
        Utils.humanClickAt(x, y)
    end)
end

-- ========================================================================
-- 🤖 API HASH CAPTCHA SOLVER
-- ========================================================================
local CAPTCHA_CONFIG = { POLL_INTERVAL = 0.2, RETRY_DELAY = 1.0, CLICK_COOLDOWN = 0.8, }
local Captcha = { Solving = false, Cache = {}, LastClick = 0 }
local BUTTON_HASHES = { ["40d02d582d76f54881f5f000c9a3712d"] = "1", ["3da8772a1380df0ea9d6e29e584d0dfa"] = "2", ["2ca84bc6e12650e6a29b371030041c71"] = "3", ["5abb9a3e809ddf2abec6bad6c30b9357"] = "4", ["f2183de3439a29ca186a1085a254ee36"] = "5", ["469569cf140da51f1b78fc640eaf6682"] = "6", ["ce4d4f4d3bc8cba41ae0ba9955d052c2"] = "7", ["4dcc9cb4f28e200508ace4b493e8b5b7"] = "8", ["151fa826f05ded1c9903149d0c451a1c"] = "9", ["fda452a0b122c2b4230fc74e5135c3fc"] = "10", ["8b7bec3549554a512cdc2a993ce8f441"] = "11", ["988d2aba9e47d6cafced32dbac0256ab"] = "12", ["6a3723b695d9e6900f8fcc9106b64008"] = "13", ["af300da49b235a2ea90d62f17fcfe8c7"] = "14", ["fd6700a486a6ced004db4d1d5eb8e098"] = "15", }
local function checkFailedToLoad()
    local topCard = PlayerGui:FindFirstChild("CardCaptchaGame")
    if not topCard then return false end
    for _, v in pairs(topCard:GetDescendants()) do
        if v:IsA("TextLabel") and string.find(string.lower(v.Text), "failed to load") then return true end
    end
    return false
end
local function captchaVisible() local captchaGame = Utils.deepWait(PlayerGui, 0, "CardCaptchaGame", "CaptchaGame"); return captchaGame and captchaGame.Visible or false end
local function getTargetId()
    local topCard = PlayerGui:FindFirstChild("CardCaptchaGame")
    if not topCard or (topCard.Enabled == false) then return nil end
    local card = Utils.deepWait(topCard, 0, "CaptchaGame", "Top", "Card")
    if not card then return nil end
    return string.match(card.Image, "id=(%d+)")
end
local function getButtonFromAPI(assetId)
    if not makeHttpRequest then
        warn("[Captcha API] HTTP Request function not available on this executor.")
        return nil
    end
    local apiUrl = "https://thumbnails.roproxy.com/v1/assets?assetIds=" .. assetId .. "&returnPolicy=PlaceHolder&size=420x420&format=Webp"
    local success, response
    for i = 1, 2 do
        success, response = pcall(function() return makeHttpRequest({ Url = apiUrl, Method = "GET" }) end)
        if success and response and response.StatusCode == 200 then break end
        task.wait(0.5)
    end
    if not (success and response and response.StatusCode == 200) then
        warn("[Captcha API] Thumbnail request failed for Asset ID:", assetId)
        return nil
    end
    local dataSuccess, decodedData = pcall(function() return HttpService:JSONDecode(response.Body) end)
    if dataSuccess and decodedData and decodedData.data and #decodedData.data > 0 then
        local imageUrl = decodedData.data[1].imageUrl or ""
        for savedHash, buttonNum in pairs(BUTTON_HASHES) do
            if string.find(imageUrl, savedHash) then
                return buttonNum
            end
        end
    end
    warn("[Captcha API] No matching hash found in local database for Asset ID:", assetId)
    return nil
end
local function getCachedButton(assetId)
    if Captcha.Cache[assetId] then return Captcha.Cache[assetId] end
    local btn = getButtonFromAPI(assetId)
    if btn then Captcha.Cache[assetId] = btn end
    return btn
end
local function clickCaptchaButton(buttonNumber)
    local buttons = Utils.deepWait(PlayerGui, 0, "CardCaptchaGame", "CaptchaGame", "Bottom", "Buttons")
    if not buttons then return false end
    local btn = buttons:FindFirstChild(tostring(buttonNumber))
    if not btn then
        warn("[Captcha Click] Target button element not found in UI:", buttonNumber)
        return false
    end
    return Utils.clickGuiObject(btn)
end
local function startSolveRoutine()
    if Captcha.Solving then return end
    Captcha.Solving = true
    _G.Campus4Runtime.CaptchaActive = true
    Logger.Debug("[Captcha] UI detected! Solver routine started.")
    Runtime.SpawnFarming(function()
        while captchaVisible() do
            if checkFailedToLoad() then
                warn("[Captcha] Detected 'Failed to Load' state. Kicking player...")
                LocalPlayer:Kick("Failed to load captcha.")
                break
            end
            local asset = getTargetId()
            if not asset then
                Utils.humanWait(CAPTCHA_CONFIG.POLL_INTERVAL, 0.05)
                continue
            end
            local now = tick()
            if now - Captcha.LastClick < CAPTCHA_CONFIG.CLICK_COOLDOWN then
                Utils.humanWait(CAPTCHA_CONFIG.POLL_INTERVAL, 0.05)
                continue
            end
            local button = getCachedButton(asset)
            if not button then
                local randomBtn = tostring(math.random(1, 15))
                warn("[Captcha] Image hash missing. Attempting refresh click (" .. randomBtn .. ")...")
                button = randomBtn
            end
            Logger.Debug(string.format("[Captcha] Solving Asset ID: %s -> Button: %s", tostring(asset), tostring(button)))
            clickCaptchaButton(button)
            Captcha.LastClick = tick()
            Utils.humanWait(CAPTCHA_CONFIG.RETRY_DELAY, 0.2)
        end
        Captcha.Solving = false
        _G.Campus4Runtime.CaptchaActive = false
        Logger.Debug("[Captcha] Solved or hidden. Shared solver state reset.")
    end)
end
Runtime.SpawnFarming(function()
    local cardCaptchaUI = PlayerGui:WaitForChild("CardCaptchaGame", 10)
    if cardCaptchaUI then
        local captchaGameFrame = cardCaptchaUI:WaitForChild("CaptchaGame", 10)
        if captchaGameFrame then
            Runtime.Connect(captchaGameFrame:GetPropertyChangedSignal("Visible"), function()
                task.defer(function()
                    if captchaGameFrame.Visible then
                        Utils.humanWait(0.2, 0.05)
                        startSolveRoutine()
                    end
                end)
            end)
        end
    end
    if captchaVisible() then startSolveRoutine() end
end)

-- ========================================================================
-- 🏷️ AUTO RP NAME + RH PROFILE PICTURE + 👗 AUTO OUTFIT (DYNAMIC DRESS UP)
-- ========================================================================
-- Startup-only behavior:
--   • Skip if a custom RP name already exists (unless SkipPFPWhenRPNameExists = false).
--   • Otherwise set a randomized RP name via HUD.Frame.Top.RPName with
--     ♡, !, and ~ variations and apply a random RH profile picture via
--     ReplicatedStorage.UpdateProfilePicture.
do
local AUTO_RP_NAMES = {
    "Hannah","Maya","Claire","Sophie","Tessa","Naomi","Grace","Zoe",
    "Audrey","Lydia","Nora","Ruby","Stella","Clara","Elena","Camille",
    "Gemma","Sienna","Margot","Talia","Sadie","Paige","Cora","Mila",
    "Isla","Amara","Laila","Rory","Quinn","Reese","Eden","Wren",
    "Lola","Josie","Hattie","Penny","Gigi","Brie","Bea","Elle",
    "Kelsey","Amber","Morgan","Sydney","Brooke","Jenna","Haley","Megan",
    "Celine","Colette","Daphne","Estelle","Fiora","Giselle","Helena","Irene",
    "Juliet","Karina","Leona","Mabel","Nadia","Olive","Phoebe","Raquel",
    "Selena","Thea","Valerie","Wendy","Ximena","Yara","Zara","Alina",
    "Bianca","Carmen","Delilah","Esme","Fiona","Gianna","Harper","Ines",
    "Jade","Kyla","Lainey","Mae","Nina","Opal","Poppy","Rhea",
    "Skylar","Tori","Una","Vera","Willa","Zelda","Avery","Brielle",
    "Callie","Dalia","Ember","Flora","Greta","Heidi","Iris","Juno",
    "Keira","Lana","Maren","Nola","Orla","Piper","Rowan","Sage",
    "Tatum","Vivi","Winter","Yvette","Zuri","Anika","Camila","Dina"
}

local AUTO_RP_PFPS = {
    "rbxassetid://115029257457567",
    "rbxassetid://86188928793281",
    "rbxassetid://111250835392849",
    "rbxassetid://18405562420",
    "rbxassetid://7941712637",
    "rbxassetid://8578542461"
}

local AUTO_RP_RNG = Random.new(
    math.floor(os.clock() * 100000) + (tonumber(LocalPlayer.UserId) or 0)
)

local function pickAutoRPName()
    local base = AUTO_RP_NAMES[AUTO_RP_RNG:NextInteger(1, #AUTO_RP_NAMES)]
    base = string.upper(string.sub(base, 1, 1)) .. string.lower(string.sub(base, 2))

    local styled = (AUTO_RP_RNG:NextInteger(1, 100) <= 45) and string.lower(base) or base
    local chance = math.clamp(tonumber(Config.AutoRPName.DecorationChance) or 0.75, 0, 1)

    if AUTO_RP_RNG:NextNumber() > chance then
        return styled
    end

    local styleRoll = AUTO_RP_RNG:NextInteger(1, 100)
    if styleRoll <= 72 then
        local suffixes = { " ♡", "♡", "!", "~" }
        local pick = suffixes[AUTO_RP_RNG:NextInteger(1, #suffixes)]
        return styled .. pick
    else
        local prefixes = { "♡ ", "~" }
        local pick = prefixes[AUTO_RP_RNG:NextInteger(1, #prefixes)]
        return pick .. styled
    end
end

local function autoRPNameWait(duration)
    local remaining = math.max(0, tonumber(duration) or 0)

    while remaining > 0 do
        while _G.Campus4Runtime.CaptchaActive or captchaVisible() do
            task.wait(Config.AutoRPName.PollRate)
        end

        local slice = math.min(remaining, 0.10)
        task.wait(slice)
        remaining -= slice
    end
end

local function applyAutoProfilePicture()
    if not Config.AutoRPName.ProfilePictureEnabled then return end
    if #AUTO_RP_PFPS == 0 then return end

    autoRPNameWait(Config.AutoRPName.ProfilePictureDelay or 1.0)

    while _G.Campus4Runtime.CaptchaActive or captchaVisible() do
        task.wait(Config.AutoRPName.PollRate)
    end

    local pfpRemote = ReplicatedStorage:FindFirstChild("UpdateProfilePicture")
        or ReplicatedStorage:WaitForChild("UpdateProfilePicture", Config.AutoRPName.UiTimeout)

    if pfpRemote and pfpRemote:IsA("RemoteEvent") then
        local pfp = AUTO_RP_PFPS[AUTO_RP_RNG:NextInteger(1, #AUTO_RP_PFPS)]
        pcall(function()
            pfpRemote:FireServer(pfp)
        end)
        Logger.Debug("🖼️ [AutoRPName] Profile picture -> " .. tostring(pfp))
    else
        Logger.Warn("⚠️ [AutoRPName] UpdateProfilePicture RemoteEvent was not found.")
    end
end

local IGNORED_DRESSUP_NAMES = {
    template = true,
    placeholder = true,
    spacer = true,
    divider = true,
    loading = true
}

local AUTO_OUTFIT_RNG = Random.new(
    math.floor(os.clock() * 100000) + (tonumber(LocalPlayer.UserId) or 0) + 1337
)

local AUTO_OUTFIT_CLOSING_DONE = false

local function autoOutfitWait(duration)
    local remaining = math.max(0, tonumber(duration) or 0)

    while remaining > 0 do
        while _G.Campus4Runtime.CaptchaActive or captchaVisible() do
            task.wait(Config.AutoOutfit.PollRate)
        end

        local slice = math.min(remaining, 0.10)
        task.wait(slice)
        remaining -= slice
    end
end

local function autoOutfitGuiInset()
    local ok, inset = pcall(function()
        return GuiService:GetGuiInset()
    end)
    return ok and inset or Vector2.new(0, 0)
end

local function autoOutfitTarget(element)
    if not element then return nil end
    if element:IsA("GuiButton") then return element end
    return element:FindFirstChildWhichIsA("GuiButton", true) or element
end

local function autoOutfitVimClick(element)
    local target = autoOutfitTarget(element)

    if not target
        or not target:IsA("GuiObject")
        or target.AbsoluteSize.X <= 0
        or target.AbsoluteSize.Y <= 0
    then
        return false
    end

    return pcall(function()
        local position = target.AbsolutePosition
        local size = target.AbsoluteSize
        local inset = autoOutfitGuiInset()
        local x = position.X + size.X / 2
        local y = position.Y + size.Y / 2 + inset.Y

        VirtualInputManager:SendMouseMoveEvent(x, y, game)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
end

local function autoOutfitHybridClick(element)
    local target = autoOutfitTarget(element)
    if not target then return false end

    local fired = false

    if type(firesignal) == "function" then
        local signals = {"MouseButton1Click","Activated","MouseButton1Down","MouseButton1Up"}

        for _, signalName in ipairs(signals) do
            local ok = pcall(function()
                local signal = target[signalName]
                if signal then firesignal(signal) end
            end)

            fired = fired or ok
        end
    end

    if type(getconnections) == "function" then
        local events = {"MouseButton1Click","Activated","MouseButton1Down","InputBegan"}

        for _, eventName in ipairs(events) do
            pcall(function()
                local signal = target[eventName]
                if not signal then return end

                for _, connection in ipairs(getconnections(signal)) do
                    if eventName == "InputBegan" then
                        connection:Fire({
                            UserInputType = Enum.UserInputType.MouseButton1,
                            UserInputState = Enum.UserInputState.Begin
                        })
                        connection:Fire({
                            UserInputType = Enum.UserInputType.Touch,
                            UserInputState = Enum.UserInputState.Begin
                        })
                    else
                        connection:Fire()
                    end
                    fired = true
                end
            end)
        end
    end

    local vimOk = autoOutfitVimClick(target)
    return fired or vimOk
end

local function autoOutfitPath(parent, ...)
    return Utils.deepWait(parent, Config.AutoOutfit.UiTimeout, ...)
end

local function getAutoOutfitDoneRefs()
    local characterCreation = PlayerGui:FindFirstChild("CharacterCreation")
    local main = characterCreation and characterCreation:FindFirstChild("Main")
    local firstSelection = main and main:FindFirstChild("FirstSelection")
    local doneButton = firstSelection and firstSelection:FindFirstChild("Done")
    return characterCreation, main, doneButton
end

local function autoOutfitApplyDoneMoveOut()
    local characterCreation, main = getAutoOutfitDoneRefs()
    if not characterCreation then return false end
    if characterCreation.Enabled == false then return true end

    local colorsGui = PlayerGui:FindFirstChild("ColorsGui")
    local colorOptions = colorsGui and colorsGui:FindFirstChild("ColorOptions")
    local moduleScript = colorOptions and colorOptions:FindFirstChild("ColorOptionsModule")

    if moduleScript and moduleScript:IsA("ModuleScript") then
        pcall(function()
            local colorModule = require(moduleScript)
            if colorModule and type(colorModule.ApplyColorsForCantRemove) == "function" then
                colorModule:ApplyColorsForCantRemove()
            end
        end)
    end

    if main then
        local magic = main:FindFirstChild("Magic")
        if magic and magic:IsA("Sound") then
            pcall(function()
                magic:Play()
            end)
        end
    end

    characterCreation.Enabled = false

    local hud = PlayerGui:FindFirstChild("HUD")
    local cameraEvent = hud and hud:FindFirstChild("CharacterCustomizationCamera")

    if cameraEvent then
        pcall(function()
            if cameraEvent:IsA("BindableEvent") then
                cameraEvent:Fire(false)
            elseif cameraEvent:IsA("RemoteEvent") then
                cameraEvent:FireServer(false)
            end
        end)
    end

    local network = ReplicatedStorage:FindFirstChild("Network")
    local functions = network and network:FindFirstChild("Functions")
    local gui = functions and functions:FindFirstChild("Gui")
    local rpName = gui and gui:FindFirstChild("RPName")
    local recolor = rpName and rpName:FindFirstChild("Recolor")
    local refreshMatching = recolor and recolor:FindFirstChild("RefreshMatching")

    if refreshMatching and refreshMatching:IsA("RemoteEvent") then
        pcall(function()
            refreshMatching:FireServer()
        end)
    end

    return characterCreation.Enabled == false
end

local function autoOutfitCloseDone()
    if AUTO_OUTFIT_CLOSING_DONE then return false end

    local characterCreation, _, doneButton = getAutoOutfitDoneRefs()
    if not characterCreation then return false end
    if characterCreation.Enabled == false then return true end

    AUTO_OUTFIT_CLOSING_DONE = true

    local closed = autoOutfitApplyDoneMoveOut()

    if not closed and doneButton then
        if type(firesignal) == "function" then
            pcall(function()
                firesignal(doneButton.MouseButton1Down)
            end)
            task.wait(0.05)
        end

        if characterCreation.Enabled then
            autoOutfitVimClick(doneButton)
        end
    end

    local started = os.clock()
    while characterCreation.Parent
        and characterCreation.Enabled
        and os.clock() - started < Config.AutoOutfit.DoneCloseTimeout
    do
        task.wait(0.05)
    end

    closed = characterCreation.Enabled == false
    AUTO_OUTFIT_CLOSING_DONE = false
    return closed
end

local function resolveDressUpButton(child, preferredButtonName)
    if preferredButtonName then
        local explicit = child:FindFirstChild(preferredButtonName)
        if explicit and explicit:IsA("GuiButton") and explicit.Visible then
            return explicit
        end
    end

    if child:IsA("GuiButton") then
        return child
    end

    local named = child:FindFirstChild("Button")
    if named and named:IsA("GuiButton") and named.Visible then
        return named
    end

    local bestButton, bestArea = nil, -1
    for _, desc in ipairs(child:GetDescendants()) do
        if desc:IsA("GuiButton") and desc.Visible then
            local lower = string.lower(desc.Name)
            if not string.find(lower, "fav", 1, true)
                and not string.find(lower, "heart", 1, true)
            then
                local area = desc.AbsoluteSize.X * desc.AbsoluteSize.Y
                if area > bestArea then
                    bestButton = desc
                    bestArea = area
                end
            end
        end
    end

    return bestButton
end

local function getDynamicDressUpEntries(container, preferredButtonName)
    local entries = {}
    if not container then return entries end

    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject")
            and child.Visible
            and not IGNORED_DRESSUP_NAMES[string.lower(child.Name)]
        then
            local button = resolveDressUpButton(child, preferredButtonName)
            if button and button.Visible
                and button.AbsoluteSize.X > 0
                and button.AbsoluteSize.Y > 0
            then
                table.insert(entries, {
                    Name = child.Name,
                    Entry = child,
                    Button = button
                })
            end
        end
    end

    return entries
end

local function pickDynamicDressUpEntry(container, preferredButtonName)
    if not container then return nil end

    local started = os.clock()
    local entries = getDynamicDressUpEntries(container, preferredButtonName)

    while #entries == 0 and os.clock() - started < Config.AutoOutfit.UiTimeout do
        autoOutfitWait(Config.AutoOutfit.PollRate)
        entries = getDynamicDressUpEntries(container, preferredButtonName)
    end

    if #entries == 0 then return nil end

    autoOutfitWait(0.15)
    entries = getDynamicDressUpEntries(container, preferredButtonName)
    if #entries == 0 then return nil end

    return entries[AUTO_OUTFIT_RNG:NextInteger(1, #entries)]
end

local function scrollDressUpEntryIntoView(container, entry)
    if not container or not entry then return end

    local scroller = container:IsA("ScrollingFrame")
        and container
        or container:FindFirstAncestorWhichIsA("ScrollingFrame")

    if not scroller then return end

    pcall(function()
        local relY = entry.AbsolutePosition.Y
            - scroller.AbsolutePosition.Y
            + scroller.CanvasPosition.Y
        scroller.CanvasPosition = Vector2.new(
            scroller.CanvasPosition.X,
            math.max(0, relY - 20)
        )
    end)

    autoOutfitWait(0.08)
end

local function equipDynamicDressUpItem(label, container, preferredButtonName)
    local picked = pickDynamicDressUpEntry(container, preferredButtonName)
    if not picked then
        Logger.Debug("⚠️ [AutoOutfit] No clickable entries found for " .. tostring(label))
        return false
    end

    scrollDressUpEntryIntoView(container, picked.Entry)
    autoOutfitHybridClick(picked.Button)
    Logger.Debug("👗 [AutoOutfit] " .. tostring(label) .. " -> " .. tostring(picked.Name))
    return true
end

local function runAutoOutfitDressUp()
    if not Config.AutoOutfit.Enabled then return end

    while _G.Campus4Runtime.CaptchaActive or captchaVisible() do
        task.wait(Config.AutoOutfit.PollRate)
    end

    local dressUpButton = autoOutfitPath(PlayerGui, "HUD", "Frame", "DressUp", "Button")
    local mainUI = autoOutfitPath(PlayerGui, "CharacterCreation", "Main")

    if not dressUpButton or not mainUI then
        Logger.Warn("⚠️ [AutoOutfit] Dress Up / CharacterCreation UI was not ready.")
        return
    end

    _G.Campus4Runtime.AutoOutfitDressing = true
    local ok, err = pcall(function()
        Logger.Debug("👗 [AutoOutfit] Opening Dress Up menu.")

        autoOutfitVimClick(dressUpButton)
        autoOutfitWait(1.5)

        if not mainUI.Visible then
            pcall(function()
                mainUI.Visible = true
                local first = mainUI:FindFirstChild("FirstSelection")
                if first then first.Visible = true end
            end)
            autoOutfitWait(1.0)
        end

        local firstSelection = mainUI:FindFirstChild("FirstSelection")
        local secondSelection = mainUI:FindFirstChild("SecondSelection")
        local thirdSelection = mainUI:FindFirstChild("ThirdSelection")
        local centralFrame = mainUI:FindFirstChild("CentralFrame")

        if not firstSelection or not secondSelection or not thirdSelection or not centralFrame then
            Logger.Warn("⚠️ [AutoOutfit] CharacterCreation menu structure changed.")
            return
        end

        local maxRetries = math.max(1, tonumber(Config.AutoOutfit.CategoryRetries) or 3)

        local function runCategoryWithRetry(label, tabButton, getContainer, preferredBtn)
            for attempt = 1, maxRetries do
                if tabButton then
                    autoOutfitHybridClick(tabButton)
                end
                autoOutfitWait(Config.AutoOutfit.StepDelay)
                local container = getContainer()
                if equipDynamicDressUpItem(label, container, preferredBtn) then
                    return true
                end
                Logger.Debug("⚠️ [AutoOutfit] " .. tostring(label) .. " attempt " .. tostring(attempt) .. "/" .. tostring(maxRetries) .. " did not find entries; retrying...")
                autoOutfitWait(0.75)
            end
            return false
        end

        -- 1) OUTFIT (dynamic from ClothesFrame.ClothesPage)
        local outfitOk = runCategoryWithRetry(
            "Outfit",
            firstSelection:FindFirstChild("Outfit"),
            function()
                local clothesFrame = centralFrame:FindFirstChild("ClothesFrame")
                return clothesFrame and clothesFrame:FindFirstChild("ClothesPage")
            end
        )
        autoOutfitWait(Config.AutoOutfit.StepDelay)

        -- 2) FACE (dynamic from MakeupFrame.FullFaceFrame.MakeupPage)
        local faceOk = runCategoryWithRetry(
            "Face",
            firstSelection:FindFirstChild("Face"),
            function()
                local makeupFrame = centralFrame:FindFirstChild("MakeupFrame")
                local fullFaceFrame = makeupFrame and makeupFrame:FindFirstChild("FullFaceFrame")
                return fullFaceFrame and fullFaceFrame:FindFirstChild("MakeupPage")
            end
        )
        autoOutfitWait(Config.AutoOutfit.StepDelay)

        -- 3) BODY TYPE / ANIMATION / SKIN
        autoOutfitHybridClick(firstSelection:FindFirstChild("Body"))
        autoOutfitWait(Config.AutoOutfit.StepDelay)

        local bodySelection = secondSelection:FindFirstChild("Body")
        if bodySelection then
            autoOutfitHybridClick(bodySelection:FindFirstChild("BodyTypes"))
            autoOutfitWait(Config.AutoOutfit.StepDelay)

            local bodyTypesFrame = centralFrame:FindFirstChild("BodyTypesFrame")
            local bodyTypesPage = bodyTypesFrame and bodyTypesFrame:FindFirstChild("ClothesPage")
            local womanBody = bodyTypesPage and bodyTypesPage:FindFirstChild("Woman")

            if womanBody then
                autoOutfitHybridClick(womanBody)
            end

            autoOutfitWait(Config.AutoOutfit.StepDelay)

            autoOutfitHybridClick(bodySelection:FindFirstChild("Animations"))
            autoOutfitWait(Config.AutoOutfit.StepDelay)

            local animations = thirdSelection:FindFirstChild("Animations")
            local walkFrame = animations and animations:FindFirstChild("WalkFrame")
            local walks = walkFrame and walkFrame:FindFirstChild("Walks")
            local stylish = walks and walks:FindFirstChild("Stylish")
            local stylishButton = stylish and stylish:FindFirstChild("Button")

            if stylishButton then
                autoOutfitHybridClick(stylishButton)
            end

            autoOutfitWait(Config.AutoOutfit.StepDelay)

            autoOutfitHybridClick(bodySelection:FindFirstChild("Skintone"))
            autoOutfitWait(Config.AutoOutfit.StepDelay)

            local skinColors = thirdSelection:FindFirstChild("Skin Colors")
            local colors = skinColors and skinColors:FindFirstChild("Colors")
            local color5 = colors and colors:FindFirstChild("5")

            if color5 then
                autoOutfitHybridClick(color5)
            end

            autoOutfitWait(Config.AutoOutfit.StepDelay)
        end

        -- 4) HAIR (dynamic from HairFrame.Inner — verified with retries before closing Done)
        local hairOk = runCategoryWithRetry(
            "Hair",
            firstSelection:FindFirstChild("Hairstyle"),
            function()
                local hairFrame = centralFrame:FindFirstChild("HairFrame")
                return hairFrame and hairFrame:FindFirstChild("Inner")
            end,
            "Button"
        )
        autoOutfitWait(Config.AutoOutfit.StepDelay)

        -- 5) DONE (only close after Outfit, Face, Body, and Hair have all run)
        local attempts = 0
        local characterCreation = PlayerGui:FindFirstChild("CharacterCreation")

        while characterCreation
            and characterCreation.Enabled
            and attempts < Config.AutoOutfit.DoneAttempts
        do
            autoOutfitCloseDone()
            attempts += 1

            if characterCreation.Enabled then
                autoOutfitWait(0.25)
            end
        end

        if characterCreation and characterCreation.Enabled then
            Logger.Warn("⚠️ [AutoOutfit] Dress Up menu stayed enabled after Done retries.")
        else
            Logger.Debug(string.format(
                "✅ [AutoOutfit] Complete (outfit=%s, face=%s, hair=%s).",
                tostring(outfitOk), tostring(faceOk), tostring(hairOk)
            ))
        end
    end)

    _G.Campus4Runtime.AutoOutfitDressing = false
    if not ok then
        Logger.Warn("❌ [AutoOutfit] " .. tostring(err))
    end
end

local function runAutoRPName()
    if not Config.AutoRPName.Enabled
        and not Config.AutoRPName.ProfilePictureEnabled
        and not Config.AutoOutfit.Enabled
    then
        return
    end

    autoRPNameWait(Config.AutoRPName.StartDelay)

    while _G.Campus4Runtime.CaptchaActive or captchaVisible() do
        task.wait(Config.AutoRPName.PollRate)
    end

    local rpNameBox = Utils.deepWait(PlayerGui, Config.AutoRPName.UiTimeout, "HUD", "Frame", "Top", "RPName")
    if not rpNameBox then
        Logger.Warn("⚠️ [AutoRPName] HUD.Frame.Top.RPName was not found.")
        if Config.AutoRPName.ProfilePictureEnabled and not Config.AutoRPName.SkipPFPWhenRPNameExists then
            applyAutoProfilePicture()
        end
        if Config.AutoOutfit.Enabled and not Config.AutoOutfit.SkipWhenRPNameExists then
            runAutoOutfitDressUp()
        end
        return
    end

    local currentText = tostring(rpNameBox.Text or "")
    local username = tostring(LocalPlayer.Name or "")
    local displayName = tostring(LocalPlayer.DisplayName or "")
    local lowered = string.lower(currentText)

    local hasCustomRPName = currentText ~= ""
        and lowered ~= string.lower(username)
        and lowered ~= string.lower(displayName)

    if hasCustomRPName then
        Logger.Debug("🏷️ [AutoRPName] Existing custom RP name detected; RP name skipped.")
        if Config.AutoRPName.ProfilePictureEnabled and not Config.AutoRPName.SkipPFPWhenRPNameExists then
            applyAutoProfilePicture()
        end
        if Config.AutoOutfit.Enabled and not Config.AutoOutfit.SkipWhenRPNameExists then
            runAutoOutfitDressUp()
        end
        return
    end

    -- 1) RP NAME
    if Config.AutoRPName.Enabled then
        local randomName = pickAutoRPName()

        if rpNameBox:IsA("TextBox") then
            pcall(function()
                rpNameBox:CaptureFocus()
                task.wait(0.05)
                rpNameBox.Text = randomName
                task.wait(0.05)
                rpNameBox:ReleaseFocus(true)
            end)
        else
            pcall(function()
                rpNameBox.Text = randomName
            end)
        end

        Logger.Debug("🏷️ [AutoRPName] RP name -> " .. tostring(randomName))
    end

    -- 2) PROFILE PICTURE
    applyAutoProfilePicture()

    -- 3) AUTO OUTFIT (dynamic Dress Up only)
    runAutoOutfitDressUp()
end

local function notifySwarmDressUpDone()
    _G.Campus4Runtime.AutoOutfitDressing = false
    _G.Campus4Runtime.AutoOutfitDone = true

    local port = tonumber(_G.SwarmPort or Config.AutoOutfit.SwarmPort) or 18765
    local uname = tostring(LocalPlayer.Name or "")
    if uname == "" then return end

    Runtime.Spawn(function()
        local sentHttp = false
        if makeHttpRequest then
            local ok = pcall(function()
                local res = makeHttpRequest({
                    Url = "http://127.0.0.1:" .. tostring(port) .. "/diamonds",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode({
                        username = uname,
                        dressup_done = true
                    })
                })
                if res and (res.StatusCode == 200 or res.Success) then
                    sentHttp = true
                end
            end)
            if not ok then sentHttp = false end
        end

        -- Fallback tag read by shadow_swarm_batch.py if HTTP is blocked
        if not sentHttp then
            print("[SWARM_DRESSUP_DONE] " .. uname)
        end
    end)

    if _G.Campus4Runtime and type(_G.Campus4Runtime.WakeController) == "function" then
        pcall(_G.Campus4Runtime.WakeController)
    end
end

Runtime.Spawn(function()
    local ok, err = pcall(runAutoRPName)
    if not ok then
        Logger.Warn("❌ [AutoRPName] " .. tostring(err))
    end
    notifySwarmDressUpDone()
end)
end

-- ========================================================================
-- ⚙️ INITIAL SETTINGS & UI NUKE
-- ========================================================================
Runtime.SpawnFarming(function()
    local owner = _G.Campus4Runtime
    while _G.Campus4Runtime == owner and not Runtime.IsDressUpGateCleared() do
        task.wait(0.20)
    end
    if _G.Campus4Runtime ~= owner then return end

    local rh4Classes = PlayerGui:WaitForChild("RH4Classes", 5)
    if rh4Classes then
        local onBtn = Utils.deepWait(rh4Classes, 3, "AnnouncementFrame", "ScheduleVisual", "ClassJoinSettings", "On")
        Utils.fireClick(onBtn)
    end
    local ytStudio = PlayerGui:FindFirstChild("YoutubeStudioGui")
    if ytStudio then
        local scrollFrame = Utils.deepWait(ytStudio, 3, "Main", "ScrollPanel", "ScrollingFrame")
        if scrollFrame then
            Utils.ensureTicked(Utils.deepWait(scrollFrame, 2, "NoToolbar", "Checkbox"))
            Utils.ensureTicked(Utils.deepWait(scrollFrame, 2, "NoCoreGui", "Checkbox"))
        end
    end
end)
Runtime.SpawnFarming(function()
    local UI_HANDLERS = { ["WonRoll"] = function(gui) Utils.hideUI(gui) end, ["Reward"] = function(gui) Utils.hideUI(gui) end,
        -- RH4 report cards can appear at different day periods.
        -- Destroy the top-level report card UI immediately when it exists.
        ["ResultsMorning"] = function(gui)
            Utils.destroyUI(gui)
            Logger.Debug("🧹 [UI] Destroyed ResultsMorning report card.")
        end, ["ResultsAfternoon"] = function(gui)
            Utils.destroyUI(gui)
            Logger.Debug("🧹 [UI] Destroyed ResultsAfternoon report card.")
        end, ["ResultsEvening"] = function(gui)
            Utils.destroyUI(gui)
            Logger.Debug("🧹 [UI] Destroyed ResultsEvening report card.")
        end, ["ResultsNight"] = function(gui)
            Utils.destroyUI(gui)
            Logger.Debug("🧹 [UI] Destroyed ResultsNight report card.")
        end, ["DailyRewardsMain"] = function(gui)
            Runtime.SpawnFarming(function()
                local claimBtn = Utils.deepWait(gui, 5, "BottomButtonsFrame", "Claim")
                if claimBtn then Utils.fireClick(claimBtn); task.wait(1.5) end
                Utils.hideUI(gui)
            end)
        end }
    local function processUI(guiObject)
        local handler = UI_HANDLERS[guiObject.Name]
        if handler then handler(guiObject) end
    end
    for _, descendant in ipairs(PlayerGui:GetDescendants()) do processUI(descendant) end
    Runtime.Connect(PlayerGui.DescendantAdded, processUI)
end)
Runtime.Connect(LocalPlayer.Idled, function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button2Down(Vector2.new(0, 0))
        task.wait(0.1)
        VirtualUser:Button2Up(Vector2.new(0, 0))
        Logger.Log("[Anti-AFK] Prevented disconnection.")
    end)
end)

-- ========================================================================
-- EXACT CLASS UI
-- ========================================================================
local RH4Classes = PlayerGui:WaitForChild("RH4Classes")
local AnnouncementFrame = RH4Classes:WaitForChild("AnnouncementFrame")
local CurrentClass = AnnouncementFrame:WaitForChild("CurrentClass")
local MinigameFrame = AnnouncementFrame:WaitForChild("AnnouncementSlide") :WaitForChild("Container") :WaitForChild("BottomTab") :WaitForChild("MinigameFrame")
local ClassStartingLabel = MinigameFrame:WaitForChild("ClassStarting")
local PointsLabel = MinigameFrame:WaitForChild("Points")
local TimerLabel = MinigameFrame:WaitForChild("Timer")
local function normalizeClassName(text) text = tostring(text or ""); text = string.gsub(text, "^%s+", ""); text = string.gsub(text, "%s+$", ""); return string.lower(text) end
local function getCurrentClassName() return tostring(CurrentClass.Text) end
local function isCurrentClass(className) return normalizeClassName(getCurrentClassName()) == normalizeClassName(className) end
local function parseClock(text)
    local minutes, seconds = string.match(tostring(text), "(%d+):(%d+)")
    if not minutes or not seconds then return nil end
    return tonumber(minutes) * 60 + tonumber(seconds)
end
local function getClassTimeRemaining() return parseClock(TimerLabel.Text) end
local function isPreClassCountdown() local text = string.lower(tostring(ClassStartingLabel.Text)); local visible = false; pcall(function() visible = ClassStartingLabel.Visible end); return visible and string.find(text, "class in", 1, true) ~= nil end
local function isClassRoundActive() local remaining = getClassTimeRemaining(); return remaining ~= nil and remaining > 1 end
local function getCharacter()
    local character = LocalPlayer.Character
    if not character then return nil, nil, nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart or humanoid.Health <= 0 then return nil, nil, nil end
    return character, humanoid, rootPart
end

-- ========================================================================
-- ✅ SWIM LOCKER / DRESS UP CHECKMARK (DONE) AUTO-CLICKER
-- ========================================================================
-- Clicks only the green checkmark (CharacterCreation.Main.FirstSelection.Done)
-- when Campus 4 opens Dress Up during Swim Locker Room / dress-up periods.
-- Never equips or modifies outfits, hair, face, body, or profile picture.
do
local CheckmarkState = {
    Closing = false,
    LastAttemptAt = 0
}

local function matchesSwimLockerClass()
    if not Config.SwimLockerCheckmark.OnlyDuringSwimLocker then
        return true
    end

    local className = normalizeClassName(getCurrentClassName())
    for _, keyword in ipairs(Config.SwimLockerCheckmark.ClassKeywords) do
        if string.find(className, keyword, 1, true) ~= nil then
            return true
        end
    end
    return false
end

local function getDoneCheckmarkRefs()
    local characterCreation = PlayerGui:FindFirstChild("CharacterCreation")
    local main = characterCreation and characterCreation:FindFirstChild("Main")
    local firstSelection = main and main:FindFirstChild("FirstSelection")
    local doneButton = firstSelection and firstSelection:FindFirstChild("Done")
    return characterCreation, main, doneButton
end

local function waitUntilCharacterCreationClosed(characterCreation, timeout)
    local deadline = os.clock() + timeout
    while characterCreation.Parent and characterCreation.Enabled and os.clock() < deadline do
        task.wait(0.05)
    end
    return not characterCreation.Parent or characterCreation.Enabled == false
end

local function fireDoneCheckmarkSignals(doneButton)
    if not doneButton then return false end

    local target = doneButton:IsA("GuiButton")
        and doneButton
        or doneButton:FindFirstChildWhichIsA("GuiButton", true)
        or doneButton

    local fired = false
    local events = { "MouseButton1Down", "MouseButton1Click", "Activated" }

    if type(firesignal) == "function" then
        for _, eventName in ipairs(events) do
            local ok = pcall(function()
                local signal = target[eventName]
                if signal then firesignal(signal) end
            end)
            if ok then fired = true end
        end
    end

    if type(getconnections) == "function" then
        for _, eventName in ipairs(events) do
            pcall(function()
                local signal = target[eventName]
                if not signal then return end
                for _, conn in ipairs(getconnections(signal)) do
                    conn:Fire()
                    fired = true
                end
            end)
        end
    end

    return fired
end

local function fallbackCloseDressUpState(characterCreation, main)
    if not characterCreation or characterCreation.Enabled == false then return true end

    if main then
        local magic = main:FindFirstChild("Magic")
        if magic and magic:IsA("Sound") then
            pcall(function() magic:Play() end)
        end
    end

    pcall(function()
        characterCreation.Enabled = false
    end)

    local hud = PlayerGui:FindFirstChild("HUD")
    local cameraEvent = hud and hud:FindFirstChild("CharacterCustomizationCamera")
    if cameraEvent then
        pcall(function()
            if cameraEvent:IsA("BindableEvent") then
                cameraEvent:Fire(false)
            elseif cameraEvent:IsA("RemoteEvent") then
                cameraEvent:FireServer(false)
            end
        end)
    end

    local network = ReplicatedStorage:FindFirstChild("Network")
    local functions = network and network:FindFirstChild("Functions")
    local gui = functions and functions:FindFirstChild("Gui")
    local rpName = gui and gui:FindFirstChild("RPName")
    local recolor = rpName and rpName:FindFirstChild("Recolor")
    local refreshMatching = recolor and recolor:FindFirstChild("RefreshMatching")
    if refreshMatching and refreshMatching:IsA("RemoteEvent") then
        pcall(function() refreshMatching:FireServer() end)
    end

    return characterCreation.Enabled == false
end

local function clickDoneCheckmark()
    if not Config.SwimLockerCheckmark.Enabled then return false end
    if CheckmarkState.Closing then return false end
    if _G.Campus4Runtime.AutoOutfitDressing then return false end
    if not matchesSwimLockerClass() then return false end
    if _G.Campus4Runtime.CaptchaActive or captchaVisible() then return false end

    local characterCreation, main, doneButton = getDoneCheckmarkRefs()
    if not characterCreation or characterCreation.Enabled == false then
        return true
    end

    local now = os.clock()
    if now - CheckmarkState.LastAttemptAt < 0.75 then
        return false
    end
    CheckmarkState.LastAttemptAt = now
    CheckmarkState.Closing = true

    local closed = false
    local ok, err = pcall(function()
        -- Short humanized settle so Done.slide finishes binding after opening
        local minD = tonumber(Config.SwimLockerCheckmark.ClickDelayMin) or 0.45
        local maxD = tonumber(Config.SwimLockerCheckmark.ClickDelayMax) or 0.90
        local waitSec = minD + math.random() * math.max(0, maxD - minD)
        task.wait(waitSec)

        if _G.Campus4Runtime.AutoOutfitDressing or _G.Campus4Runtime.CaptchaActive or captchaVisible() then return end
        characterCreation, main, doneButton = getDoneCheckmarkRefs()
        if not characterCreation or characterCreation.Enabled == false then
            closed = true
            return
        end

        -- 1) Primary: trigger Done's real signal handlers (works behind overlay & at 180x180)
        if doneButton then
            fireDoneCheckmarkSignals(doneButton)
            if waitUntilCharacterCreationClosed(characterCreation, Config.SwimLockerCheckmark.SignalWait) then
                closed = true
                Logger.Debug("✅ [SwimLocker] Clicked Done checkmark via signal.")
                return
            end

            -- 2) Fallback: real GUI click on the green checkmark button
            local clickTarget = doneButton:IsA("GuiButton")
                and doneButton
                or doneButton:FindFirstChildWhichIsA("GuiButton", true)
                or doneButton
            if clickTarget and clickTarget:IsA("GuiObject")
                and clickTarget.AbsoluteSize.X > 0
                and clickTarget.AbsoluteSize.Y > 0
            then
                Utils.clickGuiObject(clickTarget)
                if waitUntilCharacterCreationClosed(characterCreation, Config.SwimLockerCheckmark.CloseTimeout) then
                    closed = true
                    Logger.Debug("✅ [SwimLocker] Clicked Done checkmark via VIM.")
                    return
                end
            end
        end

        -- 3) Final fallback: run Done.slide's camera + ScreenGui close sequence directly
        closed = fallbackCloseDressUpState(characterCreation, main)
        if closed then
            Logger.Debug("✅ [SwimLocker] Closed Dress Up via MoveOut fallback.")
        end
    end)

    CheckmarkState.Closing = false
    if not ok then
        Logger.Warn("⚠️ [SwimLocker] Checkmark click error: " .. tostring(err))
    end
    return closed
end

if Config.SwimLockerCheckmark.Enabled then
    Runtime.SpawnFarming(function()
        local characterCreation = PlayerGui:FindFirstChild("CharacterCreation")
            or PlayerGui:WaitForChild("CharacterCreation", Config.SwimLockerCheckmark.UiTimeout)

        if not characterCreation then
            Logger.Warn("⚠️ [SwimLocker] CharacterCreation GUI not found; checkmark watcher skipped.")
            return
        end

        local function queueCheckmarkClick()
            if characterCreation.Parent
                and characterCreation.Enabled
                and not _G.Campus4Runtime.AutoOutfitDressing
                and matchesSwimLockerClass()
                and not CheckmarkState.Closing
            then
                Runtime.Spawn(clickDoneCheckmark)
            end
        end

        Runtime.Connect(characterCreation:GetPropertyChangedSignal("Enabled"), queueCheckmarkClick)
        Runtime.Connect(CurrentClass:GetPropertyChangedSignal("Text"), queueCheckmarkClick)

        local main = characterCreation:FindFirstChild("Main")
        if main and main:IsA("GuiObject") then
            Runtime.Connect(main:GetPropertyChangedSignal("Visible"), queueCheckmarkClick)
        end

        -- Handle if Dress Up was already open when the script loaded
        queueCheckmarkClick()

        -- Low-frequency safety poll in case a property signal is missed
        while characterCreation.Parent do
            if characterCreation.Enabled
                and not _G.Campus4Runtime.AutoOutfitDressing
                and matchesSwimLockerClass()
            then
                clickDoneCheckmark()
            end
            task.wait(Config.SwimLockerCheckmark.PollRate)
        end
    end)
end
end -- scope: SwimLockerCheckmark

-- ========================================================================
-- 🎓 SHARED CLASS CONTROLLER
-- ========================================================================
-- V65 sleep model:
--   * module tables stay registered (tiny/static)
--   * ONLY ActiveModule receives a Run() thread
--   * Stop() invalidates SessionId so the active module exits immediately
--   * inactive modules have no polling Run() coroutine
--   * controller wakeups are event-driven, with a 1s safety fallback
local ClassController = {
    Modules = {},
    ModuleOrder = {},
    OverrideModules = {},
    ActiveName = nil,
    ActiveModule = nil,
    SessionId = 0
}

function ClassController:Register(module)
    local key = normalizeClassName(module.ClassName)
    module._ControllerKey = key
    self.Modules[key] = module
    table.insert(self.ModuleOrder, module.ClassName)

    if module.IsOverride then
        table.insert(self.OverrideModules, module)
    end
end

function ClassController:IsSessionActive(sessionId, module)
    if self.SessionId ~= sessionId
        or self.ActiveModule ~= module
        or self.ActiveName ~= module.ClassName
        or not module:IsEnabled()
    then
        return false
    end

    if module.IsOverride then
        if not module:CheckOverride() then return false end
    else
        if not isCurrentClass(module.ClassName) then return false end
        if module.UseSharedTimer ~= false and not isClassRoundActive() then
            return false
        end
    end

    if module.ShouldStayActive then
        local ok, result = pcall(function()
            return module:ShouldStayActive()
        end)
        if not ok or result == false then return false end
    end

    return true
end

function ClassController:Wait(sessionId, module, duration)
    local started = os.clock()
    local targetDuration = math.max(0, tonumber(duration) or 0)
    local maxSlice = math.max(
        0.015,
        tonumber(Config.Controller.WaitSlice) or 0.04
    )

    while true do
        -- 🛑 PAUSE AUTOMATION DURING CAPTCHA
        while _G.Campus4Runtime.CaptchaActive do
            local pauseStarted = os.clock()
            task.wait(0.10)
            started += os.clock() - pauseStarted
        end

        if not self:IsSessionActive(sessionId, module) then
            return false
        end

        local elapsed = os.clock() - started
        if elapsed >= targetDuration then
            return true
        end

        task.wait(
            math.min(
                maxSlice,
                math.max(0.001, targetDuration - elapsed)
            )
        )
    end
end

function ClassController:Stop(reason)
    local module = self.ActiveModule
    if not module then
        self.ActiveName = nil
        return
    end

    local previousName = module.ClassName

    -- Invalidate the Run loop BEFORE calling module cleanup.
    self.SessionId += 1
    self.ActiveName = nil
    self.ActiveModule = nil

    if module.Stop then
        pcall(function()
            module:Stop(reason)
        end)
    end

    Logger.Log(
        "🛑 [ClassController] "
        .. previousName
        .. " stopped | "
        .. tostring(reason)
    )
end

function ClassController:Start(module)
    if not Runtime.FarmingReady then return end
    if not Runtime.IsDressUpGateCleared() then return end
    if _G.Campus4Runtime.StaffGuardTriggered then return end
    if self.ActiveModule or not module or not module:IsEnabled() then
        return
    end

    if not module.IsOverride then
        if not isCurrentClass(module.ClassName) then return end
        if module.UseSharedTimer ~= false and not isClassRoundActive() then
            return
        end
    end

    if module.CanStart then
        local ok, canStart = pcall(function()
            return module:CanStart()
        end)
        if not ok or canStart == false then return end
    end

    self.SessionId += 1
    local mySession = self.SessionId

    -- Release any leftover post-homework seat weld before a new class starts.
    if module ~= self.PostHomeworkSpotSit then
        local _, startHum, startRoot = getCharacter()
        if startRoot then
            local oldWeld = startRoot:FindFirstChild("LunchQuestSeatWeld")
            if oldWeld then pcall(function() oldWeld:Destroy() end) end
        end
        if startHum and startHum.Sit and self.PostHomeworkSpotSit then
            pcall(function()
                startHum.Sit = false
                startHum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
    end

    self.ActiveName = module.ClassName
    self.ActiveModule = module

    Logger.Log("\n==============================================")
    Logger.Log(
        "▶️ STARTING "
        .. (module.IsOverride and "OVERRIDE" or "CLASS")
        .. ": "
        .. module.ClassName
    )
    Logger.Log("==============================================")

    Runtime.Spawn(function()
        local success, errorMessage = pcall(function()
            module:Run(mySession)
        end)

        if not success then
            Logger.Warn(
                "❌ ["
                .. module.ClassName
                .. "] "
                .. tostring(errorMessage)
            )
        end

        if ClassController.ActiveModule == module
            and ClassController.SessionId == mySession
        then
            ClassController:Stop(
                success and "round-finished" or "module-error"
            )
        end
    end)
end

function ClassController:Update()
    -- Observe day/night transitions even when another class has higher priority.
    if self.NightLocker then self.NightLocker:WindowEligible() end
    if not Runtime.FarmingReady then return end
    if not Runtime.IsDressUpGateCleared() then return end
    if _G.Campus4Runtime.StaffGuardTriggered then
        if self.ActiveModule then self:Stop("staff-guard") end
        return
    end
    if _G.Campus4Runtime.CaptchaActive then return end

    -- Overrides are cached as module references so Update() does not rebuild
    -- names or perform a Modules lookup for every override on every wakeup.
    for _, module in ipairs(self.OverrideModules) do
        if module:IsEnabled() and module:CheckOverride() then
            if self.ActiveModule ~= module then
                self:Stop("override-triggered")
                self:Start(module)
            end
            return
        end
    end

    local currentName = getCurrentClassName()

    if self.ActiveModule then
        local module = self.ActiveModule

        if not module:IsEnabled() then
            return self:Stop("global-disabled")
        end

        if module.IsOverride then
            if not module:CheckOverride() then
                return self:Stop("override-ended")
            end
            return
        end

        if not isCurrentClass(module.ClassName) then
            return self:Stop(
                "class-changed-to-" .. tostring(currentName)
            )
        end

        if module.UseSharedTimer ~= false
            and not isClassRoundActive()
        then
            return self:Stop("timer-ended")
        end

        if module.ShouldStayActive then
            local ok, active = pcall(function()
                return module:ShouldStayActive()
            end)

            if not ok or active == false then
                return self:Stop("module-lifecycle-ended")
            end
        end

        return
    end

    -- No active module = every class Run() coroutine is asleep.
    local module = self.Modules[normalizeClassName(currentName)]
    if not module or not module:IsEnabled() then return end

    if module.UseSharedTimer ~= false and not isClassRoundActive() then
        return
    end

    if module.CanStart then
        local ok, canStart = pcall(function()
            return module:CanStart()
        end)
        if not ok or canStart == false then return end
    end

    self:Start(module)
end

-- ========================================================================
-- 🍳 BREAKFAST FASHION SHOW MODULE
-- ========================================================================
-- Voting only; cafeteria ordering, payment, food and tray automation removed.
do
local Breakfast = {
    ClassName = "Breakfast Fashion Show",
    UseSharedTimer = false,
    IsOverride = true,
    State = {
        VotesCast = 0,
        VotedUserIds = {},
        VotingFinished = false
    }
}

local function breakfastClassMatches()
    local name = normalizeClassName(getCurrentClassName())
    return string.find(name, "breakfast", 1, true) ~= nil
end

local function getBreakfastVotingRemote()
    local remote = ReplicatedStorage:FindFirstChild("CostumeContestVotingRemote")
    return remote and remote:IsA("RemoteEvent") and remote or nil
end

local function getCostumeContestUI()
    local classes = PlayerGui:FindFirstChild("RH4Classes")
    return classes and classes:FindFirstChild("CostumeContest") or nil
end

local function waitForBreakfastVoting(sessionId)
    local started = os.clock()

    while os.clock() - started < Config.Breakfast.VoteReadyTimeout do
        if not ClassController:IsSessionActive(sessionId, Breakfast) then
            return false
        end

        if getBreakfastVotingRemote() then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

                    if character and humanoid and humanoid.Health > 0 then
                        return true
                    end
                end
            end
        end

        task.wait(Config.Breakfast.PollRate)
    end

    return getBreakfastVotingRemote() ~= nil
end

local function getBreakfastVoteCandidates()
    local candidates = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer
            and not Breakfast.State.VotedUserIds[player.UserId]
        then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")

            if character and humanoid and humanoid.Health > 0 then
                table.insert(candidates, player)
            end
        end
    end

    table.sort(candidates, function(a, b)
        return a.UserId < b.UserId
    end)

    return candidates
end

local function chooseBreakfastVoteTarget()
    local candidates = getBreakfastVoteCandidates()
    if #candidates == 0 then return nil end

    local userId = math.abs(tonumber(LocalPlayer.UserId) or 0)
    local index = (userId % #candidates) + 1
    return candidates[index]
end

local function waitBreakfastVoteSlot(sessionId)
    local maxSlots = math.max(1, tonumber(Config.Breakfast.MaxInitialSlots) or 12)
    local spacing = math.max(0, tonumber(Config.Breakfast.VoteInitialSlotSpacing) or 0.10)
    local slot = math.abs(tonumber(LocalPlayer.UserId) or 0) % maxSlots
    local delay = slot * spacing

    if delay <= 0 then return true end
    return ClassController:Wait(sessionId, Breakfast, delay)
end

local function castBreakfastVotes(sessionId)
    if Breakfast.State.VotingFinished then return true end

    if not waitForBreakfastVoting(sessionId) then
        Logger.Debug("🌹 [Breakfast] Costume Contest voting remote not ready yet.")
        return false
    end

    if Breakfast.State.VotesCast == 0 then
        if not waitBreakfastVoteSlot(sessionId) then return false end
    end

    local remote = getBreakfastVotingRemote()
    if not remote then return false end

    while Breakfast.State.VotesCast < Config.Breakfast.MaxVotes do
        if not ClassController:IsSessionActive(sessionId, Breakfast) then
            return false
        end

        local target = chooseBreakfastVoteTarget()

        if not target then
            return false
        end

        local ok, err = pcall(function()
            remote:FireServer(target)
        end)

        if ok then
            Breakfast.State.VotedUserIds[target.UserId] = true
            Breakfast.State.VotesCast += 1

            Logger.Debug(
                "🌹 [Breakfast] Vote "
                .. tostring(Breakfast.State.VotesCast)
                .. "/"
                .. tostring(Config.Breakfast.MaxVotes)
                .. " -> "
                .. target.Name
            )
        else
            Logger.Warn(
                "⚠️ [Breakfast] Vote failed for "
                .. tostring(target.Name)
                .. ": "
                .. tostring(err)
            )
        end

        if Breakfast.State.VotesCast < Config.Breakfast.MaxVotes then
            if not ClassController:Wait(
                sessionId,
                Breakfast,
                Config.Breakfast.VoteDelay
            ) then
                return false
            end
        end
    end

    Breakfast.State.VotingFinished = true
    return true
end

function Breakfast:IsEnabled()
    return Config.Breakfast.Enabled
end

function Breakfast:CheckOverride()
    return breakfastClassMatches()
end

function Breakfast:CanStart()
    return breakfastClassMatches()
end

local function runBreakfastVotingWorker(sessionId)
    if Config.Breakfast.VoteStartDelay > 0 then
        if not ClassController:Wait(
            sessionId,
            Breakfast,
            Config.Breakfast.VoteStartDelay
        ) then
            return
        end
    end

    while ClassController:IsSessionActive(sessionId, Breakfast)
        and not Breakfast.State.VotingFinished
    do
        castBreakfastVotes(sessionId)

        if Breakfast.State.VotingFinished then
            break
        end

        if not ClassController:Wait(
            sessionId,
            Breakfast,
            Config.Breakfast.VotingRetryDelay
        ) then
            break
        end
    end
end

function Breakfast:Run(sessionId)
    Logger.Debug("[Breakfast] Voting-only automation active.")
    self.State.VotesCast = 0
    table.clear(self.State.VotedUserIds)
    self.State.VotingFinished = false

    runBreakfastVotingWorker(sessionId)

    -- Stay active until class ends so Update does not restart completed votes.
    while ClassController:IsSessionActive(sessionId, self) do
        if not ClassController:Wait(sessionId, self, Config.Breakfast.PollRate) then
            break
        end
    end
end

function Breakfast:Stop()
    self.State.VotesCast = 0
    table.clear(self.State.VotedUserIds)
    self.State.VotingFinished = false

    local contest = getCostumeContestUI()
    if contest then
        pcall(function()
            contest.Visible = false
        end)
    end
end

ClassController:Register(Breakfast)
end -- scope: Breakfast


-- ========================================================================
-- 👙 SWIMWEAR FASHION SHOW VOTING MODULE
-- ========================================================================
-- Uses the exact same server-side voting action already confirmed for the
-- Breakfast Fashion Show:
--
--     ReplicatedStorage.CostumeContestVotingRemote:FireServer(targetPlayer)
--
-- The module only wakes while CurrentClass is Swimwear Fashion Show.
-- It casts up to three votes on distinct active players, then sleeps until
-- the class changes.
-- ========================================================================
do
local SwimwearFashionShow = {
    ClassName = "Swimwear Fashion Show",
    UseSharedTimer = false,
    IsOverride = true,

    State = {
        VotesCast = 0,
        VotedUserIds = {},
        VotingFinished = false
    }
}

local function swimwearClassMatches()
    local name = normalizeClassName(getCurrentClassName())

    return string.find(name, "swimwear", 1, true) ~= nil
        and string.find(name, "fashion", 1, true) ~= nil
end

local function getSwimwearVotingRemote()
    local remote =
        ReplicatedStorage:FindFirstChild("CostumeContestVotingRemote")

    return remote
        and remote:IsA("RemoteEvent")
        and remote
        or nil
end

local function waitForSwimwearVoting(sessionId)
    local started = os.clock()

    while os.clock() - started
        < Config.SwimwearFashionShow.VoteReadyTimeout
    do
        if not ClassController:IsSessionActive(
            sessionId,
            SwimwearFashionShow
        ) then
            return false
        end

        if getSwimwearVotingRemote() then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    local character = player.Character
                    local humanoid =
                        character
                        and character:FindFirstChildOfClass("Humanoid")

                    if character
                        and humanoid
                        and humanoid.Health > 0
                    then
                        return true
                    end
                end
            end
        end

        task.wait(Config.SwimwearFashionShow.PollRate)
    end

    return getSwimwearVotingRemote() ~= nil
end

local function getSwimwearVoteCandidates()
    local candidates = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer
            and not SwimwearFashionShow.State.VotedUserIds[player.UserId]
        then
            local character = player.Character
            local humanoid =
                character
                and character:FindFirstChildOfClass("Humanoid")

            if character
                and humanoid
                and humanoid.Health > 0
            then
                table.insert(candidates, player)
            end
        end
    end

    table.sort(candidates, function(a, b)
        return a.UserId < b.UserId
    end)

    return candidates
end

local function chooseSwimwearVoteTarget()
    local candidates = getSwimwearVoteCandidates()
    if #candidates == 0 then return nil end

    -- Deterministic distribution across many accounts: each local account
    -- starts from a different position in the same sorted player list.
    local userId =
        math.abs(tonumber(LocalPlayer.UserId) or 0)

    local index =
        (userId % #candidates) + 1

    return candidates[index]
end

local function waitSwimwearVoteSlot(sessionId)
    local maxSlots =
        math.max(
            1,
            tonumber(Config.Breakfast.MaxInitialSlots) or 12
        )

    local spacing =
        math.max(
            0,
            tonumber(
                Config.SwimwearFashionShow.VoteInitialSlotSpacing
            ) or 0.10
        )

    local slot =
        math.abs(tonumber(LocalPlayer.UserId) or 0)
        % maxSlots

    local delay = slot * spacing

    if delay <= 0 then
        return true
    end

    return ClassController:Wait(
        sessionId,
        SwimwearFashionShow,
        delay
    )
end

local function castSwimwearVotes(sessionId)
    if SwimwearFashionShow.State.VotingFinished then
        return true
    end

    if not waitForSwimwearVoting(sessionId) then
        Logger.Debug(
            "👙 [Swimwear] Costume Contest voting remote not ready yet."
        )
        return false
    end

    if SwimwearFashionShow.State.VotesCast == 0 then
        if not waitSwimwearVoteSlot(sessionId) then
            return false
        end
    end

    local remote = getSwimwearVotingRemote()
    if not remote then return false end

    while SwimwearFashionShow.State.VotesCast
        < Config.SwimwearFashionShow.MaxVotes
    do
        if not ClassController:IsSessionActive(
            sessionId,
            SwimwearFashionShow
        ) then
            return false
        end

        local target = chooseSwimwearVoteTarget()

        if not target then
            return false
        end

        local ok, err = pcall(function()
            remote:FireServer(target)
        end)

        if ok then
            SwimwearFashionShow.State.VotedUserIds[target.UserId] = true
            SwimwearFashionShow.State.VotesCast += 1

            Logger.Debug(
                "👙 [Swimwear] Vote "
                .. tostring(SwimwearFashionShow.State.VotesCast)
                .. "/"
                .. tostring(Config.SwimwearFashionShow.MaxVotes)
                .. " -> "
                .. tostring(target.Name)
            )
        else
            Logger.Warn(
                "⚠️ [Swimwear] Vote failed for "
                .. tostring(target.Name)
                .. ": "
                .. tostring(err)
            )
        end

        if SwimwearFashionShow.State.VotesCast
            < Config.SwimwearFashionShow.MaxVotes
        then
            if not ClassController:Wait(
                sessionId,
                SwimwearFashionShow,
                Config.SwimwearFashionShow.VoteDelay
            ) then
                return false
            end
        end
    end

    SwimwearFashionShow.State.VotingFinished = true
    return true
end

function SwimwearFashionShow:IsEnabled()
    return Config.SwimwearFashionShow.Enabled
end

function SwimwearFashionShow:CheckOverride()
    return swimwearClassMatches()
end

function SwimwearFashionShow:CanStart()
    return swimwearClassMatches()
end

function SwimwearFashionShow:Run(sessionId)
    self.State.VotesCast = 0
    table.clear(self.State.VotedUserIds)
    self.State.VotingFinished = false

    Logger.Debug(
        "👙 [Swimwear] Fashion Show voting active."
    )

    if Config.SwimwearFashionShow.VoteStartDelay > 0 then
        if not ClassController:Wait(
            sessionId,
            self,
            Config.SwimwearFashionShow.VoteStartDelay
        ) then
            return
        end
    end

    while ClassController:IsSessionActive(sessionId, self)
        and not self.State.VotingFinished
    do
        castSwimwearVotes(sessionId)

        if self.State.VotingFinished then
            break
        end

        if not ClassController:Wait(
            sessionId,
            self,
            Config.SwimwearFashionShow.VotingRetryDelay
        ) then
            break
        end
    end

    -- Keep the override alive for the remainder of the fashion-show class
    -- without doing any further voting work.
    while ClassController:IsSessionActive(sessionId, self) do
        if not ClassController:Wait(
            sessionId,
            self,
            0.50
        ) then
            break
        end
    end
end

function SwimwearFashionShow:Stop()
    self.State.VotesCast = 0
    table.clear(self.State.VotedUserIds)
    self.State.VotingFinished = false
end

ClassController:Register(SwimwearFashionShow)
end -- scope: SwimwearFashionShow


-- ========================================================================
-- 🔭 STAR GAZING / TELESCOPE MODULE
-- ========================================================================
-- TelescopeGameLocalScript behavior:
--   TelescopePrompter ProximityPrompt -> RequestStart -> TelescopeGameRemote("Start")
--   server "Start" -> Show() -> Telescope UI / camera
--   dynamic BrightStar, ShootingStar, RainbowStar and UFO buttons call
--   TelescopeGameRemote("Get", type) through their normal local handlers.
--
-- We therefore enter through the real telescope prompt, then press the
-- actual spawned GUI buttons instead of blindly spamming the Get remote.
-- ========================================================================
do
local StarGazing = {
    ClassName = "Star Gazing", UseSharedTimer = false, IsOverride = true,
    State = { LastPromptAttempt = 0, ClickedButtons = {}, LastClickAt = 0, SurfaceGui = nil }
}

local function starGazingClassMatches()
    local name = normalizeClassName(getCurrentClassName())
    return string.find(name, "star gaz", 1, true) ~= nil
        or string.find(name, "stargaz", 1, true) ~= nil
        or string.find(name, "telescope", 1, true) ~= nil
end

local function getTelescopeGameUI()
    local classes = PlayerGui:FindFirstChild("RH4Classes")
    return classes and classes:FindFirstChild("TelescopeGame") or nil
end

local function getTelescopeResultsUI()
    local classes = PlayerGui:FindFirstChild("RH4Classes")
    return classes and classes:FindFirstChild("TelescopeGameResults") or nil
end

local function isGuiVisible(gui)
    if not gui then return false end
    local ok, visible = pcall(function() return gui.Visible end)
    return ok and visible == true
end

local function getTelescopePrompt()
    local minigame = Workspace:FindFirstChild("TelescopeMinigame")
    local prompter = minigame and minigame:FindFirstChild("TelescopePrompter")
    if not prompter then return nil end

    for _, object in ipairs(prompter:GetDescendants()) do
        if object:IsA("ProximityPrompt") and object.Enabled then return object end
    end
    return nil
end

local function getPromptBasePart(prompt)
    if not prompt then return nil end
    if prompt.Parent and prompt.Parent:IsA("BasePart") then return prompt.Parent end
    return prompt:FindFirstAncestorWhichIsA("BasePart")
end

local function enterTelescopeGame(sessionId)
    local now = os.clock()
    if now - StarGazing.State.LastPromptAttempt < Config.StarGazing.PromptRetry then return false end
    StarGazing.State.LastPromptAttempt = now

    local prompt = getTelescopePrompt()
    if not prompt then
        Logger.Debug("🔭 [StarGazing] Telescope prompt not ready.")
        return false
    end

    local character, humanoid, rootPart = getCharacter()
    if not character or not humanoid or not rootPart then return false end

    local basePart = getPromptBasePart(prompt)
    if basePart then
        pcall(function()
            rootPart.AssemblyLinearVelocity = Vector3.zero
            rootPart.AssemblyAngularVelocity = Vector3.zero
            character:PivotTo(basePart.CFrame * CFrame.new(0, Config.StarGazing.PromptTeleportHeight, 0))
        end)
        task.wait(0.08)
    end

    if not ClassController:IsSessionActive(sessionId, StarGazing) then return false end
    if type(fireproximityprompt) ~= "function" then
        Logger.Warn("⚠️ [StarGazing] Executor does not expose fireproximityprompt().")
        return false
    end

    local ok, err = pcall(function() fireproximityprompt(prompt) end)
    if not ok then
        Logger.Warn("⚠️ [StarGazing] Telescope prompt failed: " .. tostring(err))
        return false
    end

    local started = os.clock()
    while os.clock() - started < Config.StarGazing.UIReadyTimeout do
        if not ClassController:IsSessionActive(sessionId, StarGazing) then return false end
        if isGuiVisible(getTelescopeGameUI()) then
            Logger.Debug("🔭 [StarGazing] Telescope UI opened.")
            return true
        end
        task.wait(Config.StarGazing.PollRate)
    end

    return isGuiVisible(getTelescopeGameUI())
end

local function getTelescopeSurfaceGui()
    local cached = StarGazing.State.SurfaceGui
    if cached and cached.Parent then return cached end

    StarGazing.State.SurfaceGui = nil

    for _, object in ipairs(PlayerGui:GetChildren()) do
        if object:IsA("SurfaceGui")
            and (object:FindFirstChild("BrightStars")
                or object:FindFirstChild("RainbowStarCanvasGroup")
                or object:FindFirstChild("BrightStarTemplate"))
        then
            StarGazing.State.SurfaceGui = object
            return object
        end
    end
    return nil
end

local function guiObjectUsable(object)
    if not object or not object:IsA("GuiObject") then return false end
    local current = object
    while current and current ~= PlayerGui do
        if current:IsA("GuiObject") and not current.Visible then return false end
        current = current.Parent
    end
    return object.AbsoluteSize.X > 0 and object.AbsoluteSize.Y > 0
end

local function findTelescopeButton(root, objectName, nestedName)
    if not root then return nil end
    local object = root:FindFirstChild(objectName, true)
    if not object then return nil end

    local button = nestedName and object:FindFirstChild(nestedName, true) or nil
    if not button and object:IsA("GuiButton") then button = object end
    if button and button:IsA("GuiButton") and guiObjectUsable(button) then return button end
    return nil
end

local function getBestTelescopeTarget()
    local surface = getTelescopeSurfaceGui()
    if not surface then return nil, nil end

    local function usable(button)
        return button
            and button:IsA("GuiButton")
            and not StarGazing.State.ClickedButtons[button]
            and guiObjectUsable(button)
    end

    -- Highest-value temporary objects first. Returning immediately avoids
    -- building/sorting a candidates table every 50ms.
    local ufo = surface:FindFirstChild("UFO")
    if ufo and ufo:IsA("GuiObject") and ufo.Visible then
        local button = ufo:FindFirstChild("Button")
        if usable(button) then return button, "UFO" end
    end

    local rainbowGroup = surface:FindFirstChild("RainbowStarCanvasGroup")
    if rainbowGroup and rainbowGroup:IsA("GuiObject") and rainbowGroup.Visible then
        local rainbow = rainbowGroup:FindFirstChild("RainbowStar")
        local button = rainbow and rainbow:FindFirstChild("Button")
        if usable(button) then return button, "RainbowStar" end
    end

    local shooting = surface:FindFirstChild("ShootingStar")
    if shooting and shooting:IsA("GuiObject") and shooting.Visible then
        local button = shooting:FindFirstChild("Button")
        if usable(button) then return button, "ShootingStar" end
    end

    local brightStars = surface:FindFirstChild("BrightStars")
    if brightStars then
        for _, starFrame in ipairs(brightStars:GetChildren()) do
            if starFrame.Name == "BrightStar"
                and starFrame:IsA("GuiObject")
                and starFrame.Visible
            then
                local starImage = starFrame:FindFirstChild("BrightStar")
                local button = starImage and starImage:FindFirstChild("Button")
                if usable(button) then return button, "BrightStar" end
            end
        end
    end

    return nil, nil
end

local function pressTelescopeButton(button)
    if not button or not button.Parent then return false end

    -- The decompiled star/UFO handlers use MouseButton1Down, not Click.
    if type(getconnections) == "function" then
        local fired = false
        local ok = pcall(function()
            for _, connection in ipairs(getconnections(button.MouseButton1Down)) do
                connection:Fire()
                fired = true
            end
        end)
        if ok and fired then return true end
    end

    -- Executor-safe fallback: real pointer click at the live GUI button.
    return Utils.clickGuiObject(button)
end

local function closeTelescopeResults()
    local results = getTelescopeResultsUI()
    if not isGuiVisible(results) then return false end

    -- Confirmed live path:
    -- PlayerGui.RH4Classes.TelescopeGameResults.Close
    local close = results:FindFirstChild("Close")
    if not close or not close:IsA("GuiButton") then
        return false
    end

    local clicked = Utils.fireClick(close)
    if not clicked then
        clicked = Utils.clickGuiObject(close)
    end

    if clicked then
        Logger.Debug("🔭 [StarGazing] Closed TelescopeGameResults.")
    end

    return clicked == true
end

local function closeTelescopeGame()
    local ui = getTelescopeGameUI()
    if not isGuiVisible(ui) then return end

    local exit = ui:FindFirstChild("Exit")
    if exit and exit:IsA("GuiButton") then
        local clicked = Utils.fireClick(exit)
        if not clicked then Utils.clickGuiObject(exit) end
    end
end

function StarGazing:IsEnabled() return Config.StarGazing.Enabled end
function StarGazing:CheckOverride() return starGazingClassMatches() end
function StarGazing:CanStart() return starGazingClassMatches() end

function StarGazing:Run(sessionId)
    Logger.Debug("🔭 [StarGazing] Automation active.")
    self.State.LastPromptAttempt = 0
    table.clear(self.State.ClickedButtons)
    self.State.SurfaceGui = nil
    self.State.LastClickAt = 0

    while ClassController:IsSessionActive(sessionId, self) do
        local ui = getTelescopeGameUI()
        local results = getTelescopeResultsUI()

        if isGuiVisible(results) then
            -- V62: results used to block the Star Gazing loop indefinitely.
            -- Close the real results GUI, then let the normal controller continue.
            closeTelescopeResults()
            if not ClassController:Wait(sessionId, self, Config.StarGazing.PollRate) then break end
            continue
        end

        if not isGuiVisible(ui) then
            enterTelescopeGame(sessionId)
            if not ClassController:Wait(sessionId, self, Config.StarGazing.PollRate) then break end
            continue
        end

        local now = os.clock()
        if now - self.State.LastClickAt >= Config.StarGazing.ClickDelay then
            local button, kind = getBestTelescopeTarget()
            if button then
                if pressTelescopeButton(button) then
                    self.State.ClickedButtons[button] = os.clock()
                    self.State.LastClickAt = os.clock()
                    Logger.Debug("🔭 [StarGazing] Collected " .. tostring(kind))

                    -- Pace successful collections so the game's normal
                    -- MouseButton1Down -> TelescopeGameRemote("Get", type)
                    -- handler is never hammered by rapid replacement spawns.
                    if not ClassController:Wait(
                        sessionId,
                        self,
                        Config.StarGazing.ClickDelay
                    ) then
                        break
                    end
                end
            end
        end

        -- Drop stale button references.
        for button, clickedAt in pairs(self.State.ClickedButtons) do
            if not button or not button.Parent or os.clock() - clickedAt >= Config.StarGazing.ButtonRetry then
                self.State.ClickedButtons[button] = nil
            end
        end

        if not ClassController:Wait(sessionId, self, Config.StarGazing.PollRate) then break end
    end
end

function StarGazing:Stop()
    closeTelescopeResults()
    closeTelescopeGame()
    self.State.LastPromptAttempt = 0
    table.clear(self.State.ClickedButtons)
    self.State.SurfaceGui = nil
    self.State.LastClickAt = 0
end

ClassController:Register(StarGazing)
end -- scope: StarGazing


-- ========================================================================
-- 🧚 FAIRY FLIGHT MODULE (V64 THROUGHPUT + LOW-ALLOCATION)
-- ========================================================================
-- Confirmed FlightMinigameLocal behavior:
--   * UpdateRings supplies RandomRings / GotRings / MaxToSpawn.
--   * active ring parts use Touched, then the normal client fires
--       FlightMinigameRemote:FireServer("GetRing", ring)
--   * GetRing can fail when the player is not actually close enough.
--
-- V64 therefore still moves the character into the server-selected active
-- ring. It starts as soon as the first UpdateRings payload is ready, physically
-- passes through the ring center, gives Touched a short settle window, and only
-- uses the same GetRing call as an in-range fallback.
-- ========================================================================
do
local FairyFlight = {
    ClassName = "Fairy Flight", UseSharedTimer = false, IsOverride = true,
    State = {
        RemoteConnection = nil,
        FlightModel = nil,
        FlightData = nil,
        DataRevision = 0,
        ReadyAt = nil,
        FlyingEnabled = false,
        CurrentTarget = nil,
        LastFallbackAt = 0,
        CollectedCount = 0,

        ActiveRings = {},
        ActiveRingsDirty = true,

        NoclipActive = false,
        NoclipCharacter = nil,
        SavedCanCollide = {},
        NoclipAddedConnection = nil,
        NoclipRemovingConnection = nil
    }
}

local function fairyFlightClassMatches()
    local name = normalizeClassName(getCurrentClassName())
    return string.find(name, "fairy flight", 1, true) ~= nil
end

local function getFairyFlightRemote()
    local remote = ReplicatedStorage:FindFirstChild("FlightMinigameRemote")
    return remote and remote:IsA("RemoteEvent") and remote or nil
end

local function tapFairySpace()
    local ok = pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        task.wait(0.045)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    end)
    return ok
end

local function enableFairyFlying()
    if FairyFlight.State.FlyingEnabled then return true end
    if not tapFairySpace() then return false end
    task.wait(0.08)
    if not tapFairySpace() then return false end
    FairyFlight.State.FlyingEnabled = true
    Logger.Debug("🧚 [FairyFlight] Double-Space -> flying ON.")
    return true
end

local function disableFairyFlying()
    if not FairyFlight.State.FlyingEnabled then return true end
    local ok = tapFairySpace()
    FairyFlight.State.FlyingEnabled = false
    Logger.Debug("🧚 [FairyFlight] Single Space -> flying OFF.")
    return ok
end

local function disconnectFairyNoclipWatchers()
    Runtime.Disconnect(FairyFlight.State.NoclipAddedConnection)
    Runtime.Disconnect(FairyFlight.State.NoclipRemovingConnection)
    FairyFlight.State.NoclipAddedConnection = nil
    FairyFlight.State.NoclipRemovingConnection = nil
end

local function disableFairyWallNoclip()
    if FairyFlight.State.NoclipActive then
        for part, original in pairs(FairyFlight.State.SavedCanCollide) do
            if part and part.Parent then
                pcall(function() part.CanCollide = original end)
            end
        end
    end

    disconnectFairyNoclipWatchers()
    table.clear(FairyFlight.State.SavedCanCollide)
    FairyFlight.State.NoclipCharacter = nil
    FairyFlight.State.NoclipActive = false
end

local function applyFairyNoclipPart(object)
    if not object or not object:IsA("BasePart") then return end

    if FairyFlight.State.SavedCanCollide[object] == nil then
        FairyFlight.State.SavedCanCollide[object] = object.CanCollide
    end

    pcall(function() object.CanCollide = false end)
end

local function enableFairyWallNoclip(character)
    if not Config.FairyFlight.WallNoclip or not character then return end

    -- This used to call Character:GetDescendants() every 15-30ms while flying.
    -- Scan once per character and maintain new/removed parts with events.
    if FairyFlight.State.NoclipActive
        and FairyFlight.State.NoclipCharacter == character
    then
        return
    end

    disableFairyWallNoclip()
    FairyFlight.State.NoclipActive = true
    FairyFlight.State.NoclipCharacter = character

    for _, object in ipairs(character:GetDescendants()) do
        applyFairyNoclipPart(object)
    end

    FairyFlight.State.NoclipAddedConnection = Runtime.Connect(
        character.DescendantAdded,
        applyFairyNoclipPart
    )

    FairyFlight.State.NoclipRemovingConnection = Runtime.Connect(
        character.DescendantRemoving,
        function(object)
            FairyFlight.State.SavedCanCollide[object] = nil
        end
    )

    Logger.Debug("🧚 [FairyFlight] Wall noclip ON (tracked once).")
end

local function getFairyRingContainer()
    local model = FairyFlight.State.FlightModel
    if model and model.Parent then
        local rings = model:FindFirstChild("FlightClassRings")
        if rings then return rings end
    end

    local fallback = Workspace:FindFirstChild("FlightClassModel")
    return fallback and fallback:FindFirstChild("FlightClassRings") or nil
end

local function getFairyMaxRingGroup(data)
    if type(data) ~= "table" then return 0 end

    local maxGot = 0
    for key in pairs(data.GotRings or {}) do
        maxGot = math.max(tonumber(key) or 0, maxGot)
    end

    return maxGot + (tonumber(data.MaxToSpawn) or 0)
end

local function fairyGroupWasGot(data, groupIndex)
    local got = data and data.GotRings or nil
    if type(got) ~= "table" then return false end
    return got[groupIndex] ~= nil or got[tostring(groupIndex)] ~= nil
end

local function getFairyRandomRingIndex(data, groupIndex)
    local random = data and data.RandomRings or nil
    if type(random) ~= "table" then return nil end
    return random[groupIndex] or random[tostring(groupIndex)]
end

local function markFairyRingsDirty()
    FairyFlight.State.ActiveRingsDirty = true
end

local function rebuildFairyActiveRings()
    local active = FairyFlight.State.ActiveRings
    table.clear(active)

    local data = FairyFlight.State.FlightData
    local container = getFairyRingContainer()
    if type(data) ~= "table" or not container then
        FairyFlight.State.ActiveRingsDirty = true
        return false
    end

    local maxGroup = getFairyMaxRingGroup(data)
    local missingLivePart = false

    for groupIndex = 1, maxGroup do
        local ringIndex = getFairyRandomRingIndex(data, groupIndex)

        if ringIndex and not fairyGroupWasGot(data, groupIndex) then
            local group = container:FindFirstChild(tostring(groupIndex))
            local ring = group and group:FindFirstChild(tostring(ringIndex))

            if ring and ring:IsA("BasePart") then
                active[groupIndex] = ring
            else
                missingLivePart = true
            end
        end
    end

    -- If replication is still loading one of the active parts, rebuild again
    -- next poll instead of caching an incomplete active set.
    FairyFlight.State.ActiveRingsDirty = missingLivePart
    return next(active) ~= nil
end

local function getNextFairyRing()
    if FairyFlight.State.ActiveRingsDirty then
        rebuildFairyActiveRings()
    end

    local _, _, rootPart = getCharacter()
    if not rootPart then return nil, nil end

    local bestRing, bestGroup, bestDistance = nil, nil, math.huge

    for groupIndex, ring in pairs(FairyFlight.State.ActiveRings) do
        if not ring or not ring.Parent
            or fairyGroupWasGot(FairyFlight.State.FlightData, groupIndex)
        then
            FairyFlight.State.ActiveRings[groupIndex] = nil
        else
            local distance = (ring.Position - rootPart.Position).Magnitude
            if distance < bestDistance then
                bestRing = ring
                bestGroup = groupIndex
                bestDistance = distance
            end
        end
    end

    return bestRing, bestGroup
end

local function disconnectFairyRemote()
    Runtime.Disconnect(FairyFlight.State.RemoteConnection)
    FairyFlight.State.RemoteConnection = nil
end

local function setupFairyRemoteListener()
    if FairyFlight.State.RemoteConnection then return true end

    local remote = getFairyFlightRemote()
    if not remote then return false end

    FairyFlight.State.RemoteConnection = Runtime.Connect(
        remote.OnClientEvent,
        function(action, a2, a3)
            if action == "Setup" then
                FairyFlight.State.FlightModel = a2
                FairyFlight.State.FlightData = nil
                FairyFlight.State.DataRevision += 1
                FairyFlight.State.ReadyAt = nil
                FairyFlight.State.CurrentTarget = nil
                FairyFlight.State.CollectedCount = 0
                table.clear(FairyFlight.State.ActiveRings)
                markFairyRingsDirty()
                Logger.Debug("🧚 [FairyFlight] Setup received; waiting for first UpdateRings.")

            elseif action == "UpdateRings" then
                FairyFlight.State.FlightData = type(a2) == "table" and a2 or nil
                FairyFlight.State.DataRevision += 1
                FairyFlight.State.ReadyAt = FairyFlight.State.ReadyAt
                    or (os.clock() + Config.FairyFlight.ArenaIntroDelay)
                markFairyRingsDirty()

            elseif action == "End" then
                FairyFlight.State.FlightModel = nil
                FairyFlight.State.FlightData = nil
                FairyFlight.State.DataRevision += 1
                FairyFlight.State.ReadyAt = nil
                FairyFlight.State.CurrentTarget = nil
                table.clear(FairyFlight.State.ActiveRings)
                markFairyRingsDirty()

            elseif action == "GetRingFailed" then
                markFairyRingsDirty()
                Logger.Debug(
                    "🧚 [FairyFlight] GetRingFailed: "
                    .. tostring(a2)
                    .. " ("
                    .. tostring(a3)
                    .. ")"
                )
            end
        end
    )

    return true
end

local function waitForFairyRingCollected(sessionId, ring, groupIndex, timeout, startRevision)
    local started = os.clock()
    local duration = math.max(0, tonumber(timeout) or 0)

    while os.clock() - started < duration do
        if not ClassController:IsSessionActive(sessionId, FairyFlight) then
            return false
        end

        if fairyGroupWasGot(FairyFlight.State.FlightData, groupIndex) then
            FairyFlight.State.ActiveRings[groupIndex] = nil
            return true
        end

        if not ring or not ring.Parent then
            markFairyRingsDirty()
            return true
        end

        -- A new UpdateRings payload normally arrives immediately after a
        -- successful collection. Re-check without waiting the whole timeout.
        if startRevision
            and FairyFlight.State.DataRevision ~= startRevision
            and fairyGroupWasGot(FairyFlight.State.FlightData, groupIndex)
        then
            FairyFlight.State.ActiveRings[groupIndex] = nil
            return true
        end

        task.wait(Config.FairyFlight.PollRate)
    end

    return fairyGroupWasGot(FairyFlight.State.FlightData, groupIndex)
end

local function pivotFairyCharacter(character, rootPart, position)
    local rotationOnly = rootPart.CFrame - rootPart.Position
    local targetCFrame = CFrame.new(position) * rotationOnly

    return pcall(function()
        rootPart.AssemblyLinearVelocity = Vector3.zero
        rootPart.AssemblyAngularVelocity = Vector3.zero
        character:PivotTo(targetCFrame)
    end)
end

local function flyFairyThroughRing(sessionId, ring)
    local character, humanoid, rootPart = getCharacter()
    if not character or not humanoid or not rootPart or not ring or not ring.Parent then
        return false
    end

    enableFairyWallNoclip(character)

    local speed = math.max(10, tonumber(Config.FairyFlight.MoveSpeed) or 145)
    local maxStep = math.max(0.5, tonumber(Config.FairyFlight.MaxStep) or 2.40)
    local finalTouchDistance = math.max(0.75, tonumber(Config.FairyFlight.FinalTouchDistance) or 3.25)
    local dt = math.max(0.01, tonumber(Config.FairyFlight.PollRate) or 0.015)

    while ClassController:IsSessionActive(sessionId, FairyFlight)
        and ring
        and ring.Parent
    do
        character, humanoid, rootPart = getCharacter()
        if not character or not humanoid or not rootPart then return false end

        enableFairyWallNoclip(character)

        local targetPosition = ring.Position
        local delta = targetPosition - rootPart.Position
        local distance = delta.Magnitude

        if distance <= finalTouchDistance then
            -- The V45 singularity came from lookAt(center, center). We now
            -- preserve rotation, so moving directly through the ring center is
            -- safe and gives the game's native Touched connection a real hit.
            if not pivotFairyCharacter(character, rootPart, targetPosition) then
                return false
            end

            RunService.Heartbeat:Wait()
            return true
        end

        if distance <= 0.001 then return true end

        local step = math.min(speed * dt, maxStep, distance)
        if step <= 0.001 then return false end

        if not pivotFairyCharacter(
            character,
            rootPart,
            rootPart.Position + delta.Unit * step
        ) then
            return false
        end

        task.wait(dt)
    end

    return false
end

local function tryFairyInRangeFallback(ring)
    local remote = getFairyFlightRemote()
    local _, _, rootPart = getCharacter()

    if not remote or not rootPart or not ring or not ring.Parent then
        return false
    end

    local distance = (ring.Position - rootPart.Position).Magnitude
    if distance > Config.FairyFlight.FallbackDistance then
        return false
    end

    local now = os.clock()
    if now - FairyFlight.State.LastFallbackAt < Config.FairyFlight.FallbackRetry then
        return false
    end

    FairyFlight.State.LastFallbackAt = now

    local ok, err = pcall(function()
        remote:FireServer("GetRing", ring)
    end)

    if not ok then
        Logger.Warn("⚠️ [FairyFlight] In-range GetRing fallback failed: " .. tostring(err))
    end

    return ok
end

function FairyFlight:IsEnabled() return Config.FairyFlight.Enabled end
function FairyFlight:CheckOverride() return fairyFlightClassMatches() end
function FairyFlight:CanStart() return fairyFlightClassMatches() end

function FairyFlight:Run(sessionId)
    Logger.Debug("🧚 [FairyFlight] V64 throughput automation active.")

    self.State.FlyingEnabled = false
    self.State.CurrentTarget = nil
    self.State.LastFallbackAt = 0
    self.State.CollectedCount = 0
    table.clear(self.State.ActiveRings)
    self.State.ActiveRingsDirty = true

    -- Listener is normally already active before the class begins so Setup and
    -- the first UpdateRings cannot be missed. Reconnect only if needed.
    if not self.State.RemoteConnection then setupFairyRemoteListener() end

    while ClassController:IsSessionActive(sessionId, self) do
        local ringContainer = getFairyRingContainer()
        local readyAt = self.State.ReadyAt
        local ready = readyAt ~= nil and os.clock() >= readyAt

        if not ready
            or not ringContainer
            or type(self.State.FlightData) ~= "table"
        then
            if not ClassController:Wait(sessionId, self, Config.FairyFlight.PollRate) then break end
            continue
        end

        if not enableFairyFlying() then
            Logger.Warn("⚠️ [FairyFlight] Could not enable flying with double-Space.")
            if not ClassController:Wait(sessionId, self, 0.15) then break end
            continue
        end

        local character = LocalPlayer.Character
        if character then enableFairyWallNoclip(character) end

        local ring, groupIndex = getNextFairyRing()
        if not ring then
            self.State.ActiveRingsDirty = true
            if not ClassController:Wait(sessionId, self, Config.FairyFlight.PollRate) then break end
            continue
        end

        self.State.CurrentTarget = ring
        local revisionBeforeTouch = self.State.DataRevision

        if flyFairyThroughRing(sessionId, ring) then
            local collected = waitForFairyRingCollected(
                sessionId,
                ring,
                groupIndex,
                Config.FairyFlight.TouchSettle,
                revisionBeforeTouch
            )

            if not collected then
                tryFairyInRangeFallback(ring)
                collected = waitForFairyRingCollected(
                    sessionId,
                    ring,
                    groupIndex,
                    Config.FairyFlight.ConfirmTimeout,
                    revisionBeforeTouch
                )
            end

            if collected then
                self.State.CollectedCount += 1
                self.State.ActiveRings[groupIndex] = nil
                self.State.CurrentTarget = nil
                Logger.Debug(
                    "✅ [FairyFlight] Ring "
                    .. tostring(self.State.CollectedCount)
                    .. " collected | group "
                    .. tostring(groupIndex)
                )

                if Config.FairyFlight.RingDelay > 0 then
                    if not ClassController:Wait(
                        sessionId,
                        self,
                        Config.FairyFlight.RingDelay
                    ) then
                        break
                    end
                end
            else
                markFairyRingsDirty()
                if not ClassController:Wait(sessionId, self, 0.04) then break end
            end
        else
            markFairyRingsDirty()
            if not ClassController:Wait(sessionId, self, 0.04) then break end
        end
    end
end

function FairyFlight:Stop()
    disableFairyWallNoclip()
    disableFairyFlying()

    -- Keep both the lightweight listener and the most recent server state.
    -- The server's explicit End event owns FlightData/FlightModel cleanup.
    -- This also lets the controller recover if CurrentClass briefly flickers
    -- and restarts Fairy Flight without waiting for another UpdateRings packet.
    self.State.CurrentTarget = nil
    self.State.LastFallbackAt = 0
    table.clear(self.State.ActiveRings)
    self.State.ActiveRingsDirty = true
end

-- Attach once for the lifetime of this script. Runtime manager disconnects it
-- automatically on reinjection.
setupFairyRemoteListener()

ClassController:Register(FairyFlight)
end -- scope: FairyFlight

-- ========================================================================
-- 💻 COMPUTER CLASS MODULE
--
-- Decompiled ComputerGameLocalScript shows:
--   ComputerMinigameRemotes.ToggleGameState -> opens/closes ComputerGame
--   ComputerMinigameRemotes.Update          -> CurrentWord / NextWord state
--   ComputerMinigameRemotes.LetterTyped     -> one typed character
--
-- The minigame UI only opens after sitting at a ComputerClass chair, so this
-- module first finds a free Seat under Workspace.ComputerClass.ComputerChairs,
-- sits the local Humanoid, then types the server-provided CurrentWord.

-- ========================================================================
do
local Computer = { ClassName = "Computer", UseSharedTimer = false, IsOverride = true, State = { Remotes = nil, GameUI = nil, Active = false, CurrentWord = nil, NextWord = nil, CorrectWordCount = 0, ToggleConnection = nil, UpdateConnection = nil, LastTypedSignature = nil, LastSeatAttempt = 0, ChairContainer = nil, SeatCache = {}, SeatBuffer = {} } }
local function computerCurrentClassMatches() local current = normalizeClassName( getCurrentClassName() ); return string.find( current, "computer", 1, true ) ~= nil end
local function getComputerGameUI() local classes = PlayerGui:FindFirstChild( "RH4Classes" ); return classes and classes:FindFirstChild( "ComputerGame" ) or nil end
local function isComputerGameVisible()
    local ui = getComputerGameUI()
    if not ui then
        return false
    end
    local visible = false
    pcall(function()
        visible = ui.Visible
    end)
    return visible
end
local function getComputerRemotes() return ReplicatedStorage: FindFirstChild( "ComputerMinigameRemotes" ) end
local function disconnectComputerRemoteListeners()
    for _, field in ipairs({ "ToggleConnection", "UpdateConnection" }) do
        local connection = Computer.State[field]
        if connection then
            Runtime.Disconnect(connection)
            Computer.State[field] = nil
        end
    end
end
local function setupComputerRemoteListeners()
    disconnectComputerRemoteListeners()
    local remotes = getComputerRemotes()
    if not remotes then
        return false
    end
    local toggle = remotes:FindFirstChild( "ToggleGameState" )
    local update = remotes:FindFirstChild( "Update" )
    local letterTyped = remotes:FindFirstChild( "LetterTyped" )
    if not toggle or not update or not letterTyped then
        return false
    end
    Computer.State.Remotes = remotes
    Computer.State.GameUI = getComputerGameUI()
    Computer.State.ToggleConnection = Runtime.Connect(toggle.OnClientEvent, function(active)
                Computer.State.Active = active == true
                if active then
                    Computer.State .LastTypedSignature = nil
                end
            end)
    Computer.State.UpdateConnection = Runtime.Connect(update.OnClientEvent, function(data)
                if type(data) ~= "table" then
                    return
                end
                Computer.State.CurrentWord = tostring( data.CurrentWord or "" )
                Computer.State.NextWord = tostring( data.NextWord or "" )
                local correctWords = data.CorrectWords
                if type(correctWords) == "table" then
                    Computer.State .CorrectWordCount = #correctWords
                end
            end)
    return true
end
local function getComputerChairContainer() local computerClass = Workspace:FindFirstChild( "ComputerClass" ); return computerClass and computerClass:FindFirstChild( "ComputerChairs" ) or nil end
local function isOurComputerSeat( seat ) local chairs = getComputerChairContainer(); return seat and chairs and seat:IsDescendantOf( chairs ) end
local function refreshComputerSeatCache()
    local chairs = getComputerChairContainer()
    local cache = Computer.State.SeatCache

    if chairs == Computer.State.ChairContainer and #cache > 0 then
        return cache
    end

    Computer.State.ChairContainer = chairs
    table.clear(cache)

    if not chairs then return cache end

    -- Chair geometry is static for the class. Discover Seat instances once
    -- instead of allocating a fresh GetDescendants result every retry.
    for _, object in ipairs(chairs:GetDescendants()) do
        if object:IsA("Seat") or object:IsA("VehicleSeat") then
            table.insert(cache, object)
        end
    end

    return cache
end

local function getAvailableComputerSeats(rootPart, humanoid)
    local seats = Computer.State.SeatBuffer
    table.clear(seats)

    for _, object in ipairs(refreshComputerSeatCache()) do
        if object
            and object.Parent
            and (object.Occupant == nil or object.Occupant == humanoid)
        then
            table.insert(seats, object)
        end
    end

    table.sort(seats, function(a, b)
        return (a.Position - rootPart.Position).Magnitude
            < (b.Position - rootPart.Position).Magnitude
    end)

    return seats
end
local function waitForComputerSeatOrUI( sessionId, seat )
    local started = os.clock()
    while os.clock() - started < Config.Computer .SeatAttemptTimeout do
        if ClassController.SessionId ~= sessionId then
            return false
        end
        if isComputerGameVisible() then
            return true
        end
        local character, humanoid = getCharacter()
        if humanoid and humanoid.SeatPart == seat then
            -- Give the game's chair/minigame listener a moment to open the UI.
            task.wait( 0.10 )
            if isComputerGameVisible() then
                return true
            end
        end
        task.wait( Config.Computer.PollRate )
    end
    return isComputerGameVisible()
end
local function tryEnterComputerSeat( sessionId )
    local character, humanoid, rootPart = getCharacter()
    if not character or not humanoid or not rootPart then
        return false
    end
    if humanoid.SeatPart and isOurComputerSeat( humanoid.SeatPart ) then
        return true
    end
    local now = os.clock()
    if now - Computer.State.LastSeatAttempt < Config.Computer .SeatRetryDelay then
        return false
    end
    Computer.State.LastSeatAttempt = now
    local seats = getAvailableComputerSeats( rootPart, humanoid )
    if #seats == 0 then
        Logger.Debug( "⚠️ [Computer] No free Seat found under Workspace.ComputerClass.ComputerChairs." )
        return false
    end
    for _, seat in ipairs( seats ) do
        if ClassController.SessionId ~= sessionId then
            return false
        end
        if seat.Parent and ( seat.Occupant == nil or seat.Occupant == humanoid ) then
            pcall(function()
                character:PivotTo( seat.CFrame * CFrame.new( 0, Config.Computer .SeatTeleportHeight, 0 ) )
            end)
            task.wait( 0.08 )
            pcall(function()
                seat:Sit( humanoid )
            end)
            if waitForComputerSeatOrUI( sessionId, seat ) then
                Logger.Debug( "💺 [Computer] Seated at " .. seat:GetFullName() )
                return true
            end
        end
    end
    return false
end
local function getComputerWordSignature()
    local word = tostring( Computer.State.CurrentWord or "" )
    local nextWord = tostring( Computer.State.NextWord or "" )
    if word == "" then
        return nil
    end
    return word .. "\0" .. nextWord .. "\0" .. tostring( Computer.State .CorrectWordCount )
end
local function sendComputerWord( sessionId, word, signature )
    local remotes = Computer.State.Remotes
    local letterTyped = remotes and remotes:FindFirstChild( "LetterTyped" )
    if not letterTyped or not letterTyped:IsA( "RemoteEvent" ) then
        Logger.Warn( "⚠️ [Computer] LetterTyped RemoteEvent is unavailable." )
        return false
    end
    Logger.Debug( "⌨️ [Computer] Typing: " .. tostring( word ) )
    for index = 1, #word do
        if ClassController.SessionId ~= sessionId or not computerCurrentClassMatches() or not isComputerGameVisible() then
            return false
        end
        -- If the server already advanced to the next word, stop sending
        -- characters from the old word immediately.
        local liveWord = tostring( Computer.State.CurrentWord or "" )
        if liveWord ~= "" and liveWord ~= word then
            break
        end
        local character = string.sub( word, index, index )
        local ok, err = pcall(function()
                letterTyped: FireServer( character )
            end)
        if not ok then
            Logger.Warn( "⚠️ [Computer] LetterTyped failed: " .. tostring( err ) )
            return false
        end
        if not ClassController: Wait( sessionId, Computer, Config.Computer .LetterDelay ) then
            return false
        end
    end
    Computer.State.LastTypedSignature = signature
    -- Wait briefly for Update to rotate CurrentWord -> NextWord before the
    -- outer loop considers another submission.
    local started = os.clock()
    while os.clock() - started < Config.Computer .WordChangeTimeout do
        if ClassController.SessionId ~= sessionId then
            return false
        end
        if not isComputerGameVisible() then
            return true
        end
        local newSignature = getComputerWordSignature()
        if newSignature and newSignature ~= signature then
            return true
        end
        task.wait( Config.Computer.PollRate )
    end
    return true
end
function Computer:IsEnabled() return Config.Computer.Enabled end
function Computer:CheckOverride() return computerCurrentClassMatches() end
function Computer:CanStart() return computerCurrentClassMatches() end
function Computer:Run( sessionId )
    Logger.Debug( "💻 [Computer] Automation active." )
    self.State.Active = isComputerGameVisible()
    self.State.CurrentWord = nil
    self.State.NextWord = nil
    self.State.CorrectWordCount = 0
    self.State.LastTypedSignature = nil
    self.State.LastSeatAttempt = 0
    if not setupComputerRemoteListeners() then
        Logger.Warn( "⚠️ [Computer] ComputerMinigameRemotes are not ready yet." )
    end
    while ClassController: IsSessionActive( sessionId, self ) do
        if not self.State.Remotes or not self.State.Remotes.Parent then
            setupComputerRemoteListeners()
        end
        if not isComputerGameVisible() then
            tryEnterComputerSeat( sessionId )
            if not ClassController: Wait( sessionId, self, Config.Computer .PollRate ) then
                break
            end
            continue
        end
        local word = tostring( self.State.CurrentWord or "" )
        local signature = getComputerWordSignature()
        if word ~= "" and signature and signature ~= self.State .LastTypedSignature then
            sendComputerWord( sessionId, word, signature )
        else
            if not ClassController: Wait( sessionId, self, Config.Computer .PollRate ) then
                break
            end
        end
    end
end
function Computer:Stop()
    disconnectComputerRemoteListeners()
    self.State.Active = false
    self.State.CurrentWord = nil
    self.State.NextWord = nil
    self.State.CorrectWordCount = 0
    self.State.LastTypedSignature = nil
    self.State.Remotes = nil
    self.State.GameUI = nil
    table.clear(self.State.SeatBuffer)
    if not self.State.ChairContainer or not self.State.ChairContainer.Parent then
        self.State.ChairContainer = nil
        table.clear(self.State.SeatCache)
    end
    -- Release the computer chair cleanly when the class changes.
    local _, humanoid = getCharacter()
    if humanoid and humanoid.SeatPart and isOurComputerSeat( humanoid.SeatPart ) then
        pcall(function()
            humanoid.Sit = false
            humanoid:ChangeState( Enum.HumanoidStateType.GettingUp )
        end)
    end
end
ClassController:Register( Computer )
end -- scope: Computer

-- ========================================================================
-- 🏊 BATON SWIM MODULE (INTEGRATED FROM STANDALONE PROMPT LOGIC)
-- ========================================================================
do
local BatonSwim = {
    ClassName = "Baton Swim",
    UseSharedTimer = false,
    IsOverride = true,
    State = {
        CachedMinigame = nil,
        NextRecursiveSearchAt = 0,
        PromptGraceUntil = 0,
        DelayedPrompts = {}
    }
}

local function isConflictingSwimClass(normalizedName)
    return string.find(normalizedName, "spinner", 1, true) ~= nil
        or string.find(normalizedName, "swimwear", 1, true) ~= nil
        or string.find(normalizedName, "fashion", 1, true) ~= nil
end

local function batonClassMatches()
    local name = normalizeClassName(getCurrentClassName())
    if isConflictingSwimClass(name) then
        return false
    end
    return string.find(name, "baton", 1, true) ~= nil
        or string.find(name, "relay", 1, true) ~= nil
end

local function isAnotherRegisteredClassActive()
    local name = normalizeClassName(getCurrentClassName())
    if name == "" or isConflictingSwimClass(name) then
        return isConflictingSwimClass(name)
    end
    local mod = ClassController.Modules[name]
    if mod and mod ~= BatonSwim and mod ~= ClassController.NightLocker then
        return true
    end
    return false
end

local function getBatonMinigame(allowRecursive)
    local cached = BatonSwim.State.CachedMinigame
    if cached and cached.Parent ~= nil then
        return cached
    end

    BatonSwim.State.CachedMinigame = nil

    -- Fast O(1) direct child lookup first.
    local direct = Workspace:FindFirstChild("BatonSwimMinigame")
    if direct then
        BatonSwim.State.CachedMinigame = direct
        return direct
    end

    if not allowRecursive then
        return nil
    end

    -- Throttle recursive fallback to keep mass-instance CPU usage low.
    local now = os.clock()
    if now < BatonSwim.State.NextRecursiveSearchAt then
        return nil
    end

    BatonSwim.State.NextRecursiveSearchAt = now + Config.BatonSwim.MinigameSearchCooldown
    local nested = Workspace:FindFirstChild("BatonSwimMinigame", true)
    if nested then
        BatonSwim.State.CachedMinigame = nested
    end
    return nested
end

local function isMyBatonObjectText(objText, expectedSuffix)
    if type(objText) ~= "string" or objText == "" then
        return false
    end

    local lowerObj = string.lower(objText)
    local uname = string.lower(LocalPlayer.Name)
    local dname = string.lower(LocalPlayer.DisplayName)
    local suffix = string.lower(expectedSuffix)

    return lowerObj == (uname .. "'s " .. suffix)
        or lowerObj == (dname .. "'s " .. suffix)
end

local function findMyBatonPrompt(folder, expectedSuffix, expectedAction)
    if not folder then return nil, nil end

    for _, child in ipairs(folder:GetChildren()) do
        local main = child:FindFirstChild("Main")
        if main and main:IsA("BasePart") then
            local att = main:FindFirstChild("Attachment")
            local prompt = (att and att:FindFirstChildOfClass("ProximityPrompt"))
                or main:FindFirstChildWhichIsA("ProximityPrompt", true)

            if prompt and prompt.Enabled then
                local actionOk = (not expectedAction)
                    or (string.lower(prompt.ActionText or "") == string.lower(expectedAction))

                if actionOk and isMyBatonObjectText(prompt.ObjectText, expectedSuffix) then
                    return main, prompt
                end
            end
        end
    end

    return nil, nil
end

local function findNextBatonAction(allowRecursive)
    local mg = getBatonMinigame(allowRecursive)
    if not mg then return nil, nil, nil end

    -- 1. Priority: if Return Baton! on BatonPlatforms is enabled, return immediately.
    local platforms = mg:FindFirstChild("BatonPlatforms")
    local platMain, platPrompt = findMyBatonPrompt(platforms, "platform", "Return Baton!")
    if platMain and platPrompt then
        return platMain, platPrompt, "RETURN"
    end

    -- 2. Otherwise find and grab this account's own baton in Batons.
    local batons = mg:FindFirstChild("Batons")
    local batonMain, batonPrompt = findMyBatonPrompt(batons, "baton", "Grab!")
    if batonMain and batonPrompt then
        return batonMain, batonPrompt, "GRAB"
    end

    return nil, nil, nil
end

local function tpAndFireBatonPrompt(sessionId, part, prompt, label)
    local _, _, hrp = getCharacter()
    if not hrp or not part or not part.Parent or not prompt or not prompt.Parent then
        return false
    end

    -- TP close to Main and zero velocity so water physics do not push the avatar.
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(part.Position + Config.BatonSwim.TpOffset)
    end)

    if not ClassController:Wait(sessionId, BatonSwim, Config.BatonSwim.SettleWait) then
        return false
    end

    if not prompt.Parent or not prompt.Enabled then
        return false
    end

    _, _, hrp = getCharacter()
    if not hrp then return false end

    -- Re-snap right before firing in case swimming shifted the avatar.
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(part.Position + Config.BatonSwim.TpOffset)
    end)

    Logger.Debug(string.format(
        "🏊 [BatonSwim] %s -> %s (%s)",
        tostring(label),
        tostring(prompt.ObjectText),
        part.Parent and part.Parent.Name or "?"
    ))

    if type(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, prompt)
    else
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.05)
            prompt:InputHoldEnd()
        end)
    end

    BatonSwim.State.PromptGraceUntil = os.clock() + Config.BatonSwim.PromptGraceSeconds

    -- Wait briefly for the prompt to disable so it does not double-fire.
    local deadline = os.clock() + Config.BatonSwim.PromptDisableTimeout
    while prompt.Parent and prompt.Enabled and os.clock() < deadline do
        if not ClassController:Wait(sessionId, BatonSwim, 0.05) then
            return false
        end
    end

    if not ClassController:Wait(sessionId, BatonSwim, Config.BatonSwim.PostFireWait) then
        return false
    end

    return true
end

function BatonSwim:IsEnabled()
    return Config.BatonSwim.Enabled and _G.AutoEnableBatonSwim ~= false
end

function BatonSwim:CheckOverride()
    if batonClassMatches() then
        return true
    end

    if isAnotherRegisteredClassActive() then
        return false
    end

    if os.clock() < self.State.PromptGraceUntil then
        return true
    end

    -- Fallback activation when CurrentClass does not contain "baton"/"relay":
    -- throttled lookup activates only if an enabled prompt for this account exists.
    local main, prompt = findNextBatonAction(true)
    return main ~= nil and prompt ~= nil
end

function BatonSwim:CanStart()
    return self:CheckOverride()
end

local function rollBatonDelay(minSec, maxSec)
    local lo = math.max(0, tonumber(minSec) or 0)
    local hi = math.max(lo, tonumber(maxSec) or lo)
    if hi <= lo then
        return lo
    end
    return lo + math.random() * (hi - lo)
end

local function waitBeforeBatonAction(sessionId, prompt, label)
    if not prompt or BatonSwim.State.DelayedPrompts[prompt] then
        return true
    end

    local delay = 0
    if label == "GRAB" then
        delay = rollBatonDelay(Config.BatonSwim.GrabDelayMin, Config.BatonSwim.GrabDelayMax)
    elseif label == "RETURN" then
        delay = rollBatonDelay(Config.BatonSwim.ReturnDelayMin, Config.BatonSwim.ReturnDelayMax)
    end

    if delay <= 0 then
        BatonSwim.State.DelayedPrompts[prompt] = true
        return true
    end

    -- Keep session alive through the sleep even if fallback activation is used.
    BatonSwim.State.PromptGraceUntil = math.max(
        BatonSwim.State.PromptGraceUntil,
        os.clock() + delay + Config.BatonSwim.PromptGraceSeconds
    )

    Logger.Debug(string.format(
        "🏊 [BatonSwim] Waiting %.1fs before %s (%s)...",
        delay,
        tostring(label),
        tostring(prompt.ObjectText)
    ))

    if not ClassController:Wait(sessionId, BatonSwim, delay) then
        return false
    end

    BatonSwim.State.DelayedPrompts[prompt] = true
    return prompt.Parent ~= nil and prompt.Enabled
end

function BatonSwim:Run(sessionId)
    Logger.Debug("🏊 [BatonSwim] Automation active.")
    table.clear(self.State.DelayedPrompts)

    while ClassController:IsSessionActive(sessionId, self) do
        local targetMain, targetPrompt, label = findNextBatonAction(true)

        if targetMain and targetPrompt then
            if waitBeforeBatonAction(sessionId, targetPrompt, label) then
                tpAndFireBatonPrompt(sessionId, targetMain, targetPrompt, label)
            end
        else
            if not ClassController:Wait(sessionId, self, Config.BatonSwim.PollInterval) then
                break
            end
        end
    end
end

function BatonSwim:Stop()
    self.State.PromptGraceUntil = 0
    table.clear(self.State.DelayedPrompts)
    if self.State.CachedMinigame and self.State.CachedMinigame.Parent == nil then
        self.State.CachedMinigame = nil
    end
end

ClassController:Register(BatonSwim)
end -- scope: BatonSwim

-- ========================================================================
-- 📚 HOMEWORK MODULE (REBUILT FROM RH4HomeworkLocalScript)
-- ========================================================================
do
local Homework = { ClassName = "Homework", UseSharedTimer = false, IsOverride = true, State = { ActiveTool = nil, ActiveHomeworkId = nil } }
local HOMEWORK_DIRECTION_KEY = { Up = Enum.KeyCode.W, Left = Enum.KeyCode.A, Down = Enum.KeyCode.S, Right = Enum.KeyCode.D }
local function getHomeworkGui()
    local hw = PlayerGui:FindFirstChild( "RH4Homework" )
    if not hw then
        return nil
    end
    local withQuest = hw:FindFirstChild( "WithQuest" )
    local doHomework = hw:FindFirstChild( "DoHomeworkButton" )
    return hw, withQuest, doHomework
end
local function isHomeworkTool( object )
    if not object or not object:IsA("Tool") then
        return false
    end
    -- HomeworkId is the authoritative marker used by RH4HomeworkLocalScript.
    return object:GetAttribute( "HomeworkId" ) ~= nil
end
local function isHomeworkComplete( tool ) return tool and tool:GetAttribute("Done") == true end
local function findIncompleteHomeworkTool()
    local character = LocalPlayer.Character
    local backpack = LocalPlayer: FindFirstChildOfClass( "Backpack" )
    -- Prefer an already-equipped homework assignment.
    if character then
        for _, object in ipairs( character:GetChildren() ) do
            if isHomeworkTool(object) and not isHomeworkComplete( object ) then
                return object
            end
        end
    end
    if backpack then
        for _, object in ipairs( backpack:GetChildren() ) do
            if isHomeworkTool(object) and not isHomeworkComplete( object ) then
                return object
            end
        end
    end
    return nil
end
local function getHomeworkProgress( withQuest )
    if not withQuest then
        return nil, nil
    end
    local decorative = withQuest:FindFirstChild( "decorativethings" )
    local progress = decorative and decorative:FindFirstChild( "Progress" )
    if not progress then
        return nil, nil
    end
    local current, total = string.match( tostring( progress.Text or "" ), "(%d+)%s*/%s*(%d+)" )
    return tonumber(current), tonumber(total)
end
local function getCurrentHomeworkDirection( withQuest )
    if not withQuest then
        return nil
    end
    local recipe = withQuest:FindFirstChild( "recipe" )
    if not recipe then
        return nil
    end
    local best, bestX, bestY = nil, math.huge, math.huge

    -- CreateIcon() positions queue slots from left -> right. The game's
    -- press() checks only tbl_upv_1[1], so choose the leftmost card directly
    -- instead of creating and sorting a temporary table every input.
    for _, object in ipairs(recipe:GetChildren()) do
        if object:IsA("GuiObject")
            and object.Visible
            and HOMEWORK_DIRECTION_KEY[object.Name]
        then
            local x = object.AbsolutePosition.X
            local y = object.AbsolutePosition.Y

            if x < bestX - 1 or (math.abs(x - bestX) <= 1 and y < bestY) then
                best = object
                bestX = x
                bestY = y
            end
        end
    end

    if not best then return nil end
    return best.Name, best
end
local function sendHomeworkDirection( direction )
    local key = HOMEWORK_DIRECTION_KEY[ direction ]
    if not key then
        return false
    end
    local ok = pcall(function()
            VirtualInputManager: SendKeyEvent( true, key, false, game )
            task.wait( Config.Homework.KeyHold )
            VirtualInputManager: SendKeyEvent( false, key, false, game )
        end)
    return ok
end
local function equipHomeworkTool( tool )
    if not tool or not tool.Parent then
        return false
    end
    local character, humanoid = getCharacter()
    if not character or not humanoid then
        return false
    end
    if tool.Parent == character then
        return true
    end
    local backpack = LocalPlayer: FindFirstChildOfClass( "Backpack" )
    if tool.Parent ~= backpack then
        return false
    end
    local ok = pcall(function()
            humanoid:EquipTool( tool )
        end)
    if not ok then
        return false
    end
    local started = os.clock()
    while os.clock() - started < Config.Homework.EquipTimeout do
        if not tool.Parent then
            return false
        end
        if tool.Parent == character then
            return true
        end
        task.wait( Config.Homework.PollRate )
    end
    return tool.Parent == character
end
local function waitForHomeworkGuiReady( sessionId, tool )
    local started = os.clock()
    while os.clock() - started < Config.Homework.OpenTimeout do
        if ClassController.SessionId ~= sessionId then
            return false
        end
        if not tool or not tool.Parent or isHomeworkComplete( tool ) then
            return false
        end
        local _, withQuest, doHomework = getHomeworkGui()
        if withQuest and withQuest.Visible then
            return true
        end
        if doHomework and doHomework.Visible then
            return true
        end
        task.wait( Config.Homework.PollRate )
    end
    return false
end
local function openHomeworkMinigame( sessionId, tool )
    local _, withQuest, doHomework = getHomeworkGui()
    if withQuest and withQuest.Visible then
        return true
    end
    if not waitForHomeworkGuiReady( sessionId, tool ) then
        return false
    end
    _, withQuest, doHomework = getHomeworkGui()
    if withQuest and withQuest.Visible then
        return true
    end
    local button = doHomework and doHomework:FindFirstChild( "Button" )
    if not button or not button:IsA( "GuiButton" ) then
        Logger.Warn( "⚠️ [Homework] DoHomeworkButton.Button not found." )
        return false
    end
    -- RH4HomeworkLocalScript connects THIS exact TextButton to
    -- OpenGuiButton(). Firing the connection preserves its local u1
    -- assignment/state and lets the game's own MinigameStarted call run.
    local clicked = Utils.fireClick( button )
    -- Executor/obfuscator compatibility:
    -- some environments do not expose getconnections() reliably.
    -- If the direct connection-fire route fails, use the existing
    -- VirtualInputManager GUI click path instead.
    if not clicked then
        Logger.Debug( "📚 [Homework] getconnections click unavailable; trying GUI click fallback." )
        clicked = Utils.clickGuiObject( button )
    end
    if not clicked then
        Logger.Warn( "⚠️ [Homework] Could not activate Do Homework button using either click method." )
        return false
    end
    local openedAt = os.clock()
    while os.clock() - openedAt < Config.Homework.OpenTimeout do
        if ClassController.SessionId ~= sessionId then
            return false
        end
        if not tool or not tool.Parent or isHomeworkComplete( tool ) then
            return false
        end
        _, withQuest = getHomeworkGui()
        if withQuest and withQuest.Visible then
            return true
        end
        task.wait( Config.Homework.PollRate )
    end
    return false
end
local function waitForHomeworkProgress( sessionId, tool, previousProgress )
    local started = os.clock()
    while os.clock() - started < Config.Homework.ProgressTimeout do
        -- Do not use IsSessionActive() here after the final 18th press:
        -- the server may mark the tool Done immediately, which correctly
        -- makes CheckOverride() false before this local loop finishes.
        if ClassController.SessionId ~= sessionId then
            return false, previousProgress, false
        end
        if tool and isHomeworkComplete( tool ) then
            return true, 18, true
        end
        local _, withQuest = getHomeworkGui()
        if not withQuest or not withQuest.Visible then
            -- RH4HomeworkLocalScript hides WithQuest after the 18th correct
            -- input and fires Finished + MinigameStarted(false).
            return true, previousProgress, true
        end
        local current = getHomeworkProgress( withQuest )
        if current and current > previousProgress then
            return true, current, false
        end
        task.wait( Config.Homework.PollRate )
    end
    return false, previousProgress, false
end
function Homework:IsEnabled() return Config.Homework.Enabled end
function Homework:CheckOverride()
    local _, withQuest, doHomework = getHomeworkGui()
    if withQuest and withQuest.Visible then
        return true
    end
    -- DoHomeworkButton can remain as UI state; only treat it as an override
    -- while an actual unfinished HomeworkId Tool exists.
    local incomplete = findIncompleteHomeworkTool()
    if incomplete then
        return true
    end
    return false
end
function Homework:CanStart() return findIncompleteHomeworkTool() ~= nil or ( select( 2, getHomeworkGui() ) and select( 2, getHomeworkGui() ).Visible ) end
function Homework:Run( sessionId )
    Logger.Log( "\n==============================================" .. "\n📚 HOMEWORK AUTOMATION ACTIVE (REBUILT)" .. "\n==============================================" )
    while ClassController.SessionId == sessionId do
        local tool = findIncompleteHomeworkTool()
        if not tool then
            break
        end
        self.State.ActiveTool = tool
        self.State.ActiveHomeworkId = tool:GetAttribute( "HomeworkId" )
        Logger.Log( "📚 [Homework] Assignment: " .. tostring( tool.Name ) .. " | HomeworkId=" .. tostring( self.State.ActiveHomeworkId ) )
        -- ================================================================
        -- 1. EQUIP THE REAL HOMEWORK TOOL
        -- ================================================================
        if not equipHomeworkTool( tool ) then
            Logger.Warn( "⚠️ [Homework] Could not equip " .. tostring( tool.Name ) )
            break
        end
        -- ================================================================
        -- 2. OPEN DoHomeworkButton.Button
        -- ================================================================
        if not openHomeworkMinigame( sessionId, tool ) then
            Logger.Warn( "⚠️ [Homework] Homework minigame did not open." )
            break
        end
        local _, withQuest = getHomeworkGui()
        if not withQuest or not withQuest.Visible then
            break
        end
        local progress, total = getHomeworkProgress( withQuest )
        progress = progress or 0
        total = total or 18
        Logger.Log( "📝 [Homework] Minigame opened | " .. tostring(progress) .. "/" .. tostring(total) )
        -- ================================================================
        -- 3. FOLLOW THE SLIDING QUEUE ONE INPUT AT A TIME
        --
        -- RH4HomeworkLocalScript:
        --   press(direction)
        --      compares direction to tbl_upv_1[1]
        --      increments u3
        --      Progress:FireServer(...)
        --      Slide(...)
        --
        -- Therefore we DO NOT capture all four directions and blast them.
        -- We read ONLY the current leftmost card, submit it, wait for the
        -- game's Progress UI to acknowledge it, and then read the new queue.
        -- ================================================================
        local submitted = 0
        local failures = 0
        while ClassController.SessionId == sessionId and submitted < Config.Homework .MaxInputsPerAssignment do
            if isHomeworkComplete( tool ) then
                break
            end
            _, withQuest = getHomeworkGui()
            if not withQuest or not withQuest.Visible then
                break
            end
            progress, total = getHomeworkProgress( withQuest )
            progress = progress or 0
            total = total or 18
            if progress >= total then
                break
            end
            local direction = getCurrentHomeworkDirection( withQuest )
            if not direction then
                if not ClassController: Wait( sessionId, self, Config.Homework.PollRate ) then
                    break
                end
                continue
            end
            local before = progress
            Logger.Debug( "📚 [Homework] " .. tostring(before) .. "/" .. tostring(total) .. " -> " .. tostring(direction) )
            if not sendHomeworkDirection( direction ) then
                Logger.Warn( "⚠️ [Homework] Failed to send " .. tostring(direction) )
                break
            end
            submitted += 1
            local advanced, newProgress, finished = waitForHomeworkProgress( sessionId, tool, before )
            if finished then
                break
            end
            if advanced then
                failures = 0
                progress = newProgress
            else
                failures += 1
                Logger.Warn( "⚠️ [Homework] Progress did not advance after " .. tostring(direction) .. " | " .. tostring(before) .. "/" .. tostring(total) )
                if failures >= 3 then
                    Logger.Warn( "❌ [Homework] Stopping after 3 unacknowledged inputs." )
                    break
                end
            end
            -- The game's SlideTweenInfo is 0.2 seconds. This fixed gap keeps
            -- us from sampling the old card while it is still sliding out.
            if ClassController.SessionId ~= sessionId then
                break
            end
            task.wait( Config.Homework.InputDelay )
        end
        local finalProgress = 0
        _, withQuest = getHomeworkGui()
        if withQuest then
            finalProgress = select( 1, getHomeworkProgress( withQuest ) ) or 0
        end
        if isHomeworkComplete(tool) or not ( withQuest and withQuest.Visible ) or finalProgress >= 18 then
            Logger.Log( "✅ [Homework] Completed " .. tostring( tool.Name ) )
            if ClassController.PostHomeworkSpotSit and ClassController.PostHomeworkSpotSit.ArmAfterHomework then
                ClassController.PostHomeworkSpotSit:ArmAfterHomework(tool)
            end
        else
            Logger.Warn( "⚠️ [Homework] Assignment stopped at " .. tostring( finalProgress ) .. "/18" )
            break
        end
        -- Give the server a moment to set Done / move UI state before looking
        -- for another unfinished HomeworkId tool.
        task.wait(0.20)
    end
    self.State.ActiveTool = nil
    self.State.ActiveHomeworkId = nil
end
function Homework:Stop() self.State.ActiveTool = nil; self.State.ActiveHomeworkId = nil end
ClassController:Register( Homework )
end -- scope: Homework

-- ========================================================================
-- 📖 STUDY HALL MODULE
-- ========================================================================
do
local StudyHall = { ClassName = "Study Hall", UseSharedTimer = false, State = { IntroReadyAt = nil, SpawnMoveDone = false, Round = 0 } }
-- Exact card mapping from StudyHallLocal.
local STUDY_CARD_BY_ASSET = { ["135883583522799"] = { Name = "Backpack", Key = Enum.KeyCode.One }, ["127574325227693"] = { Name = "Unisus", Key = Enum.KeyCode.Two }, ["111192420346715"] = { Name = "Pen", Key = Enum.KeyCode.Three }, ["102150609356863"] = { Name = "Flower", Key = Enum.KeyCode.Four }, ["128066095795130"] = { Name = "Puppy", Key = Enum.KeyCode.Five } }
local function getStudyHallUI()
    local session = RH4Classes:FindFirstChild( "StudyHallCramSession" )
    if not session then
        return nil
    end
    local studying = session:FindFirstChild( "Studying" )
    local answerTime = session:FindFirstChild( "AnswerTime" )
    local timer = session:FindFirstChild( "Timer" )
    return session, studying, answerTime, timer
end
local function isGuiVisible(gui)
    if not gui then
        return false
    end
    local visible = false
    pcall(function()
        visible = gui.Visible
    end)
    return visible
end
local function getStudyHallTimeRemaining()
    local _, _, _, timer = getStudyHallUI()
    if not timer then
        return nil
    end
    local seconds = string.match( tostring( timer.Text or "" ), "(%d+)%s*s" )
    return seconds and tonumber(seconds) or nil
end
local function readStudyHallSequence()
    local _, studying = getStudyHallUI()
    local sequence = {}
    if not studying then
        return sequence
    end
    local flashcards = studying:FindFirstChild( "FlashcardsToMemorize" )
    if not flashcards then
        return sequence
    end
    for index = 1, 8 do
        local slot = flashcards:FindFirstChild( tostring(index) )
        if slot and isGuiVisible(slot) then
            local icon = slot:FindFirstChild( "Icon" )
            if icon then
                local assetId = string.match( tostring( icon.Image or "" ), "(%d+)" )
                local mapped = assetId and STUDY_CARD_BY_ASSET[ assetId ] or nil
                if mapped then
                    table.insert( sequence, { Name = mapped.Name, Key = mapped.Key, Asset = assetId } )
                end
            end
        end
    end
    return sequence
end
local function sequenceToText( sequence )
    local names = {}
    for _, card in ipairs( sequence ) do
        table.insert( names, card.Name )
    end
    return table.concat( names, " > " )
end
local function sendStudyHallKey( keyCode ) local ok = pcall(function() VirtualInputManager: SendKeyEvent( true, keyCode, false, game ); task.wait( Config.StudyHall.KeyHold ); VirtualInputManager: SendKeyEvent( false, keyCode, false, game ); end); return ok end
local function waitForStudyHallState( sessionId, predicate, timeout )
    local started = os.clock()
    while os.clock() - started < timeout do
        if not ClassController: IsSessionActive( sessionId, StudyHall ) then
            return false
        end
        local ok, result = pcall( predicate )
        if ok and result then
            return true
        end
        task.wait( Config.StudyHall.PollRate )
    end
    return false
end
local function doStudyHallSpawnMove()
    local key = Config.StudyHall.SpawnMoveKey or Enum.KeyCode.W
    local presses = Config.StudyHall.SpawnMovePresses or 2
    local pressDuration = Config.StudyHall.SpawnMovePressDuration or 0.18
    local gap = Config.StudyHall.SpawnMoveGap or 0.08
    local ok = pcall(function()
            for index = 1, presses do
                VirtualInputManager: SendKeyEvent( true, key, false, game )
                task.wait( pressDuration )
                VirtualInputManager: SendKeyEvent( false, key, false, game )
                if index < presses then
                    task.wait( gap )
                end
            end
        end)
    -- Always make sure W is released even if the input sequence errors.
    pcall(function()
        VirtualInputManager: SendKeyEvent( false, key, false, game )
    end)
    if ok then
        Logger.Log( "🚶 [StudyHall] Pressed W " .. tostring(presses) .. "x after teleport to trigger the class zone/UI." )
    else
        Logger.Warn( "⚠️ [StudyHall] Could not perform post-teleport W movement." )
    end
    return ok
end
function StudyHall:IsEnabled() return Config.StudyHall.Enabled end
function StudyHall:CanStart()
    -- ClassController only reaches this module while CurrentClass matches
    -- "Study Hall". Immediately perform one real forward movement after the
    -- schedule teleport, before requiring StudyHallCramSession to be active.
    if not self.State.SpawnMoveDone then
        self.State.SpawnMoveDone = true
        doStudyHallSpawnMove()
        self.State.IntroReadyAt = os.clock() + Config.StudyHall.IntroDelay
        Logger.Log( "⏳ [StudyHall] Waiting " .. tostring( Config.StudyHall.IntroDelay ) .. "s after movement for class intro..." )
        return false
    end
    if not self.State.IntroReadyAt then
        self.State.IntroReadyAt = os.clock() + Config.StudyHall.IntroDelay
        return false
    end
    if os.clock() < self.State.IntroReadyAt then
        return false
    end
    local session, studying, answerTime = getStudyHallUI()
    if not session or not studying or not answerTime then
        -- Keep waiting. Do NOT reset SpawnMoveDone/IntroReadyAt here,
        -- otherwise the script would repeatedly press W if the UI is late.
        return false
    end
    return isGuiVisible( session )
end
function StudyHall:ShouldStayActive()
    local session = getStudyHallUI()
    if not session then
        return false
    end
    local remaining = getStudyHallTimeRemaining()
    if remaining and remaining <= 0 then
        return false
    end
    return true
end
function StudyHall:Run( sessionId )
    Logger.Log( "\n==============================================" .. "\n📖 STUDY HALL AUTOMATION ACTIVE" .. "\n==============================================" )
    self.State.Round = 0
    while ClassController: IsSessionActive( sessionId, self ) do
        local session, studying, answerTime = getStudyHallUI()
        if not session or not studying or not answerTime then
            if not ClassController: Wait( sessionId, self, Config.StudyHall.PollRate ) then
                break
            end
            continue
        end
        -- ================================================================
        -- STUDYING PHASE
        -- ================================================================
        if isGuiVisible( studying ) then
            local sequence = readStudyHallSequence()
            -- SetupNewRound() can make Studying visible a frame before every
            -- FlashcardsToMemorize slot has received its image.
            if #sequence == 0 then
                if not ClassController: Wait( sessionId, self, Config.StudyHall.PollRate ) then
                    break
                end
                continue
            end
            self.State.Round += 1
            Logger.Log( "🧠 [StudyHall] Round " .. tostring( self.State.Round ) .. " | " .. sequenceToText( sequence ) )
            -- The decompiled StudyHallLocal binds Enter/Return to Ready().
            sendStudyHallKey( Enum.KeyCode.Return )
            local enteredAnswerMode = waitForStudyHallState( sessionId, function()
                        local _, _, answer = getStudyHallUI()
                        return answer and isGuiVisible( answer )
                    end, Config.StudyHall.ReadyTimeout )
            -- Fallback: if the keyboard binding wasn't ready yet, invoke the
            -- same local Ready button the game connects to Ready().
            if not enteredAnswerMode then
                local ready = studying: FindFirstChild( "Ready" )
                local button = ready and ready:FindFirstChild( "Button" )
                if button then
                    Utils.fireClick( button )
                end
                enteredAnswerMode = waitForStudyHallState( sessionId, function()
                            local _, _, answer = getStudyHallUI()
                            return answer and isGuiVisible( answer )
                        end, Config.StudyHall.ReadyTimeout )
            end
            if not enteredAnswerMode then
                Logger.Warn( "⚠️ [StudyHall] AnswerTime did not open." )
                if not ClassController: Wait( sessionId, self, Config.StudyHall.PollRate ) then
                    break
                end
                continue
            end
            -- ============================================================
            -- ANSWERING PHASE
            --
            -- StudyHallLocal maps:
            --   1 = Backpack
            --   2 = Unisus
            --   3 = Pen
            --   4 = Flower
            --   5 = Puppy
            --
            -- Sending the normal number keys lets the game's own Input()
            -- and CheckAnswer() functions validate the sequence and send
            -- "Right"/"Wrong" to StudyHallRemote itself.
            -- ============================================================
            for _, card in ipairs( sequence ) do
                if not ClassController: IsSessionActive( sessionId, self ) then
                    return
                end
                sendStudyHallKey( card.Key )
                if not ClassController: Wait( sessionId, self, Config.StudyHall.KeyDelay ) then
                    return
                end
            end
            -- CheckAnswer() waits 0.5s on a correct result and then
            -- SetupNewRound() returns to Studying. Wait for that transition
            -- instead of blindly assuming a fixed round duration.
            waitForStudyHallState( sessionId, function()
                    local _, study = getStudyHallUI()
                    return study and isGuiVisible( study )
                end, Config.StudyHall.RoundTimeout )
        -- ================================================================
        -- ANSWER MODE ALREADY OPEN
        --
        -- Normally this state is only entered after we have saved a sequence.
        -- If the module happens to attach mid-round, wait for the game to
        -- return to Studying rather than guessing an unknown answer.
        -- ================================================================
        elseif isGuiVisible( answerTime ) then
            if not ClassController: Wait( sessionId, self, Config.StudyHall.PollRate ) then
                break
            end
        else
            if not ClassController: Wait( sessionId, self, Config.StudyHall.PollRate ) then
                break
            end
        end
    end
end
function StudyHall:Stop()
    self.State.IntroReadyAt = nil
    self.State.SpawnMoveDone = false
    self.State.Round = 0
    -- Safety release in case the class changed during the movement nudge.
    pcall(function()
        VirtualInputManager: SendKeyEvent( false, Config.StudyHall.SpawnMoveKey or Enum.KeyCode.W, false, game )
    end)
end
ClassController:Register( StudyHall )
end -- scope: StudyHall

-- ========================================================================
-- 🏊 SWIM SPINNER MODULE
--
-- SpinnerLocal marks every dangerous spinner BasePart with the "Boop"
-- attribute and uses that part's Touched event to knock the local character
-- away.  This module therefore does NOT disable CanCollide (we still need
-- the pillar to support the player).  Instead it temporarily disables
-- CanTouch on the character's direct BaseParts while jumping.

-- ========================================================================
do
local SwimSpinner = { ClassName = "Swim Spinner",
    -- Start from CurrentClass itself. The Spinner model is created dynamically
    -- later, so the module can safely wait through the intro without relying
    -- on the shared class timer.
    UseSharedTimer = false, State = { Spinner = nil, BoopParts = {}, DescendantAddedConnection = nil, TouchShieldActive = false, TouchShieldStartedAt = 0, SavedCanTouch = {}, TouchShieldCharacter = nil, Armed = true, LastJumpAt = -math.huge } }
local function getSwimSpinnerModel() local minigame = Workspace:FindFirstChild( "JumpingPoolMinigame" ); return minigame and minigame:FindFirstChild( "Spinner" ) or nil end
local function isBoopPart(object) return object and object:IsA("BasePart") and object:GetAttribute("Boop") ~= nil end
local function addSwimBoopPart(object)
    if not isBoopPart(object) then
        return
    end
    SwimSpinner.State.BoopParts[object] = true
    Logger.Debug( "🏊 [SwimSpinner] Tracking Boop part: " .. object:GetFullName() )
end
local function disconnectSwimSpinnerWatcher()
    local connection = SwimSpinner.State .DescendantAddedConnection
    if connection then
        Runtime.Disconnect(connection)
    end
    SwimSpinner.State .DescendantAddedConnection = nil
end
local function attachSwimSpinner(spinner)
    if SwimSpinner.State.Spinner == spinner then
        return
    end
    disconnectSwimSpinnerWatcher()
    SwimSpinner.State.Spinner = spinner
    table.clear(SwimSpinner.State.BoopParts)
    if not spinner then
        return
    end
    for _, object in ipairs( spinner:GetDescendants() ) do
        addSwimBoopPart( object )
    end
    SwimSpinner.State .DescendantAddedConnection = Runtime.Connect(spinner.DescendantAdded, function(object)
                addSwimBoopPart( object )
            end)
    Logger.Debug( "🏊 [SwimSpinner] Spinner attached with " .. tostring( (function()
                local count = 0
                for _ in pairs( SwimSpinner.State.BoopParts ) do
                    count += 1
                end
                return count
            end)() ) .. " Boop part(s)." )
end
local function getPointToPartSurfaceDistance( worldPosition, part )
    if not part or not part.Parent then
        return math.huge, math.huge
    end
    local localPoint = part.CFrame: PointToObjectSpace( worldPosition )
    local half = part.Size * 0.5
    local closestLocal = Vector3.new( math.clamp( localPoint.X, -half.X, half.X ), math.clamp( localPoint.Y, -half.Y, half.Y ), math.clamp( localPoint.Z, -half.Z, half.Z ) )
    local closestWorld = part.CFrame: PointToWorldSpace( closestLocal )
    local offset = worldPosition - closestWorld
    return offset.Magnitude, math.abs( offset.Y )
end
local function getClosestSwimThreat( rootPart )
    local closestPart = nil
    local closestDistance = math.huge
    local closestVerticalGap = math.huge
    for part in pairs( SwimSpinner.State.BoopParts ) do
        if not isBoopPart(part) or not part:IsDescendantOf( Workspace ) then
            SwimSpinner.State .BoopParts[part] = nil
            continue
        end
        local distance, verticalGap = getPointToPartSurfaceDistance( rootPart.Position, part )
        if distance < closestDistance then
            closestPart = part
            closestDistance = distance
            closestVerticalGap = verticalGap
        end
    end
    return closestPart, closestDistance, closestVerticalGap
end
local function applySwimTouchShield( character )
    if not character then
        return
    end
    for _, object in ipairs( character:GetChildren() ) do
        if object:IsA("BasePart") then
            if SwimSpinner.State .SavedCanTouch[object] == nil then
                SwimSpinner.State .SavedCanTouch[object] = object.CanTouch
            end
            pcall(function()
                object.CanTouch = false
            end)
        end
    end
end
local function enableSwimTouchShield(character)
    if SwimSpinner.State.TouchShieldActive
        and SwimSpinner.State.TouchShieldCharacter == character
    then
        return
    end

    if SwimSpinner.State.TouchShieldActive then
        for part, originalCanTouch in pairs(SwimSpinner.State.SavedCanTouch) do
            if part and part.Parent then
                pcall(function() part.CanTouch = originalCanTouch end)
            end
        end
    end

    table.clear(SwimSpinner.State.SavedCanTouch)
    SwimSpinner.State.TouchShieldStartedAt = os.clock()
    SwimSpinner.State.TouchShieldActive = true
    SwimSpinner.State.TouchShieldCharacter = character
    applySwimTouchShield(character)
    Logger.Debug("🛡️ [SwimSpinner] Touch shield ON.")
end
local function disableSwimTouchShield()
    if not SwimSpinner.State .TouchShieldActive then
        return
    end
    for part, originalCanTouch in pairs( SwimSpinner.State .SavedCanTouch ) do
        if part and part.Parent then
            pcall(function()
                part.CanTouch = originalCanTouch
            end)
        end
    end
    table.clear(SwimSpinner.State.SavedCanTouch)
    SwimSpinner.State.TouchShieldCharacter = nil
    SwimSpinner.State .TouchShieldActive = false
    SwimSpinner.State .TouchShieldStartedAt = 0
    Logger.Debug( "🛡️ [SwimSpinner] Touch shield OFF." )
end
local function isSwimGrounded( humanoid )
    if not humanoid then
        return false
    end
    local state = humanoid:GetState()
    if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.FallingDown then
        return false
    end
    return humanoid.FloorMaterial ~= Enum.Material.Air
end
local function performSwimJump( humanoid, character )
    enableSwimTouchShield( character )
    SwimSpinner.State.Armed = false
    SwimSpinner.State.LastJumpAt = os.clock()
    local ok = pcall(function()
            humanoid.Jump = true
            humanoid:ChangeState( Enum.HumanoidStateType.Jumping )
        end)
    if ok then
        Logger.Debug( "🏊 [SwimSpinner] Threat close -> jump." )
    else
        Logger.Warn( "⚠️ [SwimSpinner] Failed to trigger jump." )
    end
    return ok
end
function SwimSpinner:IsEnabled() return Config.SwimSpinner.Enabled end
function SwimSpinner:CanStart() return true end
function SwimSpinner:Run( sessionId )
    Logger.Debug( "🏊 [SwimSpinner] Automation active." )
    self.State.Armed = true
    self.State.LastJumpAt = -math.huge
    while ClassController: IsSessionActive( sessionId, self ) do
        local character, humanoid, rootPart = getCharacter()
        if not character or not humanoid or not rootPart then
            if not ClassController: Wait( sessionId, self, Config.SwimSpinner .PollRate ) then
                break
            end
            continue
        end
        local spinner = getSwimSpinnerModel()
        if spinner ~= self.State.Spinner then
            attachSwimSpinner( spinner )
        end
        if self.State .TouchShieldActive then
            enableSwimTouchShield( character )
        end
        local threatPart, threatDistance, verticalGap = getClosestSwimThreat( rootPart )
        local now = os.clock()
        -- Restore touch as soon as the dangerous bar has moved away, while
        -- keeping a short minimum protected window around the actual jump.
        if self.State .TouchShieldActive then
            local protectedFor = now - self.State .TouchShieldStartedAt
            local threatClear = not threatPart or threatDistance >= Config.SwimSpinner .ClearDistance
            if protectedFor >= Config.SwimSpinner .MinTouchOff and threatClear then
                disableSwimTouchShield()
            elseif protectedFor >= Config.SwimSpinner .MaxTouchOff then
                -- Failsafe: never leave CanTouch disabled indefinitely.
                disableSwimTouchShield()
            end
        end
        -- Rearm only after the previous bar has clearly passed.
        if not self.State.Armed and not self.State .TouchShieldActive then
            local clear = not threatPart or threatDistance >= Config.SwimSpinner .ClearDistance
            if clear and now - self.State.LastJumpAt >= Config.SwimSpinner .JumpCooldown then
                self.State.Armed = true
            end
        end
        local threatClose = threatPart and threatDistance <= Config.SwimSpinner .TriggerDistance and verticalGap <= Config.SwimSpinner .MaxVerticalGap
        if self.State.Armed and threatClose and isSwimGrounded( humanoid ) and now - self.State.LastJumpAt >= Config.SwimSpinner .JumpCooldown then
            Logger.Debug( "🏊 [SwimSpinner] " .. threatPart.Name .. " | surface=" .. string.format( "%.2f", threatDistance ) .. " | vertical=" .. string.format( "%.2f", verticalGap ) )
            performSwimJump( humanoid, character )
        end
        if not ClassController: Wait( sessionId, self, Config.SwimSpinner.PollRate ) then
            break
        end
    end
end
function SwimSpinner:Stop() disableSwimTouchShield(); disconnectSwimSpinnerWatcher(); self.State.Spinner = nil; table.clear(self.State.BoopParts); self.State.Armed = true; self.State.LastJumpAt = -math.huge end
ClassController:Register( SwimSpinner )
end -- scope: SwimSpinner

-- ========================================================================
-- 📝 ENGLISH CLASS MODULE
-- ========================================================================
do
local English = { ClassName = "English", UseSharedTimer = false, State = { IntroReadyAt = nil, AnsweredSignature = nil, LastUnknownQuestion = nil } }
local EnglishClassRemote = ReplicatedStorage:WaitForChild( "EnglishClassRemote", 10 )
local EnglishCorrectByQuestion = {}
local EnglishCorrectAnswerSet = {}
local ENGLISH_EXTRA_QUESTIONS = {
    {"The diligent student always showed great ___________ in her studies.", "Perseverance"},
    {"The engineer's precise ___________ ensured the bridge was safe for everyone.", "Calculations"},
    {"I didn't give up ______ I learned how to spell the word.", "Until"},
    {"It was an _______ mistake.", "Amateur"},
    {"I'm going to win this ________!", "Argument"},
    {"I'm going to study in the _______.", "Library"},
    {"Valentines day is on ________ 14th.", "February"},
    {"A good host knows how to ___________ their guests.", "Accommodate"},
    {"It was so ____________.", "Embarrassing"},
    {"I wanted another piece of cake, because I love _______.", "Dessert"},
    {"I accidently bit my ______.", "Tongue"},
    {"That is ______ being crazy for one day.", "Enough"},
    {"_________ comes after Tuesday.", "Wednesday"},
    {"The sky is _________ today.", "Beautiful"},
    {"We'll have to wait _____ tomorrow.", "Until"},
    {"The chameleon went into __________ to protect itself.", "Camouflage"},
    {"I had drank ____ of soda at the party.", "a lot"},
    {"It's _________ that my kitten loves to chase her own tail.", "Apparent"},
    {"The ___________ is everything around us, like the air, trees, and animals.", "Environment"},
    {"The _______ of noise in the early morning was calming, as if the world was taking a deep, peaceful breath.", "Absence"},
    {"I was _________ finished with my homework when my dog jumped on the desk and knocked everything over!", "Basically"},
    {"She is __________ the happiest when she's surrounded by her friends and family.", "Definitely"},
    {"We're going to the beach ________.", "Tomorrow"},
    {"I marked the entire month on my ________ with smiley faces, because every day feels like a fun new adventure!", "Calendar"},
    {"The _________ in her eyes was contagious, inspiring everyone around her.", "Curiosity"},
    {"The fairy flew into the room wearing a _________ sparkling dress.", "Glamorous"},
    {"I'm so ________ for my friends who always make me laugh.", "Grateful"},
    {"I still can't believe what ________ when the puppy found the pile of pillows and decided it was his new bed!", "Happened"},
    {"They got an ________ medal for being a good helper.", "Honorary"},
    {"The two puppies are _______ in size and color.", "Similar"},
    {"The artist's _____ painting made everyone smile because it was so unique and fun.", "Weird"},
    {"It took her by ________.", "Surprise"},
    {"They had a __________ shopping trip.", "Successful"},
    {"Oracas are very ___________ animals.", "Intelligent"},
    {"I got my drivers _______ today!", "License"},
    {"An interesting thought ________ to her.", "Occurred"},
    {"His ________ joke made everyone giggle.", "Humorous"},
    {"The students left the room __________ after the bell rang.", "Immediately"},
    {"Please don't _________ during the movie.", "Interrupt"},
    {"The nature fairy has a lot of _________ about animals.", "Knowledge"},
    {"The __________ lit up the sky during the storm.", "Lightning"},
    {"Her bright pink dress was very __________ at the party.", "Noticeable"},
    {"We celebrated the special ________ with a big party.", "Occasion"},
    {"Her __________ efforts finally paid off when she won the race.", "Persistent"},
    {"He gave me a _____ of pie.", "Piece"},
    {"Always ________ to finish all of your school work.", "Remember"},
    {"She will _______ many gifts for her birthday.", "Receive"},
    {"Ice fairies show great __________ to the cold weather.", "Resistance"},
    {"We need to ________ the recycling from the trash.", "Separate"},
    {"He has a ________ to be late for class.", "Tendency"},
    {"We wanted to go to the park, but ____________, it started raining.", "Unfortunately"},
    {"Her explanation finally made _____ to me.", "Sense"},
    {"The dog gave a _______ bark at the stranger.", "Vicious"},
    {"I will follow you ________ you go.", "Wherever"},
    {"My dog stood _____ at the door when he heard a knock.", "Guard"},
    {"The princess invited her best ______ to the royale ball.", "Friend"},
    {"The place felt ________ as soon as I walked in.", "Familiar"},
    {"The mermaid's _________ was a secret, known only to skip the wait.", "Existence"},
    {"The rain will _________ by afternoon.", "Disappear"},
    {"She __________ forgot about the homework assignment.", "Completely"},
    {"He placed the books in the correct ________.", "Category"},
    {"The _________ of the story was full of magic and wonder.", "Beginning"},
    {"Her __________ changed after the makeover.", "Appearance"},
    {"Please help me _______ all of my goals this year.", "Achieve"},
    {"The dancer moved with a perfect ________ that captivated the audience.", "Rhythm"},
    {"Her desk was cluttered with _________ items, making it hard to find anything.", "Miscellaneous"},
    {"He made a ________ effort to help his friend in need.", "Valiant"},
    {"The young musician's ___________ performance left the audience in awe.", "Mesmerizing"},
}
local function normalizeEnglishQuestion(text) text = tostring( text or "" ); text = string.gsub( text, "^%s+", "" ); text = string.gsub( text, "%s+$", "" ); text = string.gsub( text, "%s+", " " ); return string.lower( text ) end
local function normalizeEnglishAnswer(text) text = tostring( text or "" ); text = string.gsub( text, "^%s+", "" ); text = string.gsub( text, "%s+$", "" ); return text end
local function buildEnglishAnswerDatabase()
    table.clear(EnglishCorrectByQuestion)
    table.clear(EnglishCorrectAnswerSet)

    local count = 0

    local function addRows(rows)
        if type(rows) ~= "table" then return end

        for _, row in ipairs(rows) do
            if type(row) == "table"
                and type(row[1]) == "string"
                and type(row[2]) == "string"
            then
                local questionKey = normalizeEnglishQuestion(row[1])
                local correctAnswer = normalizeEnglishAnswer(row[2])

                if questionKey ~= "" and correctAnswer ~= "" then
                    if EnglishCorrectByQuestion[questionKey] == nil then
                        count += 1
                    end

                    EnglishCorrectByQuestion[questionKey] = correctAnswer
                    EnglishCorrectAnswerSet[correctAnswer] = true
                end
            end
        end
    end

    -- Load the game's older built-in bank when available.
    local englishGui = RH4Classes:FindFirstChild("EnglishClass")
    local moduleScript = englishGui and englishGui:FindFirstChild("OLD_EnglishQuestions")

    if moduleScript and moduleScript:IsA("ModuleScript") then
        local ok, questions = pcall(require, moduleScript)

        if ok and type(questions) == "table" then
            addRows(questions)
        else
            Logger.Debug("⚠️ [English] Could not require OLD_EnglishQuestions; using extra bank.")
        end
    else
        Logger.Debug("⚠️ [English] OLD_EnglishQuestions module not found; using extra bank.")
    end

    -- User-supplied August 2026 additions. Added LAST so exact updated
    -- question text/answers take precedence over any older duplicate.
    addRows(ENGLISH_EXTRA_QUESTIONS)

    Logger.Debug(
        "📝 [English] Loaded "
        .. tostring(count)
        .. " unique question answers (including "
        .. tostring(#ENGLISH_EXTRA_QUESTIONS)
        .. " supplied additions)."
    )

    return count > 0
end

local function getEnglishUI()
    local englishGui = RH4Classes:FindFirstChild( "EnglishClass" )
    if not englishGui then
        return nil
    end
    local frame = englishGui:FindFirstChild( "Frame" )
    return englishGui, frame
end
local function isEnglishGuiEnabled( englishGui )
    if not englishGui then
        return false
    end
    local active = false
    pcall(function()
        if englishGui:IsA( "LayerCollector" ) then
            active = englishGui.Enabled
        elseif englishGui:IsA( "GuiObject" ) then
            active = englishGui.Visible
        else
            -- SurfaceGui / BillboardGui are LayerCollectors, but keep a
            -- generic fallback in case Royale High changes the container.
            active = englishGui.Enabled ~= false
        end
    end)
    return active
end
local function getEnglishChoices( frame )
    local choices = {}
    if not frame then
        return choices
    end
    for _, letter in ipairs({ "A", "B", "C", "D" }) do
        local button = frame:FindFirstChild( letter )
        local answerValue = button and button:FindFirstChild( "Answer" )
        if answerValue and answerValue:IsA( "StringValue" ) then
            table.insert( choices, { Letter = letter, Button = button, Answer = normalizeEnglishAnswer( answerValue.Value ) } )
        end
    end
    return choices
end
local function getEnglishQuestionState()
    local englishGui, frame = getEnglishUI()
    if not englishGui or not frame then
        return nil
    end
    local questionLabel = frame:FindFirstChild( "question" )
    local welcomeLabel = frame:FindFirstChild( "welcome" )
    local questionText = questionLabel and tostring( questionLabel.Text or "" ) or ""
    local welcomeText = welcomeLabel and tostring( welcomeLabel.Text or "" ) or ""
    local choices = getEnglishChoices( frame )
    if questionText == "" or #choices == 0 then
        return { Gui = englishGui, Frame = frame, Question = questionText, Welcome = welcomeText, Choices = choices, Active = false }
    end
    -- run_timer() changes welcome to:
    -- "Choose the correctly spelled answer within (N) seconds."
    local active = string.find( string.lower( welcomeText ), "choose the correctly spelled answer", 1, true ) ~= nil
    return { Gui = englishGui, Frame = frame, Question = questionText, Welcome = welcomeText, Choices = choices, Active = active }
end
local function getEnglishQuestionSignature( state )
    if not state then
        return nil
    end
    local parts = { normalizeEnglishQuestion( state.Question ) }
    for _, choice in ipairs( state.Choices or {} ) do
        table.insert( parts, choice.Letter .. "=" .. choice.Answer )
    end
    return table.concat( parts, "|" )
end
local function solveEnglishQuestion( state )
    if not state then
        return nil, nil
    end
    local questionKey = normalizeEnglishQuestion( state.Question )
    -- Preferred path: exact question -> correct answer from the game's own
    -- OLD_EnglishQuestions ModuleScript.
    local correct = EnglishCorrectByQuestion[ questionKey ]
    if correct then
        for _, choice in ipairs( state.Choices ) do
            if choice.Answer == correct then
                return correct, choice.Letter
            end
        end
    end
    -- Conservative fallback for updated text:
    -- only answer if EXACTLY ONE displayed choice is in the known set of
    -- correct spellings. If there is ambiguity, do not guess.
    local candidate = nil
    local candidateLetter = nil
    local matches = 0
    for _, choice in ipairs( state.Choices ) do
        if EnglishCorrectAnswerSet[ choice.Answer ] then
            matches += 1
            candidate = choice.Answer
            candidateLetter = choice.Letter
        end
    end
    if matches == 1 then
        return candidate, candidateLetter
    end
    return nil, nil
end
function English:IsEnabled() return Config.English.Enabled end
function English:CanStart()
    local englishGui, frame = getEnglishUI()
    if not englishGui or not frame then
        self.State.IntroReadyAt = nil
        return false
    end
    -- Campus 4 teleports into English first, then runs its intro/countdown.
    -- Start only after the same six-second gate used for the other classes.
    if not self.State.IntroReadyAt then
        self.State.IntroReadyAt = os.clock() + Config.English.IntroDelay
        Logger.Log( "⏳ [English] Waiting " .. tostring( Config.English.IntroDelay ) .. "s for class intro..." )
        return false
    end
    if os.clock() < self.State.IntroReadyAt then
        return false
    end
    return isEnglishGuiEnabled( englishGui )
end
function English:ShouldStayActive() local englishGui = getEnglishUI(); return englishGui ~= nil end
function English:Run( sessionId )
    Logger.Log( "\n==============================================" .. "\n📝 ENGLISH AUTOMATION ACTIVE" .. "\n==============================================" )
    if not EnglishClassRemote then
        Logger.Warn( "❌ [English] EnglishClassRemote missing." )
        return
    end
    if next( EnglishCorrectByQuestion ) == nil then
        buildEnglishAnswerDatabase()
    end
    self.State.AnsweredSignature = nil
    self.State.LastUnknownQuestion = nil
    while ClassController: IsSessionActive( sessionId, self ) do
        local state = getEnglishQuestionState()
        if not state or not state.Active then
            -- A non-active interval separates Result/ClassEnd/new Start.
            -- Clear this so the same exact question can be answered again
            -- later if Royale High happens to repeat it.
            self.State.AnsweredSignature = nil
            if not ClassController: Wait( sessionId, self, Config.English.PollRate ) then
                break
            end
            continue
        end
        local signature = getEnglishQuestionSignature( state )
        if signature and signature ~= self.State.AnsweredSignature then
            local answer, letter = solveEnglishQuestion( state )
            if answer then
                -- Do not fire on the exact frame the question appears.
                if not ClassController: Wait( sessionId, self, Config.English.AnswerDelay ) then
                    break
                end
                -- Re-read immediately before submitting in case Start changed.
                local freshState = getEnglishQuestionState()
                local freshSignature = getEnglishQuestionSignature( freshState )
                if freshState and freshState.Active and freshSignature == signature then
                    local freshAnswer, freshLetter = solveEnglishQuestion( freshState )
                    if freshAnswer == answer then
                        local ok, err = pcall(function()
                                EnglishClassRemote: FireServer( answer )
                            end)
                        if ok then
                            self.State.AnsweredSignature = signature
                            Logger.Log( "✅ [English] " .. tostring( freshLetter or letter ) .. ". " .. tostring( answer ) )
                        else
                            Logger.Warn( "❌ [English] FireServer failed: " .. tostring(err) )
                        end
                    end
                end
            elseif self.State.LastUnknownQuestion ~= state.Question then
                self.State.LastUnknownQuestion = state.Question
                Logger.Debug("⚠️ [English] No unambiguous answer found for: " .. tostring( state.Question ) )
            end
        end
        if not ClassController: Wait( sessionId, self, Config.English.PollRate ) then
            break
        end
    end
end
function English:Stop() self.State.IntroReadyAt = nil; self.State.AnsweredSignature = nil; self.State.LastUnknownQuestion = nil end
-- Build once up front if the module already exists.
buildEnglishAnswerDatabase()
ClassController:Register( English )
end -- scope: English

-- ========================================================================
-- 🛒 STUDENT STORE RUSH MODULE
-- ========================================================================
local ShoppingRush = { ClassName = "Student Store Rush!", UseSharedTimer = false }
ShoppingRush.State = { ActiveHeader = nil, WaitingForFreshList = false, PreviousListSignature = nil, ItemAttempts = {}, PendingCursor = 1 }
local ShoppingCache = { Objects = {}, Remotes = {}, ClickParts = {}, SignatureParts = {} }
local function normalizeShoppingName(text) text = tostring(text or ""); text = string.lower(text); text = string.gsub(text, "<.->", ""); text = string.gsub(text, "&", "and"); text = string.gsub(text, "[^%w]", ""); return text end
local function getShoppingUI()
    local minigame = RH4Classes:FindFirstChild("ShoppingMinigame")
    if not minigame then return nil end
    local list = minigame:FindFirstChild("List")
    local container = list and list:FindFirstChild("ShoppingContainer")
    local headerLabel = list and list:FindFirstChild("ShoppingHeader")
    return minigame, list, container, headerLabel
end
local function getShoppingHeaderText()
    local _, _, _, header = getShoppingUI()
    if not header then return "" end
    return string.gsub(string.gsub(tostring(header.Text or ""), "^%s+", ""), "%s+$", "")
end
local function parseShoppingCellText(rawText)
    local text = string.gsub(string.gsub(string.gsub(tostring(rawText or ""), "<.->", ""), "^%s+", ""), "%s+$", "")
    if text == "" then return nil end
    local got = tonumber(string.match(text, "%((%d+)%)%s*$")) or 0
    text = string.gsub(text, "%s*%(%d+%)%s*$", "")
    local need = tonumber(string.match(text, "%s+[xX](%d+)%s*$")) or 1
    local itemName = string.gsub(string.gsub(text, "%s+[xX]%d+%s*$", ""), "^%s+", ""); itemName = string.gsub(itemName, "%s+$", "")
    return { Item = itemName, Need = need, Got = got, Remaining = math.max(need - got, 0) }
end
local function readShoppingList()
    local _, _, container = getShoppingUI()
    local entries = {}
    if not container then return entries end
    for _, child in ipairs(container:GetChildren()) do
        local index = tonumber(string.match(child.Name, "^cell(%d+)$"))
        if index then
            local objectLabel, checkmark = child:FindFirstChild("ShoppingObject"), child:FindFirstChild("Checkmark")
            if objectLabel and objectLabel:IsA("TextLabel") then
                local parsed = parseShoppingCellText(objectLabel.Text)
                if parsed then
                    local completed = (checkmark and checkmark.Visible) or string.find(tostring(objectLabel.Text), "<s>", 1, true)
                    parsed.CellIndex = index; parsed.Cell = child; parsed.Completed = completed
                    if completed then parsed.Remaining = 0 end
                    table.insert(entries, parsed)
                end
            end
        end
    end
    table.sort(entries, function(a, b) return a.CellIndex < b.CellIndex end)
    return entries
end
local function getShoppingListSignature(entries)
    local parts = ShoppingCache.SignatureParts
    table.clear(parts)

    for _, entry in ipairs(entries or {}) do
        table.insert(parts, entry.CellIndex .. "|" .. entry.Item .. "|" .. entry.Remaining)
    end

    return table.concat(parts, "||")
end
local function findShoppingObject(itemName)
    local norm = normalizeShoppingName(itemName)
    if ShoppingCache.Objects[norm] then return ShoppingCache.Objects[norm] end
    local folder = Workspace:FindFirstChild("ShoppingClass") and Workspace.ShoppingClass:FindFirstChild("ShoppingObjects")
    if not folder then return nil end
    for _, child in ipairs(folder:GetDescendants()) do
        if normalizeShoppingName(child.Name) == norm then ShoppingCache.Objects[norm] = child return child end
    end
    return nil
end
local function findShoppingRemote(itemName)
    local norm = normalizeShoppingName(itemName)
    if ShoppingCache.Remotes[norm] then return ShoppingCache.Remotes[norm] end
    local parentRefs = ReplicatedStorage:FindFirstChild("FakeClickDetector") and ReplicatedStorage.FakeClickDetector:FindFirstChild("ParentRefs")
    if not parentRefs then return nil end
    for _, child in ipairs(parentRefs:GetChildren()) do
        if normalizeShoppingName(child.Name) == norm then
            local clicked = child:FindFirstChild("FakeClickDetector") and child.FakeClickDetector:FindFirstChild("Clicked")
            if clicked and (clicked:IsA("RemoteEvent") or clicked:IsA("UnreliableRemoteEvent")) then ShoppingCache.Remotes[norm] = clicked return clicked end
        end
    end
    return nil
end
local function getShoppingClickPart(shoppingObject)
    local id = shoppingObject:GetDebugId()
    if ShoppingCache.ClickParts[id] then return ShoppingCache.ClickParts[id] end
    local bestPart = shoppingObject:IsA("BasePart") and shoppingObject or (shoppingObject:IsA("Model") and shoppingObject.PrimaryPart)
    if not bestPart then
        local bestScore = -math.huge
        for _, descendant in ipairs(shoppingObject:GetDescendants()) do
            if descendant:IsA("BasePart") then
                local score = descendant.Size.Magnitude
                if descendant.Transparency < 0.98 then score += 1000 end
                if descendant.Name == shoppingObject.Name then score += 2000 end
                if score > bestScore then bestScore = score; bestPart = descendant end
            end
        end
    end
    if bestPart then ShoppingCache.ClickParts[id] = bestPart end
    return bestPart
end
local function fireShoppingObjectRemote(itemName, shoppingObject)
    local clicked = findShoppingRemote(itemName)
    if not clicked then return false, "remote-not-found" end
    local clickPart = getShoppingClickPart(shoppingObject)
    if not clickPart then return false, "part-not-found" end
    local ok, err = pcall(function() clicked:FireServer(clickPart.Position) end)
    if not ok then return false, err end
    Logger.Debug("📡 [Shopping] Clicked -> " .. itemName)
    return true
end
local function waitForShoppingProgress(sessionId, entry, previousHeader)
    local started = os.clock()
    local objectLabel, checkmark = entry.Cell:FindFirstChild("ShoppingObject"), entry.Cell:FindFirstChild("Checkmark")
    while os.clock() - started < Config.Shopping.UpdateTimeout do
        if not ClassController:IsSessionActive(sessionId, ShoppingRush) then return false end
        local currentHeader = getShoppingHeaderText()
        if previousHeader and currentHeader ~= previousHeader then return true end
        if checkmark and checkmark.Visible then return true end
        if objectLabel and string.find(tostring(objectLabel.Text), "<s>", 1, true) then return true end
        local parsed = parseShoppingCellText(objectLabel and objectLabel.Text or "")
        if parsed and (parsed.Got > entry.Got or parsed.Remaining < entry.Remaining) then return true end
        task.wait(0.025)
    end
    return false
end
function ShoppingRush:IsEnabled() return Config.Shopping.Enabled end
function ShoppingRush:CanStart()
    local minigame, list, container = getShoppingUI()
    if not minigame or not list or not container then return false end
    local visible = false
    pcall(function() visible = minigame.Visible and list.Visible end)
    return visible and #readShoppingList() > 0
end
function ShoppingRush:ShouldStayActive() return true end
function ShoppingRush:Run(sessionId)
    table.clear(ShoppingCache.Objects); table.clear(ShoppingCache.Remotes); table.clear(ShoppingCache.ClickParts); table.clear(ShoppingCache.SignatureParts)
    local initialHeader = getShoppingHeaderText()
    self.State = { ActiveHeader = initialHeader, ActiveListSignature = getShoppingListSignature(readShoppingList()), WaitingForFreshList = false, ItemAttempts = {}, PendingCursor = 1 }
    while ClassController:IsSessionActive(sessionId, self) do
        local currentHeader = getShoppingHeaderText()
        local currentEntries = readShoppingList()
        local currentSignature = getShoppingListSignature(currentEntries)
        if currentHeader ~= "" and currentHeader ~= self.State.ActiveHeader then
            self.State.ActiveHeader = currentHeader
            self.State.PreviousListSignature = self.State.ActiveListSignature
            self.State.WaitingForFreshList = self.State.PreviousListSignature ~= nil and currentSignature == self.State.PreviousListSignature
            self.State.ActiveListSignature = currentSignature
        end
        if self.State.WaitingForFreshList then
            if #currentEntries > 0 and currentSignature ~= self.State.PreviousListSignature then
                self.State.WaitingForFreshList = false; self.State.ActiveListSignature = currentSignature; Logger.Debug("✅ [Shopping] Fresh cells loaded for " .. currentHeader)
            else
                if not ClassController:Wait(sessionId, self, Config.Shopping.IdlePoll) then break end
                continue
            end
        end
        -- Select the Nth pending entry directly instead of allocating a second
        -- pending table every Shopping poll.
        local pendingCount = 0
        for _, candidate in ipairs(currentEntries) do
            if not candidate.Completed and candidate.Remaining > 0 then
                pendingCount += 1
            end
        end

        if pendingCount == 0 then
            if not ClassController:Wait(sessionId, self, Config.Shopping.IdlePoll) then break end
            continue
        end

        if self.State.PendingCursor > pendingCount then self.State.PendingCursor = 1 end

        local entry = nil
        local pendingIndex = 0
        for _, candidate in ipairs(currentEntries) do
            if not candidate.Completed and candidate.Remaining > 0 then
                pendingIndex += 1
                if pendingIndex == self.State.PendingCursor then
                    entry = candidate
                    break
                end
            end
        end

        if not entry then
            self.State.PendingCursor = 1
            if not ClassController:Wait(sessionId, self, Config.Shopping.IdlePoll) then break end
            continue
        end
        local shoppingObject = findShoppingObject(entry.Item)
        local madeAttempt = false
        if shoppingObject then
            local attemptKey = entry.CellIndex .. "|" .. entry.Item
            local success = fireShoppingObjectRemote(entry.Item, shoppingObject)
            if success then
                madeAttempt = true
                if waitForShoppingProgress(sessionId, entry, self.State.ActiveHeader) then
                    self.State.ItemAttempts[attemptKey] = nil; self.State.PendingCursor = 1
                else
                    self.State.ItemAttempts[attemptKey] = (self.State.ItemAttempts[attemptKey] or 0) + 1; self.State.PendingCursor += 1
                end
            else
                self.State.PendingCursor += 1
            end
        else
            self.State.PendingCursor += 1
        end
        local delay = madeAttempt and Config.Shopping.ClickDelay or Config.Shopping.IdlePoll
        if not ClassController:Wait(sessionId, self, delay) then break end
    end
end
function ShoppingRush:Stop(reason) end
ClassController:Register(ShoppingRush)

-- ========================================================================
-- 🧪 POTIONOLOGY MODULE
-- ========================================================================
do
local Potionology = { ClassName = "Potionology", UseSharedTimer = false }
local IngredientKeys = { ["8972758809"] = Enum.KeyCode.One, ["8972759801"] = Enum.KeyCode.Two, ["8972759468"] = Enum.KeyCode.Three, ["8972760388"] = Enum.KeyCode.Four }
function Potionology:IsEnabled() return Config.Potionology.Enabled end
function Potionology:CanStart() return true end
local function readPotionRecipe()
    local slots, PotionologyGame = {}, RH4Classes:FindFirstChild("PotionologyGame")
    local RecipeFrame = PotionologyGame and PotionologyGame:FindFirstChild("recipe")
    if not RecipeFrame then return slots end
    for i = 1, 10 do
        local btn = RecipeFrame:FindFirstChild("Button" .. i)
        if btn and btn.Visible then
            local asset = string.match(tostring(btn.Image or ""), "rbxassetid://(%d+)") or string.match(tostring(btn.Image or ""), "(%d+)")
            if asset and IngredientKeys[asset] then table.insert(slots, { Key = IngredientKeys[asset], Asset = asset }) end
        end
    end
    return slots
end
local function getRecipeSignature(recipe)
    local s = ""
    for _, slot in ipairs(recipe) do s = s .. slot.Asset end
    return s
end
function Potionology:Run(sessionId)
    Logger.Log("\n==============================================\n🧪 POTIONOLOGY AUTOMATION STARTED\n==============================================")
    local lastSignature = nil
    while ClassController:IsSessionActive(sessionId, self) do
        local recipe = readPotionRecipe()
        if #recipe == 0 then
            if not ClassController:Wait(sessionId, self, Config.Potionology.PollRate) then break end
            continue
        end
        local signature = getRecipeSignature(recipe)
        if signature ~= lastSignature then
            lastSignature = signature
            for _, slot in ipairs(recipe) do
                if not ClassController:IsSessionActive(sessionId, self) then return end
                pcall(function() VirtualInputManager:SendKeyEvent(true, slot.Key, false, game); task.wait(0.05); VirtualInputManager:SendKeyEvent(false, slot.Key, false, game) end)
                if not ClassController:Wait(sessionId, self, Config.Potionology.ClickDelay) then return end
            end
            local started = os.clock()
            while os.clock() - started < Config.Potionology.ChangeTimeout do
                if not ClassController:IsSessionActive(sessionId, self) then return end
                local cur = readPotionRecipe()
                if #cur == 0 or getRecipeSignature(cur) ~= signature then break end
                task.wait(Config.Potionology.PollRate)
            end
        else
            if not ClassController:Wait(sessionId, self, Config.Potionology.PollRate) then break end
        end
    end
end
function Potionology:Stop() end
ClassController:Register(Potionology)
end -- scope: Potionology

-- ========================================================================
-- 🏹 ARCHERY MODULE (Optimized Raycasts)
-- ========================================================================
do
local Archery = { ClassName = "Archery", UseSharedTimer = false }
local ArcheryRemote = ReplicatedStorage:WaitForChild("ArcheryRemote", 10)
local FireArrowRemote = ArcheryRemote and ArcheryRemote:WaitForChild("FireArrow", 10)
local ARCHERY_TAG = "ArcheryRaycastInclude"
local ArcheryTargets = {}
local ArcheryRaycastFilter = { Workspace.Terrain }
local ArcheryRaycastFilterDirty = true

Runtime.Connect(CollectionService:GetInstanceAddedSignal(ARCHERY_TAG), function(inst)
    ArcheryTargets[inst] = true
    ArcheryRaycastFilterDirty = true
end)
Runtime.Connect(CollectionService:GetInstanceRemovedSignal(ARCHERY_TAG), function(inst)
    ArcheryTargets[inst] = nil
    ArcheryRaycastFilterDirty = true
end)
for _, inst in ipairs(CollectionService:GetTagged(ARCHERY_TAG)) do
    ArcheryTargets[inst] = true
end

local SharedRaycastParams = RaycastParams.new()
SharedRaycastParams.FilterType = Enum.RaycastFilterType.Include
SharedRaycastParams.IgnoreWater = true
Archery.State = { LastFiredAt = {}, LastBlockedAt = {} }

local function refreshArcheryRaycastFilter()
    if not ArcheryRaycastFilterDirty then return end

    table.clear(ArcheryRaycastFilter)
    table.insert(ArcheryRaycastFilter, Workspace.Terrain)

    for target in pairs(ArcheryTargets) do
        if target and target.Parent then
            table.insert(ArcheryRaycastFilter, target)
        end
    end

    SharedRaycastParams.FilterDescendantsInstances = ArcheryRaycastFilter
    ArcheryRaycastFilterDirty = false
end
function Archery:IsEnabled() return Config.Archery.Enabled end
function Archery:CanStart() return LocalPlayer:GetAttribute("BowEnabled") == true end
function Archery:ShouldStayActive() return LocalPlayer:GetAttribute("BowEnabled") == true end
local function resolveArcheryTarget(target)
    if not target or not target.Parent then return nil, nil end
    if target:IsA("BasePart") and target.Name == "Apple" and target:GetAttribute("TargetActive") then return target.Position, "APPLE" end
    if target:IsA("Model") and target.Name == "BalloonforArchery" then
        local balloon = target:FindFirstChild("Balloon")
        if balloon and balloon:GetAttribute("TargetActive") then return balloon.Position, "BALLOON" end
    end
    if target:IsA("Model") and target.Name == "Target" and target:GetAttribute("TargetActive") then
        local bullseye = target:FindFirstChild("layer5", true)
        if bullseye then return bullseye.Position, "BULLSEYE" end
        pcall(function() return target:GetPivot().Position, "TARGET" end)
    end
    return nil, nil
end
local function hasArcheryLineOfSight(target, targetPosition)
    local camera = Workspace.CurrentCamera
    if not camera or not targetPosition then return false end
    local origin = camera.CFrame.Position
    local direction = targetPosition - origin
    if direction.Magnitude <= 0.01 then return false end
    -- V64: reuse one filter table. The old path rebuilt a new table for
    -- every line-of-sight check, which becomes expensive with many targets.
    refreshArcheryRaycastFilter()
    local result = Workspace:Raycast(origin, direction, SharedRaycastParams)
    if not result then return true end
    local hit = result.Instance
    if hit == Workspace.Terrain then
        if (targetPosition - result.Position).Magnitude <= Config.Archery.Tolerances.Endpoint then return true end
        return false
    end
    if hit == target or (target:IsA("Model") and hit:IsDescendantOf(target)) then return true end
    if (targetPosition - result.Position).Magnitude <= Config.Archery.Tolerances.Endpoint then return true end
    return false
end
function Archery:Run(sessionId)
    Logger.Log("\n==============================================\n🏹 ARCHERY AUTOMATION ACTIVE\n==============================================")
    if not FireArrowRemote then return end
    table.clear(self.State.LastFiredAt)
    table.clear(self.State.LastBlockedAt)
    local function E(w) local h=#w/2; local v1,v2=string.sub(w,0,h),string.sub(w,h+1,#w); local l=string.reverse(string.sub(v1,0,#v1/2))..string.reverse(string.sub(v1,#v1/2+1,#v1)); local c=string.reverse(string.sub(v2,0,#v2/2))..string.reverse(string.sub(v2,#v2/2+1,#v2))..l.."/"; local o=""; for i=1,#c do local char=string.sub(c,i,i); o=o..string.sub(string.rep("&",255),0,255-string.byte(char))..string.rep("%",string.byte(char)) end; return o end
    local token = E("BarbieIsTheQueen")
    while ClassController:IsSessionActive(sessionId, self) do
        local now = os.clock()
        local bestTarget, bestPos = nil, nil
        local bestPriority, bestLast = -math.huge, math.huge
        for target in pairs(ArcheryTargets) do
            local pos, tType = resolveArcheryTarget(target)
            if pos then
                local lastF = self.State.LastFiredAt[target] or -math.huge
                local lastB = self.State.LastBlockedAt[target] or -math.huge
                if now - lastF >= Config.Archery.Delays.TargetReuse and now - lastB >= Config.Archery.Delays.BlockedRetry then
                    if hasArcheryLineOfSight(target, pos) then
                        local prio = (tType == "BULLSEYE" and 4) or (tType == "BALLOON" and 3) or (tType == "APPLE" and 2) or 1
                        if lastF < bestLast or (lastF == bestLast and prio > bestPriority) then
                            bestTarget, bestPos, bestPriority, bestLast = target, pos, prio, lastF
                        end
                    else
                        self.State.LastBlockedAt[target] = now
                    end
                end
            end
        end
        if bestTarget and bestPos then
            self.State.LastFiredAt[bestTarget] = os.clock()
            pcall(function() FireArrowRemote:FireServer(CFrame.new(bestPos), token) end)
            if not ClassController:Wait(sessionId, self, Config.Archery.Delays.ShotCooldown) then break end
        else
            if not ClassController:Wait(sessionId, self, Config.Archery.Delays.IdlePoll) then break end
        end
    end
end
function Archery:Stop() end
ClassController:Register(Archery)
end -- scope: Archery

-- ========================================================================
-- 🏀 BASKETBALL MODULE (LEFT ONLY)
-- ========================================================================
do
local Basketball = { ClassName = "Basketball", UseSharedTimer = true }
local ShootRemote = ReplicatedStorage:WaitForChild("BasketballClass", 10) and ReplicatedStorage.BasketballClass:WaitForChild("ShootBasketball", 10)
local TP_BIN = CFrame.new(-4533, -2, 1959)
local LEFT_STATION = { CFrame = CFrame.new(-4516, -2, 1915), Hoop = Vector3.new(-4490.087, 12.5, 1915.069) }
Basketball.State = {
    ReturnGraceUntil = 0,
    OwnedBall = nil,

    BallSet = {},
    BallSnapshot = {},
    BallConnections = {},
    BallTrackedCharacter = nil,
    BallTrackedBackpack = nil,

    TouchShieldActive = false,
    TouchShieldCharacter = nil,
    SavedCanTouch = {},

    AimActive = false,
    AimHumanoid = nil,
    AimOriginalAutoRotate = nil,

    CleanupGeneration = 0,

    ShotSlotIndex = 1,
    ShotSlotCount = 1,
    ShotGroupIndex = 1,
    ShotGroupCount = 1,
    LaneMember = 1
}

function Basketball:IsEnabled() return Config.Basketball.Enabled end
function Basketball:CanStart() return (getClassTimeRemaining() or 0) > 5 end

local function isBallTool(obj)
    if not obj or not obj:IsA("Tool") then return false end
    local name = string.lower(obj.Name)
    return string.find(name, "basketball", 1, true) ~= nil or string.find(name, "ball", 1, true) ~= nil
end

local function getBallHandle(tool)
    if not tool then return nil end
    local handle = tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then return handle end
    return tool:FindFirstChildWhichIsA("BasePart", true)
end

local function getBasketballRefs() local character, humanoid, rootPart = getCharacter(); local backpack = LocalPlayer:FindFirstChildOfClass("Backpack"); return character, humanoid, rootPart, backpack end

local function isLiveBallTool(tool, character, backpack)
    if not isBallTool(tool) then return false end
    local parent = tool.Parent
    return parent ~= nil and (parent == character or parent == backpack)
end

local function disconnectBasketballBallTracker()
    for _, connection in ipairs(Basketball.State.BallConnections) do
        Runtime.Disconnect(connection)
    end

    table.clear(Basketball.State.BallConnections)
    table.clear(Basketball.State.BallSet)
    Basketball.State.BallTrackedCharacter = nil
    Basketball.State.BallTrackedBackpack = nil
end

local function trackBasketballBall(object)
    if isBallTool(object) then
        Basketball.State.BallSet[object] = true
    end
end

local function untrackBasketballBall(object)
    Basketball.State.BallSet[object] = nil
end

local function ensureBasketballBallTracker(character, backpack)
    if Basketball.State.BallTrackedCharacter == character
        and Basketball.State.BallTrackedBackpack == backpack
    then
        return
    end

    disconnectBasketballBallTracker()
    Basketball.State.BallTrackedCharacter = character
    Basketball.State.BallTrackedBackpack = backpack

    if character then
        for _, object in ipairs(character:GetChildren()) do
            trackBasketballBall(object)
        end

        table.insert(
            Basketball.State.BallConnections,
            Runtime.Connect(character.ChildAdded, trackBasketballBall)
        )
        table.insert(
            Basketball.State.BallConnections,
            Runtime.Connect(character.ChildRemoved, untrackBasketballBall)
        )
    end

    if backpack then
        for _, object in ipairs(backpack:GetChildren()) do
            trackBasketballBall(object)
        end

        table.insert(
            Basketball.State.BallConnections,
            Runtime.Connect(backpack.ChildAdded, trackBasketballBall)
        )
        table.insert(
            Basketball.State.BallConnections,
            Runtime.Connect(backpack.ChildRemoved, untrackBasketballBall)
        )
    end
end

local function findLiveBall(character, backpack, excluded)
    ensureBasketballBallTracker(character, backpack)

    for object in pairs(Basketball.State.BallSet) do
        if not object or not object.Parent then
            Basketball.State.BallSet[object] = nil
        elseif isLiveBallTool(object, character, backpack)
            and not (excluded and excluded[object])
        then
            return object
        end
    end

    return nil
end

local function snapshotBasketballTools(character, backpack)
    ensureBasketballBallTracker(character, backpack)

    local snapshot = Basketball.State.BallSnapshot
    table.clear(snapshot)

    for object in pairs(Basketball.State.BallSet) do
        if isLiveBallTool(object, character, backpack) then
            snapshot[object] = true
        end
    end

    return snapshot
end

local function clearUnownedBasketballs(character, backpack)
    ensureBasketballBallTracker(character, backpack)
    local owned = Basketball.State.OwnedBall

    for object in pairs(Basketball.State.BallSet) do
        if object ~= owned and isLiveBallTool(object, character, backpack) then
            Basketball.State.BallSet[object] = nil
            pcall(function()
                object.Enabled = false
                object:Destroy()
            end)
        end
    end
end

local function disableBasketballTouchShield()
    if not Basketball.State.TouchShieldActive then return end

    for part, original in pairs(Basketball.State.SavedCanTouch) do
        if part and part.Parent then
            pcall(function() part.CanTouch = original end)
        end
    end

    table.clear(Basketball.State.SavedCanTouch)
    Basketball.State.TouchShieldCharacter = nil
    Basketball.State.TouchShieldActive = false
end

local function enableBasketballTouchShield(character)
    if not character then return end

    if Basketball.State.TouchShieldActive
        and Basketball.State.TouchShieldCharacter == character
    then
        return
    end

    if Basketball.State.TouchShieldActive then
        disableBasketballTouchShield()
    end

    Basketball.State.TouchShieldActive = true
    Basketball.State.TouchShieldCharacter = character

    for _, object in ipairs(character:GetChildren()) do
        if object:IsA("BasePart") then
            Basketball.State.SavedCanTouch[object] = object.CanTouch
            pcall(function() object.CanTouch = false end)
        end
    end
end

local function basketballServerTime()
    local ok, value = pcall(function() return Workspace:GetServerTimeNow() end)
    if ok and type(value) == "number" then return value end
    return tick()
end

local function waitForBasketballRequestSlot(sessionId)
    local cfg = Config.Basketball.MultiInstance
    local slots = math.max(1, tonumber(cfg and cfg.Slots) or 24)
    local spacing = math.max(0.01, tonumber(cfg and cfg.SlotSpacing) or 0.08)
    local cycle = slots * spacing
    local slot = math.abs(tonumber(LocalPlayer.UserId) or 0) % slots
    local target = slot * spacing
    local phase = basketballServerTime() % cycle
    local waitTime = (target - phase) % cycle
    if waitTime > 0.005 then return ClassController:Wait(sessionId, Basketball, waitTime) end
    return ClassController:IsSessionActive(sessionId, Basketball)
end

local function initializeBasketballShotSlot()
    local roster = Players:GetPlayers()
    table.sort(roster, function(a, b) return a.UserId < b.UserId end)

    local index = 1
    for i, player in ipairs(roster) do
        if player == LocalPlayer then index = i; break end
    end

    local groupSize = math.max(1, tonumber(Config.Basketball.MultiInstance.GroupSize) or 3)
    local groupIndex = math.floor((index - 1) / groupSize) + 1
    local groupCount = math.max(1, math.ceil(#roster / groupSize))
    local laneMember = ((index - 1) % groupSize) + 1

    Basketball.State.ShotSlotIndex = index
    Basketball.State.ShotSlotCount = math.max(1, #roster)
    Basketball.State.ShotGroupIndex = groupIndex
    Basketball.State.ShotGroupCount = groupCount
    Basketball.State.LaneMember = laneMember

    Logger.Debug("🏀 [Basketball] Player " .. tostring(index) .. "/" .. tostring(#roster)
        .. " | group " .. tostring(groupIndex) .. "/" .. tostring(groupCount)
        .. " | lane member " .. tostring(laneMember) .. "/" .. tostring(groupSize))
end

local function getBasketballHoldingCFrame()
    local index = math.max(1, Basketball.State.ShotSlotIndex or 1)
    local spacing = tonumber(Config.Basketball.MultiInstance.HoldSpacing) or 3.5
    local col = (index - 1) % 5
    local row = math.floor((index - 1) / 5)
    local xOffset = (col - 2) * spacing
    local zOffset = 6 + row * spacing
    return TP_BIN * CFrame.new(xOffset, 0, zOffset)
end

local function getBasketballShotCFrame()
    local groupSize = math.max(1, tonumber(Config.Basketball.MultiInstance.GroupSize) or 3)
    local member = math.clamp(Basketball.State.LaneMember or 1, 1, groupSize)
    local spacing = tonumber(Config.Basketball.MultiInstance.LaneSpacing) or 2.75
    local centeredIndex = member - ((groupSize + 1) / 2)
    local zOffset = centeredIndex * spacing
    return LEFT_STATION.CFrame * CFrame.new(0, 0, zOffset)
end

local function moveBasketballToHoldingArea()
    local character, _, rootPart = getCharacter()
    if not character or not rootPart then return false end
    local hold = getBasketballHoldingCFrame()
    pcall(function()
        rootPart.AssemblyLinearVelocity = Vector3.zero
        rootPart.AssemblyAngularVelocity = Vector3.zero
        character:PivotTo(hold)
    end)
    return true
end

local function waitForBasketballShotSlot(sessionId)
    local duration = math.max(0.75, tonumber(Config.Basketball.MultiInstance.ShotGroupDuration) or 1.20)
    local groupCount = math.max(1, Basketball.State.ShotGroupCount or 1)
    local groupIndex = math.clamp(Basketball.State.ShotGroupIndex or 1, 1, groupCount)
    local cycle = duration * groupCount
    local targetStart = (groupIndex - 1) * duration

    while ClassController:IsSessionActive(sessionId, Basketball) do
        moveBasketballToHoldingArea()
        local phase = basketballServerTime() % cycle
        local intoGroup = phase - targetStart

        -- All 3 members of the current group are released together.
        if intoGroup >= 0 and intoGroup < duration * 0.55 then return true end
        task.wait(0.03)
    end
    return false
end

local function waitForMouse(sessionId)
    local started = os.clock()
    while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and os.clock() - started < Config.Controller.MouseReleaseTimeout do
        if not ClassController:IsSessionActive(sessionId, Basketball) then return false end
        task.wait(0.01)
    end
    return not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
end

local function forceFaceStation(humanoid, rootPart)
    if not humanoid or not rootPart or not rootPart.Parent then return end
    humanoid.AutoRotate = false
    rootPart.AssemblyAngularVelocity = Vector3.zero
    rootPart.AssemblyLinearVelocity = Vector3.zero
    rootPart.CFrame = CFrame.lookAt(rootPart.Position, Vector3.new(LEFT_STATION.Hoop.X, rootPart.Position.Y, LEFT_STATION.Hoop.Z))
end

local function getFacingErrorDegrees(rootPart)
    local desired = Vector3.new(LEFT_STATION.Hoop.X - rootPart.Position.X, 0, LEFT_STATION.Hoop.Z - rootPart.Position.Z)
    if desired.Magnitude <= 0.001 then return 0 end
    desired = desired.Unit
    local actual = Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z)
    if actual.Magnitude <= 0.001 then return 180 end
    actual = actual.Unit
    return math.deg(math.acos(math.clamp(actual:Dot(desired), -1, 1)))
end

local function stopBasketballAimLock()
    if Basketball.State.AimActive then
        local humanoid = Basketball.State.AimHumanoid
        local original = Basketball.State.AimOriginalAutoRotate

        if humanoid and humanoid.Parent and original ~= nil then
            pcall(function()
                humanoid.AutoRotate = original
            end)
        end
    end

    Basketball.State.AimActive = false
    Basketball.State.AimHumanoid = nil
    Basketball.State.AimOriginalAutoRotate = nil
end

local function startBasketballStaticAim(humanoid, rootPart)
    stopBasketballAimLock()

    if not humanoid or not rootPart then
        return false
    end

    Basketball.State.AimHumanoid = humanoid
    Basketball.State.AimOriginalAutoRotate = humanoid.AutoRotate
    Basketball.State.AimActive = true

    -- No RenderStep / Heartbeat connection. Hold AutoRotate off and face the
    -- hoop once. We correct it one more time immediately before firing.
    forceFaceStation(humanoid, rootPart)
    return true
end

local function waitForNewBallFromGiver(sessionId, before)
    local started = os.clock()
    while os.clock() - started < Config.Basketball.Timeouts.Acquisition do
        if not ClassController:IsSessionActive(sessionId, Basketball) then return nil end
        local character, _, _, backpack = getBasketballRefs()
        local ball = findLiveBall(character, backpack, before)
        if ball then return ball end
        task.wait(0.015)
    end
    return nil
end

local function getOrRequestBall(sessionId)
    local character, humanoid, rootPart, backpack = getBasketballRefs()
    if not character or not humanoid or not rootPart then return nil end

    local owned = Basketball.State.OwnedBall
    if isLiveBallTool(owned, character, backpack) then enableBasketballTouchShield(character); return owned end
    Basketball.State.OwnedBall = nil

    -- While our touch shield is active after a shot, any new live ball that
    -- appears in Character/Backpack is expected to be the game's returned
    -- replacement, because loose court balls cannot touch the character.
    if os.clock() < Basketball.State.ReturnGraceUntil then
        enableBasketballTouchShield(character)
        local returned = findLiveBall(character, backpack)
        if returned then Basketball.State.OwnedBall = returned; return returned end
        return nil
    end

    -- We need a fresh giver request. Keep the touch shield ON for the entire
    -- Basketball class so this account cannot physically collect another
    -- player's travelling shot while it waits near the giver.
    enableBasketballTouchShield(character)
    clearUnownedBasketballs(character, backpack)
    if not waitForBasketballRequestSlot(sessionId) then return nil end

    character, humanoid, rootPart, backpack = getBasketballRefs()
    if not character or not humanoid or not rootPart then return nil end
    clearUnownedBasketballs(character, backpack)
    local before = snapshotBasketballTools(character, backpack)

    character:PivotTo(TP_BIN)
    enableBasketballTouchShield(character)
    local basketballFolder = Workspace:FindFirstChild("Basketball")
    local giver = basketballFolder and basketballFolder:FindFirstChild("BallGiver")
    local prompt = giver and giver:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt then Logger.Warn("⚠️ [Basketball] BallGiver ProximityPrompt not found."); return nil end
    if not waitForMouse(sessionId) then Logger.Warn("⚠️ [Basketball] Mouse remained pressed; ball request skipped."); return nil end
    if type(fireproximityprompt) ~= "function" then Logger.Warn("❌ [Basketball] Executor does not expose fireproximityprompt()."); return nil end

    local promptOK, promptErr = pcall(function() fireproximityprompt(prompt) end)
    if not promptOK then Logger.Warn("❌ [Basketball] fireproximityprompt failed: " .. tostring(promptErr)); return nil end

    local ball = waitForNewBallFromGiver(sessionId, before)
    if not ball then Logger.Debug("⚠️ [Basketball] Prompt fired, but no NEW Basketball Tool appeared within " .. tostring(Config.Basketball.Timeouts.Acquisition) .. "s."); return nil end

    Basketball.State.OwnedBall = ball
    enableBasketballTouchShield(character)
    Logger.Debug("🏀 [Basketball] Acquired own ball in request slot " .. tostring((math.abs(tonumber(LocalPlayer.UserId) or 0) % math.max(1, Config.Basketball.MultiInstance.Slots))))
    return ball
end

function Basketball:Run(sessionId)
    Logger.Log("\n==============================================\n🏀 BASKETBALL AUTOMATION ACTIVE (LEFT ONLY)\n==============================================")
    if not ShootRemote then return end
    self.State.ReturnGraceUntil = 0
    self.State.OwnedBall = nil
    self.State.CleanupGeneration += 1 -- cancel any old post-class cleanup worker
    initializeBasketballShotSlot()

    local startCharacter, _, _, startBackpack = getBasketballRefs()
    ensureBasketballBallTracker(startCharacter, startBackpack)

    if startCharacter then enableBasketballTouchShield(startCharacter) end
    moveBasketballToHoldingArea()

    while ClassController:IsSessionActive(sessionId, self) do
        local ballTool = getOrRequestBall(sessionId)
        if not ballTool then
            local delay = os.clock() < self.State.ReturnGraceUntil and 0.05 or Config.Basketball.Delays.RequestRetry
            if not ClassController:Wait(sessionId, self, delay) then break end
            continue
        end

        local character, humanoid, rootPart, backpack = getBasketballRefs()
        if not character or not humanoid or not rootPart or not isLiveBallTool(ballTool, character, backpack) then
            self.State.OwnedBall = nil
            self.State.ReturnGraceUntil = math.max(self.State.ReturnGraceUntil, os.clock() + 0.35)
            if not ClassController:Wait(sessionId, self, Config.Basketball.Delays.Failure) then break end
            continue
        end

        enableBasketballTouchShield(character)
        clearUnownedBasketballs(character, backpack)

        -- Serialize the ACTUAL shot in groups of 3. Waiting accounts stay in
        -- the giver/holding area; only the active 3-account group enters the
        -- shooting lane during its shared server-time window.
        if not waitForBasketballShotSlot(sessionId) then break end

        character, humanoid, rootPart, backpack = getBasketballRefs()
        if not character or not humanoid or not rootPart or not isLiveBallTool(ballTool, character, backpack) then
            self.State.OwnedBall = nil
            continue
        end

        enableBasketballTouchShield(character)
        clearUnownedBasketballs(character, backpack)
        pcall(function() ballTool.ManualActivationOnly = true; ballTool.Enabled = false end)
        local shotCFrame = getBasketballShotCFrame()
        character:PivotTo(shotCFrame)

        -- V75: static aim only. There is no per-frame Basketball callback.
        -- Face once after teleport, then correct once immediately before shot.
        startBasketballStaticAim(humanoid, rootPart)

        if not ClassController:Wait(sessionId, self, 0.5) then
            stopBasketballAimLock()
            break
        end

        character, humanoid, rootPart, backpack = getBasketballRefs()
        if not character or not humanoid or not rootPart or not isLiveBallTool(ballTool, character, backpack) then
            stopBasketballAimLock()
            self.State.OwnedBall = nil
            self.State.ReturnGraceUntil = math.max(self.State.ReturnGraceUntil, os.clock() + 0.35)
            Logger.Debug("♻️ [Basketball] Old ball reference expired; waiting for returned replacement.")
            if not ClassController:Wait(sessionId, self, Config.Basketball.Delays.Failure) then break end
            continue
        end

        local fired = false
        if (rootPart.Position - shotCFrame.Position).Magnitude <= Config.Basketball.Tolerances.Position and waitForMouse(sessionId) then
            pcall(function() ballTool.Enabled = true; ballTool.ManualActivationOnly = true end)
            local equippedOK = true
            if ballTool.Parent == backpack then equippedOK = pcall(function() humanoid:EquipTool(ballTool) end) elseif ballTool.Parent ~= character then equippedOK = false end

            if not equippedOK then
                stopBasketballAimLock()
                self.State.OwnedBall = nil
                self.State.ReturnGraceUntil = math.max(self.State.ReturnGraceUntil, os.clock() + 0.35)
                Logger.Debug("♻️ [Basketball] Ball expired during EquipTool; waiting for replacement.")
                if not ClassController:Wait(sessionId, self, Config.Basketball.Delays.Failure) then break end
                continue
            end

            local equipStarted = os.clock()
            local genuinelyEquipped = false
            while os.clock() - equipStarted < Config.Basketball.Timeouts.Equip do
                if not ClassController:IsSessionActive(sessionId, self) then break end
                character, humanoid, rootPart, backpack = getBasketballRefs()
                if not character or not humanoid or not rootPart or not isLiveBallTool(ballTool, character, backpack) then break end
                if ballTool.Parent == character and getBallHandle(ballTool) then genuinelyEquipped = true; break end
                task.wait(0.015)
            end

            if genuinelyEquipped and ClassController:Wait(sessionId, self, Config.Basketball.Delays.FaceStabilize) then
                forceFaceStation(humanoid, rootPart)
                local handle = getBallHandle(ballTool)
                if handle and getFacingErrorDegrees(rootPart) <= Config.Basketball.Tolerances.FacingMax then
                    local delta = LEFT_STATION.Hoop + Vector3.new(0, Config.Basketball.ArcY, 0) - handle.Position
                    if delta.Magnitude > 0.001 then
                        local ok = pcall(function() ShootRemote:FireServer(delta.Unit, Config.Basketball.Power) end)
                        if ok then
                            fired = true
                            self.State.ReturnGraceUntil = os.clock() + Config.Basketball.Delays.ReturnGrace
                            Logger.Debug("🏀 [SHOT] LEFT | " .. tostring(Config.Basketball.Power) .. " / " .. tostring(Config.Basketball.ArcY))
                        end
                    end
                end
            end
        end

        stopBasketballAimLock()

        -- Vacate the shooting lane immediately. The fired ball continues on
        -- its own, while this character returns beside the BallGiver so the
        -- next account's shot has a clear path to the hoop.
        moveBasketballToHoldingArea()
        character = LocalPlayer.Character
        if character then enableBasketballTouchShield(character) end

        local delay = fired and Config.Basketball.Delays.Cooldown or Config.Basketball.Delays.Failure
        if not ClassController:Wait(sessionId, self, delay) then break end
    end
end

local function cleanupBasketballTools()
    local removed = 0
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local function cleanParent(parent)
        if not parent then return end
        for _, object in ipairs(parent:GetChildren()) do
            if isBallTool(object) then
                local destroyed = pcall(function() object.Enabled = false; object:Destroy() end)
                if destroyed then removed += 1 end
            end
        end
    end
    cleanParent(character); cleanParent(backpack)
    return removed
end

local function scheduleBasketballCleanupSweep()
    Basketball.State.CleanupGeneration += 1
    local generation = Basketball.State.CleanupGeneration

    Runtime.Spawn(function()
        local started = os.clock()
        local removedTotal = 0

        while generation == Basketball.State.CleanupGeneration
            and os.clock() - started < 3.0
        do
            removedTotal += cleanupBasketballTools()
            task.wait(0.10)
        end

        if removedTotal > 0 and generation == Basketball.State.CleanupGeneration then
            Logger.Debug(
                "🧹 [Basketball] Cleanup sweep removed "
                .. tostring(removedTotal)
                .. " Basketball Tool instance(s)."
            )
        end
    end)
end

function Basketball:Stop(reason)
    stopBasketballAimLock()
    self.State.ReturnGraceUntil = 0
    self.State.OwnedBall = nil
    disableBasketballTouchShield()
    cleanupBasketballTools()
    disconnectBasketballBallTracker()
    table.clear(self.State.BallSnapshot)
    scheduleBasketballCleanupSweep()
    Logger.Log("⏹️ [Basketball] Released control | " .. tostring(reason))
end

ClassController:Register(Basketball)
end -- scope: Basketball

-- ========================================================================
-- NIGHTLY LOCKER / TIDY TEXTBOOKS (in-game time, not the computer clock)
-- ========================================================================
do
local Night = {ClassName = "Night Locker", IsOverride = true, UseSharedTimer = false}
local hostOwner = _G.Campus4Runtime
local saved = _G.Campus4NightLockerState
if not saved or saved.JobId ~= game.JobId or saved.UserId ~= LocalPlayer.UserId then
    saved = {JobId = game.JobId, UserId = LocalPlayer.UserId, Epoch = 0,
        Attempts = 0, NextAttemptAt = 0}
end
if saved.RecoveryVersion ~= Config.LockerNight.RecoveryVersion then
    -- Permit the corrected loader to retry a failed night after reinjection.
    -- A confirmed cash-out remains latched and its real-time cooldown is retained.
    if saved.DoneEpoch ~= saved.Epoch then saved.Attempts, saved.NextAttemptAt = 0, 0 end
    saved.RecoveryVersion = Config.LockerNight.RecoveryVersion
end
_G.Campus4NightLockerState = saved
Night.State = saved

local function nightGuiVisible(node)
    if not node or not node:IsDescendantOf(PlayerGui) then return false end
    while node and node ~= PlayerGui do
        if node:IsA("GuiObject") and not node.Visible then return false end
        if node:IsA("ScreenGui") and not node.Enabled then return false end
        node = node.Parent
    end
    return node == PlayerGui
end

-- BEGIN NIGHT POLICY
local function parseGameClock(text)
    text = tostring(text):gsub("<[^>]*>", ""):lower()
    local hour, minute, suffix = text:match("^%s*(%d%d?):(%d%d)%s*([ap]m)%s*$")
    hour, minute = tonumber(hour), tonumber(minute)
    if not hour or not minute or hour < 1 or hour > 12 or minute > 59 then return nil end
    return (hour % 12 + (suffix == "pm" and 12 or 0)) * 60 + minute
end
local function nightWindow(minutes, goodnight, dayClass)
    if dayClass then return false end
    if goodnight then return true end
    if minutes == nil then return nil end
    return minutes >= Config.LockerNight.StartMinute or minutes < Config.LockerNight.EndMinute
end
local function observeNight(state, window)
    if window == nil then return end
    if window and not state.WasNight then
        state.Epoch += 1
        state.Attempts, state.NextAttemptAt = 0, 0
    end
    state.WasNight = window
end
local function nightReady(state, window, now, maxAttempts)
    return window == true and state.DoneEpoch ~= state.Epoch
        and state.Attempts < maxAttempts and now >= state.NextAttemptAt
end
-- END NIGHT POLICY

local clockLabel, nextClockSearch, clockWarning = nil, 0, false
local function readGameClock()
    if clockLabel and nightGuiVisible(clockLabel) then
        local minutes = parseGameClock(clockLabel.Text)
        if minutes then return minutes end
    end
    if os.clock() < nextClockSearch then return nil end
    nextClockSearch = os.clock() + Config.LockerNight.ClockSearchInterval
    clockLabel = nil
    local path = _G.Campus4LockerClockPath
    if type(path) == "table" then
        local node = PlayerGui
        for _, name in ipairs(path) do node = node and node:FindFirstChild(name) end
        if node and (node:IsA("TextLabel") or node:IsA("TextButton")) and nightGuiVisible(node) and parseGameClock(node.Text) then
            clockLabel = node
        end
    else
        local hud = PlayerGui:FindFirstChild("HUD")
        local candidate, value, ambiguous = nil, nil, false
        if hud then
            for _, node in ipairs(hud:GetDescendants()) do
                if (node:IsA("TextLabel") or node:IsA("TextButton")) and nightGuiVisible(node) then
                    local minutes = parseGameClock(node.Text)
                    if minutes then
                        if value ~= nil and value ~= minutes then ambiguous = true end
                        candidate, value = candidate or node, value or minutes
                    end
                end
            end
        end
        if not ambiguous then clockLabel = candidate end
    end
    if clockLabel then
        Logger.Log("[NightLocker] In-game clock: " .. clockLabel:GetFullName())
        return parseGameClock(clockLabel.Text)
    end
    if not clockWarning then
        clockWarning = true
        Logger.Warn("[NightLocker] No unambiguous HUD AM/PM clock yet; Goodnight detection remains active.")
    end
    return nil
end

function Night:IsEnabled()
    return Config.LockerNight.Enabled and _G.AutoEnableNightLocker ~= false
end
function Night:WindowEligible()
    local name = normalizeClassName(getCurrentClassName())
    local compact = name:gsub("%W", "")
    local goodnight = compact:find("goodnight", 1, true) ~= nil
    local stars = compact:find("stargaz", 1, true) ~= nil or compact:find("telescope", 1, true) ~= nil
    local namedModule = ClassController.Modules[name]
    local dayClass = namedModule ~= nil and namedModule ~= self and not stars and not goodnight
    local minutes = readGameClock()
    local window = nightWindow(minutes, goodnight, dayClass)
    -- A class taking priority within the same night must not reset the completion latch.
    local period = nightWindow(minutes, goodnight, false)
    if period == nil and dayClass then period = false end
    observeNight(self.State, period)
    -- Star Gazing's normal Stop() owns closing its telescope/results before we take input.
    return window == true and not stars
end
function Night:CheckOverride()
    local eligible = self:WindowEligible()
    if not eligible then return false end
    if self.Running then return true end
    if self.State.DoneEpoch == self.State.Epoch then return false end
    return nightReady(self.State, eligible, os.clock(), Config.LockerNight.MaxAttemptsPerNight)
end
function Night:CanStart()
    return self:CheckOverride() and not hostOwner.ProfileScanActive
        and not UserInputService:GetFocusedTextBox() and not GuiService.MenuIsOpen
end

local function launchNightLocker(nightGuard, onNightCashout, lastCashoutAt)
-- BEGIN NIGHT LOCKER ENGINE
-- Campus 4 locker + Tidy Textbooks cycle. Self-contained; run this file only.
-- Stop: _G.Campus4LockerClickRuntime.Stop()
-- Tidy configuration appears in startTidyController below.
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local Config = {
    Version = "9",
    StreamTimeout = 8.0,
    GuiSettleTimeout = 5.0,
    GuiStableSeconds = 0.35,
    GameButtonAttempts = 2,
    Combination = "1123",
    MaxLockerAttempts = 24,
    UnlockTimeout = 12.0,
    Debug = false,
    Target = {
        Path = { "LockerSpawn", "OuterDorm", "Colorable", "Door", "1" },
        ReferenceHitPosition = Vector3.new(10589.5078125, 103.98564910888672, 6039.72265625),
        MatchTolerance = 3.0,
        MaxPathMatches = 256,
        HallwayRadius = 120.0,
        HallwayHeightTolerance = 12.0,
    },
    LoadTimeout = 10.0,
    StandDistance = 5.0,
    FloorProbeUp = 8.0,
    FloorProbeDown = 64.0,
    MaxFloorDrop = 12.0,
    TeleportSettle = 0.50,
    TeleportTolerance = 3.0,
    CameraDistance = 2.5,
    CameraHeight = 0.5,
    MouseSettle = 0.20,
    MouseHold = 0.10,
    OpenTimeout = 5.0,
    PollRate = 0.10,
}

local Logger = {}
function Logger.Log(message) print("[Locker] " .. tostring(message)) end
function Logger.Warn(message) warn("[Locker] " .. tostring(message)) end
function Logger.Debug(message)
    if Config.Debug then Logger.Log(message) end
end

-- Stop earlier controllers before taking over input.
if _G.Campus4LockerClickRuntime and _G.Campus4LockerClickRuntime.Running then
    if _G.Campus4LockerClickRuntime.Stop then
        _G.Campus4LockerClickRuntime.Stop("Replaced by a new run.")
    else
        warn("[Locker] Previous click test is still running; wait for it to finish.")
        return
    end
end
if _G.Campus4TidyRuntime and _G.Campus4TidyRuntime.Stop then
    _G.Campus4TidyRuntime.Stop("Handing input to the merged locker controller.")
end
local previousRuntime = _G.Campus4LockerClickRuntime
local Runtime = {
    Running = true,
    Connections = {},
    PromptVersion = 0, WrongVersion = 0,
    -- Retain the tested local click location even if that reference locker streams out.
    ClickTemplate = previousRuntime and previousRuntime.ClickTemplate or nil,
}
_G.Campus4LockerClickRuntime = Runtime

local function waitForStep(seconds)
    assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
    task.wait(seconds)
    assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
end

local player = Players.LocalPlayer
local mouseDown = false
local lastX, lastY = 0, 0
local cameraState

local function releaseMouse()
    if not mouseDown then return true end
    local ok, err = pcall(function()
        VirtualInputManager:SendMouseButtonEvent(lastX, lastY, 0, false, game, 1)
    end)
    if ok then
        mouseDown = false
    else
        Logger.Warn("Mouse release failed: " .. tostring(err))
    end
    return ok
end

local function collectDoorSurfaces()
    -- Same names may appear under many different LockerSpawn instances.
    local candidates = { Workspace }
    for _, name in ipairs(Config.Target.Path) do
        local nextCandidates = {}
        for _, parent in ipairs(candidates) do
            for _, child in ipairs(parent:GetChildren()) do
                if child.Name == name then
                    table.insert(nextCandidates, child)
                    assert(#nextCandidates <= Config.Target.MaxPathMatches,
                        "Too many matching locker instances; increase MaxPathMatches.")
                end
            end
        end
        candidates = nextCandidates
    end
    return candidates
end

local function captureClickTemplate(candidates)
    if Runtime.ClickTemplate then return end
    local reference, bestDistance, ambiguous
    for _, part in ipairs(candidates) do
        if part:IsA("BasePart") then
            local point = part.CFrame:PointToObjectSpace(Config.Target.ReferenceHitPosition)
            local half = part.Size * 0.5
            local closest = Vector3.new(
                math.clamp(point.X, -half.X, half.X),
                math.clamp(point.Y, -half.Y, half.Y),
                math.clamp(point.Z, -half.Z, half.Z))
            local distance = (point - closest).Magnitude
            if distance <= Config.Target.MatchTolerance then
                if not bestDistance or distance < bestDistance - 0.01 then
                    reference, bestDistance, ambiguous = part, distance, false
                elseif math.abs(distance - bestDistance) <= 0.01 then
                    ambiguous = true
                end
            end
        end
    end
    assert(not ambiguous, "Multiple reference surfaces match the saved click position.")
    if not reference then return end

    -- Transfer the working surface point in local coordinates, not world coordinates.
    local localHit = reference.CFrame:PointToObjectSpace(Config.Target.ReferenceHitPosition)
    Runtime.ClickTemplate = {
        UnitHit = Vector3.new(localHit.X / reference.Size.X,
            localHit.Y / reference.Size.Y, localHit.Z / reference.Size.Z),
        ClassName = reference.ClassName,
        MeshId = reference:IsA("MeshPart") and reference.MeshId or nil,
    }
end

local function combinationVisible(playerGui)
    local gui = playerGui:FindFirstChild("Locker")
    local panel = gui and gui:FindFirstChild("LockerCombination")
    if not panel or not panel:IsA("GuiObject") then return false end
    local current = panel
    while current and current ~= playerGui do
        if current:IsA("GuiObject") and not current.Visible then return false end
        if current:IsA("ScreenGui") and not current.Enabled then return false end
        current = current.Parent
    end
    return current == playerGui
end

-- Use the thin horizontal axis of the door and the captured side of its surface.
local function getApproachNormal(part, localHit)
    local axes = {
        { Axis = Vector3.new(1, 0, 0), Size = part.Size.X, Hit = localHit.X },
        { Axis = Vector3.new(0, 1, 0), Size = part.Size.Y, Hit = localHit.Y },
        { Axis = Vector3.new(0, 0, 1), Size = part.Size.Z, Hit = localHit.Z },
    }
    local best, thickness
    for _, item in ipairs(axes) do
        local normal = part.CFrame:VectorToWorldSpace(item.Axis)
        if math.abs(normal.Y) < 0.5 and (not thickness or item.Size < thickness) then
            local sign = item.Hit >= 0 and 1 or -1
            best = Vector3.new(normal.X, 0, normal.Z).Unit * sign
            thickness = item.Size
        end
    end
    assert(best, "Cannot determine the front of this door.")
    return best
end

local function preflightDoor(part, localHit)
    local character = player.Character
    if not character then return false, "character unavailable" end
    local hit = part.CFrame:PointToWorldSpace(localHit)
    local normal = getApproachNormal(part, localHit)
    local approach = hit + normal * Config.StandDistance
    local spawn = part
    while spawn.Parent and spawn.Parent ~= Workspace do spawn = spawn.Parent end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character, spawn }
    params.RespectCanCollide = true
    local floor = Workspace:Raycast(approach + Vector3.new(0, Config.FloorProbeUp, 0),
        Vector3.new(0, -Config.FloorProbeDown, 0), params)
    if not floor or floor.Normal.Y <= 0.6
        or math.abs(hit.Y - floor.Position.Y) > Config.MaxFloorDrop
    then return false, "no nearby walkable floor" end

    -- Test the actual camera-to-door ray before moving the character.
    local cameraPosition = hit + normal * Config.CameraDistance + Vector3.new(0, Config.CameraHeight, 0)
    params.FilterDescendantsInstances = { character }
    params.RespectCanCollide = false
    local delta = hit - cameraPosition
    local result = Workspace:Raycast(cameraPosition, delta.Unit * (delta.Magnitude + 1), params)
    if not result or not result.Instance:IsDescendantOf(part.Parent) then
        return false, "door click path obstructed or misses geometry"
    end
    return true
end

local function resolveTargets()
    waitForStep(0)
    if Workspace.StreamingEnabled then
        Logger.Log("Requesting hallway geometry before checking locker floors and click paths.")
        local ok, err = pcall(function()
            player:RequestStreamAroundAsync(Config.Target.ReferenceHitPosition, Config.StreamTimeout)
        end)
        waitForStep(0)
        if not ok then Logger.Warn("Hallway streaming request failed: " .. tostring(err)) end
    end

    local deadline = os.clock() + Config.LoadTimeout
    local previousSummary
    repeat
        local candidates = collectDoorSurfaces()
        captureClickTemplate(candidates)
        local template = Runtime.ClickTemplate
        local lockers, seenDoors, reasons = {}, {}, {}
        local outside, rejected, nearby, unmatched = 0, 0, 0, 0
        if template then
            for _, part in ipairs(candidates) do
                if part:IsA("BasePart") and part.ClassName == template.ClassName
                    and part.Parent:IsA("Model")
                    and (not template.MeshId or part.MeshId == template.MeshId)
                then
                    if not seenDoors[part.Parent] then
                        seenDoors[part.Parent] = true
                        local offset = part.Position - Config.Target.ReferenceHitPosition
                        local horizontal = Vector3.new(offset.X, 0, offset.Z).Magnitude
                        if horizontal > Config.Target.HallwayRadius
                            or math.abs(offset.Y) > Config.Target.HallwayHeightTolerance
                        then
                            outside += 1
                        else
                            nearby += 1
                            local point = template.UnitHit
                            local localHit = Vector3.new(point.X * part.Size.X,
                                point.Y * part.Size.Y, point.Z * part.Size.Z)
                            local ok, eligible, reason = pcall(preflightDoor, part, localHit)
                            if ok and eligible then
                                table.insert(lockers, {Part = part, LocalHit = localHit})
                            else
                                rejected += 1
                                reason = tostring(ok and (reason or "unspecified rejection") or eligible)
                                reasons[reason] = (reasons[reason] or 0) + 1
                            end
                        end
                    end
                else
                    unmatched += 1
                end
            end
        end
        local detail = {}
        for reason, count in pairs(reasons) do detail[#detail + 1] = reason .. "=" .. count end
        table.sort(detail)
        local summary = string.format("Loaded surfaces=%d | template=%s | hallway=%d | eligible=%d | outside=%d | unmatched=%d | rejected=%d",
            #candidates, template and "ready" or "missing", nearby, #lockers, outside, unmatched, rejected)
        if #detail > 0 then summary ..= " | " .. table.concat(detail, "; ") end
        if summary ~= previousSummary then Logger.Log(summary); previousSummary = summary end
        Runtime.LastResolveDiagnostic = summary
        if #lockers > 0 then
            local rng = Random.new()
            for i = #lockers, 2, -1 do
                local j = rng:NextInteger(1, i)
                lockers[i], lockers[j] = lockers[j], lockers[i]
            end
            return lockers
        end
        waitForStep(Config.PollRate)
    until os.clock() >= deadline
    if not Runtime.ClickTemplate then
        error("Reference locker surface is still unavailable after the hallway load request. " .. tostring(previousSummary))
    end
    error("No hallway doors passed checks after loading. No teleport or click sent. " .. tostring(previousSummary))
end


local function teleportInFront(part, localHit)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    assert(root and humanoid and humanoid.Health > 0, "Character is not ready.")
    local hit = part.CFrame:PointToWorldSpace(localHit)
    local normal = getApproachNormal(part, localHit)
    local approach = hit + normal * Config.StandDistance

    local spawn = part
    while spawn.Parent and spawn.Parent ~= Workspace do spawn = spawn.Parent end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character, spawn }
    params.RespectCanCollide = true
    local floor = Workspace:Raycast(
        approach + Vector3.new(0, Config.FloorProbeUp, 0),
        Vector3.new(0, -Config.FloorProbeDown, 0), params)
    assert(floor and floor.Normal.Y > 0.6, "No walkable floor in front of the locker; teleport skipped.")

    local height = humanoid.HipHeight + root.Size.Y * 0.5
    if humanoid.RigType == Enum.HumanoidRigType.R6 then
        local leg = character:FindFirstChild("Left Leg")
        assert(leg and leg:IsA("BasePart"), "R6 leg is missing.")
        height += leg.Size.Y
    end
    local destination = Vector3.new(approach.X, floor.Position.Y + height + 0.1, approach.Z)
    local facing = Vector3.new(hit.X, destination.Y, hit.Z)
    local desiredRoot = CFrame.lookAt(destination, facing)

    -- Preserve the character pivot's offset from its root for either rig type.
    local rootToPivot = root.CFrame:ToObjectSpace(character:GetPivot())
    humanoid.Sit = false
    character:PivotTo(desiredRoot * rootToPivot)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    waitForStep(Config.TeleportSettle)
    assert(player.Character == character and root.Parent and humanoid.Health > 0,
        "Character changed during teleport.")
    assert((root.Position - destination).Magnitude <= Config.TeleportTolerance,
        "Character did not stay at the destination; no click sent.")
    Logger.Log("Moved in front of the locker.")
    return normal
end

local function aimAtDoor(part, localHit, normal)
    local camera = Workspace.CurrentCamera
    assert(camera and part:IsDescendantOf(Workspace), "Camera or locker is unavailable.")
    local hit = part.CFrame:PointToWorldSpace(localHit)
    local position = hit + normal * Config.CameraDistance + Vector3.new(0, Config.CameraHeight, 0)
    local aimed = CFrame.lookAt(position, hit)
    cameraState = {
        Camera = camera, Type = camera.CameraType,
        CFrame = camera.CFrame, Focus = camera.Focus, Aimed = aimed,
    }
    -- Camera sits between the character and door so the avatar doesn't cover the click.
    camera.CameraType = Enum.CameraType.Scriptable
    camera.CFrame = aimed
    camera.Focus = CFrame.new(hit)
    waitForStep(Config.MouseSettle)
    local screen, onScreen = camera:WorldToScreenPoint(hit)
    assert(onScreen and screen.Z > 0, "Door left the camera view before clicking.")
    local inset = GuiService:GetGuiInset()
    return { X = math.floor(screen.X + inset.X + 0.5), Y = math.floor(screen.Y + inset.Y + 0.5) }
end

local function restoreCamera()
    if not cameraState then return end
    local saved = cameraState
    cameraState = nil
    local camera = saved.Camera
    -- If the locker UI took over the camera, leave its new camera state alone.
    if Workspace.CurrentCamera == camera and camera.CameraType == Enum.CameraType.Scriptable
        and camera.CFrame == saved.Aimed
    then
        if saved.Type == Enum.CameraType.Scriptable then
            camera.CFrame = saved.CFrame
            camera.Focus = saved.Focus
        end
        camera.CameraType = saved.Type
    end
end

local function clickPoint(point, door)
    assert(not UserInputService:GetFocusedTextBox(), "Exit the focused text box before testing.")
    lastX, lastY = point.X, point.Y
    VirtualInputManager:SendMouseMoveEvent(lastX, lastY, game)
    waitForStep(Config.MouseSettle)
    local mouse = player:GetMouse()
    local cursorDeadline = os.clock() + 1.0
    repeat
        local surface = mouse.Target
        if surface and surface:IsDescendantOf(door) then break end
        waitForStep(Config.PollRate)
    until os.clock() >= cursorDeadline
    local surface = mouse.Target
    Logger.Log("Mouse surface: " .. (surface and surface:GetFullName() or "none"))
    assert(surface and surface:IsDescendantOf(door),
        "Mouse is not over the selected door; click skipped.")
    -- Mark before sending so error cleanup also attempts a release.
    mouseDown = true
    VirtualInputManager:SendMouseButtonEvent(lastX, lastY, 0, true, game, 1)
    waitForStep(Config.MouseHold)
    assert(releaseMouse(), "Could not release the simulated mouse button.")
end


function Runtime.Stop(reason)
    if not Runtime.Running then return end
    Runtime.Running = false
    Runtime.StopReason = reason
    if Runtime.Tidy and Runtime.Tidy.Running then Runtime.Tidy.Stop("Locker controller stopped.") end
    for _, connection in ipairs(Runtime.Connections) do connection:Disconnect() end
    table.clear(Runtime.Connections)
    releaseMouse()
    local ok, err = pcall(restoreCamera)
    if not ok then Logger.Warn("Camera cleanup: " .. tostring(err)) end
    Logger.Log(reason or "Stopped.")
end
local function connect(signal, callback)
    table.insert(Runtime.Connections, signal:Connect(callback))
end
local function visible(instance)
    if not instance or not instance:IsDescendantOf(player.PlayerGui) then return false end
    local node = instance
    while node and node ~= player.PlayerGui do
        if node:IsA("GuiObject") and not node.Visible then return false end
        if node:IsA("ScreenGui") and not node.Enabled then return false end
        node = node.Parent
    end
    return true
end
local function waitUntil(predicate, seconds)
    local deadline = os.clock() + seconds
    repeat
        assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
        local result = predicate()
        if result then return result end
        waitForStep(Config.PollRate)
    until os.clock() >= deadline
    return predicate()
end
local function required(parent, name)
    local result = parent:FindFirstChild(name)
    assert(result, "Missing instance: " .. parent:GetFullName() .. "." .. name)
    return result
end

-- BEGIN LOCKER POLICY
local function allowedMode(mode, ownerId, localUserId)
    if ownerId ~= nil and ownerId ~= localUserId then return nil end
    if mode == "Set" then return "Set" end
    if mode == "Unlock" and ownerId == localUserId then return "Unlock" end
    return nil
end
-- END LOCKER POLICY

local function clickGui(button)
    assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
    assert(button:IsA("GuiButton") and visible(button), "Requested button is not visible.")
    assert(not UserInputService:GetFocusedTextBox() and not GuiService.MenuIsOpen,
        "Close text input or the Roblox menu before running.")
    local deadline, stableAt = os.clock() + Config.GuiSettleTimeout, os.clock()
    local lastPosition, lastSize = button.AbsolutePosition, button.AbsoluteSize
    repeat
        waitForStep(Config.PollRate)
        assert(visible(button), "Button disappeared while the menu was settling.")
        local position, size = button.AbsolutePosition, button.AbsoluteSize
        if math.abs(position.X - lastPosition.X) > 1 or math.abs(position.Y - lastPosition.Y) > 1
            or math.abs(size.X - lastSize.X) > 1 or math.abs(size.Y - lastSize.Y) > 1 then
            stableAt, lastPosition, lastSize = os.clock(), position, size
        end
        if size.X > 0 and size.Y > 0 and os.clock() - stableAt >= Config.GuiStableSeconds then break end
    until os.clock() >= deadline
    assert(os.clock() - stableAt >= Config.GuiStableSeconds and lastSize.X > 0 and lastSize.Y > 0,
        "Locker menu did not settle before the click timeout.")
    -- AbsolutePosition remains in CoreUISafeInsets coordinates even with IgnoreGuiInset=true.
    local center = button.AbsolutePosition + button.AbsoluteSize * 0.5 + GuiService:GetGuiInset()
    lastX, lastY = math.floor(center.X), math.floor(center.Y)
    Logger.Log(string.format("GUI target: %s | click=(%d, %d)", button:GetFullName(), lastX, lastY))
    VirtualInputManager:SendMouseMoveEvent(lastX, lastY, game)
    mouseDown = true
    VirtualInputManager:SendMouseButtonEvent(lastX, lastY, 0, true, game, 1)
    waitForStep(Config.MouseHold)
    assert(releaseMouse(), "Could not release the mouse.")
end
local function findButton(container)
    local explicit = container:FindFirstChild("Button")
    if explicit and explicit:IsA("GuiButton") and visible(explicit) then return explicit end
    local found
    for _, child in ipairs(container:GetDescendants()) do
        if child:IsA("GuiButton") and visible(child) then
            assert(not found, "Multiple visible buttons under " .. container:GetFullName())
            found = child
        end
    end
    if not found and container:IsA("GuiButton") and visible(container) then return container end
    assert(found, "No visible button under " .. container:GetFullName())
    return found
end

local function openLocker(locker)
    local inside = required(locker, "InsideLocker")
    if visible(inside) then return end
    local network = required(game:GetService("ReplicatedStorage"), "RH4LockerNetwork")
    local submit = required(network, "SubmitCombination")
    connect(required(network, "PromptCombination").OnClientEvent, function(isOpen, mode, ownerId)
        if not Runtime.Running then return end
        Runtime.PromptVersion += 1
        if isOpen then
            Runtime.Prompt = {Mode = mode, OwnerId = ownerId, Version = Runtime.PromptVersion}
        else Runtime.Prompt = nil end
    end)
    connect(required(network, "Wrong").OnClientEvent, function() Runtime.WrongVersion += 1 end)
    local function closeKeypad()
        if not combinationVisible(player.PlayerGui) then return end
        assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
        submit:FireServer(nil, "Close")
        assert(waitUntil(function() return not combinationVisible(player.PlayerGui) end, 4),
            "Keypad did not close; no other locker will be selected.")
    end
    closeKeypad()
    local candidates = resolveTargets()
    for index = 1, math.min(#candidates, Config.MaxLockerAttempts) do
        assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
        if visible(inside) then return end
        local candidate = candidates[index]
        Runtime.Prompt = nil
        local beforePrompt = Runtime.PromptVersion
        local function attempt()
            Logger.Log(string.format("Trying random hallway locker %d/%d at %s",
                index, math.min(#candidates, Config.MaxLockerAttempts), tostring(candidate.Part.Position)))
            local normal = teleportInFront(candidate.Part, candidate.LocalHit)
            if not combinationVisible(player.PlayerGui) then
                local point = aimAtDoor(candidate.Part, candidate.LocalHit, normal)
                clickPoint(point, candidate.Part.Parent)
            end
            local prompted = waitUntil(function()
                return visible(inside) or (Runtime.Prompt and Runtime.Prompt.Version > beforePrompt
                    and combinationVisible(player.PlayerGui))
            end, Config.OpenTimeout)
            if visible(inside) then return true end
            if not prompted then return false, "No fresh combination prompt." end
            for _ = 1, 2 do
                local prompt = Runtime.Prompt
                local mode = prompt and allowedMode(prompt.Mode, prompt.OwnerId, player.UserId)
                if not mode then
                    return false, "Claimed by another player or ownership/mode unknown; skipping."
                end
                local wrongBefore, version = Runtime.WrongVersion, prompt.Version
                assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
                Logger.Log("Submitting 1123 in " .. mode .. " mode.")
                submit:FireServer(Config.Combination, mode)
                waitUntil(function()
                    return visible(inside) or Runtime.WrongVersion ~= wrongBefore
                        or (Runtime.Prompt and Runtime.Prompt.Version > version)
                end, Config.UnlockTimeout)
                if visible(inside) then return true end
                if Runtime.WrongVersion ~= wrongBefore then return false, "1123 was rejected; skipping." end
                if not Runtime.Prompt or Runtime.Prompt.Version <= version then
                    return false, "Locker did not open after combination submission."
                end
            end
            return false, "Combination prompt did not complete within two submissions."
        end
        local ok, opened, reason = pcall(attempt)
        releaseMouse()
        restoreCamera()
        assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
        if ok and opened then Logger.Log("Locker opened."); return end
        Logger.Warn(ok and reason or tostring(opened))
        closeKeypad()
    end
    error("No eligible locker opened within the attempt limit.")
end

local function startTidyController()
-- BEGIN EMBEDDED TIDY
-- Tidy Textbooks: play, intentionally lose, cash out when available, repeat.
-- Stop: _G.Campus4TidyRuntime.Stop()
local Config = {
    TargetScoreMin = 50, TargetScoreMax = 65,
    MaxOffTargetRounds = 3,
    CashoutIntervalSeconds = 30 * 60,
    CashoutWaitTimeout = 35 * 60,
    WaitForGameSeconds = 60, MaxRoundSeconds = 600,
    IdleTimeoutSeconds = 30, InputAckTimeoutSeconds = 15,
    MinPressInterval = 0.25, KeyHoldSeconds = 0.05,
    IdlePollSeconds = 0.5, LogEveryPlacements = 10,
}

-- BEGIN TESTABLE LOGIC
local function readColumns(cells)
    if not cells or #cells == 0 then return nil end
    local occupied, slots, maximum = {}, {}, 0
    for _, cell in ipairs(cells) do
        local column = cell.LayoutOrder
        if type(column) ~= "number" or column % 1 ~= 0 or column < 1 or column > 7
            or slots[column] then
            return nil
        end
        slots[column] = cell.Name
        maximum = math.max(maximum, column)
        if cell.Name == "BookTemplate" then
            table.insert(occupied, column)
        elseif cell.Name ~= "Blank" then
            return nil
        end
    end
    if #occupied == 0 then return nil end
    table.sort(occupied)
    for column = 1, maximum do
        if not slots[column] then return nil end
        local expected = column < occupied[1] and "Blank" or "BookTemplate"
        if slots[column] ~= expected then return nil end
    end
    return occupied
end


local function boardState(score, rows, scrolling)
    if scrolling or type(score) ~= "number" or score < 0 or score % 1 ~= 0 then return nil end
    local index = score == 0 and 1 or ((score - 1) % 12) + 2
    for higher = index + 1, 13 do
        if rows[higher] and #rows[higher] > 0 then return nil end
    end
    local moving = readColumns(rows[index])
    if not moving then return nil end
    if index == 1 then
        if #moving == 3 then return index, moving, nil end
        return nil
    end
    local support = readColumns(rows[index - 1])
    if not support or #moving ~= #support then return nil end
    return index, moving, support
end

local function decision(score, target, rows, scrolling)
    local index, moving, support = boardState(score, rows, scrolling)
    if not index then return nil end
    if index == 1 then
        -- An edge stack leaves room for a zero-overlap miss at the end.
        return moving[1] == 1 and "Place" or nil
    end
    local overlap = 0
    for _, column in ipairs(moving) do
        if column >= support[1] and column <= support[#support] then overlap += 1 end
    end
    local width = #moving
    local canMiss = support[1] > width or support[#support] <= 7 - width
    if not canMiss then
        -- A pre-existing centered stack may need trimming before the target.
        if score >= Config.TargetScoreMax then return "CannotLose" end
        if overlap > 0 and overlap < width then return "Place" end
        return nil
    end
    if score >= target then return overlap == 0 and "Lose" or nil end
    return overlap == width and "Place" or nil
end

local function placement(score, rows, scrolling)
    if decision(score, math.huge, rows, scrolling) == "Place" then
        return score == 0 and 1 or ((score - 1) % 12) + 2
    end
    return nil
end

local function cashoutAction(confirmed, available, pendingAt, now, timeout)
    if confirmed then return "Confirmed" end
    if pendingAt then return now - pendingAt > timeout and "Timeout" or "Wait" end
    return available and "Click" or "Wait"
end
-- END TESTABLE LOGIC

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local player = Players.LocalPlayer
assert(player, "[Tidy] Run this in the client.")
local old = _G.Campus4TidyRuntime
if old and old.Stop then old.Stop("Replaced by a new run.") end
local runtime = {Running = true, Connections = {}, LastCashoutAt = lastCashoutAt or (old and old.LastCashoutAt)}
_G.Campus4TidyRuntime = runtime
local keyDown, mouseDown, mouseX, mouseY = false, false, 0, 0

local function releaseKey()
    if not keyDown then return true end
    local ok, err = pcall(function()
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    end)
    if ok then keyDown = false else warn("[Tidy] Key release: " .. tostring(err)) end
    return ok
end
local function releaseMouse()
    if not mouseDown then return true end
    local ok, err = pcall(function()
        VirtualInputManager:SendMouseButtonEvent(mouseX, mouseY, 0, false, game, 1)
    end)
    if ok then mouseDown = false else warn("[Tidy] Mouse release: " .. tostring(err)) end
    return ok
end
function runtime.Stop(reason)
    if not runtime.Running then return end
    runtime.Running = false
    runtime.StopReason = reason
    for _, connection in ipairs(runtime.Connections) do connection:Disconnect() end
    table.clear(runtime.Connections)
    for _ = 1, 3 do
        local keyReleased, mouseReleased = releaseKey(), releaseMouse()
        if keyReleased and mouseReleased then break end
    end
    print("[Tidy] " .. (reason or "Stopped."))
end
local function connect(signal, callback)
    table.insert(runtime.Connections, signal:Connect(callback))
end
local function visible(instance)
    if not instance or not instance:IsDescendantOf(player.PlayerGui) then return false end
    local current = instance
    while current and current ~= player.PlayerGui do
        if current:IsA("GuiObject") and not current.Visible then return false end
        if current:IsA("ScreenGui") and not current.Enabled then return false end
        current = current.Parent
    end
    return true
end
local function required(parent, name)
    local item = parent:FindFirstChild(name)
    assert(item, "Missing GUI: " .. parent:GetFullName() .. "." .. name)
    return item
end
local function clickButton(button)
    assert(nightGuard(), "Campus nightly session ended.")
    assert(button:IsA("GuiButton") and visible(button), "Cash-out button is not visible.")
    -- AbsolutePosition uses CoreUISafeInsets coordinates regardless of IgnoreGuiInset.
    local center = button.AbsolutePosition + button.AbsoluteSize * 0.5 + GuiService:GetGuiInset()
    mouseX, mouseY = math.floor(center.X), math.floor(center.Y)
    VirtualInputManager:SendMouseMoveEvent(mouseX, mouseY, game)
    mouseDown = true
    VirtualInputManager:SendMouseButtonEvent(mouseX, mouseY, 0, true, game, 1)
    task.wait(Config.KeyHoldSeconds)
    assert(releaseMouse(), "Could not release the mouse after cash-out.")
end

local function run()
    assert(nightGuard(), "Campus nightly session ended.")
    local playerGui = player:WaitForChild("PlayerGui", 10)
    assert(playerGui, "PlayerGui did not load.")
    local deadline, panel = os.clock() + Config.WaitForGameSeconds, nil
    print("[Tidy] Waiting for the Tidy Textbooks panel.")
    repeat
        local locker = playerGui:FindFirstChild("Locker")
        panel = locker and locker:FindFirstChild("TidyTextbooksGame")
        if panel and visible(panel) then break end
        task.wait(0.1)
    until not runtime.Running or os.clock() >= deadline
    if not runtime.Running then return end
    assert(panel and visible(panel), "Tidy Textbooks did not open.")
    local grid, startPanel = required(panel, "Grid"), required(panel, "Start")
    local gameOver, results = required(panel, "GameOver"), required(panel, "ResultsFrame")
    local scoreLabel, leaderboard = required(results, "Score"), required(panel, "HighScoresLeaderboard")
    local cashContainer = required(gameOver, "CashOutButton")
    local cashButton = required(required(required(cashContainer, "BG"), "MoveDown"), "TextButton")
    local alreadySent, cooldown = required(gameOver, "AlreadySentScore"), required(gameOver, "CashOutCooldown")
    local rows = {}
    for i = 1, 13 do rows[i] = required(grid, tostring(i)) end

    local phase, pending, cashPending, cashConfirmed = "Ready", nil, nil, false
    local roundAt, progressAt, waitAt = os.clock(), os.clock(), os.clock()
    local lastPress, lastScore, idlePoll, waitLog = -math.huge, nil, -math.huge, -math.huge
    local queued, busy = false, false
    local offTargetRounds = 0
    local rng = Random.new()
    local function newRound()
        runtime.TargetScore = rng:NextInteger(Config.TargetScoreMin, Config.TargetScoreMax)
        roundAt, progressAt, lastScore = os.clock(), os.clock(), nil
        pending, cashPending, cashConfirmed = nil, nil, false
        phase = "Playing"
        print("[Tidy] New round: intentionally lose at score " .. runtime.TargetScore)
    end
    local function sendSpace(kind, score)
        if not runtime.Running then return end
        if not nightGuard() then runtime.Stop("Yielding to Campus."); return end
        pending = {Kind = kind, Score = score, At = os.clock()}
        lastPress = pending.At
        keyDown = true
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        task.delay(Config.KeyHoldSeconds, function()
            if not releaseKey() then runtime.Stop("Key release failed; cleanup retried it.") end
        end)
    end
    local stacker = game:GetService("ReplicatedStorage"):FindFirstChild("StackerMinigame")
    local cashRemote = stacker and stacker:FindFirstChild("CashOut")
    if cashRemote and cashRemote:IsA("RemoteEvent") then
        connect(cashRemote.OnClientEvent, function(_, canSubmit)
            if cashPending and canSubmit == false then
                cashConfirmed = true
                runtime.LastCashoutAt, runtime.Completed = os.clock(), true
                onNightCashout(runtime.LastCashoutAt)
                runtime.Stop("Nightly cash-out complete.")
            end
        end)
    end

    local function evaluate()
        if not runtime.Running then return end
        runtime.Phase = phase
        if not nightGuard() then runtime.Stop("Yielding to Campus class/captcha lifecycle."); return end
        local now = os.clock()
        -- Cooldown states never scan the board and poll only twice per second.
        if phase ~= "Playing" and now - idlePoll < Config.IdlePollSeconds then return end
        idlePoll = now
        if not visible(panel) then runtime.Stop("Tidy Textbooks closed."); return end
        local blocked = UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen
            or visible(leaderboard) or UserInputService:IsKeyDown(Enum.KeyCode.Space)

        if phase == "Ready" then
            if visible(gameOver) then
                phase, waitAt = "Cashout", now
            elseif visible(startPanel) then
                if blocked then return end
                newRound()
                sendSpace("Start", 0)
                return
            elseif visible(results) then newRound()
            elseif now - waitAt > Config.IdleTimeoutSeconds then
                runtime.Stop("No recognizable Tidy game state."); return
            else return end
        end

        if phase == "Playing" and visible(gameOver) and not (pending and pending.Kind == "Start") then
            phase, waitAt, pending = "Cashout", now, nil
            assert(releaseKey(), "Could not release Space at Game Over.")
            local finalScore = required(gameOver, "Score").Text
            print("[Tidy] Round ended. Score: " .. finalScore .. "; reward: " .. required(gameOver, "Reward").Text)
        end
        if phase == "Cashout" then
            assert(visible(gameOver), "Results panel closed while waiting for cash-out.")
            if not cashPending and not cashConfirmed and not visible(alreadySent) then
                local finalScore = tonumber(required(gameOver, "Score").Text)
                assert(finalScore and finalScore % 1 == 0, "Final score is unreadable; cash-out skipped.")
                if finalScore < Config.TargetScoreMin or finalScore > Config.TargetScoreMax then
                    offTargetRounds += 1
                    if offTargetRounds >= Config.MaxOffTargetRounds then
                        runtime.Stop("Repeated results outside 50-65; check input timing. No cash-out sent.")
                    else
                        print("[Tidy] Score " .. finalScore .. " is outside 50-65; retrying without cashing out.")
                        phase, pending, waitAt = "Restart", nil, now
                    end
                    return
                end
            end
            local intervalReady = not runtime.LastCashoutAt
                or now - runtime.LastCashoutAt >= Config.CashoutIntervalSeconds
            local action = cashoutAction(cashConfirmed or visible(alreadySent),
                visible(cashButton) and not visible(cooldown) and intervalReady,
                cashPending, now, Config.InputAckTimeoutSeconds)
            if action == "Confirmed" then
                offTargetRounds = 0
                if cashPending then
                    runtime.LastCashoutAt = now
                    runtime.Completed = true
                    onNightCashout(runtime.LastCashoutAt)
                    runtime.Stop("Nightly cash-out complete.")
                    return
                else print("[Tidy] This result was already cashed out; preparing the next round.") end
                phase, pending, cashPending, waitAt = "Restart", nil, nil, now
            elseif action == "Timeout" then
                runtime.Stop("Cash-out was clicked but not confirmed. Stopped to avoid duplicate requests.")
            elseif now - waitAt > Config.CashoutWaitTimeout then
                runtime.Stop("Cash-out never became available within 35 minutes; check cooldown and eligibility.")
            elseif action == "Click" and not blocked then
                cashPending = now
                print("[Tidy] Cashing out the displayed EXP reward.")
                clickButton(cashButton)
            elseif now - waitLog >= 300 then
                waitLog = now
                local label = cooldown:FindFirstChild("cooldown")
                print("[Tidy] Waiting for cash-out eligibility; displayed cooldown: " .. (label and label.Text or "unknown"))
            end
            return
        end
        if phase == "Restart" then
            if now - waitAt > Config.IdleTimeoutSeconds then runtime.Stop("Cannot restart while input is blocked."); return end
            if blocked or keyDown or now - lastPress < Config.MinPressInterval then return end
            newRound()
            sendSpace("Start", 0) -- The supplied Space handler restarts directly from GameOver.
            return
        end

        if now - roundAt > Config.MaxRoundSeconds then runtime.Stop("Round time limit reached."); return end
        local score = tonumber(scoreLabel.Text)
        if pending then
            local acknowledged = pending.Kind == "Start" and not visible(startPanel) and visible(results)
                or pending.Kind ~= "Start" and score and score > pending.Score
            if acknowledged then
                if pending.Kind == "Lose" then warn("[Tidy] The miss landed late; retrying a zero-overlap miss.") end
                pending, progressAt = nil, now
            elseif now - pending.At > Config.InputAckTimeoutSeconds then
                runtime.Stop("Game did not acknowledge " .. pending.Kind .. " input."); return
            else return end
        end
        if score ~= lastScore then
            lastScore, progressAt = score, now
            if score and score > 0 and score % Config.LogEveryPlacements == 0 then print("[Tidy] Score: " .. score) end
        end
        if now - progressAt > Config.IdleTimeoutSeconds then runtime.Stop("No round progress; check focus or board state."); return end
        if blocked or keyDown or now - lastPress < Config.MinPressInterval then return end
        if visible(startPanel) or not visible(results) or not visible(grid) or not score then return end

        local position = grid.Position
        local scrolling = math.abs(position.Y.Scale) > 0.001 or math.abs(position.Y.Offset) > 1
        local cells = {}
        -- Only the active/support rows need their full children copied.
        local activeIndex = score == 0 and 1 or ((score - 1) % 12) + 2
        for index = math.max(1, activeIndex - 1), 13 do
            local row = {}
            for _, child in ipairs(rows[index]:GetChildren()) do
                if child:IsA("GuiObject") and (child.Name == "BookTemplate" or child.Name == "Blank") then
                    table.insert(row, {Name = child.Name, LayoutOrder = child.LayoutOrder})
                    if index > activeIndex then break end
                end
            end
            cells[index] = row
        end
        local action = decision(score, runtime.TargetScore, cells, scrolling)
        if action == "CannotLose" then
            runtime.Stop("Existing centered stack cannot be missed without exceeding 65. Start a fresh round.")
        elseif action then
            if action == "Lose" then print("[Tidy] Target reached; dropping the books with zero overlap.") end
            sendSpace(action, score)
        end
    end

    local function schedule()
        if queued or busy or not runtime.Running then return end
        queued = true
        task.defer(function()
            queued = false
            if not runtime.Running or busy then return end
            busy = true
            local ok, err = pcall(evaluate)
            busy = false
            if not ok then runtime.Stop("Stopped: " .. tostring(err)) end
        end)
    end
    for _, row in ipairs(rows) do
        connect(row.ChildAdded, schedule)
        connect(row.ChildRemoved, schedule)
    end
    connect(scoreLabel:GetPropertyChangedSignal("Text"), schedule)
    connect(RunService.Heartbeat, function()
        if phase == "Playing" or os.clock() - idlePoll >= Config.IdlePollSeconds then schedule() end
    end)
    schedule()
end
task.spawn(function()
    local ok, err = pcall(run)
    if not ok then runtime.Stop("Stopped: " .. tostring(err)) end
end)

-- END EMBEDDED TIDY
    return _G.Campus4TidyRuntime
end

local function run()
    assert(player, "Run this on the client.")
    Logger.Log("Locker + Tidy controller v" .. Config.Version)
    local playerGui = player:WaitForChild("PlayerGui", Config.LoadTimeout)
    assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
    assert(playerGui, "PlayerGui did not load.")
    local locker = required(playerGui, "Locker")
    local tidy = required(locker, "TidyTextbooksGame")
    if not visible(tidy) then
        openLocker(locker)
        local decorate = required(required(locker, "InsideLocker"), "Decorate")
        local entry = required(decorate, "TidyTextbooks")
        local opened = false
        for attempt = 1, Config.GameButtonAttempts do
            if visible(tidy) then opened = true; break end
            local button = findButton(entry)
            local downReceived, clickReceived = false, false
            local downConnection = button.MouseButton1Down:Connect(function() downReceived = true end)
            local clickConnection = button.MouseButton1Click:Connect(function() clickReceived = true end)
            table.insert(Runtime.Connections, downConnection)
            table.insert(Runtime.Connections, clickConnection)
            local ok, err = pcall(clickGui, button)
            if ok then opened = waitUntil(function() return visible(tidy) end, Config.OpenTimeout) end
            downConnection:Disconnect()
            clickConnection:Disconnect()
            Logger.Log(string.format("Locker Game attempt %d: down=%s | click=%s | gameOpen=%s",
                attempt, tostring(downReceived), tostring(clickReceived), tostring(opened)))
            assert(ok, err)
            if opened then break end
            assert(not clickReceived, "Locker Game received the click but did not open. GUI target logged above.")
        end
        assert(opened, "Locker Game did not receive a working click. Check the logged GUI target and any overlay covering it.")
    end
    assert(Runtime.Running and nightGuard(), "Campus nightly session ended.")
    Runtime.Tidy = startTidyController()
    while Runtime.Running and Runtime.Tidy.Running do task.wait(0.5) end
end
task.spawn(function()
    local ok, err = pcall(run)
    if Runtime.Running then
        Runtime.Stop(ok and "Tidy controller finished." or ("Stopped: " .. tostring(err)))
    end
end)

-- END NIGHT LOCKER ENGINE
    return _G.Campus4LockerClickRuntime
end

function Night:SetPerformance(mode)
    if self.PerformanceMode == mode then return end
    self.PerformanceMode = mode
    if self.SavedFPS and type(setfpscap) == "function" then
        pcall(setfpscap, mode == "Waiting" and self.SavedFPS or Config.LockerNight.ActiveFPS)
    end
    if self.RenderingWasDisabled then
        local enabled = mode == "Opening"
        if type(set3drenderingenabled) == "function" then pcall(set3drenderingenabled, enabled) end
        pcall(function() RunService:Set3dRenderingEnabled(enabled) end)
    end
end
function Night:RestorePerformance()
    if self.SavedFPS and type(setfpscap) == "function" then pcall(setfpscap, self.SavedFPS) end
    if self.RenderingWasDisabled then
        if type(set3drenderingenabled) == "function" then pcall(set3drenderingenabled, false) end
        pcall(function() RunService:Set3dRenderingEnabled(false) end)
    end
    self.SavedFPS, self.RenderingWasDisabled, self.PerformanceMode = nil, nil, nil
end
function Night:Run(sessionId)
    self.Running = true
    self.State.Attempts += 1
    local epoch = self.State.Epoch
    local function guard()
        return _G.Campus4Runtime == hostOwner and self.Running and self:IsEnabled()
            and ClassController.ActiveModule == self and ClassController.SessionId == sessionId
            and not hostOwner.CaptchaActive and self:WindowEligible()
    end
    local function cashoutConfirmed(at)
        self.State.LastCashoutAt, self.State.DoneEpoch = at, epoch
        Logger.Log("[NightLocker] Cash-out confirmed; nightly visit complete. Next visit is next in-game night.")
    end
    self.SavedFPS = nil
    if type(getfpscap) == "function" then
        local ok, fps = pcall(getfpscap)
        if ok and type(fps) == "number" and fps >= 0 then self.SavedFPS = fps end
    end
    if not self.SavedFPS and _G.Campus4MassInstanceMode then
        self.SavedFPS = tonumber(_G.Campus4MassInstanceFPS) or 5
    end
    self.RenderingWasDisabled = _G.Campus4MassInstanceMode and _G.Campus4Disable3DRendering
    self:SetPerformance("Opening")
    Logger.Log(string.format("[NightLocker] Night %d, visit %d/%d: opening/resuming locker and Tidy.",
        epoch, self.State.Attempts, Config.LockerNight.MaxAttemptsPerNight))
    local engine = launchNightLocker(guard, cashoutConfirmed, self.State.LastCashoutAt)
    self.Engine = engine
    while engine and engine.Running do
        if not guard() then engine.Stop("Yielding to Campus class/captcha lifecycle."); break end
        local tidy = engine.Tidy
        self:SetPerformance(not tidy and "Opening" or (tidy.Phase == "Cashout" and "Waiting" or "Playing"))
        task.wait(Config.LockerNight.SessionPollRate)
    end
    if engine and engine.Tidy and engine.Tidy.LastCashoutAt then
        self.State.LastCashoutAt = engine.Tidy.LastCashoutAt
    end
    if engine and engine.Tidy and engine.Tidy.Completed and guard() then
        local locker = PlayerGui:FindFirstChild("Locker")
        self:ExitTidyGame(locker and locker:FindFirstChild("TidyTextbooksGame"), sessionId)
    end
    if self.State.Epoch == epoch and self.State.DoneEpoch ~= epoch then
        if hostOwner.CaptchaActive then self.State.Attempts = math.max(0, self.State.Attempts - 1) end
        self.State.NextAttemptAt = os.clock() + Config.LockerNight.RetryDelay
        Logger.Log("[NightLocker] Visit interrupted or pending. Unclaimed results are retained; recovery is limited to the nightly window.")
    end
end
function Night:ExitTidyGame(tidy, sessionId)
    if not tidy or not nightGuiVisible(tidy) then return true end
    if sessionId then
        local function ownsInput()
            return _G.Campus4Runtime == hostOwner and self.Running
                and ClassController.ActiveModule == self and ClassController.SessionId == sessionId
                and not hostOwner.CaptchaActive and not GuiService.MenuIsOpen
                and not UserInputService:GetFocusedTextBox()
        end
        local left = tidy:FindFirstChild("LeftButtons")
        local exit = left and left:FindFirstChild("ExitGame")
        local button = exit and (exit:IsA("GuiButton") and exit or exit:FindFirstChild("Button"))
        if exit and (not button or not button:IsA("GuiButton")) then
            button = nil
            for _, node in ipairs(exit:GetDescendants()) do
                if node:IsA("GuiButton") and nightGuiVisible(node) then
                    if button then button = nil; break end
                    button = node
                end
            end
        end
        if not button or not button:IsA("GuiButton") then
            Logger.Warn("[NightLocker] No unique clickable button at PlayerGui.Locker.TidyTextbooksGame.LeftButtons.ExitGame.")
            return false
        end
        for attempt = 1, Config.LockerNight.ExitAttempts do
            if not ownsInput() then return false end
            if not nightGuiVisible(tidy) then return true end
            task.wait(Config.LockerNight.ExitSettle)
            if not ownsInput() or not nightGuiVisible(button) then return false end
            local size = button.AbsoluteSize
            if size.X <= 0 or size.Y <= 0 then return false end
            local center = button.AbsolutePosition + size * 0.5 + GuiService:GetGuiInset()
            local x, y = math.floor(center.X), math.floor(center.Y)
            Logger.Log(string.format("[NightLocker] Exit click %d: %s at (%d, %d)", attempt, button:GetFullName(), x, y))
            local held = false
            local ok, err = pcall(function()
                VirtualInputManager:SendMouseMoveEvent(x, y, game)
                held = true
                VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
                task.wait(Config.LockerNight.ExitMouseHold)
            end)
            for _ = 1, 3 do
                if not held then break end
                local released = pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
                if released then held = false end
            end
            if not ok or held then
                Logger.Warn("[NightLocker] Exit input failed: " .. tostring(err or "mouse release failed"))
                return false
            end
            local deadline = os.clock() + Config.LockerNight.ExitAckTimeout
            while nightGuiVisible(tidy) and ownsInput() and os.clock() < deadline do task.wait(0.05) end
            if not nightGuiVisible(tidy) then
                Logger.Log("[NightLocker] Exit Game clicked; Tidy panel confirmed closed after cash-out.")
                return true
            end
        end
        Logger.Warn("[NightLocker] Exit clicks sent but panel stayed open; check overlays. Cash-out is already recorded.")
        return false
    end
    -- All three Exit Game controls use the same handler in StackerMinigameLocal.
    for _, name in ipairs({"LeftButtons", "GameOver", "Start"}) do
        local container = tidy:FindFirstChild(name)
        local exit = container and container:FindFirstChild("ExitGame")
        if exit then
            local buttons = exit:IsA("GuiButton") and {exit} or exit:GetDescendants()
            for _, button in ipairs(buttons) do
                if button:IsA("GuiButton") and nightGuiVisible(button) then
                    pcall(Utils.fireClick, button)
                    if not nightGuiVisible(tidy) then
                        Logger.Log("[NightLocker] Exit Game pressed; Tidy panel closed.")
                        return true
                    end
                end
            end
        end
    end
    Logger.Warn("[NightLocker] Exit Game did not close the Tidy panel; no new round will be started.")
    return false
end
function Night:Stop(reason)
    local ownedSession = self.Running or self.Engine ~= nil
    self.Running = false
    if self.State.DoneEpoch ~= self.State.Epoch then
        self.State.NextAttemptAt = os.clock() + Config.LockerNight.RetryDelay
    end
    if self.Engine and self.Engine.Running then self.Engine.Stop(reason or "Night window ended.") end
    self:RestorePerformance()
    -- Use the game's Exit Game handler so its result remains available on reopening.
    local locker = PlayerGui:FindFirstChild("Locker")
    local tidy = locker and locker:FindFirstChild("TidyTextbooksGame")
    if not ownedSession then return end
    local combination = locker and locker:FindFirstChild("LockerCombination")
    if combination and nightGuiVisible(combination) then
        local network = ReplicatedStorage:FindFirstChild("RH4LockerNetwork")
        local submit = network and network:FindFirstChild("SubmitCombination")
        if submit and submit:IsA("RemoteEvent") then
            local ok, err = pcall(function() submit:FireServer(nil, "Close") end)
            if not ok then Logger.Warn("[NightLocker] Keypad close failed: " .. tostring(err)) end
        end
    end
    if self.State.DoneEpoch == self.State.Epoch and tidy and nightGuiVisible(tidy) then
        Logger.Log("[NightLocker] Cash-out confirmed; pressing Exit Game.")
    end
    self:ExitTidyGame(tidy)
    local inside = locker and locker:FindFirstChild("InsideLocker")
    if inside and nightGuiVisible(inside) then
        -- Resolve an actual close control; never guess a server remote or force camera state.
        local candidates = {}
        local names = {close = true, exit = true, closelocker = true, exitlocker = true,
            closebutton = true, exitbutton = true}
        for _, node in ipairs(inside:GetDescendants()) do
            if node:IsA("GuiButton") and nightGuiVisible(node) then
                local cursor = node
                while cursor and cursor ~= inside do
                    if names[cursor.Name:lower():gsub("%W", "")] then
                        candidates[#candidates + 1] = node
                        break
                    end
                    cursor = cursor.Parent
                end
            end
        end
        if #candidates == 1 then
            Logger.Log("[NightLocker] Closing locker through " .. candidates[1]:GetFullName())
            Utils.fireClick(candidates[1])
        else
            Logger.Warn("[NightLocker] Locker close control is missing or ambiguous; close the locker menu manually.")
        end
    end
    self.Engine = nil
end
hostOwner.NightLockerStop = function(reason) Night:Stop(reason or "Campus runtime replaced.") end
ClassController.NightLocker = Night
ClassController:Register(Night)
end -- scope: NightLocker

-- ========================================================================
-- ⛲ AUTO-WISH (FOUNTAIN OF DREAMS) — 4:00-5:55 AM POST-TIDY (3H COOLDOWN)
-- ========================================================================
-- Registered AFTER NightLocker so Tidy Textbooks always runs first.
-- Enables safe character noclip (+ brief HRP anchor at fountain so 8 FPS
-- never drops the character through the floor), completes the wish or
-- handles ComeBackLater, fires DormFolder.TeleportToDorm to return to
-- Dorms, and restores original CanCollide states cleanly.
do
local AutoWish = {
    ClassName = "Auto-Wish Fountain",
    UseSharedTimer = false,
    IsOverride = true,
    Running = false,
    NoclipActive = false,
    NoclipCharacter = nil,
    SavedCanCollide = {},
    NoclipAddedConnection = nil,
    NoclipRemovingConnection = nil,
    AnchoredRoot = nil,
    AnchoredPrev = nil,
}

local hostOwner = _G.Campus4Runtime
local saved = _G.Campus4AutoWishState
if type(saved) ~= "table" or saved.UserId ~= LocalPlayer.UserId then
    saved = {
        UserId = LocalPlayer.UserId,
        JobId = game.JobId,
        LastWishAt = 0,       -- os.time() of last completed wish (persists across server hops)
        NextEligibleAt = 0,   -- os.time() when next wish is allowed (3h after wish, or parsed cooldown)
        DoneEpoch = -1,       -- Night epoch already handled on this server
        FallbackEpoch = 0,    -- Internal epoch if NightLocker is disabled
        WasWindow = false,
        Attempts = 0,
        NextAttemptAt = 0,
    }
end
if saved.JobId ~= game.JobId then
    -- New server: keep real-time 3h cooldown (LastWishAt / NextEligibleAt), reset per-server night counters.
    saved.JobId = game.JobId
    saved.DoneEpoch = -1
    saved.FallbackEpoch = 0
    saved.WasWindow = false
    saved.Attempts = 0
    saved.NextAttemptAt = 0
end
_G.Campus4AutoWishState = saved
AutoWish.State = saved

local function wishGuiVisible(node)
    if not node or not node:IsDescendantOf(PlayerGui) then return false end
    local current = node
    while current and current ~= PlayerGui do
        if current:IsA("GuiObject") and not current.Visible then return false end
        if current:IsA("ScreenGui") and not current.Enabled then return false end
        current = current.Parent
    end
    return current == PlayerGui
end

local function parseWishClockMinutes(text)
    local cleaned = tostring(text or ""):gsub("<[^>]*>", ""):lower()
    local hour, minute, suffix = cleaned:match("(%d%d?):(%d%d)%s*([ap]m)")
    if not hour then
        hour, suffix = cleaned:match("(%d%d?)%s*([ap]m)")
        minute = "0"
    end
    hour, minute = tonumber(hour), tonumber(minute)
    if not hour or not minute or hour < 1 or hour > 12 or minute > 59 then return nil end
    return (hour % 12 + (suffix == "pm" and 12 or 0)) * 60 + minute
end

local wishClockLabel, nextWishClockSearch = nil, 0
local function readWishClockMinutes()
    -- 1) Direct RH4Classes TimeVisual.TimeText (preferred)
    local ann = RH4Classes and RH4Classes:FindFirstChild("AnnouncementFrame")
    local tv = ann and ann:FindFirstChild("TimeVisual")
    local tt = tv and tv:FindFirstChild("TimeText")
    if tt and tt:IsA("TextLabel") then
        local m = parseWishClockMinutes(tt.Text)
        if m then return m end
    end

    -- 2) Cached HUD clock label
    if wishClockLabel and wishGuiVisible(wishClockLabel) then
        local m = parseWishClockMinutes(wishClockLabel.Text)
        if m then return m end
    end

    if os.clock() < nextWishClockSearch then return nil end
    nextWishClockSearch = os.clock() + (tonumber(Config.AutoWish.ClockSearchInterval) or 5.0)
    wishClockLabel = nil

    local path = _G.Campus4LockerClockPath
    if type(path) == "table" then
        local node = PlayerGui
        for _, name in ipairs(path) do node = node and node:FindFirstChild(name) end
        if node and (node:IsA("TextLabel") or node:IsA("TextButton")) and wishGuiVisible(node) and parseWishClockMinutes(node.Text) then
            wishClockLabel = node
            return parseWishClockMinutes(node.Text)
        end
    end

    local hud = PlayerGui:FindFirstChild("HUD")
    if hud then
        local candidate, value, ambiguous = nil, nil, false
        for _, node in ipairs(hud:GetDescendants()) do
            if (node:IsA("TextLabel") or node:IsA("TextButton")) and wishGuiVisible(node) then
                local m = parseWishClockMinutes(node.Text)
                if m then
                    if value ~= nil and value ~= m then ambiguous = true end
                    candidate, value = candidate or node, value or m
                end
            end
        end
        if not ambiguous and candidate then
            wishClockLabel = candidate
            return value
        end
    end

    return nil
end

local function getActiveNightEpoch(inWindow)
    local night = ClassController.NightLocker
    if night and night.State and (tonumber(night.State.Epoch) or 0) > 0 then
        return night.State.Epoch
    end
    if inWindow and not saved.WasWindow then
        saved.FallbackEpoch += 1
        saved.Attempts = 0
        saved.NextAttemptAt = 0
    end
    saved.WasWindow = inWindow
    return saved.FallbackEpoch
end

-- Safe character noclip (preserves each part's original CanCollide, identical to FairyFlight)
local function disconnectAutoWishNoclipWatchers()
    Runtime.Disconnect(AutoWish.NoclipAddedConnection)
    Runtime.Disconnect(AutoWish.NoclipRemovingConnection)
    AutoWish.NoclipAddedConnection = nil
    AutoWish.NoclipRemovingConnection = nil
end

local function applyAutoWishNoclipPart(object)
    if not object or not object:IsA("BasePart") then return end
    if AutoWish.SavedCanCollide[object] == nil then
        AutoWish.SavedCanCollide[object] = object.CanCollide
    end
    pcall(function() object.CanCollide = false end)
end

local function enableAutoWishNoclip(character)
    if not character then return end
    if AutoWish.NoclipActive and AutoWish.NoclipCharacter == character then return end

    if AutoWish.NoclipActive then
        for part, original in pairs(AutoWish.SavedCanCollide) do
            if part and part.Parent then
                pcall(function() part.CanCollide = original end)
            end
        end
    end

    disconnectAutoWishNoclipWatchers()
    table.clear(AutoWish.SavedCanCollide)
    AutoWish.NoclipActive = true
    AutoWish.NoclipCharacter = character

    for _, object in ipairs(character:GetDescendants()) do
        applyAutoWishNoclipPart(object)
    end

    AutoWish.NoclipAddedConnection = Runtime.Connect(character.DescendantAdded, applyAutoWishNoclipPart)
    AutoWish.NoclipRemovingConnection = Runtime.Connect(character.DescendantRemoving, function(object)
        AutoWish.SavedCanCollide[object] = nil
    end)

    Logger.Debug("⛲ [AutoWish] Character noclip ON (saved original CanCollide).")
end

local function disableAutoWishNoclip()
    if AutoWish.NoclipActive then
        for part, original in pairs(AutoWish.SavedCanCollide) do
            if part and part.Parent then
                pcall(function() part.CanCollide = original end)
            end
        end
        Logger.Debug("⛲ [AutoWish] Character collision restored.")
    end
    disconnectAutoWishNoclipWatchers()
    table.clear(AutoWish.SavedCanCollide)
    AutoWish.NoclipCharacter = nil
    AutoWish.NoclipActive = false
end

local function anchorAutoWishRoot(hrp)
    if not hrp or not hrp.Parent then return end
    if AutoWish.AnchoredRoot == hrp then return end
    if AutoWish.AnchoredRoot and AutoWish.AnchoredRoot.Parent and AutoWish.AnchoredPrev ~= nil then
        pcall(function() AutoWish.AnchoredRoot.Anchored = AutoWish.AnchoredPrev end)
    end
    AutoWish.AnchoredRoot = hrp
    AutoWish.AnchoredPrev = hrp.Anchored
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.Anchored = true
    end)
end

local function unanchorAutoWishRoot()
    local hrp = AutoWish.AnchoredRoot
    local prev = AutoWish.AnchoredPrev
    AutoWish.AnchoredRoot = nil
    AutoWish.AnchoredPrev = nil
    if hrp and hrp.Parent then
        pcall(function()
            hrp.Anchored = (prev ~= nil) and prev or false
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

local function fireDormTeleportRemote()
    local dormFolder = ReplicatedStorage:FindFirstChild("DormFolder")
    local tpDorm = dormFolder and dormFolder:FindFirstChild("TeleportToDorm")
    if tpDorm and tpDorm:IsA("RemoteEvent") then
        local ok, err = pcall(function() tpDorm:FireServer() end)
        if not ok then
            Logger.Warn("⚠️ [AutoWish] TeleportToDorm remote error: " .. tostring(err))
        end
        return ok
    end
    Logger.Warn("⚠️ [AutoWish] ReplicatedStorage.DormFolder.TeleportToDorm not found.")
    return false
end

local function wishAutoClick(button)
    if not button or not button.Parent then return false end
    local target = button:IsA("GuiButton") and button
        or button:FindFirstChildWhichIsA("GuiButton", true)
        or button
    local fired = false

    if type(firesignal) == "function" then
        for _, sigName in ipairs({ "MouseButton1Click", "Activated", "MouseButton1Down" }) do
            local ok = pcall(function()
                local sig = target[sigName]
                if sig then firesignal(sig) end
            end)
            if ok then fired = true end
        end
    end

    if type(getconnections) == "function" then
        for _, sigName in ipairs({ "MouseButton1Click", "Activated", "MouseButton1Down" }) do
            pcall(function()
                local sig = target[sigName]
                if not sig then return end
                for _, conn in ipairs(getconnections(sig)) do
                    conn:Fire()
                    fired = true
                end
            end)
        end
    end

    if not fired and target:IsA("GuiObject") and target.AbsoluteSize.X > 0 and target.AbsoluteSize.Y > 0 then
        fired = Utils.clickGuiObject(target)
    end
    return fired
end

local function wishWaitUntil(sessionId, predicate, timeout)
    local deadline = os.clock() + (timeout or Config.AutoWish.StageTimeout or 15.0)
    while os.clock() < deadline do
        if not ClassController:IsSessionActive(sessionId, AutoWish) then
            return false
        end
        local ok, res = pcall(predicate)
        if ok and res then return true end
        if not ClassController:Wait(sessionId, AutoWish, 0.25) then
            return false
        end
    end
    return false
end

local function getFountainPromptWorldPosition(prompt)
    if not prompt or not prompt.Parent then return nil end
    local p = prompt.Parent
    if p:IsA("Attachment") then return p.WorldPosition end
    if p:IsA("BasePart") then return p.Position end
    local part = p:FindFirstAncestorWhichIsA("BasePart") or p:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position or nil
end

local function findFountainPrompt()
    local fountain = Workspace:FindFirstChild("Fountain")
    if fountain then
        local pm = fountain:FindFirstChild("PersistentModel")
        local clicky = pm and pm:FindFirstChild("Clicky")
        local att = clicky and clicky:FindFirstChild("Attachment")
        local direct = att and att:FindFirstChildOfClass("ProximityPrompt")
        if direct then return direct end

        local anyInFountain = fountain:FindFirstChildWhichIsA("ProximityPrompt", true)
        if anyInFountain then return anyInFountain end
    end

    for _, desc in ipairs(Workspace:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            local action = string.lower(desc.ActionText or "")
            local obj = string.lower(desc.ObjectText or "")
            local full = string.lower(desc:GetFullName())
            if string.find(action, "wish", 1, true)
                or string.find(obj, "fountain", 1, true)
                or string.find(full, "fountain", 1, true)
            then
                return desc
            end
        end
    end

    return nil
end

local function findFountainGui()
    local exact = PlayerGui:FindFirstChild("FountainGuiV4")
    if exact then return exact end
    for _, child in ipairs(PlayerGui:GetChildren()) do
        if child:IsA("ScreenGui") and string.find(string.lower(child.Name), "fountaingui", 1, true) then
            return child
        end
    end
    return nil
end

local function fireFountainPromptSafe(prompt)
    if type(fireproximityprompt) == "function" then
        return pcall(fireproximityprompt, prompt)
    end
    return pcall(function()
        prompt:InputHoldBegin()
        task.wait((prompt.HoldDuration or 0) + 0.05)
        prompt:InputHoldEnd()
    end)
end

local function parseComeBackCooldownSeconds(text)
    local low = string.lower(tostring(text or ""))
    local hours = tonumber(string.match(low, "(%d+)%s*hour")) or 0
    local mins = tonumber(string.match(low, "(%d+)%s*min")) or 0
    local total = (hours * 3600) + (mins * 60)
    if total > 0 then
        return total + 60
    end
    return tonumber(Config.AutoWish.ComeBackLaterCooldownSeconds) or 1800
end

local function sendHaloDropWebhook(resultText)
    local url = Config.AutoWish.HaloWebhookUrl
    if not url or url == "" or not makeHttpRequest then return end

    local payload = HttpService:JSONEncode({
        content = "||@everyone|| 🎉 **HALO DROP DETECTED!** 🎉",
        embeds = {{
            title = "Fountain Wish Success!",
            description = "**Account Username:** `" .. tostring(LocalPlayer.Name) .. "`\n\n**Reward Outcome:**\n" .. tostring(resultText),
            color = 16753920,
            footer = { text = "Auto-Wish Multi-Account Tracker" }
        }}
    })

    Runtime.Spawn(function()
        pcall(function()
            makeHttpRequest({
                Url = url,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = payload
            })
        end)
    end)
end

function AutoWish:IsEnabled()
    return Config.AutoWish.Enabled and _G.AutoEnableAutoWish ~= false
end

function AutoWish:CheckOverride()
    if self.Running then return true end

    -- 1) 3-hour real-time cooldown check
    if os.time() < (saved.NextEligibleAt or 0) then
        return false
    end

    -- 2) Only inside the 4:00 AM - 5:55 AM in-game window
    local minutes = readWishClockMinutes()
    local startMin = tonumber(Config.AutoWish.StartMinute) or (4 * 60)
    local endMin = tonumber(Config.AutoWish.EndMinute) or (5 * 60 + 55)
    local inWindow = minutes ~= nil and minutes >= startMin and minutes < endMin
    if not inWindow then
        saved.WasWindow = false
        return false
    end

    -- 3) Strictly wait until NightLocker / Tidy Textbooks has finished for this night
    local night = ClassController.NightLocker
    if night and night:IsEnabled() then
        if night.Running then return false end
        if Config.AutoWish.RequireTidyDone then
            local nEpoch = tonumber(night.State and night.State.Epoch) or 0
            if nEpoch <= 0 or night.State.DoneEpoch ~= nEpoch then
                return false
            end
            local postDelay = tonumber(Config.AutoWish.PostTidyDelay) or 2.5
            local finishedAt = tonumber(night.State.LastCashoutAt) or 0
            if finishedAt > 0 and (os.clock() - finishedAt) < postDelay then
                return false
            end
        elseif night:CheckOverride() then
            return false
        end
    end

    -- 4) Once per night epoch + bounded retries
    local epoch = getActiveNightEpoch(true)
    if saved.DoneEpoch == epoch then
        return false
    end
    local maxAttempts = tonumber(Config.AutoWish.MaxAttemptsPerNight) or 2
    if saved.Attempts >= maxAttempts or os.clock() < (saved.NextAttemptAt or 0) then
        return false
    end

    return true
end

function AutoWish:CanStart()
    return self:CheckOverride()
        and not hostOwner.ProfileScanActive
        and not UserInputService:GetFocusedTextBox()
        and not GuiService.MenuIsOpen
end

function AutoWish:Run(sessionId)
    self.Running = true
    local epoch = getActiveNightEpoch(true)
    if saved.LastAttemptEpoch ~= epoch then
        saved.LastAttemptEpoch = epoch
        saved.Attempts = 0
    end
    saved.Attempts += 1

    Logger.Log(string.format(
        "⛲ [AutoWish] Starting post-Tidy fountain wish (night %d, attempt %d/%d)...",
        epoch, saved.Attempts, Config.AutoWish.MaxAttemptsPerNight or 2
    ))

    local teleportedToFountain = false
    local completedOrCooldown = false

    local ok, err = pcall(function()
        local char, hum, hrp = getCharacter()
        if not char or not hum or not hrp then
            Logger.Warn("⚠️ [AutoWish] Character not ready.")
            return
        end

        -- 1) Wake up / clear any seat weld
        local weld = hrp:FindFirstChild("LunchQuestSeatWeld")
        if weld then pcall(function() weld:Destroy() end) end
        if hum.Sit then
            pcall(function()
                hum.Sit = false
                hum.Jump = true
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
            if not ClassController:Wait(sessionId, self, 0.45) then return end
        end

        -- 2) Enable safe character noclip BEFORE teleporting
        enableAutoWishNoclip(char)

        -- 3) Ensure Fountain is loaded (Dorm remote + streaming fallback)
        local prompt = findFountainPrompt()
        if not prompt and Workspace.StreamingEnabled then
            pcall(function()
                LocalPlayer:RequestStreamAroundAsync(Config.AutoWish.FallbackFountainPos, 5.0)
            end)
            if not ClassController:Wait(sessionId, self, 0.50) then return end
            prompt = findFountainPrompt()
        end

        if not prompt then
            Logger.Debug("⛲ [AutoWish] Firing DormFolder.TeleportToDorm to load Fountain area...")
            fireDormTeleportRemote()
            if not ClassController:Wait(sessionId, self, 3.0) then return end

            char, hum, hrp = getCharacter()
            if not char or not hrp then return end
            enableAutoWishNoclip(char)
            pcall(function()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = CFrame.new(Config.AutoWish.FallbackFountainPos)
            end)
            teleportedToFountain = true
            if not ClassController:Wait(sessionId, self, 1.25) then return end
            prompt = findFountainPrompt()
        end

        if not prompt then
            Logger.Warn("⚠️ [AutoWish] Fountain ProximityPrompt not found.")
            return
        end

        -- 4) TP onto fountain prompt + anchor HRP while noclipped so 8 FPS never drops through floor
        char, hum, hrp = getCharacter()
        if not char or not hrp then return end
        enableAutoWishNoclip(char)

        local promptPos = getFountainPromptWorldPosition(prompt) or Config.AutoWish.FallbackFountainPos
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = CFrame.new(promptPos + Vector3.new(0, Config.AutoWish.TeleportOffsetY or 3.0, 0))
        end)
        teleportedToFountain = true
        if not ClassController:Wait(sessionId, self, 0.25) then return end

        anchorAutoWishRoot(hrp)
        fireFountainPromptSafe(prompt)

        -- 5) Wait for FountainGuiV4 (or newer FountainGui*)
        local fountainGui = nil
        if not wishWaitUntil(sessionId, function()
            fountainGui = findFountainGui()
            return fountainGui ~= nil
        end, 10.0) then
            Logger.Warn("⚠️ [AutoWish] FountainGui did not appear after firing prompt.")
            return
        end

        local wishIntro = fountainGui:FindFirstChild("WishIntro")
        local comeBackLater = fountainGui:FindFirstChild("ComeBackLater")
        local opened = wishWaitUntil(sessionId, function()
            wishIntro = wishIntro or fountainGui:FindFirstChild("WishIntro")
            comeBackLater = comeBackLater or fountainGui:FindFirstChild("ComeBackLater")
            return wishGuiVisible(wishIntro) or wishGuiVisible(comeBackLater)
        end, Config.AutoWish.StageTimeout)

        if not opened then
            Logger.Warn("⚠️ [AutoWish] Timed out waiting for WishIntro / ComeBackLater.")
            return
        end

        -- 6A) Fountain on server-side cooldown
        if wishGuiVisible(comeBackLater) then
            local randomDialog = comeBackLater:FindFirstChild("randomdialog", true)
            local cdText = (randomDialog and randomDialog:IsA("TextLabel")) and tostring(randomDialog.Text or "") or ""
            local waitSecs = parseComeBackCooldownSeconds(cdText)
            Logger.Log("⛲ [AutoWish] Cooldown detected: " .. (cdText ~= "" and cdText or "ComeBackLater") .. string.format(" (next check in %dm)", math.floor(waitSecs / 60)))

            saved.NextEligibleAt = os.time() + waitSecs
            saved.DoneEpoch = epoch
            completedOrCooldown = true

            local closeBtn = comeBackLater:FindFirstChild("Close", true)
            wishWaitUntil(sessionId, function()
                if not wishGuiVisible(comeBackLater) then return true end
                wishAutoClick(closeBtn)
                return false
            end, 8.0)
            return
        end

        -- 6B) Click "Wish"
        local buttons = wishIntro:FindFirstChild("Buttons")
        local wishButton = (buttons and buttons:FindFirstChild("Wish")) or wishIntro:FindFirstChild("Wish", true)
        wishWaitUntil(sessionId, function()
            if not wishGuiVisible(wishIntro) then return true end
            wishAutoClick(wishButton)
            return false
        end, Config.AutoWish.StageTimeout)

        -- 7) Optional cutscene skip (BlinkyEffect)
        local blinkyEffect = fountainGui:FindFirstChild("BlinkyEffect")
        local canvasGroup = blinkyEffect and blinkyEffect:FindFirstChild("CanvasGroup")
        local imgBtn = canvasGroup and canvasGroup:FindFirstChild("ImageButton")
        if canvasGroup and imgBtn then
            local appeared = wishWaitUntil(sessionId, function()
                return canvasGroup.GroupTransparency < 1
            end, 8.0)
            if appeared then
                wishWaitUntil(sessionId, function()
                    if canvasGroup.GroupTransparency >= 1 then return true end
                    wishAutoClick(imgBtn)
                    return false
                end, Config.AutoWish.StageTimeout)
            end
        end

        -- 8) Read Author -> select best Option (1-4)
        local targetOption = math.random(1, 4)
        local introPanel = fountainGui:FindFirstChild("Intro")
        if introPanel and wishWaitUntil(sessionId, function() return wishGuiVisible(introPanel) end, Config.AutoWish.StageTimeout) then
            local storyWriter = introPanel:FindFirstChild("StoryWriter", true)
            if storyWriter and storyWriter:IsA("TextLabel") then
                local rawAuthor = tostring(storyWriter.Text or "")
                local authorText = string.lower(rawAuthor)
                local matched = false
                for author, correctOption in pairs(Config.AutoWish.AnswerKey or {}) do
                    if string.find(authorText, string.lower(author), 1, true) then
                        targetOption = correctOption
                        matched = true
                        Logger.Log("⛲ [AutoWish] Author match (" .. rawAuthor .. ") -> Option " .. tostring(targetOption))
                        break
                    end
                end
                if not matched then
                    Logger.Log("⛲ [AutoWish] Unlisted author '" .. rawAuthor .. "' -> random Option " .. tostring(targetOption))
                end
            end

            local storySelection = fountainGui:FindFirstChild("StorySelection")
            local continueBtn = introPanel:FindFirstChild("continuebutton", true)
            wishWaitUntil(sessionId, function()
                if wishGuiVisible(storySelection) then return true end
                wishAutoClick(continueBtn)
                return false
            end, Config.AutoWish.StageTimeout)

            if storySelection and wishGuiVisible(storySelection) then
                local optFrame = storySelection:FindFirstChild("Option" .. tostring(targetOption))
                local optBtn = (optFrame and optFrame:FindFirstChild("Button")) or optFrame
                wishWaitUntil(sessionId, function()
                    if not wishGuiVisible(storySelection) then return true end
                    wishAutoClick(optBtn)
                    return false
                end, Config.AutoWish.StageTimeout)
            end
        end

        -- 9) Advance Ending -> Results -> Claim & record 3-hour cooldown
        local endingPanel = fountainGui:FindFirstChild("Ending")
        local resultsPanel = fountainGui:FindFirstChild("Results")
        if endingPanel and resultsPanel then
            local endingContinueBtn = endingPanel:FindFirstChild("continuebutton", true)
            wishWaitUntil(sessionId, function()
                if wishGuiVisible(resultsPanel) then return true end
                if wishGuiVisible(endingPanel) then wishAutoClick(endingContinueBtn) end
                return false
            end, Config.AutoWish.StageTimeout)

            if wishGuiVisible(resultsPanel) then
                local resultText = "No text found."
                for _, child in ipairs(resultsPanel:GetChildren()) do
                    if child:IsA("Frame") and child.Visible then
                        local resLabel = child:FindFirstChild("result", true)
                        if resLabel and resLabel:IsA("TextLabel") then
                            resultText = tostring(resLabel.Text or "")
                            break
                        end
                    end
                end
                Logger.Log("⛲ [AutoWish] Reward claimed: " .. resultText)

                if string.find(string.lower(resultText), "halo", 1, true) then
                    Logger.Log("🌟 [AutoWish] HALO DROP DETECTED! Sending Discord webhook...")
                    sendHaloDropWebhook(resultText)
                end

                local resultsContinueBtn = resultsPanel:FindFirstChild("continuebutton", true)
                wishWaitUntil(sessionId, function()
                    if not wishGuiVisible(resultsPanel) then return true end
                    wishAutoClick(resultsContinueBtn)
                    return false
                end, Config.AutoWish.StageTimeout)

                saved.LastWishAt = os.time()
                saved.NextEligibleAt = saved.LastWishAt + (tonumber(Config.AutoWish.CooldownSeconds) or (3 * 3600))
                saved.DoneEpoch = epoch
                completedOrCooldown = true
                Logger.Log("⛲ [AutoWish] Wish complete! 3-hour cooldown armed.")
            end
        end
    end)

    if not ok then
        Logger.Warn("❌ [AutoWish] Error: " .. tostring(err))
    end

    -- 10) Unanchor, teleport back to Dorms via remote, wait to land, then restore collision
    unanchorAutoWishRoot()
    if teleportedToFountain then
        Logger.Log("⛲ [AutoWish] Teleporting back to Dorms via remote and restoring collision...")
        fireDormTeleportRemote()
        local returnWait = tonumber(Config.AutoWish.ReturnToDormWait) or 2.5
        if ClassController:IsSessionActive(sessionId, self) then
            ClassController:Wait(sessionId, self, returnWait)
        else
            task.wait(math.min(returnWait, 1.5))
        end
    end
    disableAutoWishNoclip()

    if not completedOrCooldown then
        saved.NextAttemptAt = os.clock() + (tonumber(Config.AutoWish.RetryDelay) or 20.0)
    end
    self.Running = false
end

function AutoWish:Stop(reason)
    self.Running = false
    unanchorAutoWishRoot()
    disableAutoWishNoclip()
    Logger.Debug("⛲ [AutoWish] Cleanup complete | " .. tostring(reason))
end

hostOwner.AutoWishStop = function(reason) AutoWish:Stop(reason or "Campus runtime replaced.") end
ClassController.AutoWish = AutoWish
ClassController:Register(AutoWish)
end -- scope: AutoWish

-- ========================================================================
-- 🪑 POST-HOMEWORK SPOT SIT MODULE (9 VERIFIED SPOTS, ONCE PER PERIOD)
-- ========================================================================
-- Armed exclusively when Homework finishes an assignment. Runs once per
-- in-game period (recorded by JobId + period bucket) so AFK accounts never
-- loop, uses live per-group seat collection so RefreshingObjects respawns
-- never go stale, and yields/cleans up immediately if a new class starts.
do
local PostHomeworkSpotSit = {
    ClassName = "Post-Homework Spot Sit",
    UseSharedTimer = false,
    IsOverride = true,
    State = {
        Pending = false,
        PendingPeriodKey = nil,
        Running = false
    }
}

local function spotAccountOffset(n)
    if n <= 1 then return 0 end
    local seed = LocalPlayer and (tonumber(LocalPlayer.UserId) or 0) or 0
    if seed == 0 and LocalPlayer then
        for i = 1, #LocalPlayer.Name do
            seed = seed + string.byte(LocalPlayer.Name, i) * i
        end
    end
    return seed % n
end

local function spotRotate(list, offset)
    local out = {}
    local n = #list
    if n == 0 then return out end
    offset = offset % n
    for i = 1, n do
        out[i] = list[((i - 1 + offset) % n) + 1]
    end
    return out
end

local function getSpotPeriodKey()
    local classText = normalizeClassName(getCurrentClassName())
    local clockHalf = ""

    local hud = PlayerGui:FindFirstChild("HUD")
    if hud then
        for _, desc in ipairs(hud:GetDescendants()) do
            if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Visible then
                local raw = tostring(desc.Text or "")
                local half = string.match(string.lower(raw), "%d+:%d+%s*([ap]m)")
                if half then
                    clockHalf = half
                    break
                end
            end
        end
    end

    local bucket = (classText ~= "" and classText or "free")
        .. (clockHalf ~= "" and ("|" .. clockHalf) or "")
    return tostring(game.JobId) .. "|" .. bucket
end

local function isAnotherClassOccupyingSchedule()
    local name = normalizeClassName(getCurrentClassName())
    if name == "" then return false end
    local mod = ClassController.Modules[name]
    if mod and mod ~= PostHomeworkSpotSit and mod:IsEnabled() then
        return true
    end
    return false
end

local function clearSpotSitState(humanoid, root)
    if root then
        local weld = root:FindFirstChild("LunchQuestSeatWeld")
        if weld then pcall(function() weld:Destroy() end) end
    end
    if humanoid and humanoid.Sit then
        pcall(function()
            humanoid.Sit = false
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
        task.wait(0.08)
    end
end

local function waitForSpotSeated(sessionId, humanoid, seat, timeout)
    local deadline = os.clock() + timeout
    while os.clock() < deadline do
        if not ClassController:IsSessionActive(sessionId, PostHomeworkSpotSit) then
            return false
        end
        if seat and not seat.Parent then return false end
        if seat and (humanoid.SeatPart == seat or seat.Occupant == humanoid) then
            return true
        end
        if humanoid.SeatPart ~= nil then
            return true
        end
        RunService.Heartbeat:Wait()
    end
    return false
end

local function collectSpotSeatsIn(container, nameFilter)
    local seats = {}
    if not container then return seats end
    local filterLower = nameFilter and string.lower(nameFilter) or nil
    for _, desc in ipairs(container:GetDescendants()) do
        if desc:IsA("Seat") or desc:IsA("VehicleSeat") then
            if not filterLower or string.find(string.lower(desc.Name), filterLower, 1, true) then
                table.insert(seats, desc)
            end
        end
    end
    return seats
end

local function buildSpotGroups()
    local groups = {}
    local enabled = Config.PostHomeworkSpotSit.EnabledSpots or {}

    local function addGroup(key, usePrompt, collector)
        if enabled[key] ~= false then
            table.insert(groups, {
                Name = key,
                UsePrompt = usePrompt,
                Collect = collector
            })
        end
    end

    addGroup("SideOfPool", true, function()
        local map = Workspace:FindFirstChild("MainMapBayBay")
        return collectSpotSeatsIn(map and map:FindFirstChild("SideOfPoolSeats"), "SideOfPoolSeat")
    end)

    addGroup("CafeteriaTable", false, function()
        local cafe = Workspace:FindFirstChild("Cafeteria")
        local outside = cafe and cafe:FindFirstChild("OutsideSeatModels")
        local def = outside and outside:FindFirstChild("Default")
        local seatsFolder = def and def:FindFirstChild("Seats")
        return collectSpotSeatsIn(seatsFolder, "lunchtable")
    end)

    addGroup("PoolChair", false, function()
        local map = Workspace:FindFirstChild("MainMapBayBay")
        local poolChairs = {}
        if not map then return poolChairs end
        for _, desc in ipairs(map:GetDescendants()) do
            if desc:IsA("Model") and desc.Name == "PoolChairModelV4" then
                local sitSeat = desc:FindFirstChild("AdjustableLoungeChairSittingUp", true)
                if sitSeat and (sitSeat:IsA("Seat") or sitSeat:IsA("VehicleSeat")) then
                    table.insert(poolChairs, sitSeat)
                end
            end
        end
        return poolChairs
    end)

    addGroup("WaterChair", true, function()
        local map = Workspace:FindFirstChild("MainMapBayBay")
        local shallow = map and map:FindFirstChild("ShallowPoolSeats")
        return collectSpotSeatsIn(shallow, "waterchair")
    end)

    addGroup("PoolStep", true, function()
        local map = Workspace:FindFirstChild("MainMapBayBay")
        local shallow = map and map:FindFirstChild("ShallowPoolSeats")
        return collectSpotSeatsIn(shallow, "OnPoolStepSeat")
    end)

    addGroup("Floaties", false, function()
        local refreshing = Workspace:FindFirstChild("RefreshingObjects")
        local floatieSeats = {}
        if not refreshing then return floatieSeats end
        for _, desc in ipairs(refreshing:GetDescendants()) do
            if desc:IsA("Seat") or desc:IsA("VehicleSeat") then
                local lowerName = string.lower(desc.Name)
                local parentName = desc.Parent and string.lower(desc.Parent.Name) or ""
                if string.find(lowerName, "float", 1, true)
                    or string.find(parentName, "inner tube", 1, true)
                    or string.find(parentName, "float", 1, true)
                then
                    table.insert(floatieSeats, desc)
                end
            end
        end
        return floatieSeats
    end)

    addGroup("InfinityEdge", true, function()
        local map = Workspace:FindFirstChild("MainMapBayBay")
        return collectSpotSeatsIn(map and map:FindFirstChild("InfinityEdgeSeats"), "InfinityEdge")
    end)

    addGroup("Swing", false, function()
        local refreshing = Workspace:FindFirstChild("RefreshingObjects")
        local swingSeats = {}
        if not refreshing then return swingSeats end
        for _, desc in ipairs(refreshing:GetDescendants()) do
            if (desc:IsA("Seat") or desc:IsA("VehicleSeat")) and desc.Name == "SwingSit" then
                table.insert(swingSeats, desc)
            end
        end
        return swingSeats
    end)

    addGroup("BalconyRailing", true, function()
        local map = Workspace:FindFirstChild("MainMapBayBay")
        local railingSeats = map and map:FindFirstChild("BeachViewRailingSeats")
        return collectSpotSeatsIn(railingSeats, "RailingEdgeSeat")
    end)

    return groups
end

local function findPromptForSpotSeat(seat)
    local prompt = seat:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt and prompt.Enabled then return prompt end
    local parent = seat.Parent
    if parent and parent ~= Workspace then
        local p = parent:FindFirstChildWhichIsA("ProximityPrompt", true)
        if p and p.Enabled then return p end
    end
    return nil
end

local function fireSpotPromptSafe(prompt)
    if type(fireproximityprompt) == "function" then
        return pcall(fireproximityprompt, prompt)
    end
    return pcall(function()
        prompt:InputHoldBegin()
        task.wait((prompt.HoldDuration or 0) + 0.05)
        prompt:InputHoldEnd()
    end)
end

local function tpAndSitSpotSeat(sessionId, seat, usePrompt, humanoid, root)
    if not seat or not seat.Parent then return false, "seat_missing" end
    if seat.Occupant and seat.Occupant ~= humanoid then return false, "occupied" end

    local jMin = tonumber(Config.PostHomeworkSpotSit.ClaimJitterMin) or 0.15
    local jMax = tonumber(Config.PostHomeworkSpotSit.ClaimJitterMax) or 0.55
    if jMax > jMin then
        local jitter = math.random() * (jMax - jMin) + jMin
        if not ClassController:Wait(sessionId, PostHomeworkSpotSit, jitter) then
            return false, "session_ended"
        end
    end

    if not seat.Parent then return false, "seat_refreshed" end
    if seat.Occupant and seat.Occupant ~= humanoid then return false, "occupied_after_jitter" end

    clearSpotSitState(humanoid, root)

    pcall(function()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = seat.CFrame * CFrame.new(0, Config.PostHomeworkSpotSit.TeleportOffsetY or 1.4, 0)
    end)

    if not ClassController:Wait(sessionId, PostHomeworkSpotSit, 0.12) then
        return false, "session_ended"
    end

    if usePrompt then
        local prompt = findPromptForSpotSeat(seat)
        if prompt then
            fireSpotPromptSafe(prompt)
            if waitForSpotSeated(sessionId, humanoid, seat, Config.PostHomeworkSpotSit.PromptWaitTimeout or 1.5) then
                return true, "prompt:" .. seat:GetFullName()
            end
        end
    end

    pcall(function()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = seat.CFrame * CFrame.new(0, 1.0, 0)
    end)

    if not ClassController:Wait(sessionId, PostHomeworkSpotSit, 0.08) then
        return false, "session_ended"
    end

    pcall(function() seat:Sit(humanoid) end)
    if waitForSpotSeated(sessionId, humanoid, seat, Config.PostHomeworkSpotSit.SeatWaitTimeout or 2.0) then
        return true, "seat:" .. seat:GetFullName()
    end

    local model = seat:FindFirstAncestorWhichIsA("Model")
    local cd = model and model:FindFirstChildWhichIsA("ClickDetector", true)
    if cd and type(fireclickdetector) == "function" then
        pcall(fireclickdetector, cd, cd.MaxActivationDistance or 20)
        if waitForSpotSeated(sessionId, humanoid, seat, Config.PostHomeworkSpotSit.SeatWaitTimeout or 2.0) then
            return true, "clickdetector:" .. seat:GetFullName()
        end
    end

    return false, "sit_failed:" .. seat:GetFullName()
end

local function trySpotGroup(sessionId, group, humanoid, root)
    local seats = group.Collect()
    if #seats == 0 then
        return false, group.Name .. " (none_found)"
    end

    local rotatedSeats = spotRotate(seats, spotAccountOffset(#seats))
    local occupiedCount = 0
    local lastReason = "none_tried"

    for _, seat in ipairs(rotatedSeats) do
        if not ClassController:IsSessionActive(sessionId, PostHomeworkSpotSit) then
            return false, "session_ended"
        end
        if seat and seat.Parent then
            if seat.Occupant and seat.Occupant ~= humanoid then
                occupiedCount += 1
            else
                local ok, reason = tpAndSitSpotSeat(sessionId, seat, group.UsePrompt, humanoid, root)
                if ok then
                    return true, group.Name .. " -> " .. reason
                end
                lastReason = reason
            end
        end
    end

    if occupiedCount == #seats then
        lastReason = "all_occupied"
    end
    return false, group.Name .. " (" .. lastReason .. ")"
end

function PostHomeworkSpotSit:ArmAfterHomework(tool)
    if not self:IsEnabled() then return false end

    local periodKey = getSpotPeriodKey()
    local saved = _G.Campus4PostHomeworkSpotSitState
    local cooldown = tonumber(Config.PostHomeworkSpotSit.PeriodCooldownSeconds) or 600.0
    local prevAt = saved.CompletedAt[periodKey]

    if prevAt and (os.clock() - prevAt) < cooldown then
        Logger.Debug("🪑 [SpotSit] Already recorded for period (" .. periodKey .. "); skipping.")
        return false
    end

    self.State.Pending = true
    self.State.PendingPeriodKey = periodKey
    Logger.Log("🪑 [SpotSit] Armed after homework for period: " .. periodKey)
    return true
end

function PostHomeworkSpotSit:IsEnabled()
    return Config.PostHomeworkSpotSit.Enabled and _G.AutoEnablePostHomeworkSpotSit ~= false
end

function PostHomeworkSpotSit:CheckOverride()
    if not self.State.Pending and not self.State.Running then
        return false
    end
    if isAnotherClassOccupyingSchedule() then
        return false
    end
    return true
end

function PostHomeworkSpotSit:CanStart()
    return self:CheckOverride()
end

function PostHomeworkSpotSit:Run(sessionId)
    local periodKey = self.State.PendingPeriodKey or getSpotPeriodKey()
    local saved = _G.Campus4PostHomeworkSpotSitState

    -- Latch immediately so AFK or early class interruption never re-loops this period.
    saved.CompletedAt[periodKey] = os.clock()
    saved.LastRunAt = os.clock()
    self.State.Pending = false
    self.State.PendingPeriodKey = nil
    self.State.Running = true

    Logger.Log("🪑 [SpotSit] Running post-homework spot routine (" .. periodKey .. ")")

    local _, humanoid, root = getCharacter()
    if not humanoid or not root then
        self.State.Running = false
        return
    end

    local groups = buildSpotGroups()
    if #groups == 0 then
        self.State.Running = false
        return
    end

    local rotatedGroups = spotRotate(groups, spotAccountOffset(#groups))
    local holdSec = tonumber(Config.PostHomeworkSpotSit.HoldSeconds) or 10.0

    if Config.PostHomeworkSpotSit.Mode == "all" then
        local visited = 0
        for _, group in ipairs(rotatedGroups) do
            if not ClassController:IsSessionActive(sessionId, self) then break end
            _, humanoid, root = getCharacter()
            if not humanoid or not root then break end

            local ok, info = trySpotGroup(sessionId, group, humanoid, root)
            Logger.Log("🪑 [SpotSit] " .. tostring(ok) .. " " .. tostring(info))
            if ok then
                visited += 1
                if not ClassController:Wait(sessionId, self, holdSec) then
                    break
                end
            end
        end
        Logger.Log("🪑 [SpotSit] Finished period (" .. tostring(visited) .. "/" .. tostring(#rotatedGroups) .. " spots).")
    else
        for _, group in ipairs(rotatedGroups) do
            if not ClassController:IsSessionActive(sessionId, self) then break end
            _, humanoid, root = getCharacter()
            if not humanoid or not root then break end

            local ok, info = trySpotGroup(sessionId, group, humanoid, root)
            Logger.Log("🪑 [SpotSit] " .. tostring(ok) .. " " .. tostring(info))
            if ok then
                ClassController:Wait(sessionId, self, holdSec)
                break
            end
        end
    end

    -- Vacate the last seat and park at one of the safe ExitSpots so other accounts/players can use the seats.
    -- Skip only if a higher-priority class/override already took over the session.
    if ClassController:IsSessionActive(sessionId, self) then
        local exitSpots = Config.PostHomeworkSpotSit.ExitSpots
        if type(exitSpots) == "table" and #exitSpots > 0 then
            local _, exitHum, exitRoot = getCharacter()
            if exitHum and exitRoot then
                clearSpotSitState(exitHum, exitRoot)
                local idx = spotAccountOffset(#exitSpots) + 1
                local chosen = exitSpots[idx] or exitSpots[1]
                local jr = tonumber(Config.PostHomeworkSpotSit.ExitJitterRadius) or 0
                local jx = jr > 0 and (math.random() * 2 - 1) * jr or 0
                local jz = jr > 0 and (math.random() * 2 - 1) * jr or 0
                local dest = Vector3.new(chosen.X + jx, chosen.Y + 2.0, chosen.Z + jz)
                pcall(function()
                    exitRoot.AssemblyLinearVelocity = Vector3.zero
                    exitRoot.AssemblyAngularVelocity = Vector3.zero
                    exitRoot.CFrame = CFrame.new(dest)
                end)
                Logger.Log(string.format(
                    "🪑 [SpotSit] Vacated seat -> parked at ExitSpot #%d (%.0f, %.0f, %.0f)",
                    idx, chosen.X, chosen.Y, chosen.Z
                ))
            end
        end
    end

    self.State.Running = false
end

function PostHomeworkSpotSit:Stop(reason)
    self.State.Running = false
    local _, humanoid, root = getCharacter()
    clearSpotSitState(humanoid, root)
    Logger.Debug("🪑 [SpotSit] Cleanup complete | " .. tostring(reason))
end

ClassController.PostHomeworkSpotSit = PostHomeworkSpotSit
ClassController:Register(PostHomeworkSpotSit)
end -- scope: PostHomeworkSpotSit


-- ========================================================================

-- ========================================================================
-- 🖥️ MASS-ACCOUNT ACCOUNT OVERLAY
-- ========================================================================
-- V77 trade status follows the observable strike logic in the supplied
-- reference script:
--   • visible Trade on a target -> Unlocked
--   • target Level >= 75 + missing/hidden Trade -> +1 strike
--   • 5 qualified strikes -> local BANNED status
--   • Level < 75 never creates a strike
--
-- This remains a UI heuristic, not authoritative server-side proof of an RH
-- trade restriction. The actual Trade remotes are still the authoritative
-- source for real request/accept errors.
-- V67 uses the exact Royale High HUD paths supplied by the user:
--
-- Level:
--   PlayerGui.HUD.Frame.XPStuff.Level
--
-- Diamonds:
--   PlayerGui.HUD.Frame.Middle.DiamondsFrame.DiamondAmount
--
-- This removes the V66 level/diamond GUI discovery scans completely.
-- Both labels are read directly and their Text changes wake the overlay.
do
local Monitor = {
    Gui = nil,
    Panel = nil,
    NameLabel = nil,
    DiamondLabel = nil,
    TradeLabel = nil,
    ClassLabel = nil,
    LevelLabel = nil,
    DiamondAmountLabel = nil,
    LastLevel = nil,
    TradeCheckedForLevel75 = false,
    TradeChecking = false,
    NextTradeCheckAt = 0,
    LastTradeTargetLevel = nil,
    TradeBanStrikes = 0,
    TradeBanMaxStrikes = math.max(1, math.floor(tonumber(Config.AccountMonitor.TradeBanRequiredUsers) or 5)),
    TradeBanMissingUsers = {},
    TradeAccountBanned = false,
    TradeStatus = "Loading...",
    TradeStatusKind = "unknown"
}

local PROFILE_SHOW =
    ReplicatedStorage:FindFirstChild("Profile")
    and ReplicatedStorage.Profile:FindFirstChild("Show")

local function monitorNormalize(value)
    value = string.lower(tostring(value or ""))
    value = string.gsub(value, "%s+", " ")
    value = string.gsub(value, "^%s+", "")
    value = string.gsub(value, "%s+$", "")
    return value
end

local function formatWholeNumber(value)
    local number = math.floor(tonumber(value) or 0)
    local sign = number < 0 and "-" or ""
    local digits = tostring(math.abs(number))

    while true do
        local updated, count = string.gsub(
            digits,
            "^(-?%d+)(%d%d%d)",
            "%1,%2"
        )
        digits = updated
        if count == 0 then break end
    end

    return sign .. digits
end

local function parseLooseNumber(value)
    local textValue = tostring(value or "")
    local compact = string.gsub(textValue, ",", "")
    compact = string.gsub(compact, "%s", "")
    local number = string.match(compact, "%-?%d+%.?%d*")
    return tonumber(number)
end

local function parseLevelText(value)
    local textValue = string.lower(tostring(value or ""))
    textValue = string.gsub(textValue, ",", "")

    return tonumber(
        string.match(textValue, "level%s*[:%-]?%s*(%d+)")
        or string.match(textValue, "lvl%s*[:%-]?%s*(%d+)")
        or string.match(textValue, "lv%.?%s*[:%-]?%s*(%d+)")
        or string.match(textValue, "(%d+)")
    )
end

local function parseDiamondText(value)
    local textValue = tostring(value or "")
    local compact = string.gsub(textValue, ",", "")

    return tonumber(
        string.match(compact, "%$%s*(%d+)")
        or string.match(string.lower(compact), "(%d+)%s*diamonds?")
        or string.match(compact, "(%d+)")
    )
end

local function resolveMonitorHudLabels()
    local hud = PlayerGui:FindFirstChild("HUD")
        or PlayerGui:WaitForChild("HUD", 10)

    if not hud then
        return false
    end

    local frame = hud:FindFirstChild("Frame")
    if not frame then
        return false
    end

    local xpStuff = frame:FindFirstChild("XPStuff")
    local levelLabel = xpStuff and xpStuff:FindFirstChild("Level")

    local middle = frame:FindFirstChild("Middle")
    local diamondsFrame =
        middle and middle:FindFirstChild("DiamondsFrame")
    local diamondAmountLabel =
        diamondsFrame and diamondsFrame:FindFirstChild("DiamondAmount")

    if levelLabel then
        Monitor.LevelLabel = levelLabel
    end

    if diamondAmountLabel then
        Monitor.DiamondAmountLabel = diamondAmountLabel
    end

    return Monitor.LevelLabel ~= nil
        and Monitor.DiamondAmountLabel ~= nil
end

local function readLevel()
    local label = Monitor.LevelLabel

    if not label or not label.Parent then
        resolveMonitorHudLabels()
        label = Monitor.LevelLabel
    end

    if not label then return nil end

    local ok, value = pcall(function()
        return label.Text
    end)

    if not ok then return nil end
    local level = parseLevelText(value)
    return level and math.max(0, math.floor(level)) or nil
end

local function readDiamonds()
    local label = Monitor.DiamondAmountLabel

    if not label or not label.Parent then
        resolveMonitorHudLabels()
        label = Monitor.DiamondAmountLabel
    end

    if not label then return nil end

    local ok, value = pcall(function()
        return label.Text
    end)

    if not ok then return nil end
    local diamonds = parseDiamondText(value)
    return diamonds and math.max(0, math.floor(diamonds)) or nil
end

local function makeMonitorLabel(
    parent,
    name,
    yScale,
    heightScale,
    color,
    minTextSize,
    maxTextSize
)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.BackgroundTransparency = 1
    label.BorderSizePixel = 0
    label.Position = UDim2.fromScale(0.015, yScale)
    label.Size = UDim2.fromScale(0.97, heightScale)
    label.Font = Enum.Font.GothamBold
    label.Text = ""
    label.TextColor3 = color
    label.TextScaled = true
    label.TextWrapped = false
    label.RichText = true
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextStrokeTransparency = 0.08
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.ZIndex = 1002
    label.Active = false
    label.Selectable = false
    label.Parent = parent

    local constraint = Instance.new("UITextSizeConstraint")
    constraint.MinTextSize = minTextSize
    constraint.MaxTextSize = maxTextSize
    constraint.Parent = label

    return label
end

local function createMonitorGui()
    local old = PlayerGui:FindFirstChild("Campus4AccountMonitor")
    if old then
        pcall(function() old:Destroy() end)
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "Campus4AccountMonitor"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = PlayerGui

    local panel = Instance.new("Frame")
    panel.Name = "Background"
    panel.AnchorPoint = Vector2.new(0, 0)
    panel.Position = UDim2.fromScale(0, 0)
    panel.Size = UDim2.fromScale(1, 1)
    panel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    panel.BackgroundTransparency = 0.12
    panel.BorderSizePixel = 0
    panel.ZIndex = 1000
    panel.Active = false
    panel.Parent = gui

    -- V76: friend's large four-row overlay proportions, but with our colors.
    -- Each row uses 20% of the viewport height and TextScaled, which makes
    -- it naturally grow/shrink with tiled Roblox window resizing.
    Monitor.NameLabel =
        makeMonitorLabel(
            panel,
            "AccountLevel",
            0.05,
            0.20,
            Color3.fromRGB(255, 105, 180),
            8,
            180
        )

    Monitor.DiamondLabel =
        makeMonitorLabel(
            panel,
            "Diamonds",
            0.30,
            0.20,
            Color3.fromRGB(69, 220, 255),
            8,
            150
        )

    Monitor.TradeLabel =
        makeMonitorLabel(
            panel,
            "TradeStatus",
            0.55,
            0.20,
            Color3.fromRGB(190, 190, 190),
            8,
            130
        )

    Monitor.ClassLabel =
        makeMonitorLabel(
            panel,
            "CurrentClass",
            0.80,
            0.20,
            Color3.fromRGB(194, 154, 255),
            8,
            125
        )

    Monitor.Gui = gui
    Monitor.Panel = panel

    -- Roblox TextScaled normally recomputes automatically as AbsoluteSize
    -- changes. This lightweight viewport hook nudges the four labels after
    -- external Win32 window resizing so the scale refreshes immediately.
    local camera = Workspace.CurrentCamera
    if camera then
        Runtime.Connect(
            camera:GetPropertyChangedSignal("ViewportSize"),
            function()
                if not Monitor.Panel or not Monitor.Panel.Parent then
                    return
                end

                -- Re-assigning the same scale sizes is cheap and forces a
                -- layout/text-scale refresh on clients/executors that lag
                -- behind rapid window resizing.
                Monitor.NameLabel.Size = UDim2.fromScale(0.97, 0.20)
                Monitor.DiamondLabel.Size = UDim2.fromScale(0.97, 0.20)
                Monitor.TradeLabel.Size = UDim2.fromScale(0.97, 0.20)
                Monitor.ClassLabel.Size = UDim2.fromScale(0.97, 0.20)
            end
        )
    end
end

local function setTradeStatus(textValue, kind)
    Monitor.TradeStatus = tostring(textValue or "Unknown")
    Monitor.TradeStatusKind = kind or "unknown"

    if not Monitor.TradeLabel or not Monitor.TradeLabel.Parent then
        return
    end

    Monitor.TradeLabel.Text = "Trade Status: " .. Monitor.TradeStatus

    if kind == "available" then
        Monitor.TradeLabel.TextColor3 = Color3.fromRGB(127, 255, 108)
    elseif kind == "locked" then
        Monitor.TradeLabel.TextColor3 = Color3.fromRGB(255, 105, 105)
    elseif kind == "underlevel" then
        Monitor.TradeLabel.TextColor3 = Color3.fromRGB(195, 195, 195)
    elseif kind == "checking" then
        Monitor.TradeLabel.TextColor3 = Color3.fromRGB(255, 205, 88)
    else
        Monitor.TradeLabel.TextColor3 = Color3.fromRGB(195, 195, 195)
    end
end

local function profileGuiVisible(object)
    if not object or not object:IsA("GuiObject") then return false end

    local ok, visible = pcall(function()
        return object.Visible
            and object.AbsoluteSize.X > 0
            and object.AbsoluteSize.Y > 0
    end)

    if not ok or not visible then return false end

    local current = object.Parent
    while current and current ~= PlayerGui do
        if current:IsA("GuiObject") and current.Visible == false then
            return false
        end

        if current:IsA("LayerCollector") and current.Enabled == false then
            return false
        end

        current = current.Parent
    end

    return true
end

local function profileVisibleText(object)
    local pieces = {}

    if object:IsA("TextLabel")
        or object:IsA("TextButton")
        or object:IsA("TextBox")
    then
        local value = tostring(object.Text or "")
        if value ~= "" then table.insert(pieces, value) end
    end

    for _, child in ipairs(object:GetDescendants()) do
        if (
            child:IsA("TextLabel")
            or child:IsA("TextButton")
            or child:IsA("TextBox")
        ) and profileGuiVisible(child)
        then
            local value = tostring(child.Text or "")
            if value ~= "" then table.insert(pieces, value) end
        end
    end

    return table.concat(pieces, " ")
end

local function profileHasToken(object)
    local current = object

    while current and current ~= PlayerGui do
        local name = monitorNormalize(current.Name)

        if string.find(name, "profile", 1, true)
            or string.find(name, "diary", 1, true)
            or string.find(name, "journal", 1, true)
        then
            return true
        end

        current = current.Parent
    end

    return false
end

local function profileMentionsTarget(object, target)
    local haystack = monitorNormalize(profileVisibleText(object))
    local username = monitorNormalize(target and target.Name)
    local displayName = monitorNormalize(target and target.DisplayName)

    return (
        username ~= ""
        and string.find(haystack, username, 1, true) ~= nil
    ) or (
        displayName ~= ""
        and string.find(haystack, displayName, 1, true) ~= nil
    )
end

local function getDirectProfilePreview()
    local profileGui = PlayerGui:FindFirstChild("ProfilePreviewGui")
    local profilePreview =
        profileGui and profileGui:FindFirstChild("ProfilePreview")

    return profilePreview
end

local function getDirectProfileObjects()
    local profilePreview = getDirectProfilePreview()

    if not profilePreview then
        return nil, nil, nil
    end

    local tradeBtn = profilePreview:FindFirstChild("Trade")
    local lvlLabel = profilePreview:FindFirstChild("Level")

    return profilePreview, tradeBtn, lvlLabel
end

local function readDirectProfileLevel(lvlLabel)
    if not lvlLabel then
        return nil
    end

    local ok, rawText = pcall(function()
        return lvlLabel.Text
    end)

    if not ok then
        return nil
    end

    local value = parseLooseNumber(rawText)

    if value == nil then
        return nil
    end

    return math.max(0, math.floor(value))
end

local function closeDirectProfile(profilePreview)
    if not profilePreview or not profilePreview.Parent then
        return
    end

    local best = nil

    for _, object in ipairs(profilePreview:GetDescendants()) do
        if object:IsA("GuiButton") and profileGuiVisible(object) then
            local name = monitorNormalize(object.Name)
            local textValue = monitorNormalize(
                (object:IsA("TextButton") and object.Text) or ""
            )

            if name == "close"
                or string.find(name, "closebutton", 1, true)
                or textValue == "close"
                or textValue == "x"
                or textValue == "×"
            then
                best = object
                break
            end
        end
    end

    if best then
        local fired = Utils.fireClick(best)
        if not fired then
            Utils.clickGuiObject(best)
        end
    end
end

local function getMinPlayersForTradeCheck()
    return math.max(
        2,
        math.floor(tonumber(Config.AccountMonitor.MinPlayersForTradeCheck) or 3)
    )
end

local function getTradeBanRequiredUsers()
    return math.max(
        1,
        math.floor(
            tonumber(Config.AccountMonitor.TradeBanRequiredUsers)
                or Monitor.TradeBanMaxStrikes
                or 5
        )
    )
end

local function countMissingTradeUsers()
    local total = 0
    for _ in pairs(Monitor.TradeBanMissingUsers) do
        total += 1
    end
    return total
end

local function enoughPlayersForTradeCheck()
    return #Players:GetPlayers() >= getMinPlayersForTradeCheck()
end

local function getProfileTargets()
    local targets = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer
            and player.Parent == Players
            and player.Character
            and player.Character:FindFirstChild("HumanoidRootPart")
        then
            table.insert(targets, player)
        end
    end

    return targets
end

local function getRequiredProfileScanCount()
    local configured =
        tonumber(Config.AccountMonitor.MaxProfileTargets) or 0

    if configured <= 0 then
        -- Scan each currently available target in the server until we either
        -- find a visible Trade button (Unlocked) or confirm 5 distinct Lv75+
        -- users with missing Trade buttons (BANNED).
        return math.max(1, #Players:GetPlayers() - 1)
    end

    return math.max(1, math.floor(configured))
end

local function resetTradeBanEvidence()
    table.clear(Monitor.TradeBanMissingUsers)
    Monitor.TradeBanStrikes = 0
    Monitor.TradeAccountBanned = false
    Monitor.TradeCheckedForLevel75 = false
end

local function setWaitingForPlayerCount()
    if Monitor.TradeAccountBanned then
        return
    end

    local required = getMinPlayersForTradeCheck()
    local banRequired = getTradeBanRequiredUsers()
    local strikes = countMissingTradeUsers()
    Monitor.TradeBanStrikes = strikes

    if strikes > 0 then
        setTradeStatus(
            "Checking... "
                .. tostring(strikes)
                .. "/"
                .. tostring(banRequired)
                .. " (Wait "
                .. tostring(required)
                .. "+)",
            "checking"
        )
    else
        setTradeStatus(
            "Waiting for " .. tostring(required) .. "+ Players",
            "unknown"
        )
    end

    Monitor.TradeCheckedForLevel75 = false

    -- Do not retry from the 1-second overlay refresh while the server is
    -- too small. PlayerAdded wakes it once enough players are present.
    Monitor.NextTradeCheckAt = math.huge
end

local function checkTradeIconStatus()
    if Monitor.TradeChecking or Monitor.TradeAccountBanned then
        return
    end

    if not enoughPlayersForTradeCheck() then
        setWaitingForPlayerCount()
        return
    end

    if os.clock() < (Monitor.NextTradeCheckAt or 0) then
        return
    end

    if not PROFILE_SHOW or not PROFILE_SHOW:IsA("RemoteEvent") then
        setTradeStatus("Unknown (Profile remote unavailable)", "unknown")
        Monitor.NextTradeCheckAt =
            os.clock() + Config.AccountMonitor.TradeRetryDelay
        return
    end

    local character = LocalPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        Monitor.NextTradeCheckAt =
            os.clock() + Config.AccountMonitor.TradeRetryDelay
        return
    end

    local requiredBanUsers = getTradeBanRequiredUsers()
    Monitor.TradeBanMaxStrikes = requiredBanUsers

    Monitor.TradeChecking = true
    local existingStrikes = countMissingTradeUsers()
    if existingStrikes > 0 then
        setTradeStatus(
            "Checking... "
                .. tostring(existingStrikes)
                .. "/"
                .. tostring(requiredBanUsers),
            "checking"
        )
    else
        setTradeStatus("Scanning...", "checking")
    end

    Runtime.Spawn(function()
        while ClassController.ActiveModule
            or _G.Campus4Runtime.CaptchaActive
            or not Runtime.IsDressUpGateCleared()
        do
            if not enoughPlayersForTradeCheck() then
                setWaitingForPlayerCount()
                Monitor.TradeChecking = false; _G.Campus4Runtime.ProfileScanActive = false
                return
            end

            task.wait(0.50)
        end

        if not enoughPlayersForTradeCheck() then
            setWaitingForPlayerCount()
            Monitor.TradeChecking = false; _G.Campus4Runtime.ProfileScanActive = false
            return
        end

        _G.Campus4Runtime.ProfileScanActive = true
        local scannedThisPass = {}
        local scanCount = getRequiredProfileScanCount()
        local scanned = 0
        local sawAnyTarget = false

        while scanned < scanCount
            and countMissingTradeUsers() < requiredBanUsers
            and not Monitor.TradeAccountBanned
        do
            if not enoughPlayersForTradeCheck() then
                setWaitingForPlayerCount()
                Monitor.TradeChecking = false; _G.Campus4Runtime.ProfileScanActive = false
                return
            end

            -- Prioritize players we have not already recorded as missing Trade
            -- so small servers never double-count the same user toward 5.
            local targetPlayer = nil

            for _, player in ipairs(getProfileTargets()) do
                if not scannedThisPass[player]
                    and not Monitor.TradeBanMissingUsers[player.UserId]
                then
                    targetPlayer = player
                    break
                end
            end

            if not targetPlayer then
                break
            end

            sawAnyTarget = true
            scannedThisPass[targetPlayer] = true
            scanned += 1

            local stalePreview = getDirectProfilePreview()
            if stalePreview and profileGuiVisible(stalePreview) then
                closeDirectProfile(stalePreview)
                task.wait(0.10)
            end

            local opened = pcall(function()
                -- Same Profile.Show -> Preview path already confirmed for
                -- this game. This avoids touching/anchoring another player.
                PROFILE_SHOW:FireServer(targetPlayer, "Preview")
            end)

            if not opened then
                continue
            end

            -- Friend's visible logic waits about 2 seconds after opening a
            -- target profile before reading Level/Trade.
            task.wait(Config.AccountMonitor.TradeProfileOpenWait)

            if not enoughPlayersForTradeCheck() then
                local preview = getDirectProfilePreview()
                if preview then closeDirectProfile(preview) end
                setWaitingForPlayerCount()
                Monitor.TradeChecking = false; _G.Campus4Runtime.ProfileScanActive = false
                return
            end

            local profilePreview, tradeBtn, lvlLabel =
                getDirectProfileObjects()

            if not profilePreview
                or not profileGuiVisible(profilePreview)
            then
                -- No usable profile = ignore, exactly like the friend's
                -- "profile preview isn't visible" branch.
                continue
            end

            local targetLevel = nil
            if lvlLabel and lvlLabel:IsA("TextLabel") then
                local ok, rawText = pcall(function()
                    return lvlLabel.Text
                end)

                if ok then
                    targetLevel = parseLevelText(rawText)
                end
            end

            targetLevel =
                targetLevel ~= nil
                and math.max(0, math.floor(targetLevel))
                or 0

            Monitor.LastTradeTargetLevel = targetLevel

            -- General trade check: any visible Trade button confirms Unlocked
            -- immediately (works even in 3-player servers).
            if tradeBtn
                and tradeBtn:IsA("GuiObject")
                and tradeBtn.Visible
            then
                resetTradeBanEvidence()

                closeDirectProfile(profilePreview)
                setTradeStatus("Unlocked", "available")

                Monitor.TradeCheckedForLevel75 = true
                Monitor.TradeChecking = false; _G.Campus4Runtime.ProfileScanActive = false
                Monitor.NextTradeCheckAt = math.huge
                return
            end

            -- Trade-ban confirmation requires 5 distinct Lv75+ users with a
            -- missing/hidden Trade button.
            if targetLevel >= 75 then
                Monitor.TradeBanMissingUsers[targetPlayer.UserId] = true
                local strikes = countMissingTradeUsers()
                Monitor.TradeBanStrikes = strikes

                if strikes >= requiredBanUsers then
                    Monitor.TradeAccountBanned = true
                    Monitor.TradeCheckedForLevel75 = true
                    Monitor.TradeChecking = false; _G.Campus4Runtime.ProfileScanActive = false
                    Monitor.NextTradeCheckAt = math.huge

                    closeDirectProfile(profilePreview)
                    setTradeStatus("BANNED", "locked")
                    return
                else
                    setTradeStatus(
                        "Checking... "
                            .. tostring(strikes)
                            .. "/"
                            .. tostring(requiredBanUsers),
                        "checking"
                    )
                end
            end

            closeDirectProfile(profilePreview)
            task.wait(0.10)
        end

        -- We have not yet verified 5 distinct Lv75+ users without Trade, and
        -- did not find a visible Trade button. Keep partial distinct-user
        -- evidence and wake automatically when new players join.
        if not Monitor.TradeAccountBanned then
            local strikes = countMissingTradeUsers()
            Monitor.TradeBanStrikes = strikes

            if strikes > 0 then
                setTradeStatus(
                    "Checking... "
                        .. tostring(strikes)
                        .. "/"
                        .. tostring(requiredBanUsers)
                        .. " (Need "
                        .. tostring(requiredBanUsers)
                        .. " Users)",
                    "checking"
                )
            elseif not sawAnyTarget and #getProfileTargets() == 0 then
                setTradeStatus("No Players Found", "checking")
            else
                setTradeStatus("No Lv75+ Targets Found", "unknown")
            end

            Monitor.TradeCheckedForLevel75 = false
            Monitor.TradeChecking = false; _G.Campus4Runtime.ProfileScanActive = false
            Monitor.NextTradeCheckAt =
                os.clock() + Config.AccountMonitor.TradeRetryDelay
        end
    end)
end

local monitorHudConnections = {}

local function disconnectMonitorHudConnections()
    for i = 1, #monitorHudConnections do
        Runtime.Disconnect(monitorHudConnections[i])
    end
    table.clear(monitorHudConnections)
end

local function readCurrentClassText()
    if not CurrentClass or not CurrentClass.Parent then
        return "Waiting"
    end

    local ok, value = pcall(function()
        local content = CurrentClass.ContentText
        if content and content ~= "" then
            return content
        end
        return CurrentClass.Text
    end)

    if not ok then
        return "Waiting"
    end

    local classText = tostring(value or "")
    classText = string.gsub(classText, "^%s+", "")
    classText = string.gsub(classText, "%s+$", "")

    if classText == "" then
        return "Waiting"
    end

    return classText
end

local function updateMonitorValues()
    if not Monitor.Gui or not Monitor.Gui.Parent then
        createMonitorGui()
    end

    local level = readLevel()
    local diamonds = readDiamonds()

    local levelText =
        level ~= nil
        and ("Lv" .. formatWholeNumber(level))
        or "Lv?"

    local shortName = string.sub(tostring(LocalPlayer.Name), 1, 5)

    Monitor.NameLabel.Text =
        shortName
        .. ' <font color="#FFD84D">| '
        .. levelText
        .. "</font>"

    Monitor.DiamondLabel.Text =
        diamonds ~= nil
        and ("$" .. formatWholeNumber(diamonds))
        or "$?"

    if Monitor.ClassLabel and Monitor.ClassLabel.Parent then
        Monitor.ClassLabel.Text =
            "Class: " .. readCurrentClassText()
    end

    if level == nil then
        setTradeStatus("Waiting for level", "unknown")
    elseif level < 75 then
        if not Monitor.TradeAccountBanned then
            setTradeStatus("Locked (< 75)", "underlevel")
        end
        Monitor.TradeCheckedForLevel75 = false
    elseif Monitor.TradeAccountBanned then
        setTradeStatus("BANNED", "locked")
    else
        if Monitor.LastLevel and Monitor.LastLevel < 75 then
            resetTradeBanEvidence()
            Monitor.NextTradeCheckAt = 0
        end

        if not enoughPlayersForTradeCheck() then
            if not Monitor.TradeCheckedForLevel75 then
                setWaitingForPlayerCount()
            end
        elseif not Monitor.TradeCheckedForLevel75
            and not Monitor.TradeChecking
            and os.clock() >= (Monitor.NextTradeCheckAt or 0)
        then
            checkTradeIconStatus()
        end
    end

    Monitor.LastLevel = level
end

local function bindMonitorHudEvents()
    disconnectMonitorHudConnections()

    if not resolveMonitorHudLabels() then
        return false
    end

    table.insert(
        monitorHudConnections,
        Runtime.Connect(
            Monitor.LevelLabel:GetPropertyChangedSignal("Text"),
            updateMonitorValues
        )
    )

    table.insert(
        monitorHudConnections,
        Runtime.Connect(
            Monitor.DiamondAmountLabel:GetPropertyChangedSignal("Text"),
            updateMonitorValues
        )
    )

    return true
end

if Config.AccountMonitor.Enabled then
    createMonitorGui()
    setTradeStatus("Loading...", "unknown")

    bindMonitorHudEvents()
    updateMonitorValues()

    -- Current class/state updates immediately.
    Runtime.Connect(
        CurrentClass:GetPropertyChangedSignal("Text"),
        updateMonitorValues
    )

    pcall(function()
        Runtime.Connect(
            CurrentClass:GetPropertyChangedSignal("ContentText"),
            updateMonitorValues
        )
    end)

    -- If HUD gets rebuilt after respawn/teleport, re-bind the exact paths.
    Runtime.Connect(PlayerGui.ChildAdded, function(child)
        if child.Name == "HUD" then
            task.defer(function()
                task.wait(0.25)
                bindMonitorHudEvents()
                updateMonitorValues()
            end)
        end
    end)

    Runtime.Connect(Players.PlayerAdded, function(newPlayer)
        if (Monitor.LastLevel or 0) >= 75
            and not Monitor.TradeAccountBanned
            and not Monitor.TradeCheckedForLevel75
            and enoughPlayersForTradeCheck()
        then
            -- Wait briefly for the newcomer's character to spawn so
            -- getProfileTargets() can scan them immediately (both for 3+
            -- general checks and for reaching 5 distinct users on ban checks).
            Runtime.Spawn(function()
                if newPlayer and newPlayer ~= LocalPlayer and not newPlayer.Character then
                    local started = os.clock()
                    while newPlayer.Parent == Players
                        and not newPlayer.Character
                        and os.clock() - started < 5.0
                    do
                        task.wait(0.25)
                    end
                end
                if newPlayer and newPlayer.Character
                    and not newPlayer.Character:FindFirstChild("HumanoidRootPart")
                then
                    newPlayer.Character:WaitForChild("HumanoidRootPart", 3.0)
                end

                if (Monitor.LastLevel or 0) >= 75
                    and not Monitor.TradeAccountBanned
                    and not Monitor.TradeCheckedForLevel75
                    and enoughPlayersForTradeCheck()
                then
                    Monitor.NextTradeCheckAt = 0
                    checkTradeIconStatus()
                end
            end)
        end
    end)

    Runtime.Connect(Players.PlayerRemoving, function()
        if (Monitor.LastLevel or 0) < 75
            or Monitor.TradeAccountBanned
            or Monitor.TradeCheckedForLevel75
        then
            return
        end

        -- PlayerRemoving fires before the player disappears from GetPlayers,
        -- so predict the count after removal.
        local countAfterRemoval = #Players:GetPlayers() - 1
        if countAfterRemoval < getMinPlayersForTradeCheck() then
            setWaitingForPlayerCount()
        end
    end)

    -- Very light safety fallback only; direct Text-change events are primary.
    Runtime.Spawn(function()
        while true do
            if not Monitor.LevelLabel
                or not Monitor.LevelLabel.Parent
                or not Monitor.DiamondAmountLabel
                or not Monitor.DiamondAmountLabel.Parent
            then
                bindMonitorHudEvents()
            end

            updateMonitorValues()
            task.wait(
                math.max(
                    0.5,
                    tonumber(Config.AccountMonitor.ValueRefreshRate) or 1.0
                )
            )
        end
    end)
end
end -- scope: AccountMonitor

-- ========================================================================
-- 🌐 ACTIVE SERVER PLAYER COUNT TELEMETRY (PUBLIC LOW-POP HOP SUPPORT)
-- ========================================================================
-- Actively reports live server player count and game.JobId to
-- shadow_swarm_batch.py on PlayerAdded, PlayerRemoving, and a 15s heartbeat
-- so the launcher can hop PUBLIC accounts when count falls below 3.
do
if Config.ServerPopMonitor and Config.ServerPopMonitor.Enabled then
    local lastSentCount = nil
    local lastSentAt = 0
    local pendingReport = false

    local function pushServerPlayerCount(explicitCount, isHeartbeat)
        local uname = tostring(LocalPlayer.Name or "")
        if uname == "" then return end

        local count = explicitCount
        if count == nil then
            count = #Players:GetPlayers()
        end
        count = math.max(0, math.floor(tonumber(count) or 0))

        local now = os.clock()
        if not isHeartbeat and lastSentCount == count and (now - lastSentAt) < 5.0 then
            return
        end

        local countChanged = (lastSentCount ~= count)
        lastSentCount = count
        lastSentAt = now

        local port = tonumber(_G.SwarmPort or Config.ServerPopMonitor.SwarmPort) or 18765
        local jobId = tostring(game.JobId or "")

        Runtime.Spawn(function()
            local sentHttp = false
            if makeHttpRequest then
                local ok = pcall(function()
                    local res = makeHttpRequest({
                        Url = "http://127.0.0.1:" .. tostring(port) .. "/diamonds",
                        Method = "POST",
                        Headers = { ["Content-Type"] = "application/json" },
                        Body = HttpService:JSONEncode({
                            username = uname,
                            server_players = count,
                            job_id = jobId
                        })
                    })
                    if res and (res.StatusCode == 200 or res.Success) then
                        sentHttp = true
                    end
                end)
                if not ok then sentHttp = false end
            end

            -- Fallback tag parsed by shadow_swarm_batch.py if HTTP is blocked
            if not sentHttp and countChanged then
                print("[SWARM_PLAYERS] " .. uname .. "|" .. tostring(count) .. "|" .. jobId)
            end
        end)
    end

    local function schedulePlayerCountReport(predictedCount)
        if pendingReport then return end
        pendingReport = true
        local gap = math.max(0.1, tonumber(Config.ServerPopMonitor.MinEventGap) or 1.0)
        local waitSec = math.max(0, gap - (os.clock() - lastSentAt))

        Runtime.Spawn(function()
            if waitSec > 0 then
                task.wait(waitSec)
                pendingReport = false
                pushServerPlayerCount(#Players:GetPlayers(), false)
            else
                pendingReport = false
                pushServerPlayerCount(predictedCount, false)
            end
        end)
    end

    Runtime.Connect(Players.PlayerAdded, function()
        schedulePlayerCountReport(#Players:GetPlayers())
    end)

    Runtime.Connect(Players.PlayerRemoving, function()
        -- PlayerRemoving fires just before the leaving player is removed from GetPlayers()
        local predicted = math.max(0, #Players:GetPlayers() - 1)
        schedulePlayerCountReport(predicted)
    end)

    Runtime.Spawn(function()
        pushServerPlayerCount(#Players:GetPlayers(), true)
        local interval = math.max(5.0, tonumber(Config.ServerPopMonitor.HeartbeatInterval) or 15.0)
        while true do
            task.wait(interval)
            pushServerPlayerCount(#Players:GetPlayers(), true)
        end
    end)
end
end -- scope: ServerPopMonitor

-- ========================================================================
-- 🛡️ STAFF GUARD (MANUAL USERIDS ONLY -> LAUNCHER-DRIVEN KILL & HOP)
-- ========================================================================
-- Zero Roblox web API calls. Checks local Players against Config.StaffGuard.WatchUserIds
-- on startup and PlayerAdded. On match, immediately stops active farming and polls
-- shadow_swarm_batch.py so the launcher kills this instance, blacklists the public JobId,
-- and hops after 1-2 minutes (0 face-lock strikes).
do
if Config.StaffGuard and Config.StaffGuard.Enabled then
    local watchedIds = {}
    for uid, label in pairs(Config.StaffGuard.WatchUserIds or {}) do
        local num = tonumber(uid)
        if label and num and num > 0 then
            watchedIds[num] = (type(label) == "string" and label ~= "") and label or ("Id:" .. tostring(num))
        end
    end

    local triggered = false

    local function pushStaffAlertToLauncher(staffName, staffId, reason)
        local port = tonumber(_G.SwarmPort or Config.StaffGuard.SwarmPort) or 18765
        local uname = tostring(LocalPlayer.Name or "")
        local jobId = tostring(game.JobId or "")
        if uname == "" then return false end

        local sentHttp = false
        if makeHttpRequest then
            local ok = pcall(function()
                local res = makeHttpRequest({
                    Url = "http://127.0.0.1:" .. tostring(port) .. "/diamonds",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode({
                        username = uname,
                        staff_detected = true,
                        staff_name = tostring(staffName or "WatchedStaff"),
                        staff_userid = tostring(staffId or ""),
                        staff_reason = tostring(reason or "WatchUserId"),
                        job_id = jobId
                    })
                })
                if res and (res.StatusCode == 200 or res.Success) then
                    sentHttp = true
                end
            end)
            if not ok then sentHttp = false end
        end

        return sentHttp
    end

    local function triggerStaffEvict(plr, label)
        if triggered then return end
        triggered = true
        _G.Campus4Runtime.StaffGuardTriggered = true

        local staffName = (plr and tostring(plr.Name)) or tostring(label or "WatchedStaff")
        local staffId = (plr and tostring(plr.UserId)) or "?"
        local reason = "WatchId:" .. tostring(label or staffId)
        local jobId = tostring(game.JobId or "")

        Logger.Warn(string.format(
            "🛡️ [StaffGuard] Matched UserId %s (%s | %s) -> stopping farm & polling launcher to close/hop!",
            staffId, staffName, tostring(label)
        ))

        pcall(function()
            if ClassController and ClassController.ActiveModule then
                ClassController:Stop("staff-guard:" .. staffName)
            end
        end)

        -- Fallback log tag read by shadow_swarm_batch.py if HTTP is blocked
        print("[SWARM_STAFF] " .. tostring(LocalPlayer.Name or "") .. "|" .. staffName .. "|" .. reason .. "|" .. jobId .. "|" .. staffId)

        local owner = _G.Campus4Runtime
        Runtime.Spawn(function()
            local retryInterval = math.max(0.5, tonumber(Config.StaffGuard.ReportRetryInterval) or 2.0)
            while _G.Campus4Runtime == owner do
                pushStaffAlertToLauncher(staffName, staffId, reason)
                task.wait(retryInterval)
            end
        end)
    end

    local function checkPlayerId(plr)
        if triggered or not plr or plr == LocalPlayer then return end
        local label = watchedIds[plr.UserId]
        if label then
            triggerStaffEvict(plr, label)
        end
    end

    if next(watchedIds) ~= nil then
        Runtime.Connect(Players.PlayerAdded, checkPlayerId)
        for _, plr in ipairs(Players:GetPlayers()) do
            checkPlayerId(plr)
            if triggered then break end
        end
    end
end
end -- scope: StaffGuard

-- ========================================================================

-- CONTROLLER EVENT UPDATE & WATCHERS
-- ========================================================================
local updateQueued = false

local function requestControllerUpdate()
    if updateQueued then return end
    updateQueued = true

    task.defer(function()
        updateQueued = false
        ClassController:Update()
    end)
end
_G.Campus4Runtime.WakeController = requestControllerUpdate

-- Primary controller wake signals.
Runtime.Connect(
    CurrentClass:GetPropertyChangedSignal("Text"),
    requestControllerUpdate
)
Runtime.Connect(
    TimerLabel:GetPropertyChangedSignal("Text"),
    requestControllerUpdate
)
Runtime.Connect(
    ClassStartingLabel:GetPropertyChangedSignal("Text"),
    requestControllerUpdate
)
Runtime.Connect(
    ClassStartingLabel:GetPropertyChangedSignal("Visible"),
    requestControllerUpdate
)
Runtime.Connect(
    LocalPlayer:GetAttributeChangedSignal("BowEnabled"),
    requestControllerUpdate
)

-- Dynamic RH4 class GUI creation is event-driven instead of being scanned
-- four times per second. This is especially useful with many Roblox clients.
Runtime.Connect(RH4Classes.DescendantAdded, function()
    requestControllerUpdate()
end)

-- Homework is an override and may appear outside a normal CurrentClass
-- transition. Wake the controller when its GUI or assignment Tools change.
local function isInsideHomeworkGui(object)
    local current = object

    while current and current ~= PlayerGui do
        if current.Name == "RH4Homework" then
            return true
        end
        current = current.Parent
    end

    return false
end

Runtime.Connect(PlayerGui.DescendantAdded, function(object)
    if object.Name == "RH4Homework" or isInsideHomeworkGui(object) then
        requestControllerUpdate()
    end
end)

local homeworkContainerConnections = {}

local function disconnectHomeworkContainerConnections()
    for i = 1, #homeworkContainerConnections do
        Runtime.Disconnect(homeworkContainerConnections[i])
    end
    table.clear(homeworkContainerConnections)
end

local function shouldWakeForTool(object)
    return object
        and object:IsA("Tool")
        and (
            object:GetAttribute("HomeworkId") ~= nil
            or object:GetAttribute("Done") ~= nil
        )
end

local function bindHomeworkContainer(container)
    if not container then return end

    table.insert(
        homeworkContainerConnections,
        Runtime.Connect(container.ChildAdded, function(object)
            if shouldWakeForTool(object) then
                requestControllerUpdate()
            end
        end)
    )

    table.insert(
        homeworkContainerConnections,
        Runtime.Connect(container.ChildRemoved, function(object)
            if object and object:IsA("Tool") then
                requestControllerUpdate()
            end
        end)
    )
end

local function rebindHomeworkToolWatchers(character)
    disconnectHomeworkContainerConnections()
    bindHomeworkContainer(LocalPlayer:FindFirstChildOfClass("Backpack"))
    bindHomeworkContainer(character or LocalPlayer.Character)
    requestControllerUpdate()
end

rebindHomeworkToolWatchers(LocalPlayer.Character)

Runtime.Connect(LocalPlayer.CharacterAdded, function(character)
    rebindHomeworkToolWatchers(character)
end)

-- Backpack is normally persistent, but this catches unusual respawn/load
-- replacement behavior without needing a permanent polling loop.
Runtime.Connect(LocalPlayer.ChildAdded, function(child)
    if child:IsA("Backpack") then
        rebindHomeworkToolWatchers(LocalPlayer.Character)
    end
end)

-- ========================================================================
-- MAIN FALLBACK WATCHER
-- ========================================================================
Runtime.Spawn(function()
    Logger.Log("\n==============================================")
    Logger.Log("🎓 CAMPUS 4 CLASS CONTROLLER READY")
    Logger.Log("==============================================")
    while true do
        ClassController:Update()
        task.wait(Config.Controller.FallbackPollRate)
    end
end)
