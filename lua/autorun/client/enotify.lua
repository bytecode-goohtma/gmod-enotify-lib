if not CLIENT then return end

ENotify = ENotify or {}
ENotify.Active = ENotify.Active or {}
ENotify.Config = {
    MaxVisible     = 5,      
    Spacing        = 8,      
    Padding        = 10,     
    DefaultDuration = 5,   
    DefaultIcon    = "icon16/accept.png",
    Width          = 300,    
    Height         = 40,     
    PosX           = 20,     
    PosY           = 20,     

    ProgressHeight = 3,     
    FadeTime       = 0.5,   
}

local function BoostColor(col)
    local function f(c)
        return math.min(255, math.floor(c * 1.8 + 60))
    end
    return Color(f(col.r), f(col.g), f(col.b), col.a)
end

local PANEL = {}

function PANEL:Init()
    self.FadeAlpha = 1
    self.Duration  = ENotify.Config.DefaultDuration
    self.StartTime = CurTime()

    self:SetSize(ENotify.Config.Width, ENotify.Config.Height)
    self:SetNotificationColor(Color(30, 30, 30, 230))

    self.Icon = vgui.Create("DImage", self)
    self.Icon:SetSize(24, 24)
    self.Icon:SetPos(ENotify.Config.Padding, (self:GetTall() - 24) / 2)

    self.Label = vgui.Create("DLabel", self)
    self.Label:SetFont("DermaDefault")
    self.Label:SetTextColor(Color(255, 255, 255))
    self.Label:SetPos(ENotify.Config.Padding + 32, ENotify.Config.Padding)
    self.Label:SetSize(self:GetWide() - ENotify.Config.Padding * 2 - 32, self:GetTall() - ENotify.Config.Padding * 2)
    self.Label:SetWrap(true)
    self.Label:SetAutoStretchVertical(true)

    self.ProgressBar = vgui.Create("DPanel", self)
    self.ProgressBar:SetPos(0, self:GetTall() - ENotify.Config.ProgressHeight)
    self.ProgressBar:SetSize(self:GetWide(), ENotify.Config.ProgressHeight)
    self.ProgressBar:SetMouseInputEnabled(false)
    self.ProgressBar:SetKeyboardInputEnabled(false)
    self.ProgressBar.Paint = function(_, w, h)
        local remain = self:GetProgress()
        if remain <= 0 then return end
        local col = self.ProgressColor or Color(255, 255, 255)
        surface.SetDrawColor(col.r, col.g, col.b, col.a * self.FadeAlpha)
        surface.DrawRect(0, 0, math.floor(w * remain), h)
    end
end

function PANEL:SetNotificationColor(col)
    self.BaseColor     = Color(col.r, col.g, col.b, col.a)
    self.ProgressColor = BoostColor(col)
    self:SetBackgroundColor(col)
end

function PANEL:SetIcon(icon)
    if not icon then icon = ENotify.Config.DefaultIcon end
    self.Icon:SetImage(icon)
    self.Icon:SetImageColor(Color(255, 255, 255, 255 * self.FadeAlpha))
end

function PANEL:SetText(text)
    self.Label:SetText(text)
end

function PANEL:SetDuration(duration)
    self.Duration  = duration or ENotify.Config.DefaultDuration
    self.StartTime = CurTime()
    if self.FadeAlpha < 1 then
        self:UpdateFade(1)
    end
end

function PANEL:GetProgress()
    if not self.Duration or self.Duration <= 0 then return 0 end
    local elapsed = CurTime() - self.StartTime
    return math.Clamp(1 - elapsed / self.Duration, 0, 1)
end

function PANEL:UpdateFade(alpha)
    self.FadeAlpha = alpha
    self:SetBackgroundColor(Color(
        self.BaseColor.r,
        self.BaseColor.g,
        self.BaseColor.b,
        self.BaseColor.a * alpha
    ))
    self.Label:SetTextColor(Color(255, 255, 255, 255 * alpha))
    if IsValid(self.Icon) then
        self.Icon:SetImageColor(Color(255, 255, 255, 255 * alpha))
    end
end

function PANEL:Think()
    if self._removing then return end

    local elapsed   = CurTime() - self.StartTime
    local remaining = self.Duration - elapsed

    if remaining <= 0 then
        self._removing = true
        ENotify.Remove(self)
        return
    end

    local fadeTime = math.min(ENotify.Config.FadeTime, self.Duration * 0.5)
    local alpha = (remaining < fadeTime) and (remaining / fadeTime) or 1

    if math.abs(alpha - self.FadeAlpha) > 0.005 then
        self:UpdateFade(alpha)
    end
end

vgui.Register("ENotifyPanel", PANEL, "DPanel")

-- @param text string text
-- @param icon string (optional) icon path
-- @param duration number duration
-- @param color Color bg color
function ENotify.Add(text, icon, duration, color)
    if #ENotify.Active >= ENotify.Config.MaxVisible then
        local oldest = ENotify.Active[1]
        if IsValid(oldest) then
            ENotify.Remove(oldest)
        else
            table.remove(ENotify.Active, 1)
        end
        ErrorNoHaltWithStack( "We're out of MaxVisible notifications! (some addon is spamming with notifications?)\n" )
    end

    local panel = vgui.Create("ENotifyPanel")
    panel:SetText(text)
    panel:SetIcon(icon)
    if color then panel:SetNotificationColor(color) end

    table.insert(ENotify.Active, panel)
    ENotify.UpdatePositions()

    panel:SetDuration(duration)

    return panel
end

function ENotify.Remove(panel)
    for i, p in ipairs(ENotify.Active) do
        if p == panel then
            table.remove(ENotify.Active, i)
            break
        end
    end
    if IsValid(panel) then panel:Remove() end
    ENotify.UpdatePositions()
end

function ENotify.UpdatePositions()
    local y = ENotify.Config.PosY
    for _, panel in ipairs(ENotify.Active) do
        if IsValid(panel) then
            panel:SetPos(ENotify.Config.PosX, y)
            y = y + panel:GetTall() + ENotify.Config.Spacing
        end
    end
end

function ENotify.Clear()
    for _, panel in ipairs(ENotify.Active) do
        if IsValid(panel) then panel:Remove() end
    end
    ENotify.Active = {}
end

function ENotify.Notify(text, icon, duration, color)
    return ENotify.Add(text, icon, duration, color)
end
