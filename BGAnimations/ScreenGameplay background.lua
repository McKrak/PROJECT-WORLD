local videoChangeCount
local lateStart = false

function GetVideoChanges()
    local song = GAMESTATE:GetCurrentSong()
    if not song then return false end

    if song and song.HasMusicVideo and song:HasMusicVideo() then
        return true
    end

    local songDir = song:GetSongDir()
    local files = FILEMAN:GetDirListing(songDir .. "/")

    for _, file in ipairs(files) do
        if IsVideoFile(file) then
            return true
        end
    end

    local bg = song:GetBGChanges()
    videoChangeCount = #bg


    if #bg > 0 and bg[1].start_beat > 10 then
        lateStart = true
    end


    if bg and #bg > 0 then return true end

    return false
end

local cond;
if not (ThemePrefs.Get("VideoSize") == "Off" or ThemePrefs.Get("VideoSize") == "Small" or ThemePrefs.Get("VideoSize") == "Medium") then
    cond = not GetVideoChanges()
end

local song = GAMESTATE:GetCurrentSong()

-- load background image so it doesn't hang on black screen for MAX-EXTREME stuff
if lateStart == true then
    return Def.ActorFrame {
        Def.Sprite {
            Texture = GAMESTATE:GetCurrentSong():GetBackgroundPath(),
            InitCommand = function(s) s:scale_or_crop_background() end,
        },

        LoadActor(THEME:GetPathB("ScreenWithMenuElements", "background")) .. {
            Condition = cond
        },
    };
else
    return Def.ActorFrame {

        LoadActor(THEME:GetPathB("ScreenWithMenuElements", "background")) .. {
            Condition = cond
        },
    };
end
