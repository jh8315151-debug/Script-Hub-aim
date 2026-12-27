
















_G.__JUANSHUB_COMPILEOK=true
_G.__JUANSHUB_LOADERR=nil
_G.__JUANSHUB_LOOPERR=nil
_G.__JUANSHUB_TRACEERR=nil
_G.__JUANSHUB_CORE_VERSION="JUANSHUB-CORE"
_G.__JUANSHUB_VERSION="v2.4.22"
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
 __JH_subtitle.Text='PRIVATE TABLE ACCESS  •  VERSION 2.4.22'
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
local g=f:WaitForChild("Libraries",15)
and f:FindFirstChild"Libraries"
and f.Libraries:FindFirstChild"GameSpecific"
and f.Libraries.GameSpecific:FindFirstChild"Pool"

if not g then
error("JUAN'S HUB startup: Pool engine modules were not found in ReplicatedStorage.Libraries.GameSpecific.Pool.")
end

local h=true
local function req(i)
local j=g:FindFirstChild(i)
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
local viewController=nil
local viewModule=g:FindFirstChild"PoolViewController"
if viewModule then
 local viewOk,viewResult=pcall(require,viewModule)
 if viewOk then viewController=viewResult end
end

if not h or not(i and k and p)then
error("JUAN'S HUB startup: required pool engine modules failed to load.")
end




local r={
TrajectoryLines=true,
TrajectoryLength=220,
TrajectoryLineWidth=2,
AimAssist=true,
StickyAim=false,
PowerMode="Almighty",
GroupOverride="Auto",
AutoPlaceBIH=true,
AutoPlay=false,
AutoDelay=0.7,
SpinPreset="Center",
PredictedPocket=true,LowPerformance=false,PocketColor=Color3.fromRGB(40,255,110),PocketRingSize=24,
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
u.Rules=y
return t.BeginShot(y,z,...)
end
end
if l.IsLegalFirstContact and not t.Legal then
t.Legal=l.IsLegalFirstContact
l.IsLegalFirstContact=function(y,z,A,...)
u.Rules=y
return t.Legal(y,z,A,...)
end
end
end

local function uninstallHooks()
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
 return pocket.BowlCentre or pocket.MouthCentre or pocket.Centre or pocket.Position
end
-- JUAN'S HUB's PoolGeometry module exposes the live table pocket layout through
-- GetPockets() with no table-shape argument. Refresh it from that supported API;
-- do not call PoolPhysics.GetTable (which is not part of this hub's module API).
local function refreshPocketGeometry(_simulation)
 local pocketsOk,pockets=pcall(function() return j.GetPockets() end)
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
    entry.MouthCentre=mouth or bowl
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
-- Populate the pocket table immediately so the solver never starts with an empty layout.
refreshPocketGeometry()

local camera=workspace.CurrentCamera
local function __jhWorldPoint(point,height)
 -- JUAN'S HUB's established pool-table mapping: X maps to world X and table Y
 -- maps to negative world Z, with the table surface at world Y=5000.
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
  local projected,onScreen=currentCamera:WorldToViewportPoint(__jhWorldPoint(point,(i.BallDiameter or 0)*0.5))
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
 if not point then return nil,false end
 local view=u.Input and u.Input.View
 if view and view.Mode=="3D" then
  local currentCamera=__jhGetCamera()
  if not currentCamera then return nil,false end
  local projected,onScreen=currentCamera:WorldToViewportPoint(__jhWorldPoint(point,0))
  local pos=Vector2.new(projected.X,projected.Y)
  local viewport=currentCamera.ViewportSize
  return pos,onScreen and projected.Z>0 and pos.X>=0 and pos.Y>=0 and pos.X<=viewport.X and pos.Y<=viewport.Y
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
for C=1,360 do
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

-- Physics-sampled trajectory rendering: clone the live simulation and collect
-- real PoolStepper/PoolPhysics positions. No guessed ray/bank path is drawn.
local __jhPathCache={key=nil,paths=nil,finalSimulation=nil,requestKey=nil,busy=false,lastStarted=0,lastError=nil,errorWarned=false,failedKey=nil,failedAt=0}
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
 return string.format("%s|%.2f|%.2f|%.3f|%.3f|%.2f|%.2f|%.2f",
  tostring(shotIndex),cuePosition.X,cuePosition.Y,direction.X,direction.Y,power,spin.X,spin.Y)
end

local function __jhResolvePhysicsStep()
 local names={"Step","StepSimulation","Advance","AdvanceSimulation","Tick"}
 for _,name in ipairs(names) do
  if m and type(m[name])=="function" then return m[name] end
  if k and type(k[name])=="function" then return k[name] end
 end
 return nil
end

local function __jhRunTrace(clone,direction,power,spin,stepFunction)
 if type(stepFunction)~="function" then return nil,nil,"PoolStepper.Step is unavailable" end
 local shotOk,shotResult=pcall(k.Shoot,clone,direction,power,spin or Vector2.zero)
 if not shotOk or shotResult==false then return nil,nil,"PoolPhysics.Shoot failed" end
 local paths={}
 local function recordPositions()
  if type(clone.Balls)~="table" then return end
  for ballId,ball in pairs(clone.Balls) do
   -- Keep the final recorded position even when a ball becomes pocketed on this tick.
   if type(ball)=="table" and typeof(ball.Position)=="Vector2" then
    local line=paths[ballId] or {}
    paths[ballId]=line
    local position=ball.Position
    if #line==0 or (line[#line]-position).Magnitude>0.04 then
     if #line>=2 then
      local previous=line[#line]-line[#line-1]
      local nextDelta=position-line[#line]
      local cross=math.abs(previous.X*nextDelta.Y-previous.Y*nextDelta.X)
      if previous:Dot(nextDelta)>0 and cross<0.008*previous.Magnitude*nextDelta.Magnitude then
       line[#line]=position
      elseif #line<110 then
       line[#line+1]=position
      end
     elseif #line<110 then
      line[#line+1]=position
     end
    end
   end
  end
 end
 recordPositions()
 local previousEventCount=0
 for tick=1,3600 do
  local stepOk,stepResult=pcall(stepFunction,clone,1/120)
  if not stepOk or stepResult==false then return nil,nil,"Physics step failed: "..tostring(stepResult) end
  local eventCount=type(clone.Events)=="table" and #clone.Events or 0
  if tick%4==0 or eventCount~=previousEventCount then
   recordPositions()
   previousEventCount=eventCount
  end
  if clone.Settled then break end
  if tick%16==0 then task.wait() end
 end
 if not clone.Settled then return nil,nil,"Timed out waiting for the predicted shot to settle" end
 recordPositions()
 if next(paths)==nil then return nil,nil,"Physics simulation settled but returned no ball-position samples" end
 return paths,clone
end

local function __jhRequestTrace(simulation,matchState,cue,direction,power,spin)
 local key=__jhTraceKey(matchState,simulation,cue,direction,power,spin)
 if __jhPathCache.key==key and __jhPathCache.paths then
  return __jhPathCache.paths,__jhPathCache.finalSimulation
 end
 if __jhPathCache.failedKey==key and os.clock()-__jhPathCache.failedAt<1.5 then return nil,nil end
 local stepFunction=__jhResolvePhysicsStep()
 if not stepFunction or type(k.Clone)~="function" or type(k.Shoot)~="function" then
  local function exports(module)
   local names={}
   if type(module)=="table" then
    for name,value in pairs(module) do if type(value)=="function" then names[#names+1]=tostring(name) end end
   end
   table.sort(names)
   return #names>0 and table.concat(names,", ") or "(none)"
  end
  __jhTraceError("Could not find a per-step physics API. PoolStepper exports: "..exports(m).."; PoolPhysics exports: "..exports(k))
  __jhPathCache.failedKey=key;__jhPathCache.failedAt=os.clock()
  return nil,nil
 end
 __jhPathCache.requestKey=key
 local now=os.clock()
 if __jhPathCache.busy or now-__jhPathCache.lastStarted<0.08 then return nil,nil end
 local cloneOk,clone=pcall(k.Clone,simulation)
 if not cloneOk or not clone then
  __jhTraceError("Could not clone the active simulation")
  __jhPathCache.failedKey=key;__jhPathCache.failedAt=os.clock()
  return nil,nil
 end
 __jhPathCache.busy=true
 __jhPathCache.lastStarted=now
 task.spawn(function()
  local ok,paths,finalSimulation,traceError=pcall(__jhRunTrace,clone,direction,power,spin,stepFunction)
  if __jhPathCache.requestKey==key then
   if ok and type(paths)=="table" then
    __jhPathCache.key=key
    __jhPathCache.paths=paths
    __jhPathCache.finalSimulation=finalSimulation
    __jhPathCache.lastError=nil
    __jhPathCache.errorWarned=false
    __jhPathCache.failedKey=nil;__jhPathCache.failedAt=0
    _G.__JUANSHUB_TRACEERR=nil
   else
    __jhTraceError(ok and (traceError or "Physics trace did not settle") or tostring(paths))
    __jhPathCache.failedKey=key;__jhPathCache.failedAt=os.clock()
   end
  end
  __jhPathCache.busy=false
 end)
 return nil,nil
end

local function drawTrajectoryPath(path,color,dotted,maxDistance)
 if type(path)~="table" or #path<2 then return end
 local width=math.clamp(tonumber(r.TrajectoryLineWidth) or 2,1,5)
 local maxSegments=r.LowPerformance and 180 or 360
 local distanceLimit=math.clamp(tonumber(maxDistance) or tonumber(r.TrajectoryLength) or 220,1,1000)
 local travelled=0
 for index=1,#path-1 do
  if A.usedL>=maxSegments or travelled>=distanceLimit then break end
  local fromPoint,toPoint=path[index],path[index+1]
  local delta=toPoint-fromPoint
  local segmentLength=delta.Magnitude
  if segmentLength>0.001 then
   local shownLength=math.min(segmentLength,distanceLimit-travelled)
   local clippedEnd=fromPoint+delta.Unit*shownLength
   local a,visibleA=tableToScreen(fromPoint)
   local b,visibleB=tableToScreen(clippedEnd)
   if a and b and (visibleA or visibleB) then
    local pixelDelta=b-a
    local pixelLength=pixelDelta.Magnitude
    if pixelLength>0.5 then
     if dotted then
      local pixelDirection=pixelDelta.Unit
      local at=0
      while at<pixelLength and A.usedL<maxSegments do
       local finish=math.min(at+7,pixelLength)
       if finish>at then drawSegment(a+pixelDirection*at,a+pixelDirection*finish,color,width,0.12) end
       at+=12
      end
     else
      drawSegment(a,b,color,width,0.12)
     end
    end
   end
   travelled+=shownLength
   if shownLength<segmentLength then break end
  end
 end
end



local function getCue(B)
return B and B.Balls and B.Balls[i.CueBallNumber]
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

local function getMyGroup()
if r.GroupOverride=="Solid"then return"Solid"end
if r.GroupOverride=="Stripe"then return"Stripe"end
local B,C=mySeat()
if B then
if C and C.Groups and C.Groups[B]then return C.Groups[B]end
if u.Rules and u.Rules.Groups and u.Rules.Groups[B]then return u.Rules.Groups[B]end
local D=u.Input and u.Input.Hud
if D and D.Groups and D.Groups[B]then return D.Groups[B]end
end
return nil
end

local function isBreak()
local B=u.Input and u.Input.Simulation
local C,D=mySeat()
return(u.Rules and u.Rules.Phase=="Break")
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















local B={best=nil,bestKey=nil,solving=false,makeable=0,total=0,lastError=nil}

local C={0.50,0.75,1.00}
local D=6

local function pathBlocked(E,F,G,H)
local I=E.Order
if not I then return false end
local J=H-G
local K=J:Dot(J)
for L,M in ipairs(I)do
local N=E.Balls[M]
if N and N~=F and isActive(N)and N.Number~=i.CueBallNumber then
local O
if K<1e-6 then
O=(N.Position-G).Magnitude
else
local P=math.clamp((N.Position-G):Dot(J)/K,0,1)
O=(N.Position-(G+J*P)).Magnitude
end
if O<i.BallDiameter+0.05 then return true end
end
end
return false
end

local function cuePathBlocked(E,F,G)
local H=G-F
local I=H:Dot(H)
local J=E.Order
if not J then return false end
for K,L in ipairs(J)do
local M=E.Balls[L]
if M and isActive(M)and M.Number~=i.CueBallNumber then
local N
if I<1e-6 then
N=(M.Position-F).Magnitude
else
local O=math.clamp((M.Position-F):Dot(H)/I,0,1)
N=(M.Position-(F+H*O)).Magnitude
end
if N<i.BallDiameter+0.05 then return true end
end
end
return false
end


local function simulate(E,F,G,H,I)
if not(m and m.RunToSettle and k.Clone and k.Shoot)then
return nil
end
local J,K=pcall(k.Clone,E)
if not(J and K)then return nil end
if not pcall(k.Shoot,K,F,G,H or Vector2.zero)then return nil end
if not pcall(m.RunToSettle,K)then return nil end

local L=K.Balls[i.CueBallNumber]
local M=not L or L.Pocketed or L.Sinking

local N=false
if I then
local O=K.Balls[I.Number]
if O and(O.Pocketed or O.Sinking)then N=true end
end

local O=K.Balls[8]
local P=O and(O.Pocketed or O.Sinking)

local Q=0
for R=1,15 do
if isLegalFirst(R)then
local S=E.Balls[R]
local T=K.Balls[R]
if S and isActive(S)and T and(T.Pocketed or T.Sinking)then
Q+=1
end
end
end


local R=0
if not M and L then
local S=L.Position
local T=0
local U=0
for V=1,15 do
local W=K.Balls[V]
if W and not W.Pocketed and not W.Sinking and isLegalFirst(V)then
if I and V==I.Number then continue end
U+=1
local X=0
for Y,Z in ipairs(y)do
local _=Z.MouthCentre-W.Position
if _.Magnitude>0.5 then
local aa=_.Unit
local ab=W.Position-aa*i.BallDiameter
local ac=ab-S
if ac.Magnitude>0.5 then
local ad=ac.Unit:Dot(aa)
if ad>X then X=ad end
end
end
end
local aa=(W.Position-S).Magnitude
local ab=1-math.clamp(math.abs(aa-18)/40,0,1)
local ac=math.clamp(X,0,1)
local ad=ab*0.35+ac*0.65
if ad>T then T=ad end
end
end
if U==0 then
T=1-math.clamp((math.abs(S.X)+math.abs(S.Y))/60,0,1)
end
R=T
end

local targetState=I and K.Balls[I.Number] or nil
return{
TargetPotted=N,
CuePotted=M,
EightPotted=P,
MyPotted=Q,
LeaveScore=R,
CueRest=(not M and L)and L.Position or nil,
TargetBallNumber=I and I.Number or nil,
TargetBallPosition=targetState and targetState.Position or nil,
}
end

local function powerLabel(aa)
if aa<0.55 then return"SOFT"
elseif aa<0.68 then return"CTRL"
elseif aa<0.82 then return"MED"
elseif aa<0.95 then return"HARD"
end
return"MAX"
end

function B.compute(aa)
if B.solving then return B.best end
local ab=u.Input
local ac=ab and ab.Simulation
if not ac then return nil end
refreshPocketGeometry(ac)
local ad=getCue(ac)
if not(ad and isActive(ad)and ac.Settled)then return nil end
local E,F=mySeat()
local G=(F and F.ShotIndex or 0)
..":"..math.floor(ad.Position.X*4)
..":"..math.floor(ad.Position.Y*4)
if not aa and B.bestKey==G and B.best then return B.best end

B.solving=true
B.lastError=nil

local ae,af=pcall(function()

if isBreak()then
local H,I=math.huge
for J=1,15 do
local K=ac.Balls[J]
if isActive(K)then
local L=(K.Position-ad.Position).Magnitude
if L<H then H=L;I=K end
end
end
if I then
local J=(I.Position-ad.Position).Unit
B.best={
Dir=J,Power=1.0,Ball=I,Pocket=nil,
Ghost=I.Position-J*i.BallDiameter,
CosCut=1.0,Score=99999,Scratch=false,Dist=H,
Kind="⚡ BREAK",PowerLabel="MAX",
}
B.bestKey=G
return
end
end

local H,I=getTargets(ac)
local J=ab.Hud and ab.Hud.Spin or Vector2.zero




local K={}
for L,M in ipairs(H)do
for N,O in ipairs(y)do
local P=O.MouthCentre-M.Position
local Q=P.Magnitude
if Q<0.5 then continue end
local R=P.Unit
if O.Normal.Magnitude>0.01 and R:Dot(O.Normal)<0.12 then continue end
local S=M.Position-R*i.BallDiameter
local T=S-ad.Position
local U=T.Magnitude
if U<0.5 then continue end
local V=T.Unit
local W=V:Dot(R)
if W<0.22 then continue end

local X=pathBlocked(ac,M,M.Position,O.MouthCentre)
local Y=cuePathBlocked(ac,ad.Position,S)
if X then continue end

local Z=W*5
+(1-math.clamp(Q/(i.PlayWidth*0.9),0,1))*2
+(1-math.clamp(U/(i.PlayWidth*0.9),0,1))*1
if Y then Z-=3 end
if M.Number==8 then Z+=10 end

K[#K+1]={
Dir=V,Ball=M,Pocket=O,Ghost=S,
CosCut=W,GeoScore=Z,Dist=U,
BpDist=Q,
}
end
end


table.sort(K,function(L,M)return L.GeoScore>M.GeoScore end)
local L=math.min(#K,D)




local M={}
for N=1,L do
local O=K[N]
local P,Q,R=1.0,(-math.huge)

for S,T in ipairs(C)do
local U=simulate(ac,O.Dir,T,J,O.Ball)
if U then
local V=0
if U.CuePotted then
V=-99999
elseif U.EightPotted and O.Ball.Number~=8 then
V=-99999
elseif U.TargetPotted then
V=1000
V+=U.LeaveScore*250
V+=U.MyPotted*180
if O.Ball.Number==8 then V+=5000 end
V+=(1-T)*8
else
V=-40+U.LeaveScore*15
end
if V>Q then
Q=V;P=T;R=U
end
end
end


if not R then
Q=O.GeoScore
P=1.0
end

local S=Q+O.CosCut*3+(1-math.clamp(O.BpDist/(i.PlayWidth*0.9),0,1))
M[#M+1]={
Dir=O.Dir,Power=P,Ball=O.Ball,Pocket=O.Pocket,
Ghost=O.Ghost,CosCut=O.CosCut,Score=S,
Scratch=R and R.CuePotted or false,
Dist=O.Dist,Kind=I,
PowerLabel=powerLabel(P),
SimResult=R,
}
end


for N=L+1,math.min(#K,20)do
local O=K[N]
M[#M+1]={
Dir=O.Dir,Power=1.0,Ball=O.Ball,Pocket=O.Pocket,
Ghost=O.Ghost,CosCut=O.CosCut,Score=O.GeoScore-500,
Scratch=false,Dist=O.Dist,Kind=I,
PowerLabel="MAX",SimResult=nil,
}
end




local N=false
for O,P in ipairs(M)do
if P.Score>500 then N=true;break end
end

if not N and#H>=2 then
local O=0
for P,Q in ipairs(H)do
if O>=6 then break end
local R=Q.Position-ad.Position
if R.Magnitude>0.5 then
for S,T in ipairs(H)do
if T==Q then continue end
if O>=6 then break end
for U,V in ipairs(y)do
if O>=6 then break end
local W=V.MouthCentre-T.Position
if W.Magnitude<0.5 then continue end
local X=W.Unit
local Y=T.Position-X*i.BallDiameter
local Z=Y-Q.Position
if Z.Magnitude<0.5 then continue end
local _=Z.Unit
local ae=Q.Position-_*i.BallDiameter
local af=ae-ad.Position
if af.Magnitude<0.5 then continue end
local ag=af.Unit
if ag:Dot(_)<0.3 or _:Dot(X)<0.3 then continue end
O+=1
local ah=simulate(ac,ag,1.0,J,T)
if ah and ah.TargetPotted and not ah.CuePotted then
local ai=600+ah.LeaveScore*80
if ah.EightPotted and T.Number~=8 then ai=-99999 end
M[#M+1]={
Dir=ag,Power=1.0,Ball=T,Pocket=V,
Ghost=ae,CosCut=ag:Dot(_),Score=ai,
Scratch=false,Dist=af.Magnitude,
Kind="⚡ Combo",PowerLabel="MAX",SimResult=ah,
}
end
end
end
end
end
end

B.total=#H*math.max(#y,1)
B.makeable=#M
table.sort(M,function(ae,af)return ae.Score>af.Score end)

if#M>0 and M[1].Score>-500 then
B.best=M[1]
else





local ae,af=(-math.huge)
for ag,ah in ipairs(H)do
local ai=ah.Position-ad.Position
if ai.Magnitude<0.5 then continue end
local O=ai.Unit

local P=simulate(ac,O,0.30,J,ah)
if P then
local Q=0
if P.CuePotted then
Q=-99999
elseif P.EightPotted then
Q=-99999
elseif P.CueRest then

local R=math.huge
local S,T
local U=getMyGroup()
if U=="Solid"then S,T=9,15
elseif U=="Stripe"then S,T=1,7
else S,T=1,15 end
for V=S,T do
local W=ac.Balls[V]
if W and isActive(W)then
local X=(W.Position-P.CueRest).Magnitude
if X<R then R=X end
end
end
Q=math.clamp(R/40,0,1)*50

local V,W=i.PlayWidth/2,i.PlayHeight/2
local X=math.min(
math.abs(P.CueRest.X-V),math.abs(P.CueRest.X+V),
math.abs(P.CueRest.Y-W),math.abs(P.CueRest.Y+W)
)
if X<5 then Q+=15 end
else
Q=-ai.Magnitude*0.5
end
if Q>ae then
ae=Q
af={
Dir=O,Power=0.30,Ball=ah,Pocket=nil,
Ghost=ah.Position-O*i.BallDiameter,
CosCut=0.5,Score=Q,Kind="🛡 Safety",
Scratch=P.CuePotted or false,PowerLabel="SOFT",
SimResult=P,
}
end
end
end
B.best=af
end
B.bestKey=G
end)

if not ae then B.lastError=tostring(af)end
B.solving=false
return B.best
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
local ac=u.Input
if not ac then return false,"No match"end
local ad=ac.State
if ad~="Aiming"and ad~="Charging"and ad~="BallInHand"then return false,"Not aiming"end
if not isMyTurn()then return false,"Not your turn"end
return true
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

function ab.fire(ac,ad)
local ae=u.Input
if not ae or not ae.ShotBindable then return false,"no input"end
local af,ag=ab.canShoot()
if not af then return false,ag end
if not getCue(ae.Simulation)then return false,"no cue"end
local ah=(ae.Hud and ae.Hud.Spin)or Vector2.zero
ae.Power=0
ae.CanPlaceCueBall=false
if q and q.SetPower and ae.Hud then
pcall(q.SetPower,ae.Hud,0)
end
ae.ShotBindable:Fire(ac,math.clamp(ad,0,1),ah)
return true
end

function ab.shootBest()
local ac=B.best or B.compute(true)
if not ac then
return false,B.lastError or"No shot"
end
ab.aimAt(ac.Dir)
local ad,ae=ab.fire(ac.Dir,ac.Power)
if ad then
local af=ac.Kind=="🛡 Safety"and"Safety"or string.format("Ball %d",ac.Ball.Number)
x("⚡ Almighty",string.format("%s • %d%% [%s]",af,math.floor(ac.Power*100),ac.PowerLabel or"MAX"),s.Almighty)
end
return ad,ae
end

function ab.placeBest()
local ac=u.Input
if not ac or ac.State~="BallInHand"then return false,"No BIH"end
local ad=ac.Simulation
local ae=getCue(ad)
if not ae then return false,"No cue"end

local af,ag=i.PlayWidth,i.PlayHeight
local ah=i.BallRadius+0.3
local ai=(u.Rules and u.Rules.BehindHeadString)or false
local E,F=-af/2+ah,af/2-ah
local G,H=-ag/2+ah,ag/2-ah

if ai then
local I,J=pcall(function()return j.BreakSpot end)
if I and typeof(J)=="Vector2"then
local K=J.Y>=0 and 1 or-1
local L=K*(ag/2-ah)
local M=K*(ag/4)
G,H=math.min(L,M),math.max(L,M)
end
end

local I,J=(-math.huge)
local K=getTargets(ad)

for L=E,F,2.5 do
for M=G,H,2.5 do
local N=Vector2.new(L,M)
local O=true
local P=ad.Order
if P then
for Q,R in ipairs(P)do
local S=ad.Balls[R]
if S and S~=ae and isActive(S)and(S.Position-N).Magnitude<i.BallDiameter+0.1 then
O=false;break
end
end
end
if O then
local Q=-((L*L+M*M)*1e-4)
for R,S in ipairs(K)do
for T,U in ipairs(y)do
local V=U.MouthCentre-S.Position
if V.Magnitude>0.5 then
local W=V.Unit
local X=S.Position-W*i.BallDiameter
local Y=X-N
if Y.Magnitude>0.5 then
local Z=Y.Unit:Dot(W)
if Z>0.45 and not pathBlocked(ad,S,S.Position,U.MouthCentre)then
Q+=Z*3
end
end
end
end
end
if Q>I then I=Q;J=N end
end
end
end

if not J then return false,"No spot"end
ae.Position=J
local L=ac.View
if L and g:FindFirstChild"PoolViewController"then
local M,N=pcall(require,g.PoolViewController)
if M and N and N.SetBall then
pcall(N.SetBall,L,i.CueBallNumber,J)
end
end
x("🧲 Placed",string.format("(%.1f, %.1f)",J.X,J.Y),s.Good)
return true
end

function ab.setSpin(ac)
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

local ai=z and z.ViewportSize or Vector2.new(1280,720)
local E=math.clamp(ai.X-20,280,350)
local F=math.clamp(ai.Y-50,360,520)

local G=make("CanvasGroup",{Name="Panel",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.fromOffset(E,F),BackgroundColor3=s.Bg,BorderSizePixel=0,GroupTransparency=1,Visible=false,Parent=ae})
addCorner(G,14);addStroke(G,s.Border,1.2,0.2)
v.Panel=G

local H=false
v.isOpen=function()return H end
v.setOpen=function(I)
H=I
if I then
G.Visible=true;G.Position=UDim2.new(0.5,0,0.5,30)
c:Create(G,TweenInfo.new(0.28,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.new(0.5,0,0.5,0),GroupTransparency=0}):Play()
else
c:Create(G,TweenInfo.new(0.22,Enum.EasingStyle.Quart,Enum.EasingDirection.In),{Position=UDim2.new(0.5,0,0.5,30),GroupTransparency=1}):Play()
task.delay(0.24,function()if not H then G.Visible=false end end)
end
end

local I=make("Frame",{Size=UDim2.new(1,0,0,52),BackgroundColor3=s.BgCard,BorderSizePixel=0,Parent=G})
addCorner(I,14)
make("Frame",{Position=UDim2.new(0,0,1,-14),Size=UDim2.new(1,0,0,14),BackgroundColor3=s.BgCard,BorderSizePixel=0,Parent=I})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,16,0,8),Size=UDim2.new(1,-70,0,20),Font=Enum.Font.GothamBold,TextSize=17,TextColor3=s.Almighty,TextXAlignment=Enum.TextXAlignment.Left,Text="JUAN'S HUB",Parent=I})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,16,0,28),Size=UDim2.new(1,-70,0,14),Font=Enum.Font.Gotham,TextSize=10,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,Text="JUAN'S HUB  •  VERSION 2.4.22",Parent=I})
local J=make("TextButton",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.fromOffset(28,28),BackgroundColor3=s.BgSub,Text="✕",TextSize=12,Font=Enum.Font.GothamBold,TextColor3=s.Bad,BorderSizePixel=0,Parent=I})
addCorner(J,8)
onConn(J.Activated:Connect(function()v.setOpen(false)end))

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
local function infoCard(pageName,title,body)
 local card=make("Frame",{BackgroundColor3=s.BgSub,Size=UDim2.new(1,0,0,76),BorderSizePixel=0})
 addCorner(card,8);addStroke(card,s.Border,1,0.5)
 make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,8),Size=UDim2.new(1,-20,0,18),Font=Enum.Font.GothamBold,TextSize=11,TextColor3=s.Almighty,TextXAlignment=Enum.TextXAlignment.Left,Text=title,Parent=card})
 make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,29),Size=UDim2.new(1,-20,0,40),Font=Enum.Font.Gotham,TextSize=9,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,Text=body,Parent=card})
 card.Parent=pages[pageName]
end
infoCard("Home","JUAN'S HUB","Welcome back. Select a section from the left navigation.")
infoCard("Settings","CUSTOMIZATION","Manage the hub interface and display preferences here.")
infoCard("Update Logs","VERSION 2.4.22","v2.4.22: refreshes pocket geometry through JUAN'S HUB's supported PoolGeometry.GetPockets() API before solver/render use; projects 2D pocket and path markers through PoolTableRenderer2D.GetScreenRect/TableToScale and keeps 3D coordinates aligned with the hub's table mapping; restores TARGET selection from the current validated solver result while a physics trace is pending; samples cloned live simulations through the available PoolStepper/PoolPhysics per-step API (Step, StepSimulation, or Advance variants) for real per-ball path points, including final pocketed-ball endpoints; draws solid/dotted ball paths and applies Trajectory Length cumulatively; reports missing trace API exports through __JUANSHUB_TRACEERR and preserves low-performance overlays between refresh frames.")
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
if N then B.compute(true);if B.best and u.Input and u.Input.State=="Aiming"then ab.aimAt(B.best.Dir,true)end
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
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,24),Size=UDim2.new(1,-28,0,22),Font=Enum.Font.Gotham,TextSize=10,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,Text="2-Phase solver. Geo screen → top 6 simulated × 3 powers. Zero lag.",Parent=Q})
add(Q)


activePage="Gameplay"
add(makeSec"🤖 Never-Loses Auto Play")
add(makeToggle("Auto Play (AFK)","Runs out the table autonomously",r.AutoPlay,function(R)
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


local S=make("Frame",{AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-8),Size=UDim2.new(1,-24,0,26),BackgroundTransparency=1,Parent=G})
make("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,-85,1,0),Font=Enum.Font.GothamBold,TextSize=11,TextColor3=s.TextDim,TextXAlignment=Enum.TextXAlignment.Left,Text="JUAN'S HUB",Parent=S})
local T=makeBtn("UNLOAD",s.BgSub,26,function()_G.__JUANSHUB.Unload()end,UDim2.new(0,75,1,0))
T.AnchorPoint=Vector2.new(1,0.5);T.Position=UDim2.new(1,0,0.5,0);T.TextColor3=s.Bad;T.TextSize=10;T.Parent=S
v.setOpen(true) -- Show the complete JUAN'S HUB window on successful startup.


local function enableDrag(U,V)
local W,X,Y=false
onConn(U.InputBegan:Connect(function(Z)
if Z.UserInputType==Enum.UserInputType.MouseButton1 or Z.UserInputType==Enum.UserInputType.Touch then W=true;X=Z.Position;Y=V.Position end
end))
onConn(d.InputChanged:Connect(function(Z)
if W and(Z.UserInputType==Enum.UserInputType.MouseMovement or Z.UserInputType==Enum.UserInputType.Touch)then
local _=Z.Position-X
V.Position=UDim2.new(Y.X.Scale,Y.X.Offset+_.X,Y.Y.Scale,Y.Y.Offset+_.Y)
end
end))
onConn(d.InputEnded:Connect(function(Z)
if Z.UserInputType==Enum.UserInputType.MouseButton1 or Z.UserInputType==Enum.UserInputType.Touch then W=false end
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
 if isCue then return Color3.new(1,1,1),false end
 local numberValue=tonumber(number)
 if numberValue==8 then return Color3.new(0,0,0),false end
 if numberValue and numberValue>=9 and numberValue<=15 then
  return __jhBallPalette[numberValue-8] or Color3.new(1,1,1),true
 end
 return __jhBallPalette[numberValue] or Color3.new(1,1,1),false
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
 local _,matchState=mySeat()
 local expectedKey=tostring(matchState and matchState.ShotIndex or 0)..":"..math.floor(cue.Position.X*4)..":"..math.floor(cue.Position.Y*4)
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
 for index,pocket in ipairs(y)do
  local centre=__jhPocketCenter(pocket)
  if centre then
   local screen,visible=pocketToScreen(centre)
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
 end
 if not targetVisible then A.TargetTag.Visible=false end
end

local __jhLastVisualFrame=0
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
 if not matchState or matchState.Phase~="Playing" or not simulation then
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
  if (not direction or direction.Magnitude<1e-4) and B.best and B.best.Dir then direction=B.best.Dir end
  if direction and direction.Magnitude>1e-4 then
   direction=direction.Unit
   local power=math.max(tonumber(input.Power) or 0,0)
   if power<=0.001 and B.best and tonumber(B.best.Power) then power=B.best.Power end
   local spin=(input.Hud and input.Hud.Spin) or Vector2.zero
   tracedPaths,traceSimulation=__jhRequestTrace(simulation,matchState,cue,direction,power,spin)
   targetPocket=__jhPredictedPocketFromTrace(tracedPaths,traceSimulation,cueId)
   if not targetPocket then targetPocket=__jhBestTargetPocket() end
  end
 else
  targetPocket=__jhBestTargetPocket()
 end
 __jhDrawPredictedPockets(targetPocket)
 if not r.TrajectoryLines or not tracedPaths then endDraw();return end
 for ballId,path in pairs(tracedPaths)do
  local ball=(simulation.Balls and simulation.Balls[ballId]) or (traceSimulation and traceSimulation.Balls and traceSimulation.Balls[ballId])
  local ballNumber=ball and (ball.Number or tonumber(ballId)) or tonumber(ballId)
  local isCue=tostring(ballId)==tostring(cueId)
  local color,dotted=__jhBallTrajectoryStyle(ballNumber,isCue)
  drawTrajectoryPath(path,color,dotted,r.TrajectoryLength)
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
local ah=false
local ai

local function stickyStep()
if not r.StickyAim then return end
local E=u.Input
if not(E and E.State=="Aiming")then return end
local F=B.best or B.compute(false)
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
local H=B.best or B.compute(false)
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
if H and H.Turn==I then
task.defer(function()B.compute(true)end)
end
end


if F=="BallInHand"and r.AutoPlaceBIH and not af and G then
af=true
task.spawn(function()
task.wait(0.2)
if u.Input and u.Input.State=="BallInHand"then
ab.placeBest()
task.wait(0.1)
B.bestKey=nil
B.compute(true)
end
end)
end

if r.AutoPlay and G and not ae and(F=="Aiming"or(F=="BallInHand"and af))then
ae=true
local K=F=="BallInHand"
task.spawn(function()
task.wait(math.max(r.AutoDelay or 0.6,0.25))
local L=u.Input
local M=L and L.State
if not(r.AutoPlay and L and(M=="Aiming"or(M=="BallInHand"and K)))then
ae=false;return
end
local N=B.compute(true)
if N then

if N.Ball and N.Ball.Number==8 then
local O=(L.Hud and L.Hud.Spin)or Vector2.zero
local P=simulate(L.Simulation,N.Dir,N.Power,O,N.Ball)
if not P or not P.TargetPotted or P.CuePotted then
x("🛡 Safety","8-ball shot unsafe — playing safe",s.Warn)

ae=false;return
end
end
ab.aimSmooth(N.Dir,0.28)
local O=os.clock()
while ab.aimAnimating()and os.clock()-O<1.0 do task.wait(0.02)end
task.wait(0.08)
if u.Input and(u.Input.State=="Aiming"or(K and u.Input.State=="BallInHand"))then
ab.fire(N.Dir,N.Power)
end
end
ab.releaseAim()
ae=false
end)
end

if not G or F=="Simulating"then ae=false end
end

onConn(b.RenderStepped:Connect(function(E)
pcall(function()
updateStatus()
renderGuides()
aimAnimStep()
stickyStep()
aimAssistStep(E)
automationStep()
end)
end))




onConn(d.InputBegan:Connect(function(E,F)
if F then return end
if E.KeyCode==Enum.KeyCode.RightShift then v.setOpen(not v.isOpen())
elseif E.KeyCode==Enum.KeyCode.T then
local G=B.compute(true)
if G and u.Input then ab.aimAt(G.Dir,true);task.delay(0.8,ab.releaseAim)
x("🎯 Locked",string.format("Ball %d",G.Ball.Number),s.Accent)end
elseif E.KeyCode==Enum.KeyCode.G then ab.shootBest()
elseif E.KeyCode==Enum.KeyCode.B then ab.placeBest()end
end))




local E=false
local function Unload()
if E then return end
E=true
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
