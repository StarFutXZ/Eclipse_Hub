-- OBSIDIAN CHROME v2.0 — standalone UI component library
-- Extracted reusable UI primitives only; game automation/tab builders excluded.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local lp = Players.LocalPlayer

local Theme = {
  WindowBg = Color3.fromRGB(13, 14, 18), SidebarBg = Color3.fromRGB(11, 12, 16),
  PanelBg = Color3.fromRGB(19, 21, 27), ControlBg = Color3.fromRGB(26, 28, 36),
  ControlHover = Color3.fromRGB(36, 40, 50), DropdownBg = Color3.fromRGB(18, 20, 25),
  Border = Color3.fromRGB(42, 46, 58), ControlBorder = Color3.fromRGB(60, 66, 82),
  Divider = Color3.fromRGB(31, 34, 44), ChromeBright = Color3.fromRGB(250, 251, 255),
  ChromeMid = Color3.fromRGB(192, 198, 212), ChromeDark = Color3.fromRGB(92, 98, 114),
  Accent = Color3.fromRGB(240, 244, 255), AccentGlow = Color3.fromRGB(224, 232, 250),
  ActiveNav = Color3.fromRGB(30, 33, 43), SwitchOff = Color3.fromRGB(38, 41, 51),
  SwitchOn = Color3.fromRGB(240, 244, 255), ThumbOff = Color3.fromRGB(148, 154, 170),
  ThumbOn = Color3.fromRGB(14, 15, 20), TextMain = Color3.fromRGB(246, 248, 253),
  TextMuted = Color3.fromRGB(178, 184, 200), TextHeader = Color3.fromRGB(242, 244, 252),
  Danger = Color3.fromRGB(228, 76, 88),
}

local S = { alive = true, conns = {}, VUI = { Theme = Theme } }
function S.trackConn(c) if c then table.insert(S.conns, c) end return c end
function S.save() end -- Persistence is intentionally left to the host script.
local Exec = {}
function Exec.getUiParent()
  local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
  return pg or game:GetService("CoreGui")
end

local MenuUi = {}
local UiKit = {}
;(function()
	local Theme = S.VUI.Theme
	local menuGui = nil

	local function getUiRoot()
		return Exec.getUiParent()
	end

	local function getViewport()
		local cam = workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1280, 720)
	end

	local function round(inst, radius)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = inst
		return c
	end

	local function border(inst, col, thick, trans)
		local s = Instance.new("UIStroke")
		s.Color = col or Theme.Border
		s.Thickness = thick or 1
		s.Transparency = trans or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = inst
		return s
	end

	local function applyChromeGradient(target, rot)
		local g = Instance.new("UIGradient")
		g.Rotation = rot or 35
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Theme.ChromeDark),
			ColorSequenceKeypoint.new(0.28, Theme.ChromeBright),
			ColorSequenceKeypoint.new(0.50, Theme.ChromeMid),
			ColorSequenceKeypoint.new(0.75, Theme.ChromeBright),
			ColorSequenceKeypoint.new(1.00, Theme.ChromeDark),
		})
		g.Parent = target
		return g
	end

	local function hLine(parent, yScale, yOff, col)
		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.new(0, 0, yScale, yOff)
		line.BackgroundColor3 = col or Theme.Divider
		line.BorderSizePixel = 0
		line.Parent = parent
		return line
	end

	local SHOP_LOGO_B64 = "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"

	local function resolveSssLogoAsset()
		if typeof(getcustomasset) ~= "function" then return nil end
		local function tryLoad(fname)
			local ok, exists = pcall(function() return typeof(isfile) == "function" and isfile(fname) end)
			if ok and exists then
				local okA, asset = pcall(getcustomasset, fname)
				if okA and type(asset) == "string" and asset ~= "" then return asset end
			end
			return nil
		end
		local asset = tryLoad("Kigak_Logo.jpg") or tryLoad("Kigak_Logo.png")
		if asset then return asset end
		if typeof(writefile) == "function" and #SHOP_LOGO_B64 > 100 then
			pcall(writefile, "Kigak_Logo.jpg", Exec.b64Decode(SHOP_LOGO_B64))
			asset = tryLoad("Kigak_Logo.jpg")
			if asset then return asset end
		end
		return tryLoad("KIGAK_V11_Logo.png")
	end

	local function buildBrandEmblem(parent, size, cornerRadius, logoAsset)
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(size, size)
		box.BackgroundColor3 = Color3.fromRGB(4, 5, 8)
		box.BorderSizePixel = 0
		box.ClipsDescendants = true
		box.Parent = parent
		round(box, cornerRadius or 10)
		local rim = border(box, Color3.new(1, 1, 1), 1.4, 0.15)
		applyChromeGradient(rim, 45)
		if logoAsset then
			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(1, -2, 1, -2)
			img.Position = UDim2.fromOffset(1, 1)
			img.BackgroundTransparency = 1
			img.Image = logoAsset
			img.ScaleType = Enum.ScaleType.Fit
			img.Parent = box
			round(img, math.max(4, (cornerRadius or 10) - 2))
		else
			local glyph = Instance.new("TextLabel")
			glyph.Size = UDim2.fromScale(1, 1)
			glyph.BackgroundTransparency = 1
			glyph.Text = "S"
			glyph.TextColor3 = Theme.ChromeBright
			glyph.Font = Enum.Font.GothamBlack
			glyph.TextSize = math.floor(size * 0.58)
			glyph.Parent = box
			applyChromeGradient(glyph, 90)
		end
		return box
	end

	local dragStates = {}
	local function stopDragSmooth(targetFrame)
		local st = dragStates[targetFrame]
		if st then
			st.dragging = false
			st.active = false
			st.goalX = nil
			st.goalY = nil
			if st.posTween then
				pcall(function() st.posTween:Cancel() end)
				st.posTween = nil
			end
		end
	end

	local function registerMoveTween(targetFrame, tw)
		local st = dragStates[targetFrame]
		if not st then
			st = { dragging = false, goalX = nil, goalY = nil, active = false, posTween = nil }
			dragStates[targetFrame] = st
		elseif st.posTween then
			pcall(function() st.posTween:Cancel() end)
		end
		st.posTween = tw
	end

	local function clampPositionToViewport(frame)
		if not frame or not frame.Parent then return end
		stopDragSmooth(frame)
		local vp = getViewport()
		local sz = frame.AbsoluteSize
		local maxX = math.max(0, vp.X - sz.X)
		local maxY = math.max(0, vp.Y - sz.Y)
		local cur = frame.Position
		frame.Position = UDim2.fromOffset(math.clamp(cur.X.Offset, 0, maxX), math.clamp(cur.Y.Offset, 0, maxY))
	end

	local function bindTap(btn, fn)
		if not btn then return end
		btn.Active = true
		local lastTap = 0
		local touchStartIn, touchStartPos, touchStartAt = nil, Vector3.zero, 0
		local function handleTap()
			local now = os.clock()
			if now - lastTap < 0.16 then return end
			lastTap = now
			fn(btn)
		end
		S.trackConn(btn.Activated:Connect(handleTap))
		S.trackConn(btn.MouseButton1Click:Connect(handleTap))
		-- Direct Touch tap fallback in case ScrollingFrame or mobile executor drops Activated
		S.trackConn(btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				touchStartIn = input
				touchStartPos = input.Position
				touchStartAt = os.clock()
			end
		end))
		S.trackConn(btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch and touchStartIn == input then
				touchStartIn = nil
				if (input.Position - touchStartPos).Magnitude <= 16 and (os.clock() - touchStartAt) <= 0.55 then
					handleTap()
				end
			end
		end))
	end

	local function pointInGui(obj, x, y)
		if not obj or not obj.Parent or not obj.Visible then return false end
		local p, sz = obj.AbsolutePosition, obj.AbsoluteSize
		return x >= p.X and x <= p.X + sz.X and y >= p.Y and y <= p.Y + sz.Y
	end

	local function makeDraggableClamped(dragHandle, targetFrame, blockChilds)
		local st = dragStates[targetFrame]
		if not st then
			st = { dragging = false, goalX = nil, goalY = nil, active = false, posTween = nil }
			dragStates[targetFrame] = st
			S.trackConn(RunService.RenderStepped:Connect(function(dt)
				if not S.alive or not st.active or not targetFrame.Parent or not targetFrame.Visible then return end
				if st.goalX == nil then return end
				local cur = targetFrame.Position
				local cx, cy = cur.X.Offset, cur.Y.Offset
				local dx, dy = st.goalX - cx, st.goalY - cy
				if math.abs(dx) < 0.35 and math.abs(dy) < 0.35 then
					targetFrame.Position = UDim2.fromOffset(math.floor(st.goalX + 0.5), math.floor(st.goalY + 0.5))
					st.active = false
				else
					local alpha = 1 - math.exp(-math.min(dt, 0.05) * 30)
					targetFrame.Position = UDim2.fromOffset(cx + dx * alpha, cy + dy * alpha)
				end
			end))
		end
		local dragging, moved, activeInput, dragStart, startX, startY, userMoved = false, false, nil, Vector3.zero, 0, 0, false
		S.trackConn(dragHandle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if blockChilds then
					for _, ch in ipairs(blockChilds) do
						if pointInGui(ch, input.Position.X, input.Position.Y) then return end
					end
				end
				if st.posTween then
					pcall(function() st.posTween:Cancel() end)
					st.posTween = nil
				end
				dragging, moved, activeInput, dragStart = true, false, input, input.Position
				startX = st.goalX or targetFrame.Position.X.Offset
				startY = st.goalY or targetFrame.Position.Y.Offset
				st.dragging = true
			end
		end))
		S.trackConn(UserInputService.InputChanged:Connect(function(input)
			if not dragging then return end
			if input == activeInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - dragStart
				local thresh = (activeInput and activeInput.UserInputType == Enum.UserInputType.Touch) and 14 or 6
				if not moved and delta.Magnitude <= thresh then return end
				moved = true
				userMoved = true
				local vp = getViewport()
				local maxX = math.max(0, vp.X - targetFrame.AbsoluteSize.X)
				local maxY = math.max(0, vp.Y - targetFrame.AbsoluteSize.Y)
				st.goalX = math.clamp(startX + delta.X, 0, maxX)
				st.goalY = math.clamp(startY + delta.Y, 0, maxY)
				st.active = true
			end
		end))
		S.trackConn(UserInputService.InputEnded:Connect(function(input)
			if dragging and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragging, activeInput = false, nil
				st.dragging = false
			end
		end))
		return function() return moved end, function() return userMoved end
	end

	local function attachRowHover(row)
		row.BackgroundColor3 = Theme.ControlBg
		row.BackgroundTransparency = 1
		S.trackConn(row.MouseEnter:Connect(function()
			TweenService:Create(row, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.65 }):Play()
		end))
		S.trackConn(row.MouseLeave:Connect(function()
			TweenService:Create(row, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
		end))
	end

	local function attachBtnHover(btn, baseCol, hoverCol)
		baseCol = baseCol or Theme.ControlBg
		hoverCol = hoverCol or Theme.ControlHover
		local isTouch = UserInputService.TouchEnabled
		local sc = nil
		if not isTouch then
			sc = btn:FindFirstChildOfClass("UIScale")
			if not sc then sc = Instance.new("UIScale"); sc.Scale = 1; sc.Parent = btn end
		end
		S.trackConn(btn.MouseEnter:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = hoverCol }):Play()
		end))
		S.trackConn(btn.MouseLeave:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = baseCol }):Play()
			if sc then TweenService:Create(sc, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
		end))
		if sc then
			S.trackConn(btn.MouseButton1Down:Connect(function()
				TweenService:Create(sc, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.96 }):Play()
			end))
			S.trackConn(btn.MouseButton1Up:Connect(function()
				TweenService:Create(sc, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			end))
		end
	end

	local function nextOrd(panel)
		panel.nextOrder = panel.nextOrder + 1
		return panel.nextOrder
	end

	function UiKit.CreatePanel(parent, xScale, xOff, wScale, wOff)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(wScale, wOff, 1, 0)
		card.Position = UDim2.new(xScale, xOff, 0, 0)
		card.BackgroundColor3 = Theme.PanelBg
		card.BorderSizePixel = 0
		card.ClipsDescendants = true
		card.Parent = parent
		round(card, 11)
		border(card, Theme.Border, 1)
		local cGrad = Instance.new("UIGradient")
		cGrad.Rotation = 90
		cGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 224, 234)),
		})
		cGrad.Parent = card

		local sf = Instance.new("ScrollingFrame")
		sf.Size = UDim2.fromScale(1, 1)
		sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0
		sf.ScrollBarThickness = 4
		sf.ScrollBarImageColor3 = Theme.ChromeDark
		sf.ScrollBarImageTransparency = 0.25
		sf.ScrollingEnabled = true
		sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.Parent = card
		S.trackConn(sf.MouseEnter:Connect(function()
			TweenService:Create(sf, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { ScrollBarImageTransparency = 0 }):Play()
		end))
		S.trackConn(sf.MouseLeave:Connect(function()
			TweenService:Create(sf, TweenInfo.new(0.22, Enum.EasingStyle.Quad), { ScrollBarImageTransparency = 0.25 }):Play()
		end))

		local lay = Instance.new("UIListLayout")
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 0)
		lay.Parent = sf

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 14)
		pad.PaddingRight = UDim.new(0, 14)
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 14)
		pad.Parent = sf

		return { card = card, scroll = sf, nextOrder = 0, syncList = {}, closeDropdowns = {} }
	end

	function UiKit.AddHeader(panel, titleText)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundTransparency = 1
		row.Parent = panel.scroll

		local bar = Instance.new("Frame")
		bar.Size = UDim2.fromOffset(3, 14)
		bar.Position = UDim2.new(0, 0, 0.5, -7)
		bar.BackgroundColor3 = Theme.ChromeBright
		bar.BorderSizePixel = 0
		bar.Parent = row
		round(bar, 2)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -12, 1, -2)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = titleText
		lbl.TextColor3 = Theme.ChromeBright
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row

		hLine(row, 1, -1, Theme.Divider)
		return lbl
	end

	function UiKit.AddToggle(panel, labelText, getFn, setFn)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 40)
		row.BorderSizePixel = 0
		row.Parent = panel.scroll
		round(row, 6)
		attachRowHover(row)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -54, 1, -1)
		lbl.Position = UDim2.fromOffset(4, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.TextMain
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 14
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row

		local sw = Instance.new("TextButton")
		sw.Size = UDim2.fromOffset(44, 22)
		sw.Position = UDim2.new(1, -46, 0.5, -11)
		sw.Text = ""
		sw.AutoButtonColor = false
		sw.Parent = row
		round(sw, 11)
		local swStroke = border(sw, Theme.ControlBorder, 1)

		local thumb = Instance.new("Frame")
		thumb.Size = UDim2.fromOffset(16, 16)
		thumb.BorderSizePixel = 0
		thumb.Parent = sw
		round(thumb, 8)

		local cur = false
		local function paint(val, smooth)
			cur = val == true
			local bg = cur and Theme.SwitchOn or Theme.SwitchOff
			local thPos = cur and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
			local thCol = cur and Theme.ThumbOn or Theme.ThumbOff
			local stCol = cur and Theme.ChromeBright or Theme.ControlBorder
			if smooth then
				local ti = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				TweenService:Create(sw, ti, { BackgroundColor3 = bg }):Play()
				TweenService:Create(thumb, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = thPos, BackgroundColor3 = thCol }):Play()
				TweenService:Create(swStroke, ti, { Color = stCol }):Play()
			else
				sw.BackgroundColor3 = bg
				thumb.Position = thPos
				thumb.BackgroundColor3 = thCol
				swStroke.Color = stCol
			end
		end

		paint(getFn(), false)
		bindTap(sw, function()
			local nextVal = not cur
			local ok, ret = pcall(setFn, nextVal)
			if ok and ret ~= false then
				paint(nextVal, true)
			else
				paint(getFn(), true)
			end
			S.save()
		end)
		hLine(row, 1, -1, Theme.Divider)
		table.insert(panel.syncList, function()
			local realVal = getFn() == true
			if realVal ~= cur then paint(realVal, true) end
		end)
		return sw
	end

	function UiKit.AddSlider(panel, labelText, minVal, maxVal, stepVal, getFn, setFn, formatFn)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 52)
		row.BorderSizePixel = 0
		row.Parent = panel.scroll
		round(row, 6)
		attachRowHover(row)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -86, 0, 22)
		lbl.Position = UDim2.fromOffset(4, 5)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.TextMain
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.fromOffset(80, 22)
		valLbl.Position = UDim2.new(1, -82, 0, 5)
		valLbl.BackgroundTransparency = 1
		valLbl.TextColor3 = Theme.ChromeBright
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextSize = 12
		valLbl.Parent = row

		local hitArea = Instance.new("TextButton")
		hitArea.Size = UDim2.new(1, -8, 0, 24)
		hitArea.Position = UDim2.fromOffset(4, 24)
		hitArea.BackgroundTransparency = 1
		hitArea.Text = ""
		hitArea.AutoButtonColor = false
		hitArea.Active = true
		hitArea.Parent = row

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, 0, 0, 5)
		track.Position = UDim2.new(0, 0, 0.5, -2)
		track.BackgroundColor3 = Theme.SwitchOff
		track.BorderSizePixel = 0
		track.Parent = hitArea
		round(track, 3)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = Theme.ChromeBright
		fill.BorderSizePixel = 0
		fill.Parent = track
		round(fill, 3)
		applyChromeGradient(fill, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(13, 13)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.BackgroundColor3 = Theme.ChromeBright
		knob.BorderSizePixel = 0
		knob.Parent = track
		round(knob, 7)
		border(knob, Theme.WindowBg, 1.5)

		local lastShown = nil
		local function paint(v, smooth)
			local clamped = math.clamp(tonumber(v) or minVal, minVal, maxVal)
			local ratio = (maxVal > minVal) and ((clamped - minVal) / (maxVal - minVal)) or 0
			if smooth then
				local ti = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				TweenService:Create(fill, ti, { Size = UDim2.new(ratio, 0, 1, 0) }):Play()
				TweenService:Create(knob, ti, { Position = UDim2.new(ratio, 0, 0.5, 0) }):Play()
			else
				fill.Size = UDim2.new(ratio, 0, 1, 0)
				knob.Position = UDim2.new(ratio, 0, 0.5, 0)
			end
			valLbl.Text = formatFn and formatFn(clamped) or tostring(clamped)
			lastShown = clamped
		end

		local function applyFromX(screenX)
			local ax = track.AbsolutePosition.X
			local aw = math.max(1, track.AbsoluteSize.X)
			local ratio = math.clamp((screenX - ax) / aw, 0, 1)
			local raw = minVal + (maxVal - minVal) * ratio
			local snapped = minVal + math.floor(((raw - minVal) / stepVal) + 0.5) * stepVal
			snapped = math.clamp(snapped, minVal, maxVal)
			if stepVal < 1 then
				snapped = math.floor(snapped * 100 + 0.5) / 100
			else
				snapped = math.floor(snapped + 0.5)
			end
			if snapped ~= lastShown then
				pcall(setFn, snapped)
				paint(snapped, true)
			end
		end

		local sliding, slideInput = false, nil
		S.trackConn(hitArea.MouseEnter:Connect(function()
			TweenService:Create(knob, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(15, 15) }):Play()
		end))
		S.trackConn(hitArea.MouseLeave:Connect(function()
			if not sliding then
				TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(13, 13) }):Play()
			end
		end))
		S.trackConn(hitArea.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding, slideInput = true, input
				if panel.scroll then panel.scroll.ScrollingEnabled = false end
				TweenService:Create(knob, TweenInfo.new(0.10, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(16, 16) }):Play()
				applyFromX(input.Position.X)
			end
		end))
		S.trackConn(UserInputService.InputChanged:Connect(function(input)
			if sliding and (input == slideInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				applyFromX(input.Position.X)
			end
		end))
		S.trackConn(UserInputService.InputEnded:Connect(function(input)
			if sliding and (input == slideInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				sliding, slideInput = false, nil
				if panel.scroll then panel.scroll.ScrollingEnabled = true end
				TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(13, 13) }):Play()
				S.save()
			end
		end))

		paint(getFn(), false)
		hLine(row, 1, -1, Theme.Divider)
		table.insert(panel.syncList, function()
			if not sliding then
				local realVal = getFn()
				if realVal ~= lastShown then paint(realVal, true) end
			end
		end)
	end

	function UiKit.AddDropdown(panel, labelText, options, getFn, setFn)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 40)
		row.BorderSizePixel = 0
		row.Parent = panel.scroll
		round(row, 6)
		attachRowHover(row)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -146, 1, -1)
		lbl.Position = UDim2.fromOffset(4, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.TextMain
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row

		local boxBtn = Instance.new("TextButton")
		boxBtn.Size = UDim2.fromOffset(136, 26)
		boxBtn.Position = UDim2.new(1, -138, 0.5, -13)
		boxBtn.BackgroundColor3 = Theme.ControlBg
		boxBtn.Text = ""
		boxBtn.AutoButtonColor = false
		boxBtn.Parent = row
		round(boxBtn, 6)
		border(boxBtn, Theme.ControlBorder, 1)
		attachBtnHover(boxBtn, Theme.ControlBg, Theme.ControlHover)

		local curLbl = Instance.new("TextLabel")
		curLbl.Size = UDim2.new(1, -24, 1, 0)
		curLbl.Position = UDim2.fromOffset(8, 0)
		curLbl.BackgroundTransparency = 1
		curLbl.TextColor3 = Theme.TextMain
		curLbl.TextXAlignment = Enum.TextXAlignment.Left
		curLbl.Font = Enum.Font.GothamMedium
		curLbl.TextSize = 12
		curLbl.TextTruncate = Enum.TextTruncate.AtEnd
		curLbl.Parent = boxBtn

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.fromOffset(16, 26)
		arrow.Position = UDim2.new(1, -18, 0, 0)
		arrow.BackgroundTransparency = 1
		arrow.Text = "v"
		arrow.TextColor3 = Theme.TextMuted
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 11
		arrow.Parent = boxBtn

		local visCount = math.min(#options, 8)
		local targetDrawerH = visCount * 28 + 8
		local drawer = Instance.new("ScrollingFrame")
		drawer.LayoutOrder = nextOrd(panel)
		drawer.Size = UDim2.new(1, 0, 0, 0)
		drawer.CanvasSize = UDim2.new(0, 0, 0, #options * 28 + 8)
		drawer.ScrollBarThickness = (#options > 8) and 3 or 0
		drawer.ScrollBarImageColor3 = Theme.ControlBorder
		drawer.BackgroundColor3 = Theme.DropdownBg
		drawer.BorderSizePixel = 0
		drawer.ClipsDescendants = true
		drawer.Visible = false
		drawer.Parent = panel.scroll
		round(drawer, 6)
		border(drawer, Theme.ControlBorder, 1)

		local dLay = Instance.new("UIListLayout")
		dLay.SortOrder = Enum.SortOrder.LayoutOrder
		dLay.Padding = UDim.new(0, 2)
		dLay.Parent = drawer

		local dPad = Instance.new("UIPadding")
		dPad.PaddingTop = UDim.new(0, 4)
		dPad.PaddingBottom = UDim.new(0, 4)
		dPad.PaddingLeft = UDim.new(0, 4)
		dPad.PaddingRight = UDim.new(0, 4)
		dPad.Parent = drawer

		local optBtns, isOpen, animSeq = {}, false, 0
		local function refreshLabel()
			local curKey = getFn()
			local foundLabel = tostring(curKey)
			for _, opt in ipairs(options) do
				local k = type(opt) == "table" and opt.key or opt
				local l = type(opt) == "table" and opt.label or opt
				local active = (k == curKey)
				if active then foundLabel = l end
				local ob = optBtns[k]
				if ob then
					ob.BackgroundColor3 = active and Theme.ActiveNav or Theme.DropdownBg
					ob.TextColor3 = active and Theme.ChromeBright or Theme.TextMuted
				end
			end
			curLbl.Text = foundLabel
		end

		local function setDrawerOpen(open)
			if isOpen == open then return end
			isOpen = open
			animSeq = animSeq + 1
			local mySeq = animSeq
			TweenService:Create(arrow, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = open and 180 or 0 }):Play()
			if open then
				drawer.Visible = true
				TweenService:Create(drawer, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, targetDrawerH) }):Play()
			else
				local tw = TweenService:Create(drawer, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(1, 0, 0, 0) })
				tw:Play()
				task.delay(0.16, function()
					if animSeq == mySeq and not isOpen and drawer.Parent then
						drawer.Visible = false
					end
				end)
			end
		end

		local function closeSelf() setDrawerOpen(false) end
		table.insert(panel.closeDropdowns, closeSelf)

		for i, opt in ipairs(options) do
			local k = type(opt) == "table" and opt.key or opt
			local l = type(opt) == "table" and opt.label or opt
			local ob = Instance.new("TextButton")
			ob.LayoutOrder = i
			ob.Size = UDim2.new(1, 0, 0, 26)
			ob.BackgroundColor3 = Theme.DropdownBg
			ob.BorderSizePixel = 0
			ob.Text = "  " .. l
			ob.TextColor3 = Theme.TextMuted
			ob.TextXAlignment = Enum.TextXAlignment.Left
			ob.Font = Enum.Font.GothamMedium
			ob.TextSize = 12
			ob.AutoButtonColor = false
			ob.Parent = drawer
			round(ob, 5)
			optBtns[k] = ob

			S.trackConn(ob.MouseEnter:Connect(function()
				TweenService:Create(ob, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { BackgroundColor3 = Theme.ControlHover }):Play()
			end))
			S.trackConn(ob.MouseLeave:Connect(function()
				local bg = (getFn() == k) and Theme.ActiveNav or Theme.DropdownBg
				TweenService:Create(ob, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { BackgroundColor3 = bg }):Play()
			end))
			bindTap(ob, function()
				pcall(setFn, k, l)
				closeSelf()
				refreshLabel()
				S.save()
			end)
		end

		bindTap(boxBtn, function()
			local nextOpen = not isOpen
			if nextOpen then
				for _, fn in ipairs(panel.closeDropdowns) do
					if fn ~= closeSelf then pcall(fn) end
				end
			end
			setDrawerOpen(nextOpen)
			refreshLabel()
		end)

		refreshLabel()
		hLine(row, 1, -1, Theme.Divider)
		table.insert(panel.syncList, refreshLabel)
		return boxBtn
	end

	function UiKit.AddButton(panel, labelText, btnText, onClick, isDanger)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 40)
		row.BorderSizePixel = 0
		row.Parent = panel.scroll
		round(row, 6)
		attachRowHover(row)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -122, 1, -1)
		lbl.Position = UDim2.fromOffset(4, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.TextMain
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row

		local baseCol = isDanger and Color3.fromRGB(64, 24, 30) or Theme.ControlBg
		local hovCol = isDanger and Theme.Danger or Theme.ControlHover
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(112, 26)
		btn.Position = UDim2.new(1, -114, 0.5, -13)
		btn.BackgroundColor3 = baseCol
		btn.Text = btnText
		btn.TextColor3 = Theme.ChromeBright
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.AutoButtonColor = false
		btn.Parent = row
		round(btn, 6)
		border(btn, isDanger and Theme.Danger or Theme.ControlBorder, 1)
		attachBtnHover(btn, baseCol, hovCol)

		bindTap(btn, function() pcall(onClick, btn) end)

		hLine(row, 1, -1, Theme.Divider)
		return btn
	end

	function UiKit.AddKeybind(panel, labelText, getFn, setFn)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 40)
		row.BorderSizePixel = 0
		row.Parent = panel.scroll
		round(row, 6)
		attachRowHover(row)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -128, 1, -1)
		lbl.Position = UDim2.fromOffset(4, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.TextMain
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(116, 26)
		btn.Position = UDim2.new(1, -118, 0.5, -13)
		btn.BackgroundColor3 = Theme.ControlBg
		btn.Text = "[ " .. tostring(getFn()) .. " ]"
		btn.TextColor3 = Theme.TextMain
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.AutoButtonColor = false
		btn.Parent = row
		round(btn, 6)
		border(btn, Theme.ControlBorder, 1)
		attachBtnHover(btn, Theme.ControlBg, Theme.ControlHover)

		local listening = false
		bindTap(btn, function()
			if listening then return end
			listening = true
			btn.Text = "[ กดปุ่ม... ]"
			btn.TextColor3 = Theme.AccentGlow
			local conn
			conn = UserInputService.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
					listening = false
					if conn and conn.Connected then conn:Disconnect() end
					pcall(setFn, input.KeyCode.Name)
					btn.Text = "[ " .. tostring(input.KeyCode.Name) .. " ]"
					btn.TextColor3 = Theme.TextMain
					S.save()
				end
			end)
			S.trackConn(conn)
		end)
		hLine(row, 1, -1, Theme.Divider)
		table.insert(panel.syncList, function()
			if not listening then
				local txt = "[ " .. tostring(getFn()) .. " ]"
				if btn.Text ~= txt then btn.Text = txt end
			end
		end)
		return btn
	end

	function UiKit.AddInput(panel, labelText, placeholder, getFn, btnText, onSubmit)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 42)
		row.BorderSizePixel = 0
		row.Parent = panel.scroll
		round(row, 6)
		attachRowHover(row)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.35, -4, 1, -1)
		lbl.Position = UDim2.fromOffset(4, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.TextMain
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 12
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0.65, -78, 0, 26)
		box.Position = UDim2.new(0.35, 2, 0.5, -13)
		box.BackgroundColor3 = Theme.ControlBg
		box.ClipsDescendants = true
		box.PlaceholderText = placeholder or ""
		local lastSynced = tostring(getFn() or "")
		box.Text = lastSynced
		box.TextColor3 = Theme.TextMain
		box.PlaceholderColor3 = Theme.TextMuted
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.Font = Enum.Font.GothamMedium
		box.TextSize = 12
		box.ClearTextOnFocus = false
		box.Parent = row
		round(box, 6)
		border(box, Theme.ControlBorder, 1)
		local bPad = Instance.new("UIPadding")
		bPad.PaddingLeft = UDim.new(0, 7)
		bPad.PaddingRight = UDim.new(0, 7)
		bPad.Parent = box

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(68, 26)
		btn.Position = UDim2.new(1, -70, 0.5, -13)
		btn.BackgroundColor3 = Theme.ControlBg
		btn.Text = btnText or "ตกลง"
		btn.TextColor3 = Theme.ChromeBright
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.AutoButtonColor = false
		btn.Parent = row
		round(btn, 6)
		border(btn, Theme.ControlBorder, 1)
		attachBtnHover(btn, Theme.ControlBg, Theme.ControlHover)

		bindTap(btn, function() pcall(onSubmit, box.Text, box); S.save() end)
		S.trackConn(box.FocusLost:Connect(function(enterPressed)
			if enterPressed then pcall(onSubmit, box.Text, box); S.save() end
		end))
		hLine(row, 1, -1, Theme.Divider)
		table.insert(panel.syncList, function()
			local realTxt = tostring(getFn() or "")
			if realTxt ~= lastSynced then
				lastSynced = realTxt
				if not box:IsFocused() then box.Text = realTxt end
			end
		end)
		return box
	end

	function UiKit.AddInfo(panel, labelText, getFn)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrd(panel)
		row.Size = UDim2.new(1, 0, 0, 36)
		row.BackgroundTransparency = 1
		row.Parent = panel.scroll

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.42, 0, 1, -1)
		lbl.Position = UDim2.fromOffset(4, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.TextMuted
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 12
		lbl.Parent = row

		local val = Instance.new("TextLabel")
		val.Size = UDim2.new(0.58, -4, 1, -1)
		val.Position = UDim2.new(0.42, 0, 0, 0)
		val.BackgroundTransparency = 1
		val.Text = tostring(getFn())
		val.TextColor3 = Theme.ChromeBright
		val.TextXAlignment = Enum.TextXAlignment.Right
		val.Font = Enum.Font.GothamBold
		val.TextSize = 12
		val.TextTruncate = Enum.TextTruncate.AtEnd
		val.Parent = row

		hLine(row, 1, -1, Theme.Divider)
		table.insert(panel.syncList, function()
			local nextTxt = tostring(getFn())
			if val.Text ~= nextTxt then val.Text = nextTxt end
		end)
		return val
	end


end)()

return UiKit
