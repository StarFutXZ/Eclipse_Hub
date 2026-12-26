repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer
getgenv().Key          = ""    -- Enter your key here / Nhập Key của bạn tại đây
getgenv().Hide_UI      = false -- true = hide all Kaitun UIs and keep game screen untouched / true = ẩn toàn bộ giao diện Kaitun và giữ nguyên màn hình game
getgenv().LowCPU       = true  -- true = disable heavy effects, cut-ins, shake and shadows for smooth AFK / true = tắt hiệu ứng nặng, cắt cảnh, rung màn hình và bóng đổ để treo mượt
getgenv().Mini_Tab     = false -- true = auto-switch to Black Mini Tab only when window is shrunk <= 720x500; false = always keep UI Normal / true = tự chuyển sang Mini Tab nền đen khi thu nhỏ cửa sổ <= 720x500; false = luôn giữ UI Normal
getgenv().White_Screen = false -- true = full-tab White Screen with black text and render paused / true = phủ kín toàn Tab nền trắng chữ đen và tạm dừng render siêu nhẹ GPU
getgenv().Studio = {
    ["APL"] = {
        ["One Click"] = {
            ["Redeem Codes"] = {
                ["Enable"] = true, -- true = auto-redeem giftcodes and re-try level-locked codes as you level up / true = tự nhập Giftcode và tự thử lại các mã yêu cầu mốc Level khi lên cấp
                ["Codes"]  = {     -- Active giftcodes list (auto-checks Lv.1 to Lv.55 milestones) / Danh sách mã Giftcode hoạt động (tự động canh từ Lv.1 đến Lv.55)
                    "40KCCU", "60KCCU", "PIXELMAS", "CONTRACTQUEEN", "50KCCU", "100KCCU", "150KCCU", "200KCCU", "310KCCU",
                },
            },

            ["Claim Rewards"] = {
                ["Daily"]      = true, -- true = auto-claim Daily Login rewards / true = tự động điểm danh nhận quà hằng ngày
                ["Group"]      = true, -- true = auto-claim Group chest reward / true = tự động nhận thưởng Group
                ["Offline"]    = true, -- true = auto-claim Offline AFK rewards on join / true = tự động nhận thưởng tích lũy Offline khi vào game
                ["Quests"]     = true, -- true = auto-claim Daily Missions, Bonus Chest and Mail rewards / true = tự động nhận thưởng Nhiệm vụ ngày, Rương thưởng và Thư
                ["Milestones"] = true, -- true = auto-claim Account Milestones & Index rewards / true = tự động nhận Gems và quà Cột mốc thành tựu & Index
                ["Loot Bags"]  = true, -- true = auto-open World Boss Bags and Guild Loot Bags when gear bag has space / true = tự mở Túi thưởng World Boss và Guild khi túi trang bị còn chỗ
            },

            ["Summon"] = {
                ["Free Daily"]     = true,       -- true = auto-claim free daily 10x fighter summon every 24h / true = tự động quay 10x miễn phí mỗi 24 giờ
                ["Enable"]         = true,       -- true = spend Gems to summon stronger fighters / true = tự động dùng Gems quay tướng mới nâng đội hình
                ["Banner"]         = "Standard", -- "Standard", "Auto", or specific banner ("goldenage", "queenshounds", "cloverrivals", "tempest", "magus", "greattomb", "adolla") / Chọn Banner quay tướng
                ["Use Big Pull"]   = true,       -- true = use 50x multi-pull when unlocked and affordable / true = ưu tiên quay gộp 50x khi đủ điều kiện mở khóa và đủ Gems
                ["Min Gems"]       = 0,          -- Minimum Gems to always keep untouched / Số Gems tối thiểu luôn giữ lại không tiêu
                ["Awaken Reserve"] = 10000,      -- Gems automatically reserved once nearing Awakening (Lv.50+ Mythic carry) / Số Gems tự động tích trữ khi sắp đủ cấp Awaken tướng chủ lực (10,000 Gems)
            },

            ["Auto Team"] = {
                ["Enable"]          = true,       -- true = auto-pick & Swap In strongest balanced 4-hero squad / true = tự động chấm điểm kho tướng và Swap In đội hình 4 tướng mạnh nhất
                ["Mode"]            = "Balanced", -- "Balanced" (max 1 strong Tank + Carries), "DPS" (all Damage), or "Power" (highest Power) / Kiểu đội hình ("Balanced", "DPS", "Power")
                ["Max Tanks"]       = 1,          -- Max Tanks allowed in squad (0..4; 1 prevents all-Tank squads) / Giới hạn tối đa số tướng Tank trong đội (0..4; để 1 tránh kẹt toàn Tank)
                ["Priority Heroes"] = {},         -- Leave {} for 100% Auto Swap In, or list hero names/keys to upgrade & Swap In first (e.g. {"Soul King", "Hero Hunter"}) / Để {} để Auto 100%, hoặc điền tên tướng muốn ưu tiên nâng & Swap In vào trước
                ["Focus Boss"]      = true,       -- true = focus-target Boss and Elite enemies first / true = tự động khóa mục tiêu ưu tiên đánh Boss và quái Tinh anh
                ["Auto Ultimate"]   = true,       -- true = keep auto-cast Special/Ultimate skills active at 100 Energy / true = tự động tung chiêu cuối ngay khi đầy Năng lượng
                ["Auto Gear Skill"] = true,       -- true = keep auto-cast Gear active abilities enabled / true = tự động kích hoạt kỹ năng chủ động của Trang bị
            },

            ["Upgrade Heroes"] = {
                ["Upgrade Target First"] = true, -- true = feed Scrolls, Stars, Awaken & Gear to Priority Heroes and rising meta carries before Swap In / true = ưu tiên dồn tài nguyên cho Priority Heroes và các tướng xịn mới quay trước khi Swap In
                ["Use Scrolls"]  = true,         -- true = level active and target heroes using XP Scrolls / true = dùng cuộn XP nâng cấp tướng được chọn và đội hình đang ra trận
                ["Limit Break"]  = true, -- true = auto-apply duplicate copies to upgrade fighter Stars (up to 5 Stars) / true = tự động dùng bản sao trùng để nâng Sao đột phá tướng (tối đa 5 Sao)
                ["Awaken"]       = true, -- true = auto-awaken Lv.60 fighters to unlock Lv.80 cap and evolved skills / true = tự động thức tỉnh (Awaken) tướng Lv.60 để mở giới hạn Lv.80
                ["Craft Medals"] = true, -- true = craft Awakening Medals with Ore when eligible / true = tự động rèn Huy hiệu thức tỉnh bằng Ore khi đủ điều kiện
                ["Skill Tree"]   = true, -- true = auto-spend Fighter Skill Tree points at Lv.80+ / true = tự động cộng điểm cây Kỹ năng riêng khi tướng đạt Lv.80+
                ["Bond Focus"]   = true, -- true = auto-focus Bond XP on your strongest squad carry / true = tự động dồn điểm Thân mật (Bond) cho tướng chủ lực trong đội
            },

            ["Gear"] = {
                ["Enable"]             = true, -- true = enable automatic Blacksmith and Gear management / true = bật tự động quản lý Trang bị và Lò rèn
                ["Auto Equip"]         = true, -- true = equip the 2 best gear pieces on all 4 active squad heroes / true = tự động mặc 2 món Trang bị mạnh nhất cho cả 4 tướng chính
                ["Upgrade"]            = true, -- true = enhance equipped Epic+ gear with Ore / true = dùng Ore cường hóa Trang bị bậc Epic trở lên đang mặc
                ["Max Upgrade Lv"]     = 5,    -- Maximum enhance level per gear piece (1..5) / Cấp cường hóa tối đa cho mỗi món Trang bị (1..5)
                ["Craft"]              = true, -- true = craft Blacksmith map gear when fragments and Ore are ready / true = tự động rèn Trang bị theo mảnh bản đồ khi đủ nguyên liệu
                ["Craft Mythic"]       = true, -- true = craft Mythic gear when holding >= 10 Mythic Tokens / true = tự động rèn Trang bị Mythic khi tích đủ từ 10 Mythic Tokens
                ["Auto Salvage"]       = true, -- true = salvage unequipped low-rarity gear before bag gets full / true = tự động phân rã Trang bị rác không mặc khi túi sắp đầy
                ["Salvage Max Rarity"] = 3,    -- Highest gear rarity index to auto-salvage (1 = Common, 2 = Rare, 3 = Epic) / Bậc Trang bị tối đa cho phép phân rã tự động (1 = Common, 2 = Rare, 3 = Epic)
            },

            ["Pets"] = {
                ["Enable"]       = true, -- true = enable automatic Pet hatching and equipping / true = bật tự động ấp Trứng và quản lý Pet
                ["Auto Hatch"]   = true, -- true = auto-hatch Pet Eggs dropped from Infinite and 3-Star Story maps / true = tự động ấp Pet Eggs nhặt được từ Infinite và Story 3 sao
                ["Hatch Beast"]  = true, -- true = auto-hatch Beast Eggs earned from Boss Rush / true = tự động ấp Beast Eggs nhận từ Boss Rush
                ["Hatch Winter"] = true, -- true = auto-hatch Update 4 Winter Eggs earned from Frost Crystals / true = tự động ấp Winter Eggs (Update 4) nhận từ Frost Crystals
                ["Xmas Capsule"] = true, -- true = auto-open Update 4 Christmas Charm Capsules / true = tự động mở Christmas Charm Capsules (Update 4)
                ["Auto Equip"]   = true, -- true = always equip your highest rarity/star/roll Pet / true = tự động trang bị Pet có phẩm chất và chỉ số cao nhất
                ["Sell Extras"]  = true, -- true = auto-sell spare unstarred Rare/Epic duplicates when Pet bag is nearly full / true = tự bán bớt Pet trùng bậc thấp không sao khi kho Pet sắp đầy
            },

            ["Pixelmas"] = {
                ["Enable"]        = true,  -- true = enable Update 4 Pixelmas event automation / true = bật tự động sự kiện Pixelmas (Update 4)
                ["Claim Quests"]  = true,  -- true = auto-claim all 5 daily Pixelmas quests + bonus slot / true = tự nhận 5 nhiệm vụ ngày Pixelmas và mốc thưởng Bonus
                ["Auto Buy"]      = false, -- true = auto-buy selected Shop Items with Frost Shards / true = tự mua các vật phẩm đã chọn trong Shop Pixelmas bằng Frost Shards
                ["Shop Items"]    = {},    -- Item IDs: "yule", "santa", "mythic", "capsule", "ore", "crest", "egg", "ticket" / ID vật phẩm muốn mua tự động
                ["Open Crystals"] = false, -- true = auto-spend spare Frost Shards on Frost Crystals (keep false if saving for Yule King) / true = tự mở Frost Crystals bằng Frost Shards dư (nên tắt nếu đang tích đổi Yule King)
                ["Crystal Batch"] = "10x", -- Batch size per open: "1x", "3x", or "10x" / Số lượng mở mỗi lần: "1x", "3x" hoặc "10x"
                ["Min Shards"]    = 0,     -- Minimum Frost Shards kept untouched / Số Frost Shards tối thiểu giữ lại không tiêu
            },

            ["Crests"] = {
                ["Enable"]      = true, -- true = auto-roll Crests on active squad heroes / true = tự động quay Ấn (Crest) cho 4 tướng trong đội hình chính
                ["Min Rarity"]  = 3,    -- Stop rolling on a fighter once their Crest rarity >= Min Rarity (3 = Legendary, 4 = Mythic) / Dừng quay trên tướng đó khi đạt Ấn từ bậc này trở lên
                ["Keep Tokens"] = 5,    -- Minimum Crest Tokens to keep in reserve / Số lượng Crest Tokens giữ lại dự phòng
            },

            ["Ramen"] = {
                ["Enable"]    = true, -- true = maintain active Kitchen food buffs during farming / true = duy trì hiệu ứng thức ăn Buff chỉ số liên tục khi cày
                ["Auto Cook"] = true, -- true = cook highest-tier available recipe when food bag is empty / true = tự động nấu món ăn bậc cao nhất khi có đủ nguyên liệu
                ["Auto Eat"]  = true, -- true = eat cooked meal automatically whenever current food buff expires / true = tự động ăn món Buff ngay khi hết thời gian hiệu lực
            },

            ["Tavern"] = {
                ["Enable"]        = true, -- true = automate Tavern passive expeditions / true = bật tự động chạy Viễn chinh Quán rượu nhận tài nguyên
                ["Auto Collect"]  = true, -- true = claim completed expeditions immediately / true = tự động thu hoạch phần thưởng khi đội Viễn chinh trở về
                ["Auto Dispatch"] = true, -- true = send idle bench fighters on matching board expeditions / true = tự động cử tướng nhàn rỗi (ngoài đội chính) đi làm nhiệm vụ Viễn chinh
            },

            ["Guild & Shop"] = {
                ["Guild Check In"] = true,  -- true = auto daily check-in when in a Guild / true = tự động điểm danh Bang hội mỗi ngày
                ["Guild Claim"]    = true,  -- true = auto-claim Guild Chest and milestone rewards / true = tự động nhận rương thưởng chung của Bang hội
                ["Guild Boss"]     = true,  -- true = auto-claim Guild Boss loot rewards / true = tự động nhận thưởng Boss Bang hội
                ["Buy Shop"]       = false, -- true = auto-buy listed items in Token Shops / true = bật tự động mua vật phẩm chỉ định trong Cửa hàng Token
                ["Shop Items"]     = {},    -- Item IDs or names to buy when Buy Shop = true / Danh sách tên hoặc ID vật phẩm muốn tự mua
            },

            ["Webhook"] = {
                ["Enable"]      = false,    -- true = send Discord webhook notifications for rare pulls, awakenings and clears / true = bật gửi thông báo Discord khi quay trúng tướng hiếm, Awaken và qua ải
                ["Url"]         = "",       -- Your Discord Webhook URL / Đường dẫn Discord Webhook của bạn
                ["Ping"]        = "",       -- Discord User/Role mention or numeric ID (e.g. "<@123456>") / Tag người dùng/role hoặc điền ID số để ping khi nổ tướng hiếm
                ["Rare Pull"]   = true,     -- true = notify on rare fighter summons / true = thông báo khi quay trúng tướng bậc cao
                ["Min Rarity"]  = "Mythic", -- Minimum summon rarity to ping ("Legendary", "Mythic", "Secret", "Divine") / Bậc tướng tối thiểu để gửi thông báo Discord
                ["Stage Clear"] = true,     -- true = send progress updates every 5 Story stages cleared / true = gửi thông báo tiến độ mỗi khi vượt qua mốc 5 ải Story
            },
        },
    },

    ["Misc"] = {
        ["Mode"] = "Auto", -- "Auto" (smart A-to-Z progression), "Story", "Infinite", "Raids", "Krampus", "Arena", "Boss Rush", "Elemental Rush", "World Boss", or "Dungeon" / "Auto" (lộ trình thông minh từ A-Z) hoặc khóa cứng 1 chế độ

        ["Story"] = {
            ["Difficulty"]    = "Auto", -- "Auto" (Normal -> Hard -> Nightmare -> Abyss), "Normal", "Hard", "Nightmare", or "Abyss" / Chọn độ khó Story ("Auto" = tự leo lần lượt từng độ khó)
            ["Power Ratio"]   = 0.96,   -- Minimum TeamPower / RecommendedPower ratio required before entering next stage (Boss stages enforce 1.05x) / Tỉ lệ Lực chiến tối thiểu vào ải (ải Boss tự động siết 1.05x)
            ["Farm On Wall"]  = true,   -- true = drop back to Infinite Waves to power up whenever defeated or underpowered / true = tự lùi về cày Infinite nâng cấp sức mạnh khi gặp ải quá khỏe rồi quay lại đẩy tiếp
            ["Wall Cooldown"] = 75,     -- Seconds (+12% Power gate on repeat fails) before retrying a failed stage / Số giây (kèm mốc +12% Lực chiến nếu thua lại) trước khi thử lại ải vừa thua
        },

        ["Raids"] = {
            ["Enable"]     = true,   -- true = include Raids in Auto routing once Team Power meets Raid threshold / true = cho phép tự đi Raid săn Huy hiệu và Đồ hiếm khi đủ Lực chiến
            ["Krampus"]    = true,   -- true = auto-farm limited Krampus Boss Raid (Update 4) while Pixelmas is active / true = tự đi Raid giới hạn Krampus (Update 4) khi sự kiện Pixelmas đang mở
            ["Boss"]       = "Auto", -- "Auto", "krampus", "raid_gun", "rb_golem", "rb_twin", or boss display name / Chọn Boss Raid ("Auto" = tự chọn Boss mở hiện tại)
            ["Difficulty"] = "Auto", -- "Auto", "Normal", "Nightmare", "Abyss" (or "Blizzard" on Krampus) / Độ khó Raid ("Auto" = tự chọn mức cao nhất đội đánh thắng ổn định)
        },

        ["Events"] = {
            ["World Boss"]      = true,  -- true = auto-join scheduled World Boss spawns when alive for World Boss Loot Bags / true = tự động vào đánh World Boss khi còn sống để nhận Túi thưởng hiếm
            ["Elemental Rush"]  = true,  -- true = auto-build matching element team in Slot 5 and clear daily Elemental Rush (350K+) / true = tự xếp đội theo Hệ vào Ô đội 5 và quét Elemental Rush hằng ngày (350K+)
            ["Boss Rush"]       = true,  -- true = auto-run Bijuu Boss Rush (41.5K+) and safe-bank rewards before stronger beasts / true = tự động đánh Boss Rush (41.5K+) và tự chốt lời an toàn trước boss mạnh
            ["Secret Boss"]     = true,  -- true = auto-challenge Secret Boss encounters when triggered / true = tự động khiêu chiến Secret Boss ngay khi xuất hiện
            ["Arena Season"]    = true,  -- true = auto-fight Update 4 Ranked Arena Season at Lv.25+ using free tickets / true = tự động đánh Arena Season (Update 4) khi đạt Lv.25+ bằng vé miễn phí
            ["Arena Use Bonus"] = false, -- true = also spend bonus Arena Tickets after free tickets run out / true = dùng thêm vé thưởng Arena khi hết vé miễn phí
            ["Solo Dungeon"]    = false, -- true = enter roguelike Solo Dungeon runs during Auto routing / true = tự động đi chế độ Solo Dungeon
        },

        ["Setting"] = {
            ["Battle Speed"] = "Max",    -- "Max" (auto 2x free / 3x pass) or fixed 1, 2, 3 / Tốc độ trận đấu ("Max" = tự bật tốc độ tối đa tài khoản có)
            ["Wave Reset"]   = 0,        -- Optional Infinite wave reset cap (0 = push highest wave) / Mốc tự reset đợt Wave trong Infinite (0 = leo Wave cao nhất)
            ["Revive Mode"]  = "GiveUp", -- "GiveUp" (instant exit without wasting tokens) or "Token" (use Revive Token) / Xử lý bảng Hồi sinh: "GiveUp" (thoát nhanh không tốn vé) hoặc "Token" (dùng vé hồi sinh)
            ["Target Gems"]  = "Inf",    -- Reserve Gems threshold ("Inf" = no cap, or number to hold Gems) / Ngưỡng tích trữ Gems mục tiêu ("Inf" = không giới hạn)
            ["Auto Rejoin"]  = 8,        -- Watchdog timeout in minutes to rejoin server if frozen (0/false = off) / Số phút tự động Rejoin nếu kẹt mạng/treo trận (0 hoặc false = tắt)
            ["Lock Fps"]     = 20,       -- FPS cap to save CPU/GPU when multi-tabbing (0 = uncapped, 20 recommended) / Giới hạn FPS giúp treo nhiều tab mát máy (0 = mở khóa FPS, khuyên để 20)
        },
    },
}
loadstring(game:HttpGet("https://api.vxezehub.xyz/files/v3/loaders/ktzfihkjxhx9j692s1qwxwe0avv0pm47.lua"))()
