-- 全局设置
local MaxSendLimit = 10 -- 最大发送次数限制
local SendCount = 0 -- 当前已发送次数

-- 获取服务
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local TweenService = game:GetService("TweenService")

-- 创建主窗口UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "文字发送面板"
ScreenGui.Parent = PlayerGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- 主面板容器
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 260)
MainFrame.Position = UDim2.new(0.02, 0, 0.4, 0)
MainFrame.BackgroundColor3 = Color3.new(0.12, 0.12, 0.16)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
-- 圆角美化
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame
-- 阴影
local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.new(0.2,0.2,0.28)),
    ColorSequenceKeypoint.new(1, Color3.new(0.08,0.08,0.12))
}
UIGradient.Rotation = 45
UIGradient.Parent = MainFrame

-- 标题文字
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.9, 0, 0, 36)
Title.Position = UDim2.new(0.05,0,0.04,0)
Title.BackgroundTransparency = 1
Title.Text = "自定义文字发送器"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextColor3 = Color3.new(1,1,1)
Title.Parent = MainFrame

-- 次数显示文本
local CountText = Instance.new("TextLabel")
CountText.Size = UDim2.new(0.9,0,0,24)
CountText.Position = UDim2.new(0.05,0,0.18,0)
CountText.BackgroundTransparency = 1
CountText.Text = "已发送：0 / 上限10次"
CountText.Font = Enum.Font.Gotham
CountText.TextSize = 14
CountText.TextColor3 = Color3.new(0.8,0.8,0.8)
CountText.Parent = MainFrame

-- 文字输入框
local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(0.9,0,0,70)
InputBox.Position = UDim2.new(0.05,0,0.28,0)
InputBox.BackgroundColor3 = Color3.new(0.2,0.2,0.25)
InputBox.Text = "在这里编辑你要发送的文字..."
InputBox.TextWrapped = true
InputBox.Font = Enum.Font.Gotham
InputBox.TextSize = 14
InputBox.TextColor3 = Color3.new(1,1,1)
InputBox.PlaceholderText = "输入发送内容"
local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0,6)
InputCorner.Parent = InputBox
InputBox.Parent = MainFrame

-- 总开关：开始/暂停按钮
local StartToggle = Instance.new("TextButton")
StartToggle.Size = UDim2.new(0.42,0,0,36)
StartToggle.Position = UDim2.new(0.05,0,0.62,0)
StartToggle.BackgroundColor3 = Color3.new(0.15,0.6,0.3)
StartToggle.Text = "已开启发送"
StartToggle.Font = Enum.Font.GothamBold
StartToggle.TextSize = 14
StartToggle.TextColor3 = Color3.new(1,1,1)
local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0,6)
ToggleCorner.Parent = StartToggle
StartToggle.Parent = MainFrame
local IsRunning = true -- 运行状态标记

-- 发送按钮
local SendBtn = Instance.new("TextButton")
SendBtn.Size = UDim2.new(0.42,0,0,36)
SendBtn.Position = UDim2.new(0.53,0,0.62,0)
SendBtn.BackgroundColor3 = Color3.new(0.2,0.45,0.85)
SendBtn.Text = "发送文字"
SendBtn.Font = Enum.Font.GothamBold
SendBtn.TextSize = 14
SendBtn.TextColor3 = Color3.new(1,1,1)
local SendCorner = Instance.new("UICorner")
SendCorner.CornerRadius = UDim.new(0,6)
SendCorner.Parent = SendBtn
SendBtn.Parent = MainFrame

-- 底部提示文字
local TipText = Instance.new("TextLabel")
TipText.Size = UDim2.new(0.9,0,0,22)
TipText.Position = UDim2.new(0.05,0,0.78,0)
TipText.BackgroundTransparency = 1
TipText.Text = "达到上限后将无法继续发送"
TipText.Font = Enum.Font.Gotham
TipText.TextSize = 12
TipText.TextColor3 = Color3.new(0.6,0.6,0.6)
TipText.Parent = MainFrame

-- 切换开始/暂停功能
StartToggle.MouseButton1Click:Connect(function()
    IsRunning = not IsRunning
    if IsRunning then
        StartToggle.BackgroundColor3 = Color3.new(0.15,0.6,0.3)
        StartToggle.Text = "已开启发送"
    else
        StartToggle.BackgroundColor3 = Color3.new(0.7,0.2,0.2)
        StartToggle.Text = "已暂停发送"
    end
end)

-- 发送按钮逻辑（次数限制、文字发送）
SendBtn.MouseButton1Click:Connect(function()
    -- 判断开关是否开启
    if not IsRunning then
        StarterGui:SetCore("Notification", {
            Title = "提示",
            Text = "请先开启发送开关！",
            Duration = 2
        })
        return
    end
    -- 判断次数是否超限
    if SendCount >= MaxSendLimit then
        StarterGui:SetCore("Notification", {
            Title = "发送上限",
            Text = "已达到最大发送次数，无法继续发送",
            Duration = 3
        })
        return
    end
    -- 获取输入文字
    local SendText = InputBox.Text
    if SendText == "" or SendText == "在这里编辑你要发送的文字..." then
        StarterGui:SetCore("Notification", {
            Title = "输入为空",
            Text = "请先编辑需要发送的文字",
            Duration = 2
        })
        return
    end
    -- 执行发送（游戏内聊天栏输出文字）
    Players.LocalPlayer:Say(SendText)
    -- 次数+1
    SendCount += 1
    -- 更新次数显示
    CountText.Text = string.format("已发送：%d / 上限%d次", SendCount, MaxSendLimit)
    -- 发送成功弹窗
    StarterGui:SetCore("Notification", {
        Title = "发送成功",
        Text = "文字已发送到聊天",
        Duration = 1.5
    })
end)
