
















_G.__JUANSHUB_COMPILEOK=true
_G.__JUANSHUB_LOADERR=nil
_G.__JUANSHUB_LOOPERR=nil
_G.__JUANSHUB_TRACEERR=nil
_G.__JUANSHUB_CORE_VERSION="JUANSHUB-CORE"
_G.__JUANSHUB_VERSION="v2.4.38-geom"
if _G.__JUANSHUB and type(_G.__JUANSHUB.Unload)=="function"then
pcall(_G.__JUANSHUB.Unload)
_G.__JUANSHUB=nil
end





-- JUAN'S HUB local key gate. This is a client-side demo, not secure server authentication.
local __JH_KEYS={['JUAN-12H-A7K9']={duration=43200,deviceLimit=10},['JUAN-12H-B4M2']={duration=43200},['JUAN-12H-C8P5']={duration=43200},['JUAN-12H-D3R6']={duration=43200},['JUAN-UNLIMITED-X9Q2']={duration=nil}}
local __JH_OWNER_KEY='JUAN-OWNER-7VQ2-K9MX'
local __JH_STORE='JuansHub_KeyStore_v1.json'
local __JH_sessions,__JH_generated={},{}
local __JH_activeKey,__JH_expiry=nil,nil
local __JH_Http=game:GetService('HttpService')
local function __JH_save()
 if type(writefile)~='function' then return false end
 local ok,data=pcall(function() return __JH_Http:JSONEncode({generatedKeys=__JH_generated,keySessions=__JH_sessions}) end)
 if not ok then return false end
 return pcall(writefile,__JH_STORE,data)
end
local function __JH_load()
 if type(readfile)~='function' then return end
 local ok,raw=pcall(function() if type(isfile)=='function' and not isfile(__JH_STORE) then return nil end return readfile(__JH_STORE) end)
 if not ok or type(raw)~='string' or raw=='' then return end
 local good,data=pcall(function() return __JH_Http:JSONDecode(raw) end)
 if not good or type(data)~='table' then return end
 if type(data.generatedKeys)=='table' then for k,v in pairs(data.generatedKeys) do if type(k)=='string' and type(v)=='table' then __JH_generated[k]=v;if not v.revoked then __JH_KEYS[k]={duration=v.duration,deviceLimit=v.deviceLimit,generated=true} end end end end
 if type(data.keySessions)=='table' then for k,v in pairs(data.keySessions) do if type(k)=='string' and type(v)=='table' then __JH_sessions[k]=v end end end
end
__JH_load()
local __JH_player=game:GetService('Players').LocalPlayer
if not __JH_player then repeat task.wait();__JH_player=game:GetService('Players').LocalPlayer until __JH_player end
local __JH_gui,__JH_panel,__JH_title,__JH_box,__JH_status,__JH_unlock,__JH_event
local __JH_uiOk,__JH_uiErr=pcall(function()
 __JH_gui=Instance.new('ScreenGui')
 __JH_gui.Name='JuansHubAccess'
 __JH_gui.ResetOnSpawn=false
 __JH_gui.IgnoreGuiInset=true
 __JH_gui.DisplayOrder=200000
 __JH_gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 __JH_gui.Enabled=true

 -- Prefer the normal PlayerGui. Some mobile executors return a gethui()
 -- container that accepts UI children but does not render them in-game.
 local __JH_parented=false
 local __JH_playerGui=nil
 local __JH_playerGuiOk,__JH_playerGuiResult=pcall(function()
  return __JH_player:WaitForChild('PlayerGui',8)
 end)
 if __JH_playerGuiOk then __JH_playerGui=__JH_playerGuiResult end
 local function __JH_tryParent(parent)
  if not parent then return false end
  local ok=pcall(function()
   __JH_gui.Parent=parent
   __JH_gui.Enabled=true
  end)
  return ok and __JH_gui.Parent==parent
 end
 if __JH_playerGui then __JH_parented=__JH_tryParent(__JH_playerGui) end
 if not __JH_parented and type(gethui)=='function' then
  local ok,parent=pcall(function() return gethui() end)
  if ok and parent then __JH_parented=__JH_tryParent(parent) end
 end
 if not __JH_parented then
  local ok,core=pcall(function() return game:GetService('CoreGui') end)
  if ok then __JH_parented=__JH_tryParent(core) end
 end
 assert(__JH_parented,"Could not attach JUAN'S HUB access screen to PlayerGui, gethui, or CoreGui")

 __JH_panel=Instance.new('Frame')
 __JH_panel.AnchorPoint=Vector2.new(0.5,0.5)
 __JH_panel.Size=UDim2.fromOffset(340,205)
 __JH_panel.Position=UDim2.fromScale(0.5,0.5)
 __JH_panel.BackgroundColor3=Color3.fromRGB(14,19,32)
 __JH_panel.BorderSizePixel=0
 __JH_panel.Visible=true
 __JH_panel.Parent=__JH_gui
 Instance.new('UICorner',__JH_panel).CornerRadius=UDim.new(0,12)
 local __JH_panelStroke=Instance.new('UIStroke',__JH_panel)
 __JH_panelStroke.Color=Color3.fromRGB(45,125,255)
 __JH_panelStroke.Transparency=0.35
 __JH_panelStroke.Thickness=1.2

 __JH_title=Instance.new('TextLabel')
 __JH_title.BackgroundTransparency=1
 __JH_title.Position=UDim2.fromOffset(16,12)
 __JH_title.Size=UDim2.new(1,-32,0,30)
 __JH_title.Font=Enum.Font.GothamBold
 __JH_title.Text="JUAN'S HUB ACCESS"
 __JH_title.TextColor3=Color3.fromRGB(255,215,0)
 __JH_title.TextSize=18
 __JH_title.Parent=__JH_panel

 local __JH_subtitle=Instance.new('TextLabel')
 __JH_subtitle.BackgroundTransparency=1
 __JH_subtitle.Position=UDim2.fromOffset(16,40)
 __JH_subtitle.Size=UDim2.new(1,-32,0,18)
 __JH_subtitle.Font=Enum.Font.Gotham
 __JH_subtitle.Text='PRIVATE TABLE ACCESS  •  VERSION 2.4.34'
 __JH_subtitle.TextColor3=Color3.fromRGB(0,210,255)
 __JH_subtitle.TextSize=9
 __JH_subtitle.TextXAlignment=Enum.TextXAlignment.Left
 __JH_subtitle.Parent=__JH_panel

 __JH_box=Instance.new('TextBox')
 __JH_box.Position=UDim2.fromOffset(16,72)
 __JH_box.Size=UDim2.new(1,-32,0,38)
 __JH_box.BackgroundColor3=Color3.fromRGB(29,38,55)
 __JH_box.PlaceholderText='Enter your access key'
 __JH_box.Text=''
 __JH_box.TextColor3=Color3.new(1,1,1)
 __JH_box.PlaceholderColor3=Color3.fromRGB(145,160,185)
 __JH_box.Font=Enum.Font.Gotham
 __JH_box.TextSize=12
 __JH_box.ClearTextOnFocus=false
 __JH_box.Parent=__JH_panel
 Instance.new('UICorner',__JH_box).CornerRadius=UDim.new(0,7)

 __JH_status=Instance.new('TextLabel')
 __JH_status.BackgroundTransparency=1
 __JH_status.Position=UDim2.fromOffset(16,116)
 __JH_status.Size=UDim2.new(1,-32,0,34)
 __JH_status.Font=Enum.Font.Gotham
 __JH_status.Text='Enter a valid key to continue.'
 __JH_status.TextColor3=Color3.fromRGB(145,160,185)
 __JH_status.TextSize=10
 __JH_status.TextWrapped=true
 __JH_status.TextXAlignment=Enum.TextXAlignment.Left
 __JH_status.Parent=__JH_panel

 __JH_unlock=Instance.new('TextButton')
 __JH_unlock.Position=UDim2.fromOffset(16,158)
 __JH_unlock.Size=UDim2.new(1,-32,0,34)
 __JH_unlock.BackgroundColor3=Color3.fromRGB(45,125,255)
 __JH_unlock.Text="UNLOCK JUAN'S HUB"
 __JH_unlock.TextColor3=Color3.new(1,1,1)
 __JH_unlock.Font=Enum.Font.GothamBold
 __JH_unlock.TextSize=11
 __JH_unlock.Parent=__JH_panel
 Instance.new('UICorner',__JH_unlock).CornerRadius=UDim.new(0,8)
 __JH_event=Instance.new('BindableEvent')
end)
if not __JH_uiOk then
 _G.__JUANSHUB_LOADERR='Access UI startup: '..tostring(__JH_uiErr)
 warn("[JUAN'S HUB] Access UI startup failed: "..tostring(__JH_uiErr))
 pcall(function()
  game:GetService('StarterGui'):SetCore('SendNotification',{Title="JUAN'S HUB",Text='Unable to display access screen. Check Delta GUI permissions.',Duration=8})
 end)
 return
end
warn("[JUAN'S HUB] Access screen attached to PlayerGui/executor UI and enabled.")
local function __JH_tryUnlock()
 local entered=__JH_box.Text:gsub('%s','');local info=__JH_KEYS[entered];local gen=__JH_generated[entered]
 if gen and gen.revoked then info=nil end
 if not info then __JH_status.Text='Invalid or revoked key.';__JH_status.TextColor3=Color3.fromRGB(255,70,70);return end
 local session=__JH_sessions[entered]
 if session and session.expiry and os.time()>=session.expiry then __JH_status.Text='Key expired. Get a new key.';__JH_status.TextColor3=Color3.fromRGB(255,70,70);return end
 if not session then session={started=os.time()};if info.duration then session.expiry=session.started+info.duration end;__JH_sessions[entered]=session;__JH_save() end
 __JH_activeKey=entered;__JH_expiry=session.expiry;__JH_event:Fire()
end
__JH_unlock.Activated:Connect(__JH_tryUnlock);__JH_box.FocusLost:Connect(function(enter) if enter then __JH_tryUnlock() end end)
__JH_event.Event:Wait()
__JH_box.Visible=false
__JH_unlock.Visible=false
__JH_status.Text='ACCESS ACCEPTED  •  Loading game modules...'
__JH_status.TextColor3=Color3.fromRGB(40,255,110)

local a,aa=pcall(function()

local a=game:GetService"Players"
local b=game:GetService"RunService"
local c=game:GetService"TweenService"
local d=game:GetService"UserInputService"

local e=a.LocalPlayer
if not e then
repeat task.wait()until a.LocalPlayer
e=a.LocalPlayer
end

local f=game:GetService"ReplicatedStorage"
-- Match the game engine's loader: wait for each nested folder instead of
-- assuming all descendants exist the instant Libraries first appears.
local libraries=f:WaitForChild("Libraries",20)
local gameSpecific=libraries and libraries:WaitForChild("GameSpecific",20)
local g=gameSpecific and gameSpecific:WaitForChild("Pool",20)

if not g then
error("JUAN'S HUB startup: Pool engine modules were not found in ReplicatedStorage.Libraries.GameSpecific.Pool.")
end

local h=true
local function req(i)
local j=g:WaitForChild(i,20)
if not j then h=false;return nil end
local k,l=pcall(require,j)
if not k then h=false;return nil end
return l
end

local i=req"PoolConstants"
local j=req"PoolGeometry"
local k=req"PoolPhysics"
local l=req"PoolRules"
local m=req"PoolStepper"
local n=req"PoolMatchTypes"
local o=req"PoolMatchReplica"
local p=req"PoolInputController"
local q=req"PoolHudRenderer"
local tableRenderer=req"PoolTableRenderer2D"
local viewController=req("PoolViewController")
local matchClient=req("PoolMatchClient")

if not h or not(i and k and p and viewController and matchClient)then
error("JUAN'S HUB startup: required pool engine modules failed to load.")
end




local r={
TrajectoryLines=false,
TrajectoryLength=400,
TrajectoryLineWidth=3,
RandomSpin=false,
RandomSpinStrength=50,
AimAssist=false,
StickyAim=false,
PowerMode="Almighty",
GroupOverride="Auto",
AutoPlaceBIH=false,
AutoPlay=false,
AutoDelay=0.7,
SpinPreset="Center",
PredictedPocket=false,LowPerformance=false,PocketColor=Color3.fromRGB(40,255,110),PocketRingSize=24,
}




local s={
Bg=Color3.fromRGB(11,13,24),
BgCard=Color3.fromRGB(17,20,37),
BgSub=Color3.fromRGB(24,28,52),
Border=Color3.fromRGB(48,55,96),
Text=Color3.fromRGB(242,245,255),
TextDim=Color3.fromRGB(140,148,185),
Accent=Color3.fromRGB(0,240,255),
Accent2=Color3.fromRGB(138,43,226),
Good=Color3.fromRGB(0,230,118),
Bad=Color3.fromRGB(255,68,68),
Warn=Color3.fromRGB(255,200,0),
Enemy=Color3.fromRGB(255,110,50),
White=Color3.fromRGB(255,255,255),
Cue=Color3.fromRGB(255,255,255),
Deflect=Color3.fromRGB(180,105,255),
Almighty=Color3.fromRGB(255,215,0),
}




local t:{[string]:any}={}
local u:{[string]:any}={
Input=nil,
Rules=nil,
Client=nil,
Hooks=t,
}
local v:{[string]:any}={}
local w:{RBXScriptConnection}={}
local x:(title:string,body:string,col:Color3?)->()

local function onConn(y)
w[#w+1]=y
return y
end

local function installHooks()
if matchClient and type(matchClient.Update)=="function" and not t.ClientUpdate and (not table.isfrozen or not table.isfrozen(matchClient)) then
 t.ClientUpdate=matchClient.Update
 matchClient.Update=function(client,...)
  if type(client)=="table" then
   u.Client=client
   if type(client.Input)=="table" then u.Input=client.Input end
   if type(client.Rules)=="table" then u.Rules=client.Rules end
  end
  return t.ClientUpdate(client,...)
 end
end
if p.Update and not t.InputUpdate then
t.InputUpdate=p.Update
p.Update=function(y,z,...)
u.Input=y
return t.InputUpdate(y,z,...)
end
end
if p.SetState and not t.SetState then
t.SetState=p.SetState
p.SetState=function(y,z,...)
u.Input=y
return t.SetState(y,z,...)
end
end
if l.BeginShot and not t.BeginShot then
t.BeginShot=l.BeginShot
l.BeginShot=function(y,z,...)
if u.Input and z==u.Input.Simulation then u.Rules=y end
return t.BeginShot(y,z,...)
end
end
if l.IsLegalFirstContact and not t.Legal then
t.Legal=l.IsLegalFirstContact
l.IsLegalFirstContact=function(y,z,A,...)
if u.Input and z==u.Input.Simulation then u.Rules=y end
return t.Legal(y,z,A,...)
end
end
end

local function uninstallHooks()
if t.ClientUpdate and matchClient then matchClient.Update=t.ClientUpdate end
if t.SetState and p then p.SetState=t.SetState end
if t.InputUpdate and p then p.Update=t.InputUpdate end
if t.BeginShot and l then l.BeginShot=t.BeginShot end
if t.Legal and l then l.IsLegalFirstContact=t.Legal end
table.clear(t)
end

installHooks()




local y={}
local function __jhPocketCenter(pocket)
 if not pocket then return nil end
 -- Visual markers should sit on the mouth/opening of the pocket (cloth edge).
 -- BowlCentre sits deeper inside the pocket and reads as off-centre on screen.
 return pocket.MouthCentre or pocket.Centre or pocket.BowlCentre or pocket.Position
end
-- PoolGeometry.GetPockets must receive the active table shape. The upstream
-- Pool engine obtains it from PoolPhysics.GetTable(simulation); calling
-- GetPockets() without that shape can return fallback geometry and offset markers.
local function refreshPocketGeometry(simulation)
 if type(simulation)~="table" then return #y>0 end
 local shapeOk,tableShape=pcall(k.GetTable,simulation)
 if not shapeOk or type(tableShape)~="table" then return #y>0 end
 local pocketsOk,pockets=pcall(j.GetPockets,tableShape)
 if not pocketsOk or type(pockets)~="table" then return #y>0 end
 local refreshed={}
 for index,pocket in pairs(pockets) do
  if type(pocket)=="table" then
   local mouth=pocket.MouthCentre or pocket.Centre or pocket.Position
   local bowl=pocket.BowlCentre or mouth
   local centre=bowl or mouth
   if typeof(centre)=="Vector2" then
    local entry={}
    for key,value in pairs(pocket) do entry[key]=value end
    entry.Id=pocket.Id
    entry.Number=pocket.Number
    entry.Index=pocket.Index or index
    entry.MouthCentre=mouth
    entry.BowlCentre=bowl or mouth
    entry.Normal=(pocket.Normal and typeof(pocket.Normal)=="Vector2") and pocket.Normal or Vector2.zero
    entry.Radius=pocket.Radius or (i.BallRadius and i.BallRadius*1.05) or 2.1
    refreshed[#refreshed+1]=entry
   end
  end
 end
 if #refreshed>0 then y=refreshed end
 return #y>0
end
-- Pocket geometry is populated from the live simulation in B.compute/renderGuides.
-- Do not seed markers from a shape-less fallback table.

local camera=workspace.CurrentCamera
local function __jhWorldPoint(point,height)
 -- Prefer the same coordinate conversion used by the pool view itself. The
 -- manual mapping is retained only as a compatibility fallback.
 if viewController and type(viewController.ToWorld)=="function" then
  local ok,world=pcall(viewController.ToWorld,point,height or 0)
  if ok and typeof(world)=="Vector3" then return world end
 end
 return Vector3.new(point.X,5000+(height or 0),-point.Y)
end
local function __jhGetCamera()
 if not camera or camera~=workspace.CurrentCamera then camera=workspace.CurrentCamera end
 return camera
end
local function tableToScreen(point)
 if not point then return nil,false end
 local view=u.Input and u.Input.View
 if view and view.Mode=="3D" then
  local currentCamera=__jhGetCamera()
  if not currentCamera then return nil,false end
  local projected,onScreen=currentCamera:WorldToViewportPoint(__jhWorldPoint(point,i.BallRadius or 0))
  local pos=Vector2.new(projected.X,projected.Y)
  local viewport=currentCamera.ViewportSize
  local visible=onScreen and projected.Z>0 and pos.X>=0 and pos.Y>=0 and pos.X<=viewport.X and pos.Y<=viewport.Y
  return pos,visible
 end
 local renderer2D=view and view.Renderer2D
 if renderer2D and tableRenderer and type(tableRenderer.GetScreenRect)=="function" and type(tableRenderer.TableToScale)=="function" then
  local ok,origin,size,scale=pcall(function()
   local rectOrigin,rectSize=tableRenderer.GetScreenRect(renderer2D)
   local tableScale=tableRenderer.TableToScale(point)
   return rectOrigin,rectSize,tableScale
  end)
  if ok and origin and size and scale and size.X>0 and size.Y>0 then
   local pos=origin+Vector2.new(scale.X.Scale*size.X,scale.Y.Scale*size.Y)
   local visible=pos.X>=origin.X and pos.Y>=origin.Y and pos.X<=origin.X+size.X and pos.Y<=origin.Y+size.Y
   return pos,visible
  end
 end
 -- Fallback only for clients whose renderer module does not expose the measurement helpers.
 if renderer2D and renderer2D.Root and renderer2D.Root.Parent then
  local root=renderer2D.Root
  local fw,fh=i.FrameWidth,i.FrameHeight
  if fw and fh and fw>0 and fh>0 then
   local pos=root.AbsolutePosition+Vector2.new((0.5+point.X/fw)*root.AbsoluteSize.X,(0.5-point.Y/fh)*root.AbsoluteSize.Y)
   return pos,pos.X>=root.AbsolutePosition.X and pos.Y>=root.AbsolutePosition.Y and pos.X<=root.AbsolutePosition.X+root.AbsoluteSize.X and pos.Y<=root.AbsolutePosition.Y+root.AbsoluteSize.Y
  end
 end
 return nil,false
end
local function pocketToScreen(point)
 -- Pocket rings are projected on the cloth/table surface, while ball paths
 -- use tableToScreen's ball-centre height. Both share the renderer's 2D map.
 if not point then return nil,false end
 local view=u.Input and u.Input.View
 if view and view.Mode=="3D" then
  local currentCamera=__jhGetCamera()
  if not currentCamera then return nil,false end
  local projected,onScreen=currentCamera:WorldToViewportPoint(__jhWorldPoint(point,0))
  local pos=Vector2.new(projected.X,projected.Y)
  local viewport=currentCamera.ViewportSize
  local visible=onScreen and projected.Z>0 and pos.X>=0 and pos.Y>=0 and pos.X<=viewport.X and pos.Y<=viewport.Y
  return pos,visible
 end
 local renderer2D=view and view.Renderer2D
 if renderer2D and tableRenderer and type(tableRenderer.GetScreenRect)=="function" and type(tableRenderer.TableToScale)=="function" then
  local ok,origin,size,scale=pcall(function()
   local rectOrigin,rectSize=tableRenderer.GetScreenRect(renderer2D)
   local tableScale=tableRenderer.TableToScale(point)
   return rectOrigin,rectSize,tableScale
  end)
  if ok and origin and size and scale and size.X>0 and size.Y>0 then
   local pos=origin+Vector2.new(scale.X.Scale*size.X,scale.Y.Scale*size.Y)
   local visible=pos.X>=origin.X and pos.Y>=origin.Y and pos.X<=origin.X+size.X and pos.Y<=origin.Y+size.Y
   return pos,visible
  end
 end
 return tableToScreen(point)
end
local function inchesToScreen(distance)
 local view=u.Input and u.Input.View
 if view and view.Mode=="3D" then
  local currentCamera=__jhGetCamera()
  if not currentCamera then return math.max(distance or 0,0) end
  local origin=currentCamera:WorldToViewportPoint(__jhWorldPoint(Vector2.zero,0))
  local offset=currentCamera:WorldToViewportPoint(__jhWorldPoint(Vector2.new(distance or 0,0),0))
  return math.abs(offset.X-origin.X)
 end
 local renderer2D=view and view.Renderer2D
 if renderer2D and tableRenderer and type(tableRenderer.GetScreenRect)=="function" then
  local ok,origin,size=pcall(tableRenderer.GetScreenRect,renderer2D)
  if ok and size and i.PlayWidth and i.PlayWidth>0 then return math.abs((distance or 0)/i.PlayWidth*size.X) end
 end
 if renderer2D and renderer2D.Root and renderer2D.Root.Parent and i.FrameWidth and i.FrameWidth>0 then
  return math.abs((distance or 0)/i.FrameWidth*renderer2D.Root.AbsoluteSize.X)
 end
 return math.max(distance or 0,0)
end




local A={
segments={},circles={},
usedL=0,usedC=0,
Gui=nil,TargetTag=nil,
}

do
local B=Instance.new"ScreenGui"
B.Name="JuansHubVisuals"
B.ResetOnSpawn=false
B.IgnoreGuiInset=true
B.DisplayOrder=60000
B.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
B.Parent=e:WaitForChild"PlayerGui"
A.Gui=B

-- Segmented UI lines: same lightweight Frame-based drawing approach used by
-- JUAN'S HUB v2.4.12. The segment pool is reused instead of creating frames per frame.
for C=1,720 do
 local D=Instance.new"Frame"
 D.AnchorPoint=Vector2.new(0.5,0.5)
 D.BorderSizePixel=0
 D.BackgroundColor3=s.White
 D.BackgroundTransparency=0.12
 D.Visible=false
 D.ZIndex=10
 D.Parent=B
 A.segments[#A.segments+1]=D
end

for C=1,80 do
 local D=Instance.new"Frame"
 D.AnchorPoint=Vector2.new(0.5,0.5)
 D.BackgroundTransparency=1
 D.Visible=false
 D.ZIndex=11
 local E=Instance.new("Frame",D)
 E.AnchorPoint=Vector2.new(0.5,0.5)
 E.Size=UDim2.fromScale(1,1)
 E.BackgroundTransparency=1
 Instance.new("UICorner",E).CornerRadius=UDim.new(1,0)
 local F=Instance.new("UIStroke",E)
 F.Thickness=2
 F.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 local G=Instance.new("Frame",D)
 G.AnchorPoint=Vector2.new(0.5,0.5)
 G.Size=UDim2.fromScale(1,1)
 G.BackgroundColor3=s.White
 G.BackgroundTransparency=1
 G.BorderSizePixel=0
 Instance.new("UICorner",G).CornerRadius=UDim.new(1,0)
 D.Parent=B
 A.circles[#A.circles+1]={H=D,S=F,F=G}
end

local C=Instance.new"TextLabel"
C.Name="PredictedPocketTarget"
C.AnchorPoint=Vector2.new(0.5,1)
C.Size=UDim2.fromOffset(58,16)
C.BackgroundColor3=r.PocketColor
C.BackgroundTransparency=0.05
C.BorderSizePixel=0
C.Font=Enum.Font.GothamBold
C.TextSize=9
C.TextColor3=Color3.fromRGB(10,16,25)
C.Text="TARGET"
C.Visible=false
C.ZIndex=51
C.Parent=B
Instance.new("UICorner",C).CornerRadius=UDim.new(0,5)
A.TargetTag=C
end

local function drawSegment(B,C,D,E,F)
 if not(B and C)then return end
 local G=A.usedL
 if G>=#A.segments then return end
 local H=C-B
 local I=H.Magnitude
 if I<1 or I>9000 then return end
 G+=1;A.usedL=G
 local J=A.segments[G]
 J.Visible=true
 J.Position=UDim2.fromOffset((B.X+C.X)*0.5,(B.Y+C.Y)*0.5)
 J.Size=UDim2.fromOffset(I,math.clamp(tonumber(E) or 2,1,5))
 J.Rotation=math.deg(math.atan2(H.Y,H.X))
 J.BackgroundColor3=D or s.White
 J.BackgroundTransparency=math.clamp(F or 0.12,0,1)
end

local function drawCircle(B,C,D,E,F,G)
 if not B then return end
 local H=A.usedC
 if H>=#A.circles then return end
 H+=1;A.usedC=H
 local I=A.circles[H]
 local J=math.clamp(C*2,4,800)
 I.H.Visible=true
 I.H.Position=UDim2.fromOffset(B.X,B.Y)
 I.H.Size=UDim2.fromOffset(J,J)
 I.S.Color=D or s.White
 I.S.Thickness=E or 2
 I.S.Transparency=math.clamp(G==nil and 0.12 or G,0,1)
 I.F.BackgroundColor3=D or s.White
 I.F.BackgroundTransparency=math.clamp(F==nil and 1 or F,0,1)
end

local function beginDraw()
 A.usedL=0
 A.usedC=0
end

local function endDraw()
 for B=A.usedL+1,#A.segments do A.segments[B].Visible=false end
 for B=A.usedC+1,#A.circles do A.circles[B].H.Visible=false end
end

-- Physics-sampled trajectory rendering. The worker publishes partial samples while
-- it advances a cloned simulation, so a long settle does not leave the preview blank.
local __jhPathCache={key=nil,paths=nil,finalSimulation=nil,busy=false,activeJob=0,activeKey=nil,jobSerial=0,generation=0,lastStarted=0,lastError=nil,errorWarned=false,failedKey=nil,failedAt=0}
local function __jhTraceError(message)
 __jhPathCache.lastError=tostring(message)
 _G.__JUANSHUB_TRACEERR=__jhPathCache.lastError
 if not __jhPathCache.errorWarned then
  warn("[JUAN'S HUB] Trajectory trace unavailable: "..__jhPathCache.lastError)
  __jhPathCache.errorWarned=true
 end
end
local function __jhTraceKey(matchState,simulation,cue,direction,power,spin)
 local shotIndex=matchState and (matchState.ShotIndex or matchState.Turn) or 0
 local cuePosition=cue and cue.Position or Vector2.zero
 spin=typeof(spin)=="Vector2" and spin or Vector2.zero
 return string.format("%s|%.3f|%.3f|%.6f|%.6f|%.3f|%.3f|%.3f",
  tostring(shotIndex),cuePosition.X,cuePosition.Y,direction.X,direction.Y,power,spin.X,spin.Y)
end
local function __jhResolvePhysicsStep()
 -- The supplied upstream 8 Ball Duels engine advances cloned shots with
 -- PoolPhysics.Step(simulation, 1/120). Prefer that exact, verified API.
 if k and type(k.Step)=="function" then return k.Step,"PoolPhysics.Step" end
 local names={"Step","StepSimulation","Advance","AdvanceSimulation","Tick"}
 for _,name in ipairs(names) do
  if m and type(m[name])=="function" then return m[name],"PoolStepper."..name end
  if k and type(k[name])=="function" then return k[name],"PoolPhysics."..name end
 end
 return nil,nil
end
local function __jhRunTrace(clone,direction,power,spin,stepFunction,publishPaths,isCurrentJob)
 if type(stepFunction)~="function" then return nil,nil,"PoolPhysics.Step is unavailable" end
 local paths={}
 local function recordPositions()
  if type(clone.Balls)~="table" then return end
  for ballId,ball in pairs(clone.Balls) do
   if type(ball)=="table" and typeof(ball.Position)=="Vector2" then
    local line=paths[ballId] or {}
    paths[ballId]=line
    local position=ball.Position
    -- Keep denser samples early so the first collision / cut is accurate on screen
    local minDelta = (#line < 12) and 0.015 or 0.03
    if #line==0 or (line[#line]-position).Magnitude>minDelta then
     if #line>=2 then
      local previous=line[#line]-line[#line-1]
      local nextDelta=position-line[#line]
      local cross=math.abs(previous.X*nextDelta.Y-previous.Y*nextDelta.X)
      -- Only collapse truly collinear points; keep curves and collisions
      if previous.Magnitude>1e-6 and previous:Dot(nextDelta)>0 and cross<0.0015*previous.Magnitude*nextDelta.Magnitude then
       line[#line]=position
      elseif #line<280 then
       line[#line+1]=position
      end
     elseif #line<280 then
      line[#line+1]=position
     end
    end
   end
  end
 end
 local function publish()
  if type(publishPaths)=="function" then pcall(publishPaths,paths) end
 end
 local function stillCurrent()
  return type(isCurrentJob)~="function" or isCurrentJob()
 end
 if not stillCurrent() then return nil,nil,"Trace superseded" end
 -- Capture the starting layout before Shoot changes ball velocities.
 recordPositions()
 publish()
 local shotOk,shotResult=pcall(k.Shoot,clone,direction,power,spin or Vector2.zero)
 if not shotOk or shotResult==false or shotResult==nil then return nil,nil,"PoolPhysics.Shoot failed: "..tostring(shotResult) end
 local previousEventCount=type(clone.Events)=="table" and #clone.Events or 0
 for tick=1,3600 do
  if not stillCurrent() then return nil,nil,"Trace superseded" end
  local stepOk,stepError=pcall(stepFunction,clone,1/120)
  -- PoolPhysics.Step is a side-effecting API; the upstream engine ignores its
  -- return value, so only a thrown error should abort this prediction.
  if not stepOk then return nil,nil,"Physics step failed: "..tostring(stepError) end
  local eventCount=type(clone.Events)=="table" and #clone.Events or 0
  -- Dense samples at the start of the shot (first contact / cut), then every other tick
  if tick<=80 or tick%2==0 or eventCount~=previousEventCount then
   recordPositions()
   previousEventCount=eventCount
   publish()
  end
  if clone.Settled then break end
  if tick%16==0 then
   task.wait()
  end
 end
 if not clone.Settled then return nil,nil,"Timed out waiting for the predicted shot to settle" end
 recordPositions()
 publish()
 if next(paths)==nil then return nil,nil,"Physics simulation settled but returned no ball-position samples" end
 return paths,clone
end
local function __jhRequestTrace(simulation,matchState,cue,direction,power,spin)
 local key=__jhTraceKey(matchState,simulation,cue,direction,power,spin)
 local cacheMatchesRequest=__jhPathCache.key==key and type(__jhPathCache.paths)=="table"
 local cachedPaths=cacheMatchesRequest and __jhPathCache.paths or nil
 local cachedSimulation=cacheMatchesRequest and __jhPathCache.finalSimulation or nil
 -- A trace belongs to one exact aim/power/spin input. Never reuse a previous
 -- direction's paths: doing so makes the line jump or appear to glitch.
 if __jhPathCache.busy then
  if __jhPathCache.activeKey==key then return cachedPaths,cachedSimulation end
  -- Supersede the old trace when the player changes aim.
  __jhPathCache.generation+=1
  __jhPathCache.activeJob=0
  __jhPathCache.activeKey=nil
  __jhPathCache.busy=false
  __jhPathCache.key=nil
  __jhPathCache.paths=nil
  __jhPathCache.finalSimulation=nil
 end
 if cacheMatchesRequest and cachedPaths then return cachedPaths,cachedSimulation end
 if __jhPathCache.failedKey==key and os.clock()-__jhPathCache.failedAt<1.5 then return cachedPaths,cachedSimulation end
 local stepFunction,stepName=__jhResolvePhysicsStep()
 if not stepFunction or type(k.Clone)~="function" or type(k.Shoot)~="function" then
  local function exports(module)
   local names={}
   if type(module)=="table" then
    for name,value in pairs(module) do if type(value)=="function" then names[#names+1]=tostring(name) end end
   end
   table.sort(names)
   return #names>0 and table.concat(names,", ") or "(none)"
  end
  __jhTraceError("Could not find the PoolPhysics trace API (expected PoolPhysics.Step, Clone and Shoot). Step API: "..tostring(stepName).."; PoolStepper exports: "..exports(m).."; PoolPhysics exports: "..exports(k))
  __jhPathCache.failedKey=key;__jhPathCache.failedAt=os.clock()
  return cachedPaths,cachedSimulation
 end
 local now=os.clock()
 -- No time throttle: renderGuides requests the newest aim each frame, and
 -- generation checks cancel superseded trace jobs.
 local cloneOk,clone=pcall(k.Clone,simulation)
 if not cloneOk or type(clone)~="table" then
  __jhTraceError("Could not clone the active PoolPhysics simulation: "..tostring(clone))
  __jhPathCache.failedKey=key;__jhPathCache.failedAt=os.clock()
  return cachedPaths,cachedSimulation
 end
 __jhPathCache.busy=true
 __jhPathCache.lastStarted=now
 __jhPathCache.jobSerial+=1
 local jobId=__jhPathCache.jobSerial
 __jhPathCache.activeJob=jobId
 __jhPathCache.activeKey=key
 local generation=__jhPathCache.generation
 local function publishPartial(paths)
  if __jhPathCache.activeJob==jobId and __jhPathCache.generation==generation then
   __jhPathCache.key=key
   __jhPathCache.paths=paths
   __jhPathCache.finalSimulation=nil
  end
 end
 task.spawn(function()
  local function isCurrentJob()
   return __jhPathCache.activeJob==jobId and __jhPathCache.generation==generation
  end
  local ok,paths,finalSimulation,traceError=pcall(__jhRunTrace,clone,direction,power,spin,stepFunction,publishPartial,isCurrentJob)
  if __jhPathCache.activeJob==jobId then
   __jhPathCache.busy=false
   __jhPathCache.activeJob=0
   __jhPathCache.activeKey=nil
   if __jhPathCache.generation==generation then
    if ok and type(paths)=="table" then
     __jhPathCache.key=key
     __jhPathCache.paths=paths
     __jhPathCache.finalSimulation=finalSimulation
     __jhPathCache.lastError=nil
     __jhPathCache.errorWarned=false
     __jhPathCache.failedKey=nil;__jhPathCache.failedAt=0
     _G.__JUANSHUB_TRACEERR=nil
    else
     if __jhPathCache.key==key then
      __jhPathCache.key=nil
      __jhPathCache.paths=nil
      __jhPathCache.finalSimulation=nil
     end
     __jhTraceError(ok and (traceError or "Physics trace did not settle") or tostring(paths))
     __jhPathCache.failedKey=key;__jhPathCache.failedAt=os.clock()
    end
   end
  end
 end)
 return cachedPaths,cachedSimulation
end
local function __jhRefreshTrajectoryCache()
 __jhPathCache.generation+=1
 __jhPathCache.activeJob=0
 __jhPathCache.activeKey=nil
 __jhPathCache.busy=false
 __jhPathCache.key=nil
 __jhPathCache.paths=nil
 __jhPathCache.finalSimulation=nil
 __jhPathCache.failedKey=nil
 __jhPathCache.failedAt=0
 __jhPathCache.lastStarted=0
 __jhPathCache.lastError=nil
 __jhPathCache.errorWarned=false
 _G.__JUANSHUB_TRACEERR=nil
end
-- Lynx / Kos style trajectory:
-- dual-layer glow (outer soft + inner bright core), long continuous paths,
-- bounce kinks get a ring, path end gets a rest ring, first contact gets a ghost ball dot.
local function drawTrajectoryPath(path,color,maxDistance,opts)
 if type(path)~="table" or #path<2 then return end
 opts=opts or {}
 local width=math.clamp(tonumber(r.TrajectoryLineWidth) or 3,1.5,7)
 local maxSegments=r.LowPerformance and 260 or 900
 local distanceLimit=math.clamp(tonumber(maxDistance) or tonumber(r.TrajectoryLength) or 400,20,2000)
 local travelled=0
 local screenPoints={}
 local worldTravel={0}
 for index=1,#path-1 do
  local fromPoint,toPoint=path[index],path[index+1]
  local delta=toPoint-fromPoint
  local segmentLength=delta.Magnitude
  if segmentLength>0.0004 then
   local shownLength=math.min(segmentLength,distanceLimit-travelled)
   local clippedEnd=fromPoint+delta.Unit*shownLength
   local a=tableToScreen(fromPoint)
   local b=tableToScreen(clippedEnd)
   if a then
    if #screenPoints==0 or (screenPoints[#screenPoints]-a).Magnitude>0.4 then
     screenPoints[#screenPoints+1]=a
     worldTravel[#worldTravel+1]=travelled
    end
   end
   if b then
    if #screenPoints==0 or (screenPoints[#screenPoints]-b).Magnitude>0.4 then
     screenPoints[#screenPoints+1]=b
     worldTravel[#worldTravel+1]=travelled+shownLength
    end
   end
   travelled+=shownLength
   if shownLength<segmentLength then break end
  end
 end
 if #screenPoints<2 then return end

 local coreColor=color or s.White
 local glowColor=Color3.new(
  math.clamp(coreColor.R*0.45+0.55,0,1),
  math.clamp(coreColor.G*0.45+0.55,0,1),
  math.clamp(coreColor.B*0.45+0.55,0,1)
 )

 -- Outer glow pass then bright core (premium hub look)
 for pass=1,2 do
  local passWidth=(pass==1) and (width+2.4) or width
  local passColor=(pass==1) and glowColor or coreColor
  local passAlpha=(pass==1) and 0.55 or 0.02
  for i=1,#screenPoints-1 do
   if A.usedL>=maxSegments then break end
   local a,b=screenPoints[i],screenPoints[i+1]
   if (b-a).Magnitude>=0.35 then
    drawSegment(a,b,passColor,passWidth,passAlpha)
   end
  end
 end

 -- Bounce markers: sharp direction changes along the path
 if not r.LowPerformance then
  for i=2,#path-1 do
   local prev=path[i]-path[i-1]
   local nxt=path[i+1]-path[i]
   if prev.Magnitude>0.08 and nxt.Magnitude>0.08 then
    local ang=math.acos(math.clamp(prev.Unit:Dot(nxt.Unit),-1,1))
    if ang>0.35 then -- ~20 degrees kink = cushion / collision
     local sp=tableToScreen(path[i])
     if sp then
      drawCircle(sp,math.max(3.2,width*0.9),coreColor,1.6,0.35,0.05)
     end
    end
   end
  end
 end

 -- Rest ring at the end of the drawn path
 local endScreen=screenPoints[#screenPoints]
 if endScreen then
  drawCircle(endScreen,math.max(5,width*1.35),coreColor,2.0,0.55,0.08)
 end

 -- Optional ghost / first-contact marker
 if opts.ghostWorld then
  local gp=tableToScreen(opts.ghostWorld)
  if gp then
   drawCircle(gp,math.max(7,width*2.1),coreColor,2.4,0.72,0)
   drawCircle(gp,math.max(2.4,width*0.7),Color3.new(1,1,1),1.2,0.15,0)
  end
 end
end

local function drawInstantAimLine(origin,direction,color,length)
 if not origin or not direction or direction.Magnitude<1e-5 then return end
 direction=direction.Unit
 length=math.clamp(tonumber(length) or 55,12,160)
 local tip=origin+direction*length
 local a,va=tableToScreen(origin)
 local b,vb=tableToScreen(tip)
 if a and b and (va or vb) and (b-a).Magnitude>1 then
  local w=math.clamp(tonumber(r.TrajectoryLineWidth) or 3,1.5,7)
  local c=color or Color3.fromRGB(0,245,255)
  drawSegment(a,b,Color3.new(c.R*0.5+0.5,c.G*0.5+0.5,c.B*0.5+0.5),w+2.2,0.5)
  drawSegment(a,b,c,w,0.08)
 end
end

local function getCue(simulation)
 if not simulation or type(simulation.Balls)~="table" then return nil end
 local cueId=i.CueBallNumber
 if type(k.CueNumber)=="function" then
  local ok,result=pcall(k.CueNumber,simulation)
  if ok and result~=nil then cueId=result end
 end
 return simulation.Balls[cueId]
end

local function isActive(B)return B and not B.Pocketed and not B.Sinking end

local function mySeat()
local B,C=pcall(function()
return o and o.GetState and o.GetState()
end)
if B and C then
if n and n.SeatOf then
local D,E=pcall(n.SeatOf,C,e.UserId)
if D and E then return E,C end
end
if C.Seats then
if C.Seats[1]==e.UserId then return 1,C end
if C.Seats[2]==e.UserId then return 2,C end
end
if C.Players then
for D,E in pairs(C.Players)do
local F=(type(E)=="table"and(E.UserId or E.Id))or E
if F==e.UserId then return D,C end
end
end
end
return nil,nil
end

local function isMyTurn()
local B,C=mySeat()
if not B or not C or C.Phase~="Playing"then return false end
return C.Turn==B,C,B
end

local function currentRules(input)
 return (u.Client and u.Client.Rules) or u.Rules or (input and input.Rules)
end

-- The match client owns the authoritative live objects. Its references can be
-- replaced between turns, so refresh them before planning and rendering.
local function refreshLiveState()
 local client=u.Client
 if type(client)~="table" then return end
 if type(client.Input)=="table" then u.Input=client.Input end
 if type(client.Rules)=="table" then u.Rules=client.Rules end
 local input=u.Input
 if type(input)=="table" then
  for _,field in ipairs({"Simulation","Hud","View"}) do
   local liveValue=client[field]
   if liveValue~=nil and input[field]~=liveValue then pcall(function() input[field]=liveValue end) end
  end
 end
end

local function liveReady(input,requireAiming)
 refreshLiveState()
 input=input or u.Input
 if not input or input~=u.Input then return false,"No live match input" end
 local seat,state=mySeat()
 if not seat or not state or state.Phase~="Playing" or state.Turn~=seat then
  return false,"Waiting for your active turn"
 end
 local simulation=input.Simulation
 if type(simulation)~="table" or simulation.Settled~=true then
  return false,"Waiting for the live simulation to settle"
 end
 if type(currentRules(input))~="table" then return false,"Waiting for live rules" end
 if requireAiming then
  if input.State~="Aiming" then return false,"Not in the aiming state" end
  local bindable=input.ShotBindable
  if not bindable or type(bindable.Fire)~="function" then return false,"Shot input is unavailable" end
 else
  if input.State~="Aiming" and input.State~="BallInHand" then return false,"Match input is not ready" end
 end
 if input.Pending==true or input.Covered==true then return false,"A shot is still pending" end
 for _,field in ipairs({"ShotQueue","PatchQueue"}) do
  local queue=input[field]
  if type(queue)=="table" and #queue>0 then return false,"Waiting for queued match updates" end
 end
 return true
end

local function getMyGroup()
if r.GroupOverride=="Solid"then return"Solid"end
if r.GroupOverride=="Stripe"then return"Stripe"end
local B,C=mySeat()
if B then
if C and C.Groups and C.Groups[B]then return C.Groups[B]end
local rules=currentRules(u.Input)
 if rules and rules.Groups and rules.Groups[B]then return rules.Groups[B]end
local D=u.Input and u.Input.Hud
if D and D.Groups and D.Groups[B]then return D.Groups[B]end
end
return nil
end

local function isBreak()
local B=u.Input and u.Input.Simulation
local C,D=mySeat()
return(currentRules(u.Input) and currentRules(u.Input).Phase=="Break")
or(D and D.RulesPhase=="Break")
or(D and D.Phase=="Break")
or(B and B.IsBreakShot)
end

local function isLegalFirst(B)
if not B or B==i.CueBallNumber then return false end
if isBreak()then return true end
local C=getMyGroup()
if not C then return B~=8 end

local D=u.Input and u.Input.Simulation
local E=0
if D and D.Balls then
local F,G=(C=="Solid"and 1 or 9),(C=="Solid"and 7 or 15)
for H=F,G do if isActive(D.Balls[H])then E+=1 end end
end
if E==0 then return B==8 end
if B==8 then return false end
if C=="Solid"then return B>=1 and B<=7 end
if C=="Stripe"then return B>=9 and B<=15 end
return false
end

local function getTargets(B)
local C={}
for D=1,15 do
local E=B.Balls[D]
if isActive(E)and isLegalFirst(D)then C[#C+1]=E end
end
local D=getMyGroup()
local E="Open Table"
if D=="Solid"then
E=(#C==1 and C[1].Number==8)and"8-Ball"or"Solids"
elseif D=="Stripe"then
E=(#C==1 and C[1].Number==8)and"8-Ball"or"Stripes"
end
return C,E
end















local B={best=nil,bestKey=nil,solving=false,makeable=0,total=0,lastError=nil,requestId=0,requestKey=nil,failedKey=nil,failedAt=0,validPlacement=nil}
local __jhPlannerDT=1/120
local __jhPlannerMaxCandidates=150
local __jhPlannerMaxEvaluations=42
local __jhPlannerBudget=18
local function __jhPlannerCopy(value,seen)
 if type(value)~="table" then return value end
 seen=seen or {};if seen[value] then return seen[value] end
 local result={};seen[value]=result
 for key,item in pairs(value) do result[key]=__jhPlannerCopy(item,seen) end
 return result
end
local function __jhSimActive(ball)
 return ball and not ball.Pocketed and not ball.Sinking and not ball.Destroyed
end
local function __jhSolverKey(simulation,matchState,seat,rules)
 if not simulation or type(simulation.Balls)~="table" then return nil end
 local liveSpin=u.Input and u.Input.Hud and u.Input.Hud.Spin
 local spinKey=typeof(liveSpin)=="Vector2" and string.format("%.3f:%.3f",liveSpin.X,liveSpin.Y) or "0:0"
 local parts={
  tostring(matchState and matchState.ShotIndex or 0),tostring(matchState and matchState.Turn or (rules and rules.Turn) or 0),
  tostring(matchState and matchState.Phase or (rules and rules.Phase) or ""),tostring(seat or 0),
  tostring(rules and rules.BallInHand),tostring(rules and rules.BehindHeadString),tostring(rules and rules.GameType),
  tostring(rules and rules.CallPocket),tostring(r.GroupOverride),tostring((matchState and matchState.Groups and matchState.Groups[seat]) or (rules and rules.Groups and rules.Groups[seat]) or ""),
  spinKey,
  tostring(simulation.Table),tostring(simulation.Modifiers)
 }
 for _,id in ipairs(simulation.Order or {}) do
  local ball=simulation.Balls[id]
  if ball then
   local position=ball.Position or Vector2.zero
   parts[#parts+1]=string.format("%s:%.3f:%.3f:%s:%s:%s",tostring(id),position.X,position.Y,tostring(ball.Pocketed),tostring(ball.Sinking),tostring(ball.Destroyed))
  end
 end
 return table.concat(parts,"|")
end
local function __jhPlannerClear(simulation,a,b,skipA,skipB,radius)
 local delta=b-a;local lengthSquared=delta:Dot(delta)
 if lengthSquared<1e-8 then return false end
 for _,id in ipairs(simulation.Order or {}) do
  local ball=simulation.Balls[id]
  if id~=skipA and id~=skipB and __jhSimActive(ball) then
   local t=math.clamp((ball.Position-a):Dot(delta)/lengthSquared,0,1)
   local minimum=(radius or i.BallRadius or 2)+(ball.Radius or i.BallRadius or 2)+0.002
   if (ball.Position-(a+delta*t)).Magnitude<minimum then return false end
  end
 end
 return true
end
local function __jhValidPlacement(simulation,rules,position)
 if not simulation or not rules or typeof(position)~="Vector2" then return false end
 if type(l.ClampPlacement)=="function" then
  local ok,clamped=pcall(l.ClampPlacement,rules,position)
  if not ok or typeof(clamped)~="Vector2" or (clamped-position).Magnitude>0.001 then return false end
 end
 local shapeOk,shape=pcall(k.GetTable,simulation)
 if not shapeOk or not shape then return false end
 if type(j.IsInsidePlayArea)=="function" then
  local ok,inside=pcall(j.IsInsidePlayArea,position,i.BallRadius,shape)
  if not ok or not inside then return false end
 end
 local cueId=(type(k.CueNumber)=="function" and k.CueNumber(simulation)) or i.CueBallNumber
 for _,id in ipairs(simulation.Order or {}) do
  local ball=simulation.Balls[id]
  if id~=cueId and __jhSimActive(ball) then
   if (position-ball.Position).Magnitude<(i.BallRadius or 2)+(ball.Radius or i.BallRadius or 2)+0.02 then return false end
  end
 end
 return true
end
B.validPlacement=__jhValidPlacement
local function powerLabel(power)
 if power<0.55 then return "SOFT" elseif power<0.68 then return "CTRL" elseif power<0.82 then return "MED" elseif power<0.95 then return "HARD" end
 return "MAX"
end
local function __jhPlannerLegalTarget(rules,simulation,id)
 if rules and rules.Phase=="Break" then return true end
 if r.GroupOverride~="Auto" then
  local ball=simulation.Balls[id]
  return ball and isLegalFirst(ball.Number or tonumber(id)) or false
 end
 if type(l.IsLegalFirstContact)=="function" then
  local ok,result=pcall(l.IsLegalFirstContact,rules,simulation,id)
  if ok then return result==true end
 end
 local ball=simulation.Balls[id]
 return ball and isLegalFirst(ball.Number or tonumber(id)) or false
end
local function __jhPlannerPower(distance)
 local physics=i.Physics or {}
 local deceleration=tonumber(physics.RollingDeceleration) or 20
 local minimum=tonumber(physics.MinShotSpeed) or 0
 local maximum=tonumber(physics.MaxShotSpeed) or 80
 local curve=math.max(tonumber(physics.PowerCurve) or 1,0.1)
 local inputMinimum=(i.Input and tonumber(i.Input.MinimumPower)) or 0.08
 local speed=math.sqrt(math.max(2*deceleration*math.max(distance+5,1),0))
 local normalized=maximum>minimum and math.clamp((speed-minimum)/(maximum-minimum),0,1) or 1
 return math.clamp(normalized^(1/curve),inputMinimum,1)
end
local function __jhBuildCandidates(simulation,rules,shouldCancel,yieldWork)
 local cueId=(type(k.CueNumber)=="function" and k.CueNumber(simulation)) or i.CueBallNumber
 local cue=simulation.Balls[cueId]
 if not cue then return {} end
 local shape=k.GetTable(simulation)
 local pockets=j.GetPockets(shape)
 local radius=i.BallRadius or 2
 local liveSpin=(u.Input and u.Input.Hud and typeof(u.Input.Hud.Spin)=="Vector2") and u.Input.Hud.Spin or Vector2.zero
 local placements={{position=cue.Position,placement=nil}}
 if rules.BallInHand then
  for _,x in ipairs({-.62,-.25,.2,.6}) do
   for _,yValue in ipairs({-.55,0,.55}) do
    local proposed=Vector2.new(shape.HalfWidth*x,shape.HalfHeight*yValue)
    local pos=proposed
    if type(l.ClampPlacement)=="function" then
     local ok,value=pcall(l.ClampPlacement,rules,proposed)
     if ok and typeof(value)=="Vector2" then pos=value end
    end
    if __jhValidPlacement(simulation,rules,pos) then placements[#placements+1]={position=pos,placement=pos} end
   end
  end
 end
 local proposals={}
 local function propose(origin,direction,target,pocket,distance,rank,kind,override)
  if direction.Magnitude<1e-5 then return end
  local force=override or __jhPlannerPower(distance)
  proposals[#proposals+1]={direction=direction.Unit,power=math.clamp(force,(i.Input and i.Input.MinimumPower) or 0.08,1),spin=Vector2.zero,
   target=target,call=pocket and pocket.Id or nil,pocket=pocket,
   placement=rules.BallInHand and origin or nil,rank=rank or 0,kind=kind or "DIRECT"}
 end
 local wx=shape.HalfWidth-radius
 local wy=shape.HalfHeight-radius
 local operations=0
 for _,placement in ipairs(placements) do
  local origin=placement.position
  if not rules.BallInHand or __jhValidPlacement(simulation,rules,origin) then
   for _,id in ipairs(simulation.Order or {}) do
    local ball=simulation.Balls[id]
    if id~=cueId and __jhSimActive(ball) then
     local legal=__jhPlannerLegalTarget(rules,simulation,id)
     if legal then
      for pocketIndex,pocket in ipairs(pockets) do
       operations+=1
       if operations%18==0 then yieldWork() end
       if shouldCancel() then return {} end
       local pocketPoint=pocket.BowlCentre or pocket.MouthCentre or pocket.Centre or pocket.Position
       if typeof(pocketPoint)=="Vector2" then
        local out=pocketPoint-ball.Position
        if out.Magnitude>0.01 then
         local ghost=ball.Position-out.Unit*(radius+(ball.Radius or radius))
         local approach=ghost-origin
         local cut=approach.Magnitude>0.01 and approach.Unit:Dot(out.Unit) or 0
         if cut>0.12 and j.IsInsidePlayArea(ghost,radius*0.1,shape)
          and __jhPlannerClear(simulation,origin,ghost,cueId,id,radius)
          and __jhPlannerClear(simulation,ball.Position,pocketPoint,cueId,id,radius) then
          propose(origin,approach,id,pocket,approach.Magnitude+out.Magnitude/(cut*cut),200*cut,"DIRECT")
         end
         for _,image in ipairs({Vector2.new(2*wx-ghost.X,ghost.Y),Vector2.new(-2*wx-ghost.X,ghost.Y),
          Vector2.new(ghost.X,2*wy-ghost.Y),Vector2.new(ghost.X,-2*wy-ghost.Y)}) do
          local kick=image-origin
          if kick.Magnitude>0.01 then propose(origin,kick,id,pocket,kick.Magnitude+out.Magnitude,90,"KICK") end
         end
         for _,image in ipairs({Vector2.new(2*wx-pocketPoint.X,pocketPoint.Y),Vector2.new(-2*wx-pocketPoint.X,pocketPoint.Y),
          Vector2.new(pocketPoint.X,2*wy-pocketPoint.Y),Vector2.new(pocketPoint.X,-2*wy-pocketPoint.Y)}) do
          local bank=image-ball.Position
          if bank.Magnitude>0.01 then
           local contact=ball.Position-bank.Unit*(radius+(ball.Radius or radius))
           local incoming=contact-origin
           local angle=incoming.Magnitude>0.01 and incoming.Unit:Dot(bank.Unit) or 0
           if angle>0.2 and j.IsInsidePlayArea(contact,radius*0.1,shape) and __jhPlannerClear(simulation,origin,contact,cueId,id,radius) then
            propose(origin,incoming,id,pocket,incoming.Magnitude+bank.Magnitude/(angle*angle),80*angle,"BANK")
           end
          end
         end
        end
       end
      end
      local direct=ball.Position-origin
      if direct.Magnitude>0.01 and __jhPlannerClear(simulation,origin,ball.Position,cueId,id,radius) then
       local tangent=Vector2.new(-direct.Y,direct.X).Unit
       propose(origin,direct,id,nil,direct.Magnitude,-12,"SAFETY",0.18)
       propose(origin,direct,id,nil,direct.Magnitude,-18,"SAFETY",0.42)
       propose(origin,direct+tangent*(radius*0.75),id,nil,direct.Magnitude,-28,"SAFETY",0.24)
       propose(origin,direct-tangent*(radius*0.75),id,nil,direct.Magnitude,-28,"SAFETY",0.24)
      end
     end
    end
   end
   if isBreak() then
    local nearest,nearestDistance=nil,math.huge
    for _,id in ipairs(simulation.Order or {}) do
     local ball=simulation.Balls[id]
     if id~=cueId and __jhSimActive(ball) then
      local distance=(ball.Position-origin).Magnitude
      if distance<nearestDistance then nearest,nearestDistance=ball,distance end
     end
    end
    if nearest and nearestDistance>0.01 then
     local direction=(nearest.Position-origin).Unit
     for _,offset in ipairs({0,.01,-.01,.03,-.03}) do
      local c,sn=math.cos(offset),math.sin(offset)
      local rotated=Vector2.new(direction.X*c-direction.Y*sn,direction.X*sn+direction.Y*c)
      proposals[#proposals+1]={direction=rotated,power=1,spin=liveSpin,target=nearest.Number or nearest.Id,placement=rules.BallInHand and origin or nil,rank=1000,kind="BREAK"}
     end
    end
   end
  end
 end
 table.sort(proposals,function(a,b) return a.rank>b.rank end)
 local proposalBuckets={DIRECT={},KICK={},BANK={},SAFETY={},BREAK={}}
 for _,proposal in ipairs(proposals) do
  local bucket=proposalBuckets[proposal.kind or "DIRECT"] or proposalBuckets.DIRECT
  bucket[#bucket+1]=proposal
 end
 local mixedProposals={}
 local proposalKinds={"DIRECT","BANK","KICK","SAFETY","BREAK"}
 local proposalIndex=1
 while true do
  local added=false
  for _,kind in ipairs(proposalKinds) do
   local proposal=proposalBuckets[kind][proposalIndex]
   if proposal then mixedProposals[#mixedProposals+1]=proposal;added=true end
  end
  if not added then break end
  proposalIndex+=1
 end
 proposals=mixedProposals
 local candidates,seen={},{}
 local function add(proposal,power,angle,spin)
  if #candidates>=__jhPlannerMaxCandidates then return end
  angle=angle or 0
  local co,si=math.cos(angle),math.sin(angle)
  local direction=Vector2.new(proposal.direction.X*co-proposal.direction.Y*si,proposal.direction.X*si+proposal.direction.Y*co)
  local candidate={direction=direction,power=math.clamp(power,(i.Input and i.Input.MinimumPower) or 0.08,1),spin=spin or proposal.spin or liveSpin,
   target=proposal.target,call=proposal.call,pocket=proposal.pocket,placement=proposal.placement,kind=proposal.kind}
  local pos=candidate.placement or cue.Position
  local key=string.format("%s:%.4f:%.4f:%.3f:%.2f:%.2f:%.2f:%.2f",tostring(candidate.call),direction.X,direction.Y,candidate.power,candidate.spin.X,candidate.spin.Y,pos.X,pos.Y)
  if not seen[key] then seen[key]=true;candidates[#candidates+1]=candidate end
 end
 local baselineCount=math.min(28,__jhPlannerMaxCandidates)
 for index,proposal in ipairs(proposals) do
  if shouldCancel() then break end
  add(proposal,proposal.power)
  if #candidates>=baselineCount then break end
  if index%24==0 then yieldWork() end
 end
 -- First evaluate a broad set of unique lines. Only then spend the remaining
 -- budget on power and spin brackets for the highest-ranked direct/bank/kick shots.
 for index,proposal in ipairs(proposals) do
  if shouldCancel() or #candidates>=__jhPlannerMaxCandidates or index>10 then break end
  if proposal.call then
   add(proposal,math.clamp(proposal.power*1.2,0.1,1))
   add(proposal,math.clamp(proposal.power*0.8,0.1,1))
   for _,power in ipairs({0.25,0.5,0.75,1}) do add(proposal,power) end
   for _,spin in ipairs({Vector2.new(0,0.4),Vector2.new(0,-0.4),Vector2.new(0.4,0),Vector2.new(-0.4,0)}) do
    add(proposal,proposal.power,0,spin)
   end
  end
  if index%4==0 then yieldWork() end
 end
 return candidates
end
local function __jhPlannerLeaveScore(simulation,rules,cueId)
 local cue=simulation.Balls[cueId]
 if not __jhSimActive(cue) then return 0 end
 local shapeOk,shape=pcall(k.GetTable,simulation)
 if not shapeOk or not shape then return 0 end
 local pocketOk,pockets=pcall(j.GetPockets,shape)
 if not pocketOk or type(pockets)~="table" then return 0 end
 local radius=i.BallRadius or 2
 local best=0
 for _,id in ipairs(simulation.Order or {}) do
  local ball=simulation.Balls[id]
  if id~=cueId and __jhSimActive(ball) and __jhPlannerLegalTarget(rules,simulation,id) then
   for _,pocket in ipairs(pockets) do
    local point=pocket.BowlCentre or pocket.MouthCentre or pocket.Centre or pocket.Position
    if typeof(point)=="Vector2" then
     local out=point-ball.Position
     if out.Magnitude>0.01 then
      local axis=out.Unit
      local ghost=ball.Position-axis*(radius+(ball.Radius or radius))
      local approach=ghost-cue.Position
      if approach.Magnitude>0.01 and approach.Unit:Dot(axis)>0.18
       and __jhPlannerClear(simulation,cue.Position,ghost,cueId,id,radius)
       and __jhPlannerClear(simulation,ball.Position,point,cueId,id,radius) then
       local distanceFactor=1-math.clamp(approach.Magnitude/math.max((i.PlayWidth or 100)*0.95,1),0,1)
       local score=approach.Unit:Dot(axis)*0.72+distanceFactor*0.28
       if score>best then best=score end
      end
     end
    end
   end
  end
 end
 return math.clamp(best,0,1)
end
local function __jhSimulateCandidate(base,rules,shot,jobId,deadline,seat,key)
 if not k.Clone or not k.Shoot or not l.BeginShot or not l.ResolveShot then return nil end
 local cloneOk,simulation=pcall(k.Clone,base)
 if not cloneOk or type(simulation)~="table" then return nil end
 local match=__jhPlannerCopy(rules)
 local cueId=(type(k.CueNumber)=="function" and k.CueNumber(simulation)) or i.CueBallNumber
 if shot.placement then
  if not rules.BallInHand or not __jhValidPlacement(simulation,rules,shot.placement) then return nil end
  local cue=simulation.Balls[cueId]
  if not cue then return nil end
  cue.Position=shot.placement;cue.Pocketed=false;cue.Sinking=false;cue.Destroyed=false
 end
 local contextOk,context=pcall(l.BeginShot,match,simulation)
 if not contextOk or type(context)~="table" then return nil end
 context.CalledPocket=shot.call
 local shotOk,shotResult=pcall(k.Shoot,simulation,shot.direction,shot.power,shot.spin or Vector2.zero)
 if not shotOk or shotResult==false or shotResult==nil then return nil end
 local stepFunction=__jhResolvePhysicsStep()
 if type(stepFunction)~="function" then error("PoolPhysics.Step is unavailable for rule-resolved shot simulation") end
 local settled=false
 for tick=1,3600 do
  if B.requestId~=jobId or os.clock()>=deadline then return nil end
  local stepOk,stepError=pcall(stepFunction,simulation,__jhPlannerDT)
  if not stepOk then error("Physics simulation step failed: "..tostring(stepError)) end
  if simulation.Settled then settled=true;break end
  if tick%64==0 then task.wait() end
 end
 if not settled then return nil end
 local resolveOk,result=pcall(l.ResolveShot,match,simulation,context)
 if not resolveOk or type(result)~="table" then return nil end
 local cue=simulation.Balls[cueId]
 local cuePotted=not cue or cue.Pocketed or cue.Sinking
 local targetId=shot.target
 local target=targetId and simulation.Balls[targetId] or nil
 local targetPotted=target and (target.Pocketed or target.Sinking) or false
 local eight=simulation.Balls[8]
 local eightPotted=eight and (eight.Pocketed or eight.Sinking) or false
 local pottedSet,pots,wrong={},0,0
 for _,id in result.Potted or {} do
  pottedSet[id]=true
  if id~=cueId then
   local groupOk,group=pcall(l.GetGroup,rules,rules.Turn)
   if not groupOk or group==nil then groupOk,group=pcall(l.GetGroup,match,rules.Turn) end
   local moneyOk,money=pcall(l.MoneyBall,rules)
   local nineOk,isNine=pcall(l.IsNineBall,rules)
   local ballGroupOk,ballGroup=pcall(i.GetGroup,id)
   if not (nineOk and isNine) and groupOk and group and moneyOk and id~=money and ballGroupOk and ballGroup~=group then wrong+=1
   else pots+=1 end
  end
 end
 local legal=result.Legal==true
 local leave=__jhPlannerLeaveScore(simulation,match,cueId)
 local score
 if result.Winner and result.Winner~=rules.Turn then score=-100000
 elseif result.Winner==rules.Turn then score=100000
 elseif not legal then score=-12000+pots*350
 else
  score=pots*1350+leave*520+(result.Continues and 450 or 0)-shot.power*18-wrong*1250
  if targetPotted then score+=420 elseif targetId then score-=80 end
  if shot.kind=="SAFETY" and pots==0 then score+=leave*220 end
 end
 if cuePotted then score-=50000 end
 if result.WrongPocket then score-=2500 end
 return {shot=shot,score=score,result=result,simulation=simulation,cuePotted=cuePotted,targetPotted=targetPotted,
  eightPotted=eightPotted,pots=pots,wrong=wrong,leave=leave,legal=legal,cueRest=(not cuePotted and cue.Position) or nil,
  targetPosition=target and target.Position or nil,potted=pottedSet}
end
function B.compute(force)
 refreshLiveState()
 local input=u.Input
 local ready=liveReady(input,false)
 if not ready then return nil end
 local simulation=input and input.Simulation
 if not simulation or not simulation.Settled then return nil end
 refreshPocketGeometry(simulation)
 local cue=getCue(simulation)
 if not (cue and isActive(cue)) then return nil end
 local seat,matchState=mySeat()
 local rules=currentRules(input)
 if type(rules)~="table" then B.lastError="Waiting for live PoolRules state";return nil end
 local key=__jhSolverKey(simulation,matchState,seat,rules)
 if not key then return nil end
 if B.best and B.bestKey==key and not force then return B.best end
 if B.solving and B.requestKey==key then return nil end
 if not force and B.failedKey==key and os.clock()-B.failedAt<1.1 then return nil end
 B.requestId+=1
 local jobId=B.requestId
 B.requestKey=key
 B.solving=true
 B.best=nil;B.bestKey=nil;B.lastError=nil;B.total=0;B.makeable=0
 local deadline=os.clock()+__jhPlannerBudget
 task.spawn(function()
  local ok,best,evaluated,total=pcall(function()
   if type(l.ResolveShot)~="function" then error("PoolRules.ResolveShot is unavailable; refusing unverified shot recommendations") end
   local function cancelled()
    if B.requestId~=jobId or u.Input~=input then return true end
    local currentSeat,currentState=mySeat()
    local activeRules=currentRules(input)
    return __jhSolverKey(input.Simulation,currentState,currentSeat,activeRules)~=key
   end
   local function yieldWork()
    if cancelled() then error("Planner request superseded") end
    task.wait()
   end
   local candidates=__jhBuildCandidates(simulation,rules,cancelled,yieldWork)
   if cancelled() then error("Planner request superseded") end
   local totalCandidates=#candidates
   B.total=totalCandidates
   local bestRecord=nil
   local checked=0
   for index,shot in ipairs(candidates) do
    if checked>=__jhPlannerMaxEvaluations or os.clock()>=deadline or cancelled() then break end
    local result=__jhSimulateCandidate(simulation,rules,shot,jobId,deadline,seat,key)
    checked+=1
    if result and result.legal and not result.cuePotted and (not result.result.Winner or result.result.Winner==rules.Turn) then
     local targetBall=shot.target and simulation.Balls[shot.target] or nil
     local pocket=shot.pocket
     local kind=shot.kind=="BANK" and "⚡ BANK" or (shot.kind=="KICK" and "⚡ KICK" or (shot.kind=="SAFETY" and "🛡 Safety" or (shot.kind=="BREAK" and "⚡ BREAK" or "⚡ DIRECT")))
     local pocketPoint=pocket and (pocket.BowlCentre or pocket.MouthCentre or pocket.Centre or pocket.Position)
     local ghost=nil
     if targetBall and typeof(pocketPoint)=="Vector2" then
      local pocketDirection=pocketPoint-targetBall.Position
      if pocketDirection.Magnitude>0.001 then ghost=targetBall.Position-pocketDirection.Unit*(i.BallDiameter or (i.BallRadius or 2)*2) end
     end
     local candidate={Dir=shot.direction,Power=shot.power,Spin=shot.spin or Vector2.zero,Ball=targetBall,Pocket=pocket,
      Ghost=ghost,CosCut=0,Score=result.score,Scratch=result.cuePotted,Dist=targetBall and (targetBall.Position-cue.Position).Magnitude or 0,
      Kind=kind,PowerLabel=powerLabel(shot.power),Placement=shot.placement,SimResult={TargetPotted=result.targetPotted,CuePotted=result.cuePotted,
       EightPotted=result.eightPotted,MyPotted=result.pots,LeaveScore=result.leave,CueRest=result.cueRest,
       TargetBallNumber=targetBall and targetBall.Number or shot.target,TargetBallPosition=result.targetPosition,
       Legal=result.legal,Winner=result.result.Winner,Continues=result.result.Continues,Potted=result.result.Potted,WrongPocket=result.result.WrongPocket},
      Legal=result.legal,Evaluated=checked,PlannerCandidate=shot}
     if not bestRecord or candidate.Score>bestRecord.Score then bestRecord=candidate end
     if candidate.Score>=100000 then break end
    end
    if index%2==0 then task.wait() end
   end
   return bestRecord,checked,totalCandidates
  end)
  if B.requestId~=jobId then return end
  B.solving=false
  if ok then
   local currentSeat,currentState=mySeat()
   local activeRules=currentRules(u.Input)
   local currentKey=u.Input and __jhSolverKey(u.Input.Simulation,currentState,currentSeat,activeRules)
   if currentKey==key then
    B.best=best
    B.bestKey=best and key or nil
    B.makeable=best and evaluated or 0
    B.total=total or B.total
    B.lastError=best and nil or "No legal simulated shot found in the current search budget"
    if not best then B.failedKey=key;B.failedAt=os.clock() else B.failedKey=nil;B.failedAt=0 end
   end
  else
   local message=tostring(best)
   if not string.find(message,"superseded",1,true) then B.lastError=message;B.failedKey=key;B.failedAt=os.clock() end
  end
 end)
 return nil
end

local aa
local ab={}

function ab.aimAnimating()return aa~=nil end

function ab.aimSmooth(ac,ad)
local ae=u.Input
if not ae then return false end
local af=ae.Direction
if not af or af.Magnitude<1e-4 then ae.Direction=ac;return true end
af=af.Unit
local ag=ac.Unit
local ah=math.clamp(af:Dot(ag),-1,1)
local ai=math.acos(ah)
if ai<1e-4 then ae.Direction=ag;return true end
aa={
base=math.atan2(af.Y,af.X),
turn=(af.X*ag.Y-af.Y*ag.X)>=0 and 1 or-1,
total=ai,
t0=os.clock(),
dur=math.max(ad or 0.28,0.06),
}
ae.AimLocked=true
return true
end

function ab.canShoot()
 local input=u.Input
 if not input then return false,"No match" end
 return liveReady(input,true)
end

function ab.aimAt(ac,ad)
local ae=u.Input
if not ae then return false end
ae.Direction=ac
if ad then
ae.AimLocked=true
if ae.Mouse and ae.Mouse.mouseViewport then
ae.AimAnchor=ae.Mouse.mouseViewport
end
end
return true
end

function ab.releaseAim()
local ac=u.Input
if not ac then return end
ac.AimLocked=false
ac.AimAnchor=nil
end

function ab.fire(direction,power,plannedSpin)
 local input=u.Input
 if not input or not input.ShotBindable then return false,"no input" end
 -- Hard turn gate: never fire on opponent turn or mid-simulation
 local myTurn,matchState,seat=isMyTurn()
 if not myTurn then return false,"Not your turn" end
 if not matchState or matchState.Phase~="Playing" then return false,"Match not in Playing phase" end
 if input.State~="Aiming" then return false,"Not aiming" end
 if input.Pending==true or input.Covered==true then return false,"Shot still pending" end
 local sim=input.Simulation
 if type(sim)~="table" or sim.Settled~=true then return false,"Simulation not settled" end
 local canShoot,reason=ab.canShoot()
 if not canShoot then return false,reason end
 if not getCue(sim) then return false,"no cue" end
 if typeof(direction)~="Vector2" or direction.Magnitude<1e-4 then return false,"invalid shot direction" end
 direction=direction.Unit
 power=math.clamp(tonumber(power) or 0,0,1)
 local spin=(typeof(plannedSpin)=="Vector2" and plannedSpin) or ((input.Hud and input.Hud.Spin) or Vector2.zero)
 if input.Hud and typeof(plannedSpin)=="Vector2" then
  local applied=false
  if q and type(q.SetSpin)=="function" then applied=pcall(q.SetSpin,input.Hud,spin) end
  if not applied then pcall(function()input.Hud.Spin=spin end) end
 end
 -- Final re-check right before bindable fire
 myTurn=isMyTurn()
 if not myTurn or u.Input~=input or input.State~="Aiming" then return false,"Turn changed before fire" end
 input.Power=0
 input.CanPlaceCueBall=false
 if q and q.SetPower and input.Hud then pcall(q.SetPower,input.Hud,0) end
 input.ShotBindable:Fire(direction,math.clamp(power,0,1),spin)
 return true
end

function ab.shootBest()
 local input=u.Input
 if not input then return false,"No match" end
 if input.State=="BallInHand" then return ab.placeBest() end
 if input.State~="Aiming" then return false,"Not aiming" end
 local function announce(best)
  local label=best.Kind=="🛡 Safety" and "Safety" or (best.Ball and string.format("Ball %d",best.Ball.Number) or "Shot")
  x("⚡ Almighty",string.format("%s • %d%% [%s]",label,math.floor(best.Power*100),best.PowerLabel or "MAX"),s.Almighty)
 end
 local best=B.compute(false)
 if best then
  if not best.SimResult or best.SimResult.Legal~=true or best.SimResult.CuePotted then return false,"Planner rejected the shot as illegal or unsafe" end
  ab.aimAt(best.Dir)
  local fired,reason=ab.fire(best.Dir,best.Power,best.Spin)
  if fired then announce(best) end
  return fired,reason
 end
 if B.manualPending then return false,"Shot planning is already in progress" end
 if not B.solving then B.compute(true) end
 local requestKey=B.requestKey
 B.manualPending=true
 task.spawn(function()
  local ok,err=pcall(function()
   local started=os.clock()
   while B.solving and B.requestKey==requestKey and os.clock()-started<20 do task.wait(0.04) end
   if input~=u.Input or input.State~="Aiming" or not isMyTurn() then return end
   local planned=B.best
   if not planned or B.bestKey~=requestKey or not planned.Ball or not isActive(planned.Ball) then return end
   if not planned.SimResult or planned.SimResult.Legal~=true or planned.SimResult.CuePotted then return end
   if planned.Kind~="🛡 Safety" and not planned.SimResult.TargetPotted then return end
   ab.aimSmooth(planned.Dir,0.24)
   local aimStarted=os.clock()
   while ab.aimAnimating() and os.clock()-aimStarted<0.8 do task.wait(0.02) end
   if input~=u.Input or input.State~="Aiming" or B.bestKey~=requestKey then return end
   local fired=ab.fire(planned.Dir,planned.Power,planned.Spin)
   if fired then announce(planned) end
  end)
  B.manualPending=false
  if not ok then warn("[JUAN'S HUB] Manual planner action: "..tostring(err)) end
 end)
 return true,"Planner started; it will fire only after a current legal result is verified"
end

function ab.lockBest()
 local input=u.Input
 if not input or input.State~="Aiming" then return false,"Not aiming" end
 local best=B.compute(false)
 if best then ab.aimAt(best.Dir,true);task.delay(0.8,ab.releaseAim);return true end
 if B.manualLockPending then return false,"Planner is already evaluating" end
 if not B.solving then B.compute(true) end
 local requestKey=B.requestKey
 B.manualLockPending=true
 task.spawn(function()
  local started=os.clock()
  while B.solving and B.requestKey==requestKey and os.clock()-started<20 do task.wait(0.04) end
  if input==u.Input and input.State=="Aiming" and B.best and B.bestKey==requestKey then
   ab.aimAt(B.best.Dir,true);task.delay(0.8,ab.releaseAim)
  end
  B.manualLockPending=false
 end)
 return true,"Planner started"
end

function ab.placeBest(onFinished)
 local input=u.Input
 if not input or input.State~="BallInHand" then return false,"No BIH" end
 local rules=currentRules(input)
 if not rules or not rules.BallInHand then return false,"Game rules do not report cue-ball-in-hand" end
 local function finish(success,message)
  if type(onFinished)=="function" then pcall(onFinished,success,message) end
 end
 local function applyPlacement(best,requestKey)
  if input~=u.Input or input.State~="BallInHand" then finish(false,"Ball-in-hand state changed");return false end
  local position=best and best.Placement
  if typeof(position)~="Vector2" or not __jhValidPlacement(input.Simulation,rules,position) then
   finish(false,"Planner did not find a rule-valid placement");return false
  end
  local cue=getCue(input.Simulation)
  if not cue then finish(false,"Cue ball is unavailable");return false end
  cue.Position=position;cue.Pocketed=false;cue.Sinking=false
  if input.View and viewController and type(viewController.SetBall)=="function" then
   pcall(viewController.SetBall,input.View,cue.Number or i.CueBallNumber,position)
  elseif input.View and g:FindFirstChild("PoolViewController") then
   local ok,view=pcall(require,g.PoolViewController)
   if ok and view and type(view.SetBall)=="function" then pcall(view.SetBall,input.View,cue.Number or i.CueBallNumber,position) end
  end
  input.Dragging=false;input.CanPlaceCueBall=false
  if p and type(p.SetState)=="function" then
   local stateOk=pcall(p.SetState,input,"Aiming")
   if not stateOk then input.State="Aiming" end
  else input.State="Aiming" end
  B.requestId+=1;B.solving=false;B.requestKey=nil;B.best=nil;B.bestKey=nil;B.failedKey=nil
  x("🧲 Placed",string.format("(%.1f, %.1f)",position.X,position.Y),s.Good)
  task.defer(function()task.wait(0.05);if u.Input==input and input.State=="Aiming" then B.compute(true) end end)
  finish(true,"Cue ball placed")
  return true
 end
 local currentBest=B.compute(false)
 if currentBest and typeof(currentBest.Placement)=="Vector2" then return applyPlacement(currentBest,B.bestKey) end
 if not B.solving then B.compute(true) end
 local requestKey=B.requestKey
 if not B.solving and not B.best then
  finish(false,B.lastError or "No placement plan found")
  return false,B.lastError or "No placement plan found"
 end
 task.spawn(function()
  local started=os.clock()
  while B.solving and B.requestKey==requestKey and os.clock()-started<20 do task.wait(0.04) end
  if input~=u.Input or input.State~="BallInHand" then finish(false,"Ball-in-hand state changed");return end
  if B.best and B.bestKey==requestKey then applyPlacement(B.best,requestKey)
  else finish(false,B.lastError or "No rule-valid placement found") end
 end)
 return true,"Planner is finding a legal cue-ball position"
end

local __jhLastManualSpinPreset=r.SpinPreset or "Center"
function ab.setSpin(ac)
if ac~="Random" then __jhLastManualSpinPreset=ac end
local ad=u.Input
if not(ad and ad.Hud)then return end
local ae=Vector2.zero
if ac=="Follow"then ae=Vector2.new(0,0.7)
elseif ac=="Draw"then ae=Vector2.new(0,-0.7)
elseif ac=="Left"then ae=Vector2.new(-0.7,0)
elseif ac=="Right"then ae=Vector2.new(0.7,0)end
r.SpinPreset=ac
if q and q.SetSpin then
pcall(q.SetSpin,ad.Hud,ae)
end
if v.SpinBtns then
for af,ag in pairs(v.SpinBtns)do
ag.BackgroundColor3=(af==ac)and s.Accent or s.BgSub
ag.TextColor3=(af==ac)and s.Bg or s.Text
end
end
end

local __jhRandomSpinTurnKey=nil
local __jhSpinRandom=Random.new()
local function __jhRandomSpinStep()
 local input=u.Input
 if input and (input.State=="Simulating" or (input.Simulation and input.Simulation.Settled==false)) then
  __jhRandomSpinTurnKey=nil
  return
 end
 if not r.RandomSpin then return end
 if not(input and input.State=="Aiming" and input.Hud)then return end
 local isTurn,matchState=isMyTurn()
 if not isTurn or not matchState then __jhRandomSpinTurnKey=nil;return end
 local cue=getCue(input.Simulation)
 local cuePosition=cue and cue.Position or Vector2.zero
 local shotKey=string.format("%s:%s:%.2f:%.2f",tostring(matchState.ShotIndex or matchState.Turn or 0),tostring(matchState.Turn or 0),cuePosition.X,cuePosition.Y)
 if shotKey==__jhRandomSpinTurnKey then return end
 -- Claim this shot key before calling the HUD API so an error cannot cause per-frame rerolls.
 __jhRandomSpinTurnKey=shotKey
 local strength=math.clamp(tonumber(r.RandomSpinStrength) or 0,0,100)/100
 local angle=__jhSpinRandom:NextNumber(0,math.pi*2)
 local radius=0.7*strength*math.sqrt(__jhSpinRandom:NextNumber())
 local spin=Vector2.new(math.cos(angle)*radius,math.sin(angle)*radius)
 local applied=false
 if q and type(q.SetSpin)=="function" then applied=pcall(q.SetSpin,input.Hud,spin) end
 if not applied then applied=pcall(function()input.Hud.Spin=spin end) end
 if applied then
  r.SpinPreset="Random"
  if v.SpinBtns then
   for _,button in pairs(v.SpinBtns)do
    button.BackgroundColor3=s.BgSub
    button.TextColor3=s.Text
   end
  end
 else
  warn("[JUAN'S HUB] Random Spin could not be applied through PoolHudRenderer.SetSpin or Hud.Spin.")
 end
end




local ac=Instance.new"Frame"
ac.Name="Toasts"
ac.AnchorPoint=Vector2.new(0.5,0)
ac.Position=UDim2.new(0.5,0,0,60)
ac.Size=UDim2.new(0,320,0,180)
ac.BackgroundTransparency=1
ac.Parent=Instance.new"Folder"

local ad={}
x=function(ae,af,ag)
if not v.Gui then return end
local ah=Instance.new"Frame"
ah.BackgroundColor3=s.BgCard;ah.BorderSizePixel=0
ah.Size=UDim2.new(1,0,0,48);ah.BackgroundTransparency=1;ah.Parent=ac
Instance.new("UICorner",ah).CornerRadius=UDim.new(0,10)
local ai=Instance.new("UIStroke",ah);ai.Color=ag or s.Accent;ai.Transparency=0.35;ai.Thickness=1.2

local E=Instance.new("Frame",ah)
E.Size=UDim2.new(0,4,1,-12);E.Position=UDim2.new(0,8,0,6)
E.BackgroundColor3=ag or s.Accent;E.BorderSizePixel=0
Instance.new("UICorner",E).CornerRadius=UDim.new(1,0)

local F=Instance.new("TextLabel",ah)
F.BackgroundTransparency=1;F.Position=UDim2.new(0,20,0,6);F.Size=UDim2.new(1,-26,0,18)
F.Font=Enum.Font.GothamBold;F.TextSize=13;F.TextColor3=s.Text
F.TextXAlignment=Enum.TextXAlignment.Left;F.Text=ae

local G=Instance.new("TextLabel",ah)
G.BackgroundTransparency=1;G.Position=UDim2.new(0,20,0,24);G.Size=UDim2.new(1,-26,0,16)
G.Font=Enum.Font.Gotham;G.TextSize=11;G.TextColor3=s.TextDim
G.TextXAlignment=Enum.TextXAlignment.Left;G.Text=af

ad[#ad+1]=ah
for H,I in ipairs(ad)do I.Position=UDim2.new(0,0,0,(H-1)*54)end
c:Create(ah,TweenInfo.new(0.22,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency=0.05}):Play()

task.delay(2.5,function()
c:Create(ah,TweenInfo.new(0.28),{BackgroundTransparency=1}):Play()
for H,I in ipairs(ah:GetChildren())do
if I:IsA"TextLabel"then c:Create(I,TweenInfo.new(0.28),{TextTransparency=1}):Play()
elseif I:IsA"Frame"then c:Create(I,TweenInfo.new(0.28),{BackgroundTransparency=1}):Play()
elseif I:IsA"UIStroke"then c:Create(I,TweenInfo.new(0.28),{Transparency=1}):Play()end
end
task.delay(0.32,function()
local H=table.find(ad,ah)
if H then table.remove(ad,H)end
ah:Destroy()
for I,J in ipairs(ad)do J.Position=UDim2.new(0,0,0,(I-1)*54)end
end)
end)
end




local function make(ae,af)
local ag=Instance.new(ae)
for ah,ai in pairs(af)do if ah~="Parent"then ag[ah]=ai end end
if af.Parent then ag.Parent=af.Parent end
return ag
end

local function addCorner(ae,af)return make("UICorner",{CornerRadius=UDim.new(0,af or 10),Parent=ae})end
local function addStroke(ae,af,ag,ah)return make("UIStroke",{Color=af or s.Border,Thickness=ag or 1,Transparency=ah or 0.3,Parent=ae})end

local function makeToggle(ae,af,ag,ah)
local ai=make("Frame",{BackgroundColor3=s.BgCard,Size=UDim2.new(1,0,0,50),BorderSizePixel=0})
addCorner(ai,10);addStroke(ai,s.Border,1,0.5)
local E=ag
local F=make("Frame",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.fromOffset(46,24),BackgroundColor3=E and s.Accent or s.BgSub,BorderSizePixel=0,Parent=ai})
addCorner(F,12)
local G=addStroke(F,E and s.Accent or s.Border,1.2,0.3)
local H=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=E and UDim2.new(1,-13,0.5,0)or UDim2.new(0,13,0.5,0),Size=UDim2.fromOffset(16,16),BackgroundColor3=E and s.Bg or s.White,BorderSizePixel=0,Parent=F})
addCorner(H,8)
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,8),Size=UDim2.new(1,-75,0,18),Font=Enum.Font.GothamBold,TextSize=13,TextColor3=s.Text,TextXAlignment=Enum.TextXAlignment.Left,Text=ae,Parent=ai})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,26),Size=UDim2.new(1,-75,0,14),Font=Enum.Font.Gotham,TextSize=10,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,Text=af or"",Parent=ai})
local I=make("TextButton",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Text="",Parent=ai})
onConn(I.Activated:Connect(function()
E=not E
c:Create(F,TweenInfo.new(0.2),{BackgroundColor3=E and s.Accent or s.BgSub}):Play()
G.Color=E and s.Accent or s.Border
c:Create(H,TweenInfo.new(0.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=E and UDim2.new(1,-13,0.5,0)or UDim2.new(0,13,0.5,0),BackgroundColor3=E and s.Bg or s.White}):Play()
task.spawn(ah,E)
end))
return ai
end

local function makeSlider(ae,af,ag,ah,ai,E,F)
local G=make("Frame",{BackgroundColor3=s.BgCard,Size=UDim2.new(1,0,0,56),BorderSizePixel=0})
addCorner(G,10);addStroke(G,s.Border,1,0.5)
local H=ah
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,7),Size=UDim2.new(0.6,0,0,16),Font=Enum.Font.GothamBold,TextSize=12,TextColor3=s.Text,TextXAlignment=Enum.TextXAlignment.Left,Text=ae,Parent=G})
local I=make("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-14,0,7),Size=UDim2.new(0.35,0,0,16),Font=Enum.Font.GothamBold,TextSize=12,TextColor3=s.Accent,TextXAlignment=Enum.TextXAlignment.Right,Text=tostring(ah)..(E or""),Parent=G})
local J=make("Frame",{Position=UDim2.new(0,14,0,32),Size=UDim2.new(1,-28,0,6),BackgroundColor3=s.BgSub,BorderSizePixel=0,Parent=G})
addCorner(J,3)
local K=math.clamp((H-af)/(ag-af),0,1)
local L=make("Frame",{Size=UDim2.new(K,0,1,0),BackgroundColor3=s.Accent,BorderSizePixel=0,Parent=J})
addCorner(L,3)
local M=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(K,0,0.5,0),Size=UDim2.fromOffset(14,14),BackgroundColor3=s.White,BorderSizePixel=0,Parent=J})
addCorner(M,7)
local N=function(N)local O=10^(ai or 0);return tostring(math.floor(N*O+0.5)/O)end
local O=false
local function setX(P)
local Q=math.clamp((P-J.AbsolutePosition.X)/math.max(J.AbsoluteSize.X,1),0,1)
H=af+(ag-af)*Q
local R=(H-af)/(ag-af)
L.Size=UDim2.new(R,0,1,0);M.Position=UDim2.new(R,0,0.5,0)
I.Text=N(H)..(E or"");F(H)
end
local P=make("TextButton",{BackgroundTransparency=1,Position=UDim2.new(0,0,0,22),Size=UDim2.new(1,0,0,36),Text="",Parent=G})
onConn(P.InputBegan:Connect(function(Q)
if Q.UserInputType==Enum.UserInputType.MouseButton1 or Q.UserInputType==Enum.UserInputType.Touch then O=true;setX(Q.Position.X)end
end))
onConn(P.InputEnded:Connect(function(Q)
if Q.UserInputType==Enum.UserInputType.MouseButton1 or Q.UserInputType==Enum.UserInputType.Touch then O=false end
end))
onConn(d.InputChanged:Connect(function(Q)
if O and(Q.UserInputType==Enum.UserInputType.MouseMovement or Q.UserInputType==Enum.UserInputType.Touch)then setX(Q.Position.X)end
end))
return G
end

local function makeBtn(ae,af,ag,ah,ai)
local E=make("TextButton",{Size=ai or UDim2.new(1,0,0,ag or 38),BackgroundColor3=af or s.BgCard,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=s.Text,Text=ae,BorderSizePixel=0})
addCorner(E,10);addStroke(E,s.Border,1,0.4)
onConn(E.Activated:Connect(function()task.spawn(ah)end))
return E
end

local function makeSec(ae)
local af=make("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,24)})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,4,0,4),Size=UDim2.new(1,-8,1,0),Font=Enum.Font.GothamBold,TextSize=11,TextColor3=s.Almighty,TextXAlignment=Enum.TextXAlignment.Left,Text="▍ "..ae:upper(),Parent=af})
return af
end




do
local ae=make("ScreenGui",{Name="JuansHubUI",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=100000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Parent=e:WaitForChild"PlayerGui"})
v.Gui=ae

local af=make("TextButton",{Name="Orb",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,36,0.8,0),Size=UDim2.fromOffset(58,58),BackgroundColor3=s.BgCard,Text="⚡",TextSize=24,Font=Enum.Font.GothamBold,TextColor3=s.Almighty,BorderSizePixel=0,Parent=ae})
addCorner(af,29);addStroke(af,s.Almighty,2,0.1)
local ag=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(58,58),BackgroundTransparency=1,Parent=af})
addCorner(ag,29)
local ah=addStroke(ag,s.Accent2,3,0.3)
task.spawn(function()
while af.Parent do
c:Create(ah,TweenInfo.new(1.4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Transparency=0.8,Thickness=6}):Play()
task.wait(1.4)
c:Create(ah,TweenInfo.new(1.4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Transparency=0.3,Thickness=2.5}):Play()
task.wait(1.4)
end
end)

local viewportSize=(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280,720)
local E,F=700,400
local panelLeft=math.max(0,(viewportSize.X-E)*0.5)
local panelTop=math.max(0,(viewportSize.Y-F)*0.5)
local G=make("CanvasGroup",{Name="Panel",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(panelLeft+E*0.5,panelTop+F*0.5),Size=UDim2.fromOffset(E,F),BackgroundColor3=s.Bg,BorderSizePixel=0,GroupTransparency=1,Visible=false,Parent=ae})
addCorner(G,14);addStroke(G,s.Border,1.2,0.2)
v.Panel=G

local H=false
v.isOpen=function()return H end
v.setOpen=function(I)
H=I
if I then
G.Visible=true
c:Create(G,TweenInfo.new(0.22,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{GroupTransparency=0}):Play()
else
c:Create(G,TweenInfo.new(0.18,Enum.EasingStyle.Quart,Enum.EasingDirection.In),{GroupTransparency=1}):Play()
task.delay(0.20,function()if not H then G.Visible=false end end)
end
end

local I=make("Frame",{Size=UDim2.new(1,0,0,52),BackgroundColor3=s.BgCard,BorderSizePixel=0,Active=true,Parent=G})
addCorner(I,14)
make("Frame",{Position=UDim2.new(0,0,1,-14),Size=UDim2.new(1,0,0,14),BackgroundColor3=s.BgCard,BorderSizePixel=0,Parent=I})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,16,0,8),Size=UDim2.new(1,-104,0,20),Font=Enum.Font.GothamBold,TextSize=17,TextColor3=s.Almighty,TextXAlignment=Enum.TextXAlignment.Left,Text="JUAN'S HUB",Parent=I})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,16,0,28),Size=UDim2.new(1,-104,0,14),Font=Enum.Font.Gotham,TextSize=10,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,Text="JUAN'S HUB  •  VERSION 2.4.34",Parent=I})
local J=make("TextButton",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.fromOffset(28,28),BackgroundColor3=s.BgSub,Text="✕",TextSize=12,Font=Enum.Font.GothamBold,TextColor3=s.Bad,BorderSizePixel=0,Parent=I})
addCorner(J,8)
onConn(J.Activated:Connect(function()v.setOpen(false)end))
local Min=make("TextButton",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-46,0.5,0),Size=UDim2.fromOffset(28,28),BackgroundColor3=s.BgSub,Text="—",TextSize=16,Font=Enum.Font.GothamBold,TextColor3=s.Almighty,BorderSizePixel=0,Parent=I})
addCorner(Min,8)
local minimized=false
local normalPanelSize=UDim2.fromOffset(700,400)
local savedChildVisibility={}
local function clampPanelToViewport()
 local currentCamera=workspace.CurrentCamera
 local viewport=currentCamera and currentCamera.ViewportSize or Vector2.new(1280,720)
 local size=G.AbsoluteSize
 local absolute=G.AbsolutePosition
 local x=math.clamp(absolute.X,0,math.max(0,viewport.X-size.X))
 local y=math.clamp(absolute.Y,0,math.max(0,viewport.Y-size.Y))
 G.Position=UDim2.fromOffset(x+size.X*G.AnchorPoint.X,y+size.Y*G.AnchorPoint.Y)
end
onConn(Min.Activated:Connect(function()
 minimized=not minimized
 if minimized then
  savedChildVisibility={}
  for _,child in ipairs(G:GetChildren())do
   if child~=I and child:IsA("GuiObject")then savedChildVisibility[child]=child.Visible;child.Visible=false end
  end
  G.Size=UDim2.fromOffset(400,52)
  Min.Text="□"
  task.defer(function()task.wait();clampPanelToViewport()end)
 else
  G.Size=normalPanelSize
  for child,wasVisible in pairs(savedChildVisibility)do if child and child.Parent==G then child.Visible=wasVisible end end
  savedChildVisibility={}
  Min.Text="—"
  task.defer(function()task.wait();clampPanelToViewport()end)
 end
end))

local K=make("Frame",{Position=UDim2.new(0,12,0,58),Size=UDim2.new(1,-24,0,28),BackgroundTransparency=1,Parent=G})
make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),Parent=K})
local function mkChip()
local L=make("Frame",{Size=UDim2.new(0.333,-4,1,0),BackgroundColor3=s.BgCard,BorderSizePixel=0,Parent=K})
addCorner(L,8);addStroke(L,s.Border,1,0.5)
return make("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Font=Enum.Font.GothamBold,TextSize=10,TextColor3=s.TextDim,Text="—",Parent=L})
end
v.ChipTurn=mkChip();v.ChipGroup=mkChip();v.ChipInfo=mkChip()

-- JUAN'S HUB original sidebar navigation layout.
local Nav=make("ScrollingFrame",{Name="Sidebar",Position=UDim2.new(0,10,0,94),Size=UDim2.new(0,104,1,-134),BackgroundColor3=s.BgCard,BorderSizePixel=0,ScrollBarThickness=2,CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,Parent=G})
addCorner(Nav,9);addStroke(Nav,s.Border,1,0.45)
make("UIListLayout",{Padding=UDim.new(0,5),Parent=Nav})
make("UIPadding",{PaddingTop=UDim.new(0,7),PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingBottom=UDim.new(0,7),Parent=Nav})
local host=make("Frame",{Position=UDim2.new(0,122,0,94),Size=UDim2.new(1,-132,1,-134),BackgroundColor3=s.BgCard,BorderSizePixel=0,ClipsDescendants=true,Parent=G})
addCorner(host,9);addStroke(host,s.Border,1,0.45)
local pageNames={"Home","Gameplay","Visuals","Settings","Update Logs","Key","Owner"}
local pages,tabButtons={},{}
for _,pageName in ipairs(pageNames)do
 local pageFrame=make("ScrollingFrame",{Name=pageName:gsub("%s",""),Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=s.Accent,CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false,Parent=host})
 make("UIListLayout",{Padding=UDim.new(0,6),Parent=pageFrame})
 make("UIPadding",{PaddingTop=UDim.new(0,9),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9),PaddingBottom=UDim.new(0,6),Parent=pageFrame})
 pages[pageName]=pageFrame
 local tab=make("TextButton",{Size=UDim2.new(1,0,0,31),BackgroundColor3=s.BgCard,Text=pageName=="Update Logs" and "UPDATE LOGS" or pageName:upper(),TextSize=9,Font=Enum.Font.GothamBold,TextColor3=s.TextDim,BorderSizePixel=0,Parent=Nav})
 addCorner(tab,7);addStroke(tab,s.Border,1,0.55);tabButtons[pageName]=tab
end
local activePage="Home"
local function selectPage(pageName)
 activePage=pageName
 for name,pageFrame in pairs(pages)do pageFrame.Visible=(name==pageName)end
 for name,tab in pairs(tabButtons)do
  local selected=(name==pageName);tab.BackgroundColor3=selected and s.Accent or s.BgCard;tab.TextColor3=selected and s.Bg or s.TextDim
 end
end
for pageName,tab in pairs(tabButtons)do onConn(tab.Activated:Connect(function()selectPage(pageName)end)) end
selectPage("Home")
local function add(M)M.Parent=pages[activePage] end
local function infoCard(pageName,title,body,cardHeight)
 local height=cardHeight or 76
 local card=make("Frame",{BackgroundColor3=s.BgSub,Size=UDim2.new(1,0,0,height),BorderSizePixel=0})
 addCorner(card,8);addStroke(card,s.Border,1,0.5)
 make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,8),Size=UDim2.new(1,-20,0,18),Font=Enum.Font.GothamBold,TextSize=11,TextColor3=s.Almighty,TextXAlignment=Enum.TextXAlignment.Left,Text=title,Parent=card})
 make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,29),Size=UDim2.new(1,-20,0,math.max(40,height-36)),Font=Enum.Font.Gotham,TextSize=9,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,Text=body,Parent=card})
 card.Parent=pages[pageName]
end
infoCard("Home","JUAN'S HUB","Welcome back. Select a section from the left navigation.")
infoCard("Settings","CUSTOMIZATION","Manage the hub interface and display preferences here.")
infoCard("Update Logs","VERSION 2.4.34","v2.4.34: refreshes live match state before each update, blocks shots until the active turn and settled simulation are verified, improves trace preview fallback and runtime diagnostics, and adjusts the three requested pocket markers.",128)
infoCard("Update Logs","JUAN'S HUB VISUALS","Trajectory Lines now use the JUAN'S HUB segmented renderer, with a user-adjustable maximum path length. Predicted Pocket markers use the actual pocket center and identify the selected pocket with a TARGET label.")

-- Live license details and functional owner console.
local function __jhCard(page,title)
 local f=make("Frame",{BackgroundColor3=s.BgCard,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BorderSizePixel=0,Parent=pages[page]})
 addCorner(f,9);addStroke(f,s.Border,1,0.45)
 make("UIPadding",{PaddingTop=UDim.new(0,9),PaddingBottom=UDim.new(0,9),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),Parent=f})
 make("UIListLayout",{Padding=UDim.new(0,5),Parent=f})
 make("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,18),Font=Enum.Font.GothamBold,TextSize=10,TextColor3=s.Almighty,TextXAlignment=Enum.TextXAlignment.Left,Text=title,Parent=f})
 return f
end
local function __jhLabel(parent,text,height,color)
 return make("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,height or 24),Font=Enum.Font.GothamBold,TextSize=10,TextColor3=color or s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,Text=text,Parent=parent})
end
local function __jhInput(parent,placeholder,default)
 local x=make("TextBox",{Size=UDim2.new(1,0,0,32),BackgroundColor3=s.BgSub,Text=default or "",PlaceholderText=placeholder,TextColor3=s.Text,PlaceholderColor3=s.TextDim,Font=Enum.Font.Gotham,TextSize=10,ClearTextOnFocus=false,Parent=parent});addCorner(x,7);return x
end
local function __jhButton(parent,text,fn)
 local x=make("TextButton",{Size=UDim2.new(1,0,0,32),BackgroundColor3=s.BgCard,Text=text,TextColor3=s.Text,Font=Enum.Font.GothamBold,TextSize=10,BorderSizePixel=0,Parent=parent});addCorner(x,7);addStroke(x,s.Border,1,0.45);x.Activated:Connect(fn);return x
end
local __jhLicense=__jhCard("Key","CONNECTED ACCESS KEY")
__jhLabel(__jhLicense,"STATUS   CONNECTED",22,s.Good)
__jhLabel(__jhLicense,"KEY   "..tostring(__JH_activeKey),24,s.Text)
__jhLabel(__jhLicense,__JH_expiry and ("EXPIRES   "..os.date("%m/%d/%Y %I:%M:%S %p",__JH_expiry)) or "EXPIRES   Unlimited",34,s.Text)
__jhLabel(__jhLicense,"Local demo license only. Cross-device validation requires an online server.",42,Color3.fromRGB(255,190,90))
local __jhOwner=__jhCard("Owner","OWNER CONSOLE")
local __jhOwnerStatus=__jhLabel(__jhOwner,"STATUS   LOCKED",22,s.TextDim)
local __jhOwnerPass=__jhInput(__jhOwner,"Owner password","")
local __jhTools=make("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Visible=false,Parent=__jhOwner})
make("UIListLayout",{Padding=UDim.new(0,6),Parent=__jhTools})
local __jhHours=__jhInput(__jhTools,"Lifetime in hours (0 = unlimited)","12")
local __jhDevices=__jhInput(__jhTools,"Device limit (0 = unlimited)","1")
local __jhOutput=__jhLabel(__jhTools,"New key will appear here.",45,s.Good)
local __jhLast=""
local function __jhNewKey()
 local chars="ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
 local function part() local o={};for i=1,4 do local n=math.random(1,#chars);o[i]=chars:sub(n,n) end;return table.concat(o) end
 return "JUAN-CUSTOM-"..part().."-"..part()
end
__jhButton(__jhOwner,"UNLOCK OWNER CONSOLE",function()
 if __jhOwnerPass.Text==__JH_OWNER_KEY then __jhTools.Visible=true;__jhOwnerPass.Visible=false;__jhOwnerStatus.Text="STATUS   UNLOCKED";__jhOwnerStatus.TextColor3=s.Good
 else __jhOwnerStatus.Text="STATUS   INCORRECT PASSWORD";__jhOwnerStatus.TextColor3=s.Bad end
end)
__jhButton(__jhTools,"GENERATE KEY",function()
 local hours,devices=tonumber(__jhHours.Text),tonumber(__jhDevices.Text)
 if not hours or not devices or hours<0 or devices<0 or hours%1~=0 or devices%1~=0 then __jhOutput.Text="Use whole numbers 0 or greater.";return end
 local k;repeat k=__jhNewKey() until not __JH_KEYS[k]
 local duration=hours>0 and hours*3600 or nil;local limit=devices>0 and devices or nil
 __JH_KEYS[k]={duration=duration,deviceLimit=limit,generated=true};__JH_generated[k]={duration=duration,deviceLimit=limit,revoked=false};__jhLast=k;__JH_save()
 __jhOutput.Text="CREATED: "..k.." | "..(hours==0 and "Unlimited" or hours.." hours after first use")
end)
__jhButton(__jhTools,"COPY LAST GENERATED KEY",function()
 if __jhLast~="" then pcall(function() if setclipboard then setclipboard(__jhLast) end end);__jhOutput.Text="Last key: "..__jhLast end
end)
local __jhManage=__jhInput(__jhTools,"Generated key to manage","")
local __jhExtend=__jhInput(__jhTools,"Hours to extend","12")
__jhButton(__jhTools,"REVOKE KEY",function()
 local k=__jhManage.Text:gsub("%s","");if not __JH_generated[k] then __jhOutput.Text="Not a generated key.";return end
 __JH_generated[k].revoked=true;__JH_KEYS[k]=nil;__JH_sessions[k]=nil;__JH_save();__jhOutput.Text="Revoked: "..k
end)
__jhButton(__jhTools,"EXTEND KEY",function()
 local k=__jhManage.Text:gsub("%s","");local hrs=tonumber(__jhExtend.Text);local item=__JH_generated[k];local rec=__JH_sessions[k]
 if not item or item.revoked or not hrs or hrs<=0 or hrs%1~=0 then __jhOutput.Text="Enter active key and positive whole hours.";return end
 if rec and rec.expiry then rec.expiry=math.max(os.time(),rec.expiry)+hrs*3600
 elseif not rec and item.duration then item.duration=item.duration+hrs*3600;__JH_KEYS[k].duration=item.duration
 else __jhOutput.Text="This key does not need extending.";return end
 __JH_save();__jhOutput.Text="Extended "..k.." by "..hrs.." hours."
end)
local __jhInventory=__jhLabel(__jhTools,"No generated keys yet.",120,s.TextDim);__jhInventory.TextYAlignment=Enum.TextYAlignment.Top
__jhButton(__jhTools,"REFRESH KEY INVENTORY",function()
 local rows={};for k,v in pairs(__JH_generated) do local rec=__JH_sessions[k];local state=v.revoked and "REVOKED" or (rec and rec.expiry and os.time()>=rec.expiry and "EXPIRED" or "ACTIVE / UNUSED");rows[#rows+1]=k.." | "..state.." | "..(v.duration and (tostring(v.duration/3600).."h") or "Unlimited") end
 table.sort(rows);__jhInventory.Text=#rows>0 and table.concat(rows,"\n") or "No generated keys yet."
end)
__jhLabel(__jhOwner,"SECURITY NOTE   Client-side owner credentials and keys are visible in this script. Local storage does not sync across devices and is not secure server authentication.",58,Color3.fromRGB(255,190,90))

selectPage("Home")
activePage="Gameplay"
-- Existing aiming controls remain available under Gameplay, not Visuals.
add(makeToggle("Aim Assist","Magnetic snap",r.AimAssist,function(N)r.AimAssist=N;if not N then ab.releaseAim()end end))
add(makeToggle("Sticky Aimbot","Lock to best target",r.StickyAim,function(N)
r.StickyAim=N
if N then ab.lockBest()
else ab.releaseAim()end
end))
add(makeSec"🎱 Target Group")
local M=make("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,34)})
make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5),Parent=M})
v.GBtns={}
local function mkG(N,O)
local P=make("TextButton",{Size=UDim2.new(0.333,-4,1,0),BackgroundColor3=(r.GroupOverride==N)and s.Accent or s.BgCard,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=(r.GroupOverride==N)and s.Bg or s.Text,Text=O,BorderSizePixel=0,Parent=M})
addCorner(P,8);addStroke(P,s.Border,1,0.4)
onConn(P.Activated:Connect(function()
r.GroupOverride=N
for Q,R in pairs(v.GBtns)do R.BackgroundColor3=(Q==N)and s.Accent or s.BgCard;R.TextColor3=(Q==N)and s.Bg or s.Text end
B.compute(true)
end))
v.GBtns[N]=P
end
mkG("Auto","AUTO");mkG("Solid","● SOLIDS");mkG("Stripe","◍ STRIPES")
add(M)


local __jhLastVisualFrame=0
activePage="Visuals"
add(makeSec"🎯 JUAN'S HUB Visuals")
add(makeToggle("Trajectory Lines","Draw ball paths sampled from the live physics simulation",r.TrajectoryLines,function(N)r.TrajectoryLines=N end))
add(makeSlider("Trajectory Length",40,400,r.TrajectoryLength,0," in",function(N)r.TrajectoryLength=N end))
-- Pocket prediction controls are independent of the trajectory path renderer.
add(makeToggle("Predicted Pocket","Show pocket markers and the selected TARGET",r.PredictedPocket,function(N)r.PredictedPocket=N;if not N then A.TargetTag.Visible=false end end))
add(makeBtn("REFRESH TRAJECTORY",s.BgCard,34,function()__jhRefreshTrajectoryCache()end))
add(makeToggle("Low Performance Mode","Throttle visual refresh to reduce rendering load",r.LowPerformance,function(N)r.LowPerformance=N;__jhLastVisualFrame=0 end))
local __jhColors={{name="Green",value=Color3.fromRGB(40,255,110)},{name="Cyan",value=Color3.fromRGB(0,210,255)},{name="Purple",value=Color3.fromRGB(180,80,255)},{name="Yellow",value=Color3.fromRGB(255,220,40)},{name="Red",value=Color3.fromRGB(255,55,65)},{name="White",value=Color3.fromRGB(255,255,255)}}
local __jhSizes={16,20,24,28,32,36,40,44}
local __jhWidths={1,2,3,4,5}
local function __jhCycleControl(title,values,getter,setter,formatter)
 local current=1
 for i,value in ipairs(values)do if value==getter() then current=i break end end
 local button
 button=makeBtn(title.."  •  "..formatter(getter()),s.BgCard,34,function()
  current=current%#values+1
  setter(values[current])
  button.Text=title.."  •  "..formatter(getter())
 end)
 add(button)
 return button
end
local colorValues={}
for _,entry in ipairs(__jhColors)do colorValues[#colorValues+1]=entry.value end
local function colorName(value)
 for _,entry in ipairs(__jhColors)do if entry.value==value then return entry.name end end
 return "Custom"
end
__jhCycleControl("Predicted Pocket Color",colorValues,function()return r.PocketColor end,function(value)r.PocketColor=value end,colorName)
__jhCycleControl("Ring Size",__jhSizes,function()return r.PocketRingSize end,function(value)r.PocketRingSize=value end,function(value)return tostring(value).." px" end)
__jhCycleControl("Line Width",__jhWidths,function()return r.TrajectoryLineWidth end,function(value)r.TrajectoryLineWidth=value end,function(value)return tostring(value).." px" end)




activePage="Gameplay"
add(makeSec"∞ Almighty Power Engine")
local Q=make("Frame",{BackgroundColor3=s.BgCard,Size=UDim2.new(1,0,0,52),BorderSizePixel=0})
addCorner(Q,10);addStroke(Q,s.Almighty,1.2,0.3)
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,6),Size=UDim2.new(1,-28,0,16),Font=Enum.Font.GothamBold,TextSize=13,TextColor3=s.Almighty,TextXAlignment=Enum.TextXAlignment.Left,Text="⚡ ALMIGHTY — ACTIVE",Parent=Q})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,24),Size=UDim2.new(1,-28,0,22),Font=Enum.Font.Gotham,TextSize=10,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,Text="Rule-resolved physics planner: direct, kick and bank routes, power and spin brackets, safe-shot scoring, and validated cue placement.",Parent=Q})
add(Q)


activePage="Gameplay"
add(makeSec"🤖 Auto Play")
add(makeToggle("Auto Play (AFK)","Uses the physics planner and verifies the active turn before sending a selected shot",r.AutoPlay,function(R)
r.AutoPlay=R
x("🤖 Auto",R and"Active — never-loses engine"or"Off",R and s.Good or s.TextDim)
end))
add(makeSlider("Reaction Delay",0.3,3,r.AutoDelay,1,"s",function(R)r.AutoDelay=R end))
add(makeToggle("Auto Place BIH","Snap cue to runout spot",r.AutoPlaceBIH,function(R)r.AutoPlaceBIH=R end))
add(makeBtn("🧲 PLACE BEST SPOT",s.BgCard,36,function()
local R,S=ab.placeBest();if not R then x("🧲 Fail",S or"err",s.Warn)end
end))


activePage="Gameplay"
add(makeSec"🌀 Spin")
local R=make("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,32)})
make("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5),Parent=R})
v.SpinBtns={}
local function mkSpin(S,T)
local U=makeBtn(T,s.BgCard,32,function()ab.setSpin(S)end,UDim2.new(0.25,-4,1,0))
U.Parent=R;U.TextSize=10;v.SpinBtns[S]=U
end
mkSpin("Center","• Ctr");mkSpin("Follow","⬆ Top");mkSpin("Draw","⬇ Back");mkSpin("Left","◀ Left")
add(R)
add(makeToggle("Random Spin","Choose one randomized cue-ball spin when a new shot enters Aiming; it does not reroll while you aim",r.RandomSpin,function(value)
 r.RandomSpin=value
 if not value then
  __jhRandomSpinTurnKey=nil
  ab.setSpin(__jhLastManualSpinPreset or "Center")
 end
end))
add(makeSlider("Random Spin Strength",0,100,r.RandomSpinStrength,0,"%",function(value)r.RandomSpinStrength=value end))


local S=make("Frame",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-8),Size=UDim2.new(1,-24,0,26),BackgroundTransparency=1,Parent=G})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,-85,1,0),Font=Enum.Font.GothamBold,TextSize=11,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,Text="JUAN'S HUB",Parent=S})
local T=makeBtn("UNLOAD",s.BgSub,26,function()_G.__JUANSHUB.Unload()end,UDim2.new(0,75,1,0))
T.AnchorPoint=Vector2.new(1,0.5);T.Position=UDim2.new(1,0,0.5,0);T.TextColor3=s.Bad;T.TextSize=10;T.Parent=S
v.setOpen(true) -- Show the complete JUAN'S HUB window on successful startup.


local function enableDrag(U,V)
local dragging=false
local startPointer,startPosition
onConn(U.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  dragging=true;startPointer=input.Position;startPosition=V.AbsolutePosition
 end
end))
onConn(d.InputChanged:Connect(function(input)
 if dragging and(input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch)then
  local delta=input.Position-startPointer
  local currentCamera=workspace.CurrentCamera
  local viewport=(currentCamera and currentCamera.ViewportSize) or Vector2.new(1280,720)
  local size=V.AbsoluteSize
  local x=math.clamp(startPosition.X+delta.X,0,math.max(0,viewport.X-size.X))
  local y=math.clamp(startPosition.Y+delta.Y,0,math.max(0,viewport.Y-size.Y))
  V.Position=UDim2.fromOffset(x+size.X*V.AnchorPoint.X,y+size.Y*V.AnchorPoint.Y)
 end
end))
onConn(d.InputEnded:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
end))
end
enableDrag(I,G);enableDrag(af,af)
onConn(af.Activated:Connect(function()v.setOpen(not v.isOpen())end))

ac.Parent=ae
end




local function cueDeflect(ae,af,ag,ah)
 if not(ag and ag.Kind=="Ball"and ag.ObjectDirection)then return nil,nil end
 local ai=ag.CueDirection
 local E=ag.CueDistance
 if ai and E then return ai,E end
 local F=i.Physics
 if not F then return nil,nil end
 if not ai then
  local G=af:Dot(ag.ObjectDirection)
  local H=af-ag.ObjectDirection*(G*(1+(F.BallRestitution or 0.95))/2)
  if H.Magnitude>0.05 then ai=H.Unit end
 end
 if not E then
  local G,H=pcall(function()return k.GetShotSpeed(ae,ah)end)
  if G and k.RollDistance and H then
   local J=math.sqrt(math.max(H*H-2*(F.RollingDeceleration or 20)*(ag.Distance or 0),0))
   local K=math.clamp(ag.ImpactFraction or 0,0,0.999)
   local L,M=pcall(k.RollDistance,J*math.sqrt(1-K*K))
   if L then E=M end
  end
 end
 return ai,E
end

local __jhBallPalette={
 [1]=Color3.fromRGB(255,220,35),[2]=Color3.fromRGB(45,105,255),
 [3]=Color3.fromRGB(235,45,55),[4]=Color3.fromRGB(145,65,210),
 [5]=Color3.fromRGB(245,135,35),[6]=Color3.fromRGB(35,170,85),
 [7]=Color3.fromRGB(125,45,55),
}
local function __jhBallTrajectoryStyle(number,isCue)
 if isCue then return Color3.new(1,1,1) end
 local numberValue=tonumber(number)
 if numberValue==8 then return Color3.fromRGB(190,198,210) end
 if numberValue and numberValue>=9 and numberValue<=15 then
  return __jhBallPalette[numberValue-8] or Color3.new(1,1,1)
 end
 return __jhBallPalette[numberValue] or Color3.new(1,1,1)
end

local function __jhPocketKey(pocket,index)
 if not pocket then return nil end
 return pocket.Id or pocket.Number or pocket.Index or index
end
local function __jhSamePocket(a,b,indexA,indexB)
 if not a or not b then return false end
 if a==b then return true end
 local ka,kb=__jhPocketKey(a,indexA),__jhPocketKey(b,indexB)
 if ka~=nil and kb~=nil and tostring(ka)==tostring(kb) then return true end
 local ca,cb=__jhPocketCenter(a),__jhPocketCenter(b)
 return ca~=nil and cb~=nil and (ca-cb).Magnitude<0.05
end
local function __jhBestTargetPocket()
 local input=u.Input
 local simulation=input and input.Simulation
 local cue=simulation and getCue(simulation)
 if not cue then return nil end
 local seat,matchState=mySeat()
 local expectedKey=__jhSolverKey(simulation,matchState,seat,currentRules(input))
 local best=B.best
 if not best or B.bestKey~=expectedKey then return nil end
 local result=best.SimResult
 if not(best.Pocket and result and result.TargetPotted and not result.CuePotted)then return nil end
 local endpoint=result.TargetBallPosition
 if typeof(endpoint)=="Vector2" then
  local nearest,nearestDistance=nil,math.huge
  for index,pocket in ipairs(y)do
   local centre=__jhPocketCenter(pocket)
   if centre then
    local distance=(endpoint-centre).Magnitude
    if distance<nearestDistance then nearest,nearestDistance=pocket,distance end
   end
  end
  if nearest and nearestDistance<=math.max((tonumber(i.BallRadius) or 2)*9,12) then return nearest end
 end
 return best.Pocket
end

local function __jhPredictedPocketFromTrace(paths,finalSimulation,cueId)
 if type(paths)~="table" or type(finalSimulation)~="table" or type(finalSimulation.Balls)~="table" then return nil end
 local cue=finalSimulation.Balls[cueId]
 if cue and (cue.Pocketed or cue.Sinking) then return nil end
 local bestPocket,bestDistance=nil,math.huge
 for ballId,path in pairs(paths)do
  if tostring(ballId)~=tostring(cueId) and type(path)=="table" and #path>0 then
   local ball=finalSimulation.Balls[ballId]
   if ball and (ball.Pocketed or ball.Sinking) then
    local endpoint=path[#path] or ball.Position
    if endpoint then
     for _,pocket in ipairs(y)do
      local centre=__jhPocketCenter(pocket)
      if centre then
       local distance=(endpoint-centre).Magnitude
       if distance<bestDistance then bestDistance=distance;bestPocket=pocket end
      end
     end
    end
   end
  end
 end
 local threshold=math.max((tonumber(i.BallRadius) or 2)*8,10)
 if bestPocket and bestDistance<=threshold then return bestPocket end
 return nil
end

local function __jhDrawPredictedPockets(targetPocket)
 if not r.PredictedPocket then A.TargetTag.Visible=false;return end
 local diameter=math.clamp(tonumber(r.PocketRingSize) or 24,16,44)
 local targetVisible=false
 -- Split the six projected pockets into top and bottom rows first, then sort
 -- each row left-to-right. This remains correct with perspective/skew where a
 -- top pocket's X coordinate can overlap the adjacent pocket in the other row.
 local projectedPockets={}
 local screenOrder={}
 for index,pocket in ipairs(y)do
  local centre=__jhPocketCenter(pocket)
  if centre then
   local pos,visible=pocketToScreen(centre)
   if pos then
    local entry={index=index,position=pos,visible=visible}
    projectedPockets[index]=entry
    screenOrder[#screenOrder+1]=entry
   end
  end
 end
 table.sort(screenOrder,function(a,b)
  if math.abs(a.position.Y-b.position.Y)>0.001 then return a.position.Y<b.position.Y end
  return a.position.X<b.position.X
 end)
 local rows,columns={},{}
 local rowEntries={top={},bottom={}}
 for rank,entry in ipairs(screenOrder)do
  local row=(rank<=3) and "top" or "bottom"
  rows[entry.index]=row
  rowEntries[row][#rowEntries[row]+1]=entry
 end
 local columnNames={[1]="left",[2]="middle",[3]="right"}
 for row,entries in pairs(rowEntries)do
  table.sort(entries,function(a,b)return a.position.X<b.position.X end)
  for rank,entry in ipairs(entries)do columns[entry.index]=rank end
 end
 for index,pocket in ipairs(y)do
  local projected=projectedPockets[index]
  local screen=projected and projected.position
  local visible=projected and projected.visible
  if screen then
   local selected=targetPocket~=nil and __jhSamePocket(targetPocket,pocket,nil,index)
   local size=selected and diameter+8 or diameter
   drawCircle(screen,size*0.5,selected and (r.PocketColor or s.Good) or Color3.fromRGB(180,195,220),selected and 3.5 or 1.5,selected and 0.82 or 1,selected and 0 or 0.12)
   if selected and visible then
    A.TargetTag.BackgroundColor3=r.PocketColor or s.Good
    A.TargetTag.Position=UDim2.fromOffset(screen.X,screen.Y-size*0.5-5)
    A.TargetTag.Visible=true
    targetVisible=true
   end
  end
 end
 if not targetVisible then A.TargetTag.Visible=false end
end
local __jhLastVisualFrame=0

-- ============================================================
-- Geometric backup tracer (Kos / Lynx / Ninja style fallback)
-- Used when PoolPhysics is busy or fails so lines never blank.
-- Ghost ball = exact contact center; object path = centerline;
-- cue after hit = approximate tangent (90 deg for stun).
-- ============================================================
local function __jhBallRadius(sim)
 local r = 0.5
 if type(i)=="table" and i.BallRadius then r=tonumber(i.BallRadius) or r end
 if type(C)=="table" and C.BallRadius then r=tonumber(C.BallRadius) or r end
 if sim and type(sim.Balls)=="table" then
  for _,b in pairs(sim.Balls) do
   if type(b)=="table" and tonumber(b.Radius) then r=tonumber(b.Radius); break end
  end
 end
 return r
end

local function __jhReflect(dir, normal)
 -- dir and normal as Vector2, normal should be unit
 local n = normal.Unit
 return dir - 2 * dir:Dot(n) * n
end

local function __jhFirstHit(cuePos, direction, balls, cueId, radius, maxDist)
 direction = direction.Unit
 maxDist = maxDist or 400
 local bestT, bestKind, bestId, bestPoint, bestNormal = maxDist, nil, nil, nil, nil
 -- Balls
 if type(balls)=="table" then
  for id, ball in pairs(balls) do
   if tostring(id)~=tostring(cueId) and type(ball)=="table" and typeof(ball.Position)=="Vector2" then
    local active = true
    if ball.Pocketed==true or ball.Active==false then active=false end
    if active then
     local toBall = ball.Position - cuePos
     local proj = toBall:Dot(direction)
     if proj > 0.01 then
      local closest = cuePos + direction * proj
      local dist = (ball.Position - closest).Magnitude
      local need = radius * 2
      if dist < need then
       local offset = math.sqrt(math.max(need*need - dist*dist, 0))
       local t = proj - offset
       if t > 0.01 and t < bestT then
        bestT = t
        bestKind = "ball"
        bestId = id
        bestPoint = cuePos + direction * t
        bestNormal = (bestPoint - ball.Position)
        if bestNormal.Magnitude > 1e-6 then bestNormal = bestNormal.Unit else bestNormal = -direction end
       end
      end
     end
    end
   end
  end
 end
 -- Simple axis-aligned rail fallback using pocket geometry bounds if available
 local halfW, halfL = 12.8/2, 24.8/2
 if type(g)=="table" then
  if g.TableHalfWidth then halfW = tonumber(g.TableHalfWidth) or halfW end
  if g.TableHalfLength then halfL = tonumber(g.TableHalfLength) or halfL end
 end
 local rails = {
  {point=Vector2.new(0, halfL-radius), normal=Vector2.new(0,-1)},
  {point=Vector2.new(0,-(halfL-radius)), normal=Vector2.new(0,1)},
  {point=Vector2.new(halfW-radius, 0), normal=Vector2.new(-1,0)},
  {point=Vector2.new(-(halfW-radius), 0), normal=Vector2.new(1,0)},
 }
 for _,rail in ipairs(rails) do
  local denom = direction:Dot(rail.normal)
  if denom < -1e-6 then
   local t = (rail.point - cuePos):Dot(rail.normal) / denom
   if t > 0.01 and t < bestT then
    bestT = t
    bestKind = "rail"
    bestId = nil
    bestPoint = cuePos + direction * t
    bestNormal = rail.normal
   end
  end
 end
 return bestKind, bestId, bestPoint, bestNormal, bestT
end

local function __jhGeometricTrace(simulation, cue, direction, maxBounces)
 if not cue or typeof(cue.Position)~="Vector2" or typeof(direction)~="Vector2" or direction.Magnitude<1e-5 then
  return nil
 end
 local radius = __jhBallRadius(simulation)
 local cueId = nil
 if type(k)=="table" and type(k.CueNumber)=="function" then
  pcall(function() cueId = k.CueNumber(simulation) end)
 end
 cueId = cueId or 0
 local paths = {}
 local cuePath = {cue.Position}
 paths[cueId] = cuePath
 local pos = cue.Position
 local dir = direction.Unit
 local remaining = math.clamp(tonumber(r.TrajectoryLength) or 400, 40, 800)
 local bounces = 0
 maxBounces = maxBounces or 4
 local firstBallId, ghostPos = nil, nil

 while remaining > 1 and bounces <= maxBounces do
  local kind, hitId, hitPoint, hitNormal, t = __jhFirstHit(pos, dir, simulation.Balls, cueId, radius, remaining)
  if not hitPoint or not t or t > remaining then
   cuePath[#cuePath+1] = pos + dir * remaining
   break
  end
  cuePath[#cuePath+1] = hitPoint
  remaining = remaining - t
  if kind == "ball" and not firstBallId then
   firstBallId = hitId
   ghostPos = hitPoint
   local target = simulation.Balls[hitId]
   if target and typeof(target.Position)=="Vector2" then
    -- Object ball travels along centers line
    local objDir = (target.Position - hitPoint)
    if objDir.Magnitude < 1e-6 then objDir = (target.Position - pos) end
    if objDir.Magnitude > 1e-6 then
     objDir = objDir.Unit
     local objPath = {target.Position, target.Position + objDir * math.min(remaining * 0.85, 120)}
     paths[hitId] = objPath
    end
    -- Cue leaves approximately along tangent for stun (perpendicular to contact normal)
    local tangent = Vector2.new(-hitNormal.Y, hitNormal.X)
    if dir:Dot(tangent) < 0 then tangent = -tangent end
    dir = tangent.Unit
   else
    break
   end
   bounces = bounces + 1
  elseif kind == "rail" then
   pos = hitPoint + hitNormal * 0.02
   dir = __jhReflect(dir, hitNormal).Unit
   bounces = bounces + 1
  else
   break
  end
  pos = hitPoint + dir * 0.02
 end
 return paths, ghostPos, firstBallId
end


local function renderGuides()
 if r.LowPerformance then
  local now=os.clock()
  if now-__jhLastVisualFrame<0.10 then return end
  __jhLastVisualFrame=now
 end
 beginDraw()
 local input=u.Input
 local simulation=input and input.Simulation
 local seat,matchState=mySeat()
 if not matchState or matchState.Phase~="Playing" or not simulation or not input then
  A.TargetTag.Visible=false
  endDraw()
  return
 end
  refreshPocketGeometry(simulation)
 local cue=getCue(simulation)
 local cueId=i.CueBallNumber
 if type(k.CueNumber)=="function" then
  local ok,result=pcall(k.CueNumber,simulation)
  if ok and result~=nil then cueId=result end
 end
 local aiming=input.State=="Aiming" or input.State=="Charging"
 local tracedPaths,traceSimulation=nil,nil
 local targetPocket=nil
 if cue and isActive(cue) and simulation.Settled and aiming and (r.TrajectoryLines or r.PredictedPocket) then
  local direction=input.Direction
  if not direction or direction.Magnitude<1e-4 then
   local currentSeat,currentState=mySeat()
   local currentKey=__jhSolverKey(simulation,currentState,currentSeat,currentRules(input))
   if B.best and B.bestKey==currentKey then direction=B.best.Dir end
  end
  if direction and direction.Magnitude>1e-4 then
   direction=direction.Unit
   local power=math.clamp(tonumber(input.Power) or 0,0,1)
   if power<=0.001 and B.best and tonumber(B.best.Power) then power=math.clamp(B.best.Power,0,1) end
    -- Keep the preview visible before the player starts charging the cue.
    if power<=0.001 then power=0.5 end
   local spin=(input.Hud and input.Hud.Spin) or Vector2.zero
   if typeof(spin)~="Vector2" then spin=Vector2.zero end
   if power>0.001 then tracedPaths,traceSimulation=__jhRequestTrace(simulation,matchState,cue,direction,power,spin) end
   -- While aiming, only the trace for this exact live direction may choose
   -- the pocket. B.best can describe a different optimized direction.
   targetPocket=__jhPredictedPocketFromTrace(tracedPaths,traceSimulation,cueId)
  end
 else
  targetPocket=__jhBestTargetPocket()
 end
 __jhDrawPredictedPockets(targetPocket)
 if r.TrajectoryLines then
  local liveDir = (input and typeof(input.Direction)=="Vector2" and input.Direction.Magnitude>1e-4) and input.Direction.Unit or nil
  -- Instant cyan aim beam (always visible while aiming)
  if cue and isActive(cue) and aiming and liveDir then
   drawInstantAimLine(cue.Position,liveDir,Color3.fromRGB(0,245,255),math.min(80,tonumber(r.TrajectoryLength) or 400))
  end

  local pathsToDraw = tracedPaths
  local ghostFromGeom = nil
  if type(pathsToDraw)~="table" and type(__jhPathCache.paths)=="table" then
   pathsToDraw = __jhPathCache.paths
  end

  -- Geometric fallback (Kos/Ninja style) when physics paths are not ready
  if type(pathsToDraw)~="table" and cue and isActive(cue) and aiming and liveDir and simulation then
   local gPaths, gGhost = __jhGeometricTrace(simulation, cue, liveDir, 4)
   if type(gPaths)=="table" then
    pathsToDraw = gPaths
    ghostFromGeom = gGhost
   end
  end

  if type(pathsToDraw)=="table" then
   local orderedPaths={}
   for ballId,path in pairs(pathsToDraw) do
    if type(path)=="table" and #path>=2 then orderedPaths[#orderedPaths+1]={id=ballId,path=path} end
   end
   table.sort(orderedPaths,function(a,b)
    local aCue=tostring(a.id)==tostring(cueId)
    local bCue=tostring(b.id)==tostring(cueId)
    if aCue~=bCue then return aCue end
    local an,bn=tonumber(a.id),tonumber(b.id)
    if an and bn then return an<bn end
    return tostring(a.id)<tostring(b.id)
   end)
   for _,entry in ipairs(orderedPaths) do
    local ballId,path=entry.id,entry.path
    local ball=(simulation.Balls and simulation.Balls[ballId]) or (traceSimulation and traceSimulation.Balls and traceSimulation.Balls[ballId])
    local ballNumber=ball and (ball.Number or tonumber(ballId)) or tonumber(ballId)
    local isCue=tostring(ballId)==tostring(cueId)
    local color=__jhBallTrajectoryStyle(ballNumber,isCue)
    if isCue then color=Color3.fromRGB(0,245,255) end
    local ghost = ghostFromGeom
    if isCue and not ghost and #path>=2 then
     -- prefer first kink as contact approx
     ghost = path[math.min(3,#path)]
    end
    drawTrajectoryPath(path,color,r.TrajectoryLength,{ghostWorld=(isCue and ghost) or nil})
   end
  end
 end
 endDraw()
end

local function updateStatus()
if not v.ChipTurn then return end
local ae=u.Input
local af=isMyTurn()
if not ae then
v.ChipTurn.Text="WAITING";v.ChipTurn.TextColor3=s.TextDim
v.ChipGroup.Text="—";v.ChipGroup.TextColor3=s.TextDim
v.ChipInfo.Text="—";return
end
v.ChipTurn.Text=af and"▶ YOU"or"⏳ OPP"
v.ChipTurn.TextColor3=af and s.Good or s.Warn
local ag=getMyGroup()
v.ChipGroup.Text=ag=="Solid"and"● SOL"or(ag=="Stripe"and"◍ STR"or"OPEN")
v.ChipGroup.TextColor3=ag=="Solid"and s.Warn or(ag=="Stripe"and s.Accent or s.TextDim)
local ah=ae.Simulation
if ah then
local ai,E=0,0
for F=1,15 do local G=ah.Balls[F];if isActive(G)then if F<8 then ai+=1 elseif F>8 then E+=1 end end end
v.ChipInfo.Text=string.format("●%d ◍%d",ai,E)
end
end




local ae=false
local af=false
local ag
local autoFiredKey=nil
local autoAttemptKey=nil
local autoRetryAt=0
local ah=false
local ai

local function stickyStep()
if not r.StickyAim then return end
local E=u.Input
if not(E and E.State=="Aiming")then return end
local F=B.compute(false)
if F then ab.aimAt(F.Dir,true)end
end

local function aimAssistStep(E)
if not r.AimAssist or r.StickyAim or ab.aimAnimating()or ae then
if ah then ah=false;ab.releaseAim()end;return
end
local F=u.Input
if not(F and F.State=="Aiming")or not isMyTurn()then
if ah then ah=false;ab.releaseAim()end;return
end
local G=F.Direction
if not G or G.Magnitude<1e-4 then return end
G=G.Unit
local H=B.compute(false)
if not(H and H.Dir)then return end
local I=math.clamp(G:Dot(H.Dir),-1,1)
local J=math.acos(I)
if J>math.rad(12)then if ah then ah=false;ab.releaseAim()end;return end
local K=d:GetMouseLocation()
local L=ai and(K-ai).Magnitude or 0
ai=K
if L>4 then if ah then ah=false;ab.releaseAim()end;return end
local M=G.X*H.Dir.Y-G.Y*H.Dir.X
local N=M>=0 and 1 or-1
if J<0.005 then F.Direction=H.Dir
else
local O=math.clamp(J*E*7,0.002,J)
local P=math.atan2(G.Y,G.X)+N*O
F.Direction=Vector2.new(math.cos(P),math.sin(P))
end
F.AimLocked=true;ah=true
end

local function aimAnimStep()
if not aa then return end
local E=u.Input
if not E then aa=nil;return end
local F=aa
local G=math.clamp((os.clock()-F.t0)/F.dur,0,1)
local H=1-(1-G)^3
local I=F.total*H
E.Direction=Vector2.new(math.cos(F.base+F.turn*I),math.sin(F.base+F.turn*I))
if G>=1 then
E.Direction=Vector2.new(math.cos(F.base+F.turn*F.total),math.sin(F.base+F.turn*F.total))
aa=nil
end
end

local function automationStep()
local E=u.Input
if not E then return end
local F=E.State
local G,H,I=isMyTurn()

local J=H and(tostring(H.ShotIndex)..":"..tostring(H.Turn))or nil
if J~=ag then
ag=J
af=false
autoFiredKey=nil
autoAttemptKey=nil
autoRetryAt=0
if H and H.Turn==I then
task.defer(function()B.compute(true)end)
end
end


if F=="BallInHand"and r.AutoPlaceBIH and not af and G then
 af=true
 task.spawn(function()
  task.wait(0.2)
  if u.Input and u.Input.State=="BallInHand"then
   local started=ab.placeBest(function(success)if not success then af=false end end)
   if not started then af=false end
  else af=false end
 end)
end

if r.AutoPlay and G and not ae and autoFiredKey~=J and F=="Aiming" and (autoAttemptKey~=J or os.clock()>=autoRetryAt) then
 ae=true
 local shotToken=J
 local inputAtStart=E
 local cueAtStart=getCue(E.Simulation)
 local cuePositionAtStart=cueAtStart and cueAtStart.Position
 local turnAtStart=H and H.Turn
 local shotIndexAtStart=H and H.ShotIndex
 local seatAtStart=I
 task.spawn(function()
  local function retryLater(extra)
   autoAttemptKey=shotToken
   autoRetryAt=os.clock()+(extra or 0.9)
  end
  local function stillMyTurnAndSameShot(input)
   if not r.AutoPlay then return false end
   if not input or input~=u.Input then return false end
   if input.State~="Aiming" then return false end
   if input.Pending==true or input.Covered==true then return false end
   local myTurn,currentState,currentSeat=isMyTurn()
   if not myTurn then return false end
   if not currentState or currentState.Phase~="Playing" then return false end
   if currentState.Turn~=turnAtStart or currentState.ShotIndex~=shotIndexAtStart then return false end
   if currentSeat~=seatAtStart then return false end
   local cue=getCue(input.Simulation)
   if not cue or not isActive(cue) or not cuePositionAtStart then return false end
   if type(input.Simulation)~="table" or input.Simulation.Settled~=true then return false end
   return (cue.Position-cuePositionAtStart).Magnitude<0.25
  end
  -- Humanized think delay; never rush on opponent frames
  task.wait(math.max(tonumber(r.AutoDelay) or 0.7,0.45))
  if not stillMyTurnAndSameShot(u.Input) then ae=false;retryLater(0.5);return end

  -- Wait for planner if needed (pot-first preference)
  local candidate=B.compute(false)
  local planningStarted=os.clock()
  while (not candidate or not candidate.SimResult) and B.solving and os.clock()-planningStarted<12 do
   task.wait(0.05)
   if not stillMyTurnAndSameShot(u.Input) then break end
   candidate=B.compute(false)
  end
  if not stillMyTurnAndSameShot(u.Input) then ae=false;retryLater();return end
  if not candidate or not candidate.Ball or not candidate.Dir or candidate.Dir.Magnitude<0.99 then
   ae=false;retryLater(1.2);return
  end

  local targetNumber=candidate.Ball.Number
  local result=candidate.SimResult
  local breakShot=isBreak() and (candidate.Kind=="⚡ BREAK" or candidate.Kind=="BREAK")
  local safetyShot=(candidate.Kind=="🛡 Safety" or candidate.Kind=="SAFETY")

  -- Always require a legal first-contact ball for your group
  if not isActive(candidate.Ball) or not isLegalFirst(targetNumber) then
   ae=false;retryLater(1.0);return
  end

  -- POT-FIRST policy for AutoPlay:
  -- 1) Prefer verified potting shots only
  -- 2) Safety only as last resort when sim says legal + no scratch + no 8 fouled
  -- 3) Never fire random/unverified candidates
  if breakShot then
   if not isBreak() then ae=false;retryLater();return end
   if not result or result.Legal~=true or result.CuePotted then ae=false;retryLater();return end
  elseif safetyShot then
   -- Only take safety if nothing better and it is verified legal
   if not result or result.Legal~=true or result.CuePotted then ae=false;retryLater();return end
   if result.EightPotted and targetNumber~=8 then ae=false;retryLater();return end
   -- Prefer waiting a bit longer for a real pot plan if solver is still working
   if B.solving then
    local waitPot=os.clock()
    while B.solving and os.clock()-waitPot<2.5 do
     task.wait(0.05)
     local better=B.compute(false)
     if better and better.SimResult and better.SimResult.TargetPotted and better.SimResult.Legal and not better.SimResult.CuePotted then
      candidate=better
      targetNumber=candidate.Ball and candidate.Ball.Number
      result=candidate.SimResult
      safetyShot=false
      break
     end
     if not stillMyTurnAndSameShot(u.Input) then ae=false;retryLater();return end
    end
   end
   if safetyShot and (not result or not result.Legal or result.CuePotted) then ae=false;retryLater();return end
  else
   -- Normal potting shot: must pot target, stay legal, no scratch, no accidental 8
   if not result or result.Legal~=true or result.CuePotted then ae=false;retryLater();return end
   if not result.TargetPotted then ae=false;retryLater(1.0);return end
   if targetNumber==8 and not result.EightPotted then ae=false;retryLater();return end
   if targetNumber~=8 and result.EightPotted then ae=false;retryLater();return end
  end

  if not stillMyTurnAndSameShot(u.Input) then ae=false;retryLater();return end
  if not isActive(candidate.Ball) or not isLegalFirst(targetNumber) then ae=false;retryLater();return end

  ab.aimSmooth(candidate.Dir,0.32)
  local aimStarted=os.clock()
  while ab.aimAnimating() and os.clock()-aimStarted<1.2 do
   task.wait(0.02)
   if not stillMyTurnAndSameShot(u.Input) then break end
  end
  task.wait(0.08)
  local current=u.Input
  if stillMyTurnAndSameShot(current) and isActive(candidate.Ball) and isLegalFirst(targetNumber) then
   local fired=ab.fire(candidate.Dir,candidate.Power,candidate.Spin)
   if fired then
    autoFiredKey=shotToken
    autoAttemptKey=shotToken
   else
    retryLater(1.0)
   end
  else
   retryLater(0.6)
  end
  ab.releaseAim()
  ae=false
 end)
 end

if not G or F=="Simulating" or F=="Waiting" then
 ae=false
 if not G then autoFiredKey=nil;autoAttemptKey=nil end
end
end

local __jhLoopErrorWarned=false
onConn(b.RenderStepped:Connect(function(E)
 refreshLiveState()
 local ok,err=pcall(function()
  __jhRandomSpinStep()
  updateStatus()
  renderGuides()
  aimAnimStep()
  stickyStep()
  aimAssistStep(E)
  automationStep()
 end)
 if not ok then
  _G.__JUANSHUB_LOOPERR=tostring(err)
  if not __jhLoopErrorWarned then
   __jhLoopErrorWarned=true
   warn("[JUAN'S HUB] Runtime update error: "..tostring(err))
   if type(x)=="function" then pcall(x,"JUAN'S HUB","Runtime update error — see executor console",s.Warn) end
  end
 else
  _G.__JUANSHUB_LOOPERR=nil
 end
end))




onConn(d.InputBegan:Connect(function(E,F)
if F then return end
if E.KeyCode==Enum.KeyCode.RightShift then v.setOpen(not v.isOpen())
elseif E.KeyCode==Enum.KeyCode.T then
local locked,reason=ab.lockBest()
if locked then x("🎯 Locked",reason or "Best legal line",s.Accent) end
elseif E.KeyCode==Enum.KeyCode.G then ab.shootBest()
elseif E.KeyCode==Enum.KeyCode.B then ab.placeBest()end
end))




local E=false
local function Unload()
if E then return end
E=true
B.requestId+=1;B.solving=false;B.requestKey=nil;B.best=nil;B.bestKey=nil
for F,G in ipairs(w)do pcall(function()G:Disconnect()end)end
uninstallHooks()
if v.Gui then pcall(function()v.Gui:Destroy()end)end
if A.Gui then pcall(function()A.Gui:Destroy()end)end
_G.__JUANSHUB=nil
end

_G.__JUANSHUB={Unload=Unload,Settings=r,Solver=B,Actions=ab,Live=u,UI=v}
task.spawn(function()
 while _G.__JUANSHUB do
  task.wait(1)
  if __JH_expiry and os.time()>=__JH_expiry then pcall(Unload);break end
 end
end)

x("⚡ JUAN'S HUB","INTEGRATED GAME ENGINE",s.Almighty)

end)
if not a then
_G.__JUANSHUB_LOADERR=tostring(aa)
warn("[JUAN'S HUB] Main startup failed: "..tostring(aa))
if __JH_gui and __JH_gui.Parent and __JH_status then
 __JH_box.Visible=true
 __JH_box.Text=''
 __JH_box.PlaceholderText='Startup stopped — see the error above'
 __JH_unlock.Visible=false
 __JH_status.Text='STARTUP FAILED: '..tostring(aa):sub(1,220)
 __JH_status.TextColor3=Color3.fromRGB(255,75,75)
 __JH_panel.Size=UDim2.fromOffset(360,230)
 __JH_box.Position=UDim2.fromOffset(16,72)
 __JH_status.Position=UDim2.fromOffset(16,118)
 __JH_status.Size=UDim2.new(1,-32,0,96)
end
else
if __JH_gui then pcall(function() __JH_gui:Destroy() end) end
end
