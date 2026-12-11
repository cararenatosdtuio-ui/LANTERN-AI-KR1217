-- LANTERN Roblox Connect Studio Plugin
-- Install: Roblox Studio > Plugins > Manage Plugins > Create New Plugin, then paste this Script.
-- Configure API URL and plugin token in the dock widget. Do not share the token.
local HttpService = game:GetService("HttpService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local toolbar = plugin:CreateToolbar("LANTERN")
local openButton = toolbar:CreateButton("LANTERN Connect", "Open LANTERN Roblox Connect", "rbxassetid://4458901886")
local widgetInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 340, 420, 280, 300)
local widget = plugin:CreateDockWidgetPluginGui("LanternConnectWidget", widgetInfo)
widget.Title = "LANTERN Roblox Connect"
local frame = Instance.new("Frame"); frame.Size=UDim2.fromScale(1,1); frame.BackgroundColor3=Color3.fromRGB(15,19,30); frame.Parent=widget
local pad=Instance.new("UIPadding");pad.PaddingTop=UDim.new(0,12);pad.PaddingLeft=UDim.new(0,12);pad.PaddingRight=UDim.new(0,12);pad.Parent=frame
local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,9);layout.Parent=frame
local function label(text,size)
 local x=Instance.new("TextLabel");x.Size=UDim2.new(1,0,0,size or 24);x.BackgroundTransparency=1;x.TextColor3=Color3.fromRGB(235,239,249);x.TextXAlignment=Enum.TextXAlignment.Left;x.Font=Enum.Font.Gotham;x.TextSize=12;x.Text=text;x.Parent=frame;return x
end
local function input(placeholder,key)
 local x=Instance.new("TextBox");x.Size=UDim2.new(1,0,0,32);x.BackgroundColor3=Color3.fromRGB(29,36,53);x.TextColor3=Color3.new(1,1,1);x.PlaceholderText=placeholder;x.Text=plugin:GetSetting(key) or "";x.ClearTextOnFocus=false;x.Font=Enum.Font.Code;x.TextSize=11;x.Parent=frame
 x.FocusLost:Connect(function()plugin:SetSetting(key,x.Text)end);return x
end
local function button(text,callback)
 local b=Instance.new("TextButton");b.Size=UDim2.new(1,0,0,34);b.BackgroundColor3=Color3.fromRGB(112,83,211);b.TextColor3=Color3.new(1,1,1);b.Text=text;b.Font=Enum.Font.GothamBold;b.TextSize=12;b.Parent=frame;b.MouseButton1Click:Connect(callback);return b
end
label("웹사이트 API 주소");local urlBox=input("https://your-api.onrender.com","apiUrl")
label("Studio 플러그인 토큰");local tokenBox=input("Render의 STUDIO_PLUGIN_TOKEN과 동일한 값","apiToken")
label("웹사이트 사용자 ID");local userBox=input("웹사이트 브라우저 사용자 ID","userId")
local status=label("연결 대기 중",34);status.TextWrapped=true
local function request(path,method,body)
 local base=(urlBox.Text or ""):gsub("/+$","");if base=="" then error("API 주소를 입력하세요") end
 local headers={["Content-Type"]="application/json",["x-lantern-studio-token"]=tokenBox.Text,["x-lantern-user"]=userBox.Text}
 local result=HttpService:RequestAsync({Url=base..path,Method=method or "GET",Headers=headers,Body=body and HttpService:JSONEncode(body) or nil})
 if not result.Success then error("API 오류 "..tostring(result.StatusCode)..": "..result.Body) end
 return HttpService:JSONDecode(result.Body)
end
local function applyMap(spec)
 if type(spec)~="table" or type(spec.parts)~="table" then error("맵 데이터 형식이 올바르지 않습니다") end
 if #spec.parts>120 then error("맵 파트 수 제한을 초과했습니다") end
 local folder=Instance.new("Folder");folder.Name="LANTERN Generated Map - "..tostring(spec.name or "Untitled")
 for _,p in ipairs(spec.parts) do
  local cls=({Part="Part",WedgePart="WedgePart",TrussPart="TrussPart"})[p.type] or "Part"
  local part=Instance.new(cls);part.Name=tostring(p.name or "GeneratedPart"):sub(1,80)
  local pos=p.position or {0,5,0};local size=p.size or {4,4,4};local color=p.color or {120,120,150}
  part.Position=Vector3.new(pos[1] or 0,pos[2] or 5,pos[3] or 0)
  part.Size=Vector3.new(math.clamp(size[1] or 4,.2,512),math.clamp(size[2] or 4,.2,512),math.clamp(size[3] or 4,.2,512))
  part.Color=Color3.fromRGB(math.clamp(color[1] or 120,0,255),math.clamp(color[2] or 120,0,255),math.clamp(color[3] or 150,0,255))
  local mat=Enum.Material[p.material or "Concrete"];if mat then part.Material=mat end
  part.Anchored=true;part.Parent=folder
 end
 folder.Parent=workspace;Selection:Set({folder})
end
local function applyAnimation(spec)
 if type(spec)~="table" or type(spec.frames)~="table" then error("애니메이션 설계 데이터가 올바르지 않습니다") end
 local sequence=Instance.new("KeyframeSequence")
 sequence.Name="LANTERN Animation - "..tostring(spec.name or "Generated")
 sequence.Loop=true
 for _,frameData in ipairs(spec.frames) do
  local keyframe=Instance.new("Keyframe")
  keyframe.Time=math.max(0,tonumber(frameData.time) or 0)
  local root=Instance.new("Pose");root.Name="HumanoidRootPart";root.CFrame=CFrame.new();root.Parent=keyframe
  local moving=frameData.pose=="step"
  local torso=Instance.new("Pose");torso.Name="LowerTorso";torso.CFrame=CFrame.Angles(0,0,moving and math.rad(5) or 0);torso.Parent=root
  local upper=Instance.new("Pose");upper.Name="UpperTorso";upper.CFrame=CFrame.Angles(moving and math.rad(-4) or 0,0,0);upper.Parent=torso
  local leftArm=Instance.new("Pose");leftArm.Name="LeftUpperArm";leftArm.CFrame=CFrame.Angles(moving and math.rad(-25) or 0,0,0);leftArm.Parent=upper
  local rightArm=Instance.new("Pose");rightArm.Name="RightUpperArm";rightArm.CFrame=CFrame.Angles(moving and math.rad(25) or 0,0,0);rightArm.Parent=upper
  local leftLeg=Instance.new("Pose");leftLeg.Name="LeftUpperLeg";leftLeg.CFrame=CFrame.Angles(moving and math.rad(20) or 0,0,0);leftLeg.Parent=torso
  local rightLeg=Instance.new("Pose");rightLeg.Name="RightUpperLeg";rightLeg.CFrame=CFrame.Angles(moving and math.rad(-20) or 0,0,0);rightLeg.Parent=torso
  keyframe.Parent=sequence
 end
 sequence.Parent=game:GetService("ServerStorage")
 Selection:Set({sequence})
end

local busy=false
button("연결 테스트",function()
 local ok,result=pcall(function()return request("/health","GET")end)
 status.Text=ok and "서버 연결 성공 · "..tostring(result.service) or tostring(result)
end)
button("제작 명령 가져오기",function()
 if busy then return end;busy=true
 local ok,err=pcall(function()
  local result=request("/api/studio/next","GET")
  if not result.command then status.Text="대기 중인 맵 명령이 없습니다.";return end
  if result.command.kind=="map" or result.command.kind=="model" then
   ChangeHistoryService:SetWaypoint("Before LANTERN Build")
   applyMap(result.command.payload)
   ChangeHistoryService:SetWaypoint("After LANTERN Build")
   status.Text="모델/맵을 Workspace에 생성했습니다."
  elseif result.command.kind=="animation" then
   applyAnimation(result.command.payload)
   status.Text="애니메이션 KeyframeSequence를 ServerStorage에 생성했습니다."
  else status.Text="지원하지 않는 명령: "..tostring(result.command.kind) end
 end)
 if not ok then status.Text="오류: "..tostring(err) end
 busy=false
end)
openButton.Click:Connect(function()widget.Enabled=not widget.Enabled end)
