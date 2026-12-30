local a=game:GetService("Players")
local b=game:GetService("RunService")
local c=game:GetService("UserInputService")
local d=game:GetService("TweenService")
local e=game:GetService("HttpService")
local f=a.LocalPlayer
local g=(getgenv and getgenv())or _G
if type(g.BobaUnload)=="function"then pcall(g.BobaUnload)end
local h=true
local i={}
local j={
Bg=Color3.fromRGB(17,17,24),Side=Color3.fromRGB(22,22,31),Panel=Color3.fromRGB(27,27,38),
Line=Color3.fromRGB(50,48,68),Text=Color3.fromRGB(232,228,245),Muted=Color3.fromRGB(135,130,160),
Accent=Color3.fromRGB(236,112,196),Accent2=Color3.fromRGB(150,110,255),
}
local k={
{"Pink",Color3.fromRGB(255,80,140)},{"Violet",Color3.fromRGB(170,120,255)},
{"Mint",Color3.fromRGB(90,230,160)},{"White",Color3.fromRGB(255,255,255)},
{"Yellow",Color3.fromRGB(255,210,90)},
}
local l={
AimEnabled=false,AimMode="Hold",AimNPCs=false,SilentAim=false,VisCheck=true,TargetPart="Head",AimKey=Enum.KeyCode.E,
Smooth=35,Predict=false,TrigEnabled=false,TrigDelay=60,HitChance=80,
SilentOffX=0,SilentOffY=0,AimMethod="Raycast",SilentSpread=0.3,ShotOnly=false,RedirectMs=300,TrigPart=true,AutoLoad=false,AutoSave=false,Probe=false,
FovShow=true,FovRadius=120,FovFill=false,FovColor=k[4][2],
Priority="Crosshair",AimTeam=false,AimFriends=false,AimMatchTeam=true,AimMatchGame=true,
Esp=true,Box=true,Tracer=true,TracerOrigin="Bottom",Name=true,Health=true,Dist=true,
MaxDist=1500,EspTeam=false,EspMatchTeam=true,EspMatchGame=true,HideDead=true,EspColor=k[1][2],EspTracerColor=k[1][2],EspTextColor=k[1][2],
Skeleton=false,EspSkelColor=k[4][2],TargetName="",
BoxStyle="Full",BoxFill=false,EspFillColor=k[1][2],EspFillTrans=0.75,
WorldSky=false,WorldSkyAll="",WorldSkyBk="",WorldSkyDn="",WorldSkyFt="",WorldSkyLf="",WorldSkyRt="",WorldSkyUp="",
WorldSounds=false,WorldSoundFind=false,WorldShotId="rbxassetid://5859316293",WorldKillId="rbxassetid://7361085557",WorldShotVol=2.5,WorldKillVol=2.5,
AutoFire=false,AutoIgnoreFov=true,AutoVis=true,AutoRange=300,AutoDelay=0,AutoEquip=true,AutoAim="Smart",
Fly=false,FlySpeed=80,FlyKey=Enum.KeyCode.F,ClickTP=false,TPWalk=false,TPWalkSpeed=40,FlyPanel=false,TPWalkPanel=false,
Hitbox=false,HitboxSize=8,HbEnemiesOnly=true,Chams=true,HbFill=Color3.fromRGB(255,105,180),HbFillTrans=0.5,
EspChams=false,EspChamsFill=Color3.fromRGB(105,205,255),EspChamsTrans=0.22,
Avatar=false,AvatarName="",AvatarAnims=false,AvatarAnimAll="Default",AvatarIdle1="Default",AvatarIdle2="Default",
AvatarWalk="Default",AvatarRun="Default",AvatarJump="Default",AvatarFall="Default",
MenuKey=Enum.KeyCode.RightControl,Watermark=true,Notifs=true,ConfigName="default",
}
local m={}
for n,o in pairs(l)do m[n]=o end
local n={
{"Astronaut",891621366,891633237,891667138,891636393,891627522,891617961},
{"Bubbly",910004836,910009958,910034870,910025107,910016857,910001910},
{"Cartoony",742637544,742638445,742640026,742638842,742637942,742637151},
{"Elder",845397899,845400520,845403856,845386501,845398858,845396048},
{"Knight",657595757,657568135,657552124,657564596,658409194,657600338},
{"Ninja",656117400,656118341,656121766,656118852,656117878,656115606},
{"Pirate",750781874,750782770,750785693,750783738,750782230,750780242},
{"Robot",616088211,616089559,616095330,616091570,616090535,616087089},
{"Stylish",616136790,616138447,616146177,616140816,616139451,616134815},
{"SuperHero",616111295,616113536,616122287,616117076,616115533,616108001},
{"Zombie",616158929,616160636,616168032,616163682,616161997,616157476},
{"Confident",1069977950,1069987858,1070017263,1070001516,1069984524,1069973677},
}
n.names={"Default"}
for o,p in ipairs(n)do n.names[o+1]=p[1]end
local o={
{"Aimbot",
{{"Aimbot",{"toggle","Enable Aimbot","AimEnabled"},{"toggle","Silent Aim","SilentAim"},
{"toggle","Visible Check","VisCheck"},{"drop","Target Part",{"Head","Torso","Closest"},"TargetPart"},
{"drop","Aim Mode",{"Hold","Always"},"AimMode"},{"bind","Aim Key","AimKey"},{"slider","Smoothness",0,100,35,"Smooth","%"},
{"toggle","Prediction","Predict"}},
{"Triggerbot",{"toggle","Enable Triggerbot","TrigEnabled"},{"slider","Delay",0,500,60,"TrigDelay"," ms"},
{"slider","Hit Chance",1,100,80,"HitChance","%"},
{"toggle","Aim At Target Part","TrigPart"},
{"slider","Redirect Window",50,800,300,"RedirectMs"," ms"}},
{"Auto Fire",{"toggle","Enable Auto Fire","AutoFire"},{"toggle","Auto Equip Gun","AutoEquip"},
{"drop","Fire At",{"Smart","Selected Part","Focus Point"},"AutoAim"},{"toggle","Ignore FOV","AutoIgnoreFov"},
{"toggle","Visible Only","AutoVis"},{"slider","Range",50,1500,300,"AutoRange"," st",10},
{"slider","Delay",0,500,0,"AutoDelay"," ms"}},
{"Method",{"toggle","Only On Shot","ShotOnly"}}},
{{"FOV Circle",{"toggle","Show Circle","FovShow"},{"slider","Radius",20,400,120,"FovRadius"," px"},
{"toggle","Filled","FovFill"},{"color","Color","FovColor",4}},
{"Targeting",{"drop","Priority",{"Distance","Health","Crosshair"},"Priority"},
{"toggle","Team Check","AimTeam"},{"toggle","Ignore Friends","AimFriends"},{"toggle","Target NPCs","AimNPCs"},
{"textbox","Target Player","TargetName","name (optional)"},
{"toggle","Match: Hide Teammates","AimMatchTeam"},{"toggle","Match: Same Game Only","AimMatchGame"}},
{"Silent Offset",{"slider","X Offset",-3,3,0,"SilentOffX"," st",0.05},
{"slider","Y Offset",-3,3,0,"SilentOffY"," st",0.05},
{"slider","Spread",0,1.5,0.3,"SilentSpread"," st",0.05},{"button","Zero Offset"}},
{"Preview",{"preview"}}}},
{"Visuals",
{{"ESP",{"toggle","Enable ESP","Esp"},{"toggle","Boxes","Box"},{"drop","Box Style",{"Full","Corner"},"BoxStyle"},
{"toggle","Box Fill","BoxFill"},{"slider","Fill Transparency",0,1,0.75,"EspFillTrans","",0.05},{"toggle","Tracers","Tracer"},
{"drop","Tracer Origin",{"Bottom","Center","Top"},"TracerOrigin"},{"toggle","Names","Name"},
{"toggle","Health","Health"},{"toggle","Distance","Dist"},{"toggle","Skeleton","Skeleton"}}},
{{"Filters",{"slider","Max Distance",100,5000,1500,"MaxDist"," st"},{"toggle","Team Check","EspTeam"},
{"toggle","Match: Hide Teammates","EspMatchTeam"},{"toggle","Match: Same Game Only","EspMatchGame"}},
{"Player Chams",{"toggle","Enable Player Chams","EspChams"},{"color","Chams Color","EspChamsFill"},
{"slider","Chams Transparency",0,1,0.22,"EspChamsTrans","",0.05}},
{"Colors",{"color","Box Color","EspColor"},{"color","Fill Color","EspFillColor"},{"color","Tracer Color","EspTracerColor"},
{"color","Text Color","EspTextColor"},
{"color","Skeleton Color","EspSkelColor"}}}},
{"Hitbox",
{{"Hitbox Expander",{"toggle","Enable Hitbox Expander","Hitbox"},{"slider","Size",2,40,8,"HitboxSize"," st"},
{"toggle","Enemies Only","HbEnemiesOnly"}}},
{{"Chams",{"toggle","Show Chams","Chams"},{"color","Fill Color","HbFill"},
{"slider","Fill Transparency",0,1,0.5,"HbFillTrans","",0.05}}}},
{"Movement",
{{"Fly",{"toggle","Enable Fly","Fly"},{"slider","Fly Speed",20,500,80,"FlySpeed"," st/s",10},
{"bind","Fly Key","FlyKey"},{"toggle","Click TP","ClickTP"},{"button","Toggle Fly Menu"}}},
{{"TPWalk",{"toggle","Enable TPWalk","TPWalk"},{"slider","TPWalk Speed",10,200,40,"TPWalkSpeed"," st/s",5},
{"button","Toggle TPWalk Menu"}}}},
{"World",
{{"Skybox",{"toggle","Custom Skybox","WorldSky"},{"textbox","All Faces","WorldSkyAll","asset id"},
{"textbox","Back","WorldSkyBk","asset id"},{"textbox","Down","WorldSkyDn","asset id"},
{"textbox","Front","WorldSkyFt","asset id"},{"textbox","Left","WorldSkyLf","asset id"},
{"textbox","Right","WorldSkyRt","asset id"},{"textbox","Up","WorldSkyUp","asset id"}}},
{{"Gun Sounds",{"toggle","Custom Gun Sounds","WorldSounds"},{"textbox","Gunshot Sound","WorldShotId","asset id"},
{"slider","Gunshot Volume",0,10,2.5,"WorldShotVol","",0.1},{"textbox","Gunkill Sound","WorldKillId","asset id"},
{"slider","Gunkill Volume",0,10,2.5,"WorldKillVol","",0.1},{"toggle","Find Playing Sounds","WorldSoundFind"}}}},
{"Avatar",
{{"Copy Avatar",{"toggle","Copy Avatar","Avatar"},{"textbox","Username / Id","AvatarName","roblox name"},
{"button","Copy Now"}}},
{{"Animations",{"toggle","Custom Animations","AvatarAnims"},{"drop","All Animations",n.names,"AvatarAnimAll"},
{"drop","Idle 1",n.names,"AvatarIdle1"},{"drop","Idle 2",n.names,"AvatarIdle2"},
{"drop","Walk",n.names,"AvatarWalk"},{"drop","Run",n.names,"AvatarRun"},
{"drop","Jump",n.names,"AvatarJump"},{"drop","Fall",n.names,"AvatarFall"}}}},
{"Misc",
{{"Interface",{"bind","Menu Key","MenuKey"},{"toggle","Watermark","Watermark"},
{"toggle","Notifications","Notifs"}}},
{{"Config",{"drop","Config",{"default","legit","rage"},"ConfigName"},{"toggle","Auto Load On Start","AutoLoad"},{"toggle","Auto Save Changes","AutoSave"},{"button","Save Config"},
{"button","Load Config"},{"button","Reset Settings"}}}},
}
local p=setmetatable({},{__mode="k"})
local function q(r,s,t)
local u=Instance.new(r)
for v,w in pairs(s)do u[v]=w end
if t then
if u:IsA("GuiObject")and s.LayoutOrder==nil then
p[t]=(p[t]or 0)+1
u.LayoutOrder=p[t]
end
u.Parent=t
end
return u
end
local function r(s,t)return q("UICorner",{CornerRadius=UDim.new(0,t)},s)end
local function s(t,u,v)
return q("UIStroke",{Color=u,Thickness=v or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},t)
end
local function t(u,v,w)
d:Create(u,TweenInfo.new(w or 0.15,Enum.EasingStyle.Quad),v):Play()
end
local function u(v)
return v.UserInputType==Enum.UserInputType.MouseButton1 or v.UserInputType==Enum.UserInputType.Touch
end
local function v(w)
return w.UserInputType==Enum.UserInputType.MouseMovement or w.UserInputType==Enum.UserInputType.Touch
end
local function w(x,y)
return q("UIListLayout",{Padding=UDim.new(0,y),SortOrder=Enum.SortOrder.LayoutOrder},x)
end
local x=f:WaitForChild("PlayerGui")
local function y(z)
local A={
function()return game:GetService("CoreGui")end,
function()return gethui and gethui()end,
function()return x end,
}
for B,C in ipairs(A)do
local D,E=pcall(C)
if D and typeof(E)=="Instance"and pcall(function()z.Parent=E end)and z.Parent==E then
return E
end
end
return nil
end
local z=q("ScreenGui",{Name="BobaHud",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=50})
local A=y(z)
if not A then error("boba.cc: no GUI parent accepted the HUD")end
local B=q("Frame",{
AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundTransparency=1,BorderSizePixel=0,
},z)
r(B,999)
local C=s(B,l.FovColor,1.5)
local function D()
B.Visible=l.FovShow
B.Size=UDim2.fromOffset(l.FovRadius*2,l.FovRadius*2)
B.BackgroundColor3=l.FovColor
B.BackgroundTransparency=l.FovFill and 0.88 or 1
C.Color=l.FovColor
end
D()
local E=q("Frame",{
Position=UDim2.fromOffset(10,10),Size=UDim2.fromOffset(0,24),AutomaticSize=Enum.AutomaticSize.X,
BackgroundColor3=j.Bg,BorderSizePixel=0,
},z)
r(E,4)
s(E,j.Line)
q("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},E)
local F=q("TextLabel",{
Size=UDim2.fromOffset(0,24),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=1,Text="boba.cc",
Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=j.Text,
},E)
local G=q("Frame",{Size=UDim2.new(1,0,0,2),BackgroundColor3=j.Accent,BorderSizePixel=0},E)
q("UIGradient",{Color=ColorSequence.new(j.Accent,j.Accent2)},G)
local function H(I)
local J=I.Character
return J and J:FindFirstChildOfClass("Humanoid")
end
local function I(J)
return f.Team~=nil and J.Team==f.Team
end
local J={}
local function K(L)
local M=J[L]
if M==nil then
J[L]=false
task.spawn(function()
local N,O=pcall(f.IsFriendsWith,f,L.UserId)
J[L]=N and O==true
end)
return false
end
return M
end
local L,M={},0
local N
local function O()
local P={}
for Q,R in ipairs(a:GetPlayers())do
if R~=f and R.Character then table.insert(P,{player=R,char=R.Character})end
end
if l.AimNPCs then
if os.clock()-M>1 then
M=os.clock()
table.clear(L)
for Q,R in ipairs(workspace:GetDescendants())do
local S=R:IsA("Humanoid")and R.Parent
if S and S:IsA("Model")and S~=f.Character and S.Name~="BobaAvatarShell"and not a:GetPlayerFromCharacter(S)then
table.insert(L,S)
end
end
end
for Q,R in ipairs(L)do
if R.Parent then table.insert(P,{char=R})end
end
end
return P
end
local function P(Q)
local R=l.TargetName
if R==""then return false end
R=string.lower(R)
return not(string.find(string.lower(Q.Name),R,1,true)or string.find(string.lower(Q.DisplayName),R,1,true))
end
local function Q(R)
local S=R.char:FindFirstChildOfClass("Humanoid")
if not S or S.Health<=0 then return nil end
local T=R.player
if T then
if l.AimTeam and I(T)then return nil end
if not N(T,l.AimMatchTeam,l.AimMatchGame)then return nil end
if l.AimFriends and K(T)then return nil end
if P(T)then return nil end
elseif l.TargetName~=""then
return nil
end
return S
end
local R=RaycastParams.new()
R.FilterType=Enum.RaycastFilterType.Exclude
local S=RaycastParams.new()
S.FilterType=Enum.RaycastFilterType.Exclude
local T={char=nil,me=nil,second=RaycastParams.new()}
T.second.FilterType=Enum.RaycastFilterType.Exclude
local function U(V,W,X)
local Y=f.Character
if T.char~=X or T.me~=Y then
T.char,T.me=X,Y
S.FilterDescendantsInstances=Y and{X,Y}or{X}
end
local Z=Y and Y:FindFirstChild("HumanoidRootPart")
local _=Z and Z.Position or V.CFrame.Position
local aa=W.Position-_
local ab=workspace:Raycast(_,aa,S)
if not ab then return true end
local ac
for ad=1,4 do
local ae=ab.Instance
if ae.ClassName=="Terrain"or ae.Transparency<1 then return false end
ac=ac or(Y and{X,Y}or{X})
ac[#ac+1]=ae
T.second.FilterDescendantsInstances=ac
ab=workspace:Raycast(_,aa,T.second)
if not ab then return true end
end
return false
end
local function V(W,X,Y)
local Z=W:FindFirstChild("Head")
local _=W:FindFirstChild("UpperTorso")or W:FindFirstChild("Torso")or W:FindFirstChild("HumanoidRootPart")
if l.TargetPart=="Head"then return Z or _ end
if l.TargetPart=="Torso"then return _ or Z end
local aa,ab
for ac,ad in ipairs({Z or _,_ or Z})do
local ae=X:WorldToViewportPoint(ad.Position)
local af=(Vector2.new(ae.X,ae.Y)-Y).Magnitude
if not ab or af<ab then aa,ab=ad,af end
end
return aa
end
local function W(X)
local Y=X.ViewportSize/2
local Z,_
for aa,ab in ipairs(O())do
local ac=Q(ab)
local ad=ac and V(ab.char,X,Y)
if ad then
local ae=X:WorldToViewportPoint(ad.Position)
if ae.Z>0 then
local af=(Vector2.new(ae.X,ae.Y)-Y).Magnitude
if af<=l.FovRadius and(not l.VisCheck or U(X,ad,ab.char))then
local ag=af
if l.Priority=="Distance"then
ag=ae.Z
elseif l.Priority=="Health"then
ag=ac.Health
end
if not _ or ag<_ then Z,_=ad,ag end
end
end
end
end
return Z
end
local X={armed=false,hooked={index=false,namecall=false},matchState=nil}
local Y
local Z={target=nil,since=0,allowed=false,last=0,force=nil,hookFailed={},nextScan=0}
local _={tool=nil,conn=nil,untilT=0,weapon=nil,root=nil}
local aa=0.08
local ab={start=-1,rx=0,ry=0}
local ac={part=nil,t=-1,nextScan=0}
local function ad()return(math.random()+math.random()+math.random()-1.5)/1.5 end
local ae
local function af()return l.AimMethod=="Raycast"and"namecall"or"index"end
local function ag()return Z.hookFailed.namecall and"index"or"namecall"end
local ah,ai=0,0
local function aj(ak)
if not l.Probe then return end
local al=os.clock()
if al-ai>1 then ai,ah=al,0 end
ah+=1
if ah<=12 then print("[boba probe] "..ak)end
end
local function ak(al)
if c.MouseBehavior==Enum.MouseBehavior.LockCenter or not c.MouseEnabled then
return al.ViewportSize/2
end
return c:GetMouseLocation()
end
local function al(am)
local an=X.matchState
if not an then return false end
local ao,ap=pcall(function()return an.sameGame(am,f)and not an.sameTeam(am,f)end)
return ao and ap==true
end
X.clearParams=RaycastParams.new()
X.clearParams.FilterType=Enum.RaycastFilterType.Exclude
local function am(an,ao,ap)
local aq=X.matchState
local ar,as=pcall(aq.getMatchId,f)
local at=workspace:FindFirstChild("ActiveMaps")
local au=ar and type(as)=="string"and at and at:FindFirstChild(as)or nil
local av={f.Character}
local aw=X.clearParams
local ax=ao.Position-an
for ay=1,12 do
aw.FilterDescendantsInstances=av
local az=workspace:Raycast(an,ax,aw)
if not az then return true end
local aA=az.Instance
if aA:IsDescendantOf(ap)then return true end
local aB=aA:FindFirstAncestorOfClass("Model")
local aC=aB and a:GetPlayerFromCharacter(aB)
if aC then
if al(aC)then return false end
table.insert(av,aB)
elseif au and aA:IsDescendantOf(au)and aA.Transparency>=1 then
table.insert(av,aA)
else
return false
end
end
return false
end
local function an(ao,ap,aq)
local ar,as
for at,au in ipairs(a:GetPlayers())do
local av=au~=f and au.Character
local aw=av and av:FindFirstChildOfClass("Humanoid")
if aw and aw.Health>0 and al(au)and not(l.AimFriends and K(au))and not P(au)then
local ax=V(av,ao,aq)
if ax then
local ay=ao:WorldToViewportPoint(ax.Position)
local az=(Vector2.new(ay.X,ay.Y)-aq).Magnitude
if ay.Z>0 and az<=l.FovRadius then
local aA=az
if l.Priority=="Distance"then
aA=(ax.Position-ap).Magnitude
elseif l.Priority=="Health"then
aA=aw.Health
end
if(not as or aA<as)and(not l.VisCheck or am(ap,ax,av))then
ar,as=ax,aA
end
end
end
end
end
return ar
end
local function ao()
local ap=workspace.CurrentCamera
local aq=f.Character
local ar=aq and aq:FindFirstChild("HumanoidRootPart")
if not(ap and ar)then return nil end
return an(ap,ar.Position,ak(ap))
end
local function ap(aq,ar,as)
local at=aq.Position
if as and l.SilentAim and ar then
local au=ar.CFrame
local av=math.clamp(l.SilentSpread,0,1.5)
local aw=math.clamp(l.SilentOffX,-3,3)+ab.rx*av
local ax=math.clamp(l.SilentOffY,-3,3)+ab.ry*av
at+=au.RightVector*aw+au.UpVector*ax
end
return at
end
local function aq()
local ar=ao()
return ar and ap(ar,workspace.CurrentCamera,true)or nil
end
local ar=c.IsMouseButtonPressed
local function as()
if not l.ShotOnly then return true end
if ar(c,Enum.UserInputType.MouseButton1)then return true end
return os.clock()<=_.untilT
end
local function at()
if Z.force~=nil then return true end
if ar(c,Enum.UserInputType.MouseButton1)then return true end
return os.clock()<=_.untilT
end
local function au()
local av=os.clock()
local aw=Z.force
if aw then
if av<=aw.untilT then
if aw.hold then
local ax=aw.part
if ax and ax.Parent then return ax.CFrame*aw.offset end
return aw.pos
end
if not aw.used then
aw.used=true
aw.untilT=math.min(aw.untilT,av+0.06)
end
return aw.pos
end
Z.force=nil
end
if l.SilentAim and X.armed and as()then
local ax=ac.part
if ax and ax.Parent and av-ac.t<0.15 then
if av-ab.start>aa then
ab.start=av
ab.rx,ab.ry=ad(),ad()
end
return ap(ax,workspace.CurrentCamera,true)
end
end
return nil
end
local function av(aw)
if not(l.SilentAim and X.armed and _.weapon)then
ac.part=nil
return
end
if aw<ac.nextScan then return end
ac.nextScan=aw+0.033
ac.part,ac.t=ao(),aw
end
local function aw(ax)
local ay=ac.part
if ay and ay.Parent and ax-ac.t<0.15 then return ay end
return nil
end
i[#i+1]=c.InputBegan:Connect(function(ax)
if ax.UserInputType==Enum.UserInputType.MouseButton1 or ax.UserInputType==Enum.UserInputType.Touch then
_.untilT=os.clock()+l.RedirectMs/1000
end
end)
local function ax()
local ay=f.Character
local az=ay and ay:FindFirstChildOfClass("Tool")
if az and az:FindFirstChild("fire")and az:FindFirstChild("showBeam")then return az end
return nil
end
local function ay()
_.weapon=ax()
local az=f.Character
_.root=az and az:FindFirstChild("HumanoidRootPart")
local aA=f.Character and f.Character:FindFirstChildOfClass("Tool")
if aA==_.tool then return end
if _.conn then _.conn:Disconnect()end
_.tool,_.conn=aA,nil
if aA then
_.conn=aA.Activated:Connect(function()_.untilT=os.clock()+l.RedirectMs/1000 end)
end
end
local function az(aA)
if not getcallingscript then return true,false end
local aB,aC=pcall(getcallingscript)
aC=aB and aC or nil
if aC==nil then return true,false end
local aD=aC
for aE=1,6 do
if aD==aA then return true,true end
aD=aD.Parent
if aD==nil then break end
end
return false,true
end
local function aA(aB,aC)
local aD=g.BobaHooks
if not aD then
aD={}
g.BobaHooks=aD
end
local aE=aD[aB]
if not aE then
aE={}
aE.original=hookmetamethod(game,aB=="namecall"and"__namecall"or"__index",newcclosure(function(...)
local aF=aE.handler
if aF then return aF(aE.original,...)end
return aE.original(...)
end))
aD[aB]=aE
end
aE.handler=aC
end
local function aB()
local aC=f:GetMouse()
aA("index",function(aD,aE,aF)
if h and aE==aC and(aF=="Hit"or aF=="UnitRay"or aF=="Target")and not checkcaller()then
local aG=(l.SilentAim and l.AimMethod=="Mouse")or(Z.force~=nil and Z.hookFailed.namecall==true)
if aG or l.Probe then
local aH=_.weapon
if aH and az(aH)then
aj("weapon read Mouse."..aF)
if aG and aF~="Target"then
local aI,aJ=pcall(au)
if aI and aJ then
if aF=="Hit"then return CFrame.new(aJ)end
local aK=aD(aE,aF)
local aL=aJ-aK.Origin
if aL.Magnitude>0.01 then return Ray.new(aK.Origin,aL.Unit)end
end
end
end
end
end
return aD(aE,aF)
end)
end
local aC={Raycast=true,FindPartOnRay=true,FindPartOnRayWithIgnoreList=true,FindPartOnRayWithWhitelist=true}
local function aD(aE,aF)
local aG=aE=="Raycast"and aF[1]or(typeof(aF[1])=="Ray"and aF[1].Origin or nil)
if typeof(aG)~="Vector3"then return"workspace:"..aE.." (origin is not a Vector3)"end
local aH,aI=_.root,workspace.CurrentCamera
return string.format("workspace:%s origin %.1f st from root, %.1f st from camera, MouseBehavior=%s",aE,
aH and(aG-aH.Position).Magnitude or-1,aI and(aG-aI.CFrame.Position).Magnitude or-1,
c.MouseBehavior.Name)
end
local function aE(aF,aG,aH)
if aF=="Raycast"then
if typeof(aG)=="Vector3"and typeof(aH)=="Vector3"then return aG,aH end
return nil
end
if typeof(aG)=="Ray"then return aG.Origin,aG.Direction end
return nil
end
local function aF(aG,aH,aI)
if aH.Magnitude<0.01 then return false,false end
local aJ=workspace.CurrentCamera
if aJ then
local aK,aL=aH.Unit,aJ.CFrame.LookVector
if aK.X*aL.X+aK.Y*aL.Y+aK.Z*aL.Z<(aI and-0.6 or 0.2)then return false,false end
end
local aK=_.root
local aL=aK~=nil and(aG-aK.Position).Magnitude<=8
local aM=aJ~=nil and(aG-aJ.CFrame.Position).Magnitude<=4
return aL,aM
end
local function aG(aH,aI,aJ,aK)
local aL=au()
if not aL then return false end
local aM=aL-aJ
if aM.Magnitude<0.01 then return false end
local aN=aM.Unit*aK.Magnitude
if aH=="Raycast"then aI[2]=aN else aI[1]=Ray.new(aJ,aN)end
return true
end
local function aH(aI,...)
local aJ=Z.force~=nil or(l.SilentAim and l.AimMethod=="Raycast")
local aK,aL=aE(aI,...)
if aK==nil then return nil end
local aM=Z.force
local aN,aO=aF(aK,aL,aM~=nil and aM.loose==true)
local aP=aN or aO
if not((aP and aJ)or l.Probe)then return nil end
if checkcaller()then return nil end
local aQ,aR=az(_.weapon)
if not aQ then return nil end
local aS=table.pack(...)
if l.Probe then
aj(aD(aI,aS)..(aP and(aR and" [shot-like, weapon script]"or" [shot-like, caller unknown]")or" [not shot-like, left alone]"))
end
if not(aP and aJ)then return nil end
local aT=at()
if aN then
if not aT and(not aR or l.ShotOnly)then return nil end
elseif not(aR and aT)then
return nil
end
if aG(aI,aS,aK,aL)then return aS end
return nil
end
local function aI()
aA("namecall",function(aJ,aK,...)
local aL=getnamecallmethod()
if aC[aL]then
if aK==workspace and h and _.weapon and(Z.force~=nil or l.Probe or(l.SilentAim and l.AimMethod=="Raycast"))then
local aM,aN=pcall(aH,aL,...)
if setnamecallmethod then setnamecallmethod(aL)end
if aM and aN then return aJ(aK,table.unpack(aN,1,aN.n))end
end
elseif l.Probe and aL=="FireServer"and h and _.weapon then
pcall(function(...)
if not checkcaller()and typeof(aK)=="Instance"and aK.Parent==_.weapon then
local aM=table.pack(...)
local aN={}
for aO=1,aM.n do aN[aO]=typeof(aM[aO])..":"..string.sub(tostring(aM[aO]),1,48)end
aj(aK.Name..":FireServer("..table.concat(aN,", ")..")")
end
end,...)
if setnamecallmethod then setnamecallmethod(aL)end
end
return aJ(aK,...)
end)
end
local aJ=false
local aK=q("TextButton",{
AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-24,0.5,0),Size=UDim2.fromOffset(64,64),
BackgroundColor3=j.Bg,BackgroundTransparency=0.15,Text="AIM",Font=Enum.Font.GothamBold,TextSize=14,
TextColor3=j.Accent,AutoButtonColor=false,BorderSizePixel=0,Visible=false,
},z)
r(aK,32)
s(aK,j.Accent,1.5)
aK.InputBegan:Connect(function(aL)
if u(aL)then
aJ=true
aK.BackgroundColor3=j.Accent
aK.TextColor3=j.Bg
end
end)
i[#i+1]=c.InputEnded:Connect(function(aL)
if u(aL)and aJ then
aJ=false
aK.BackgroundColor3=j.Bg
aK.TextColor3=j.Accent
end
end)
b:BindToRenderStep("BobaAim",Enum.RenderPriority.Camera.Value+1,function()
aK.Visible=l.AimEnabled and l.AimMode=="Hold"
if not l.AimEnabled then return end
if not(l.AimMode=="Always"or aJ or c:IsKeyDown(l.AimKey))then return end
local aL=workspace.CurrentCamera
if not aL then return end
local aM=W(aL)
if not aM then return end
local aN=aM.Position
if l.Predict then aN+=aM.AssemblyLinearVelocity*0.1 end
local aO=math.clamp(1-l.Smooth/100,0.02,1)
aL.CFrame=aL.CFrame:Lerp(CFrame.lookAt(aL.CFrame.Position,aN),aO)
end)
local function aL(aM,aN)
local aO=f.Character and f.Character:FindFirstChild("HumanoidRootPart")
if not aO then return true end
local aP=aM-aO.Position
if aP.Magnitude<0.05 then return true end
R.FilterDescendantsInstances={f.Character}
local aQ=workspace:Raycast(aO.Position,aP.Unit*(aP.Magnitude+2),R)
return aQ==nil or aQ.Instance:IsDescendantOf(aN)
end
local aM={
"Head","UpperTorso","Torso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand",
"Left Arm","Right Arm","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot","Left Leg","Right Leg",
}
local function aN(aO,aP,aQ,aR)
if not(aP:IsA("BasePart")and aP.CanQuery~=false and aP.Transparency<1)then return nil end
if not U(aO,aP,aQ)then return nil end
local aS=aO:WorldToViewportPoint(aP.Position)
if aS.Z<=0 then return nil end
return(Vector2.new(aS.X,aS.Y)-aR).Magnitude
end
local function aO(aP,aQ,aR,aS)
local aT,aU,aV=nil,nil,false
for aW,aX in ipairs(aM)do
local aY=aP:FindFirstChild(aX)
if aY then
aV=true
local aZ=aN(aQ,aY,aP,aR)
if aZ then
if aS then return aY end
if not aU or aZ<aU then aT,aU=aY,aZ end
end
end
end
if aV then return aT end
for aW,aX in ipairs(aP:GetDescendants())do
local aY=aN(aQ,aX,aP,aR)
if aY then
if aS then return aX end
if not aU or aY<aU then aT,aU=aX,aY end
end
end
return aT
end
local function aP(aQ,aR,aS)
local aT=V(aQ,aR,aS)
if aT and U(aR,aT,aQ)then return aT end
return aO(aQ,aR,aS,true)or aT
end
local function aQ(aR)
if l.SilentAim and X.armed then
local aS=aw(os.clock())
if not aS then return nil end
return aS.Parent,ap(aS,aR,true),aS
end
local aS=ak(aR)
local aT=aR:ViewportPointToRay(aS.X,aS.Y)
R.FilterDescendantsInstances=f.Character and{f.Character}or{}
local aU=workspace:Raycast(aT.Origin,aT.Direction*1000,R)
local aV=aU and aU.Instance:FindFirstAncestorOfClass("Model")
local aW=aV and a:GetPlayerFromCharacter(aV)
local aX
if aV then
if aW then
if aW~=f then aX={player=aW,char=aV}end
elseif l.AimNPCs and aV:FindFirstChildOfClass("Humanoid")then
aX={char=aV}
end
end
if not(aX and Q(aX))then return nil end
local aY,aZ=aU.Position,aU.Instance
if l.TrigPart or aZ.Name=="ExpandedHitbox"then
local a_,a0=pcall(aP,aV,aR,aS)
if a_ and a0 then
aY,aZ=ap(a0,aR,false),a0
elseif aZ.Name=="ExpandedHitbox"then
return nil
end
end
if l.VisCheck and not aL(aY,aV)then return nil end
return aV,aY,aZ
end
local aR={nextScan=0,target=nil,since=0,weapon=nil,readyAt=0,msStamp=-10,keepUntil=0}
local aS=RaycastParams.new()
aS.FilterType=Enum.RaycastFilterType.Include
local function aT(aU,aV,aW)
if l.AutoAim=="Selected Part"then
local aX=V(aU,aV,aW)
return aX,aX and aX.Position
elseif l.AutoAim=="Focus Point"then
aS.FilterDescendantsInstances={aU}
local aX=aV:ViewportPointToRay(aW.X,aW.Y)
local aY=workspace:Raycast(aX.Origin,aX.Direction*1000,aS)
if aY and aY.Instance.Name~="ExpandedHitbox"then return aY.Instance,aY.Position end
local aZ=aO(aU,aV,aW)or V(aU,aV,aW)
return aZ,aZ and aZ.Position
end
local aX=aP(aU,aV,aW)
return aX,aX and aX.Position
end
local aU=0
local function aV(aW)
local aX=f:FindFirstChildOfClass("Backpack")
local aY=H(f)
if not(aX and aY and aY.Health>0)then return false end
for aZ,a_ in ipairs(aX:GetChildren())do
if a_:IsA("Tool")and a_:FindFirstChild("fire")and a_:FindFirstChild("showBeam")then
if aW-aU>=0.5 then
aU=aW
aY:EquipTool(a_)
end
return true
end
end
return false
end
local function aW()
if X.matchState then return X.matchState end
local aX=os.clock()
if aX-aR.msStamp<2 then return nil end
aR.msStamp=aX
X.matchState=Y()
return X.matchState
end
local function aX(aY)
if aW()then return al(aY)end
return N(aY,true,true)
end
local function aY(aZ,a_,a0)
local a1=aW()
local a2=_.root
if a1 and a2 and a_ then
local a3,a4=pcall(am,a2.Position,a_,a0)
if a3 then return a4 end
end
return aL(aZ,a0)
end
local function aZ(a_)
local a0=_.root
if not a0 then return nil end
local a1=a0.Position
local a2=ak(a_)
local a3,a4,a5,a6
for a7,a8 in ipairs(O())do
local a9=Q(a8)
local ba=a9 and a9.RootPart
if ba and(ba.Position-a1).Magnitude>l.AutoRange+12 then a9=nil end
local bb,bc,bd=false,nil,nil
if a9 then bb,bc,bd=pcall(aT,a8.char,a_,a2)end
if bb and bc and bd and(not a8.player or aX(a8.player))then
local be=(bd-a1).Magnitude
local bf=a8.char==aR.target and be-4 or be
if be<=l.AutoRange and(not a6 or bf<a6)then
local bg=true
if not l.AutoIgnoreFov then
local bh=a_:WorldToViewportPoint(bd)
bg=bh.Z>0 and(Vector2.new(bh.X,bh.Y)-a2).Magnitude<=l.FovRadius
end
if bg and(not l.AutoVis or aY(bd,bc,a8.char))then
a3,a4,a5,a6=a8.char,bc,bd,bf
end
end
end
end
return a3,a5,a4
end
local function a_(a0)
local a1=workspace.CurrentCamera
if not(l.AutoFire and a1)then
aR.target=nil
return false
end
if a0<aR.nextScan then return aR.target~=nil end
aR.nextScan=a0+0.03
local a2=H(f)
if not(a2 and a2.Health>0)then
aR.target=nil
return false
end
local a3,a4,a5=aZ(a1)
if not a3 then
if a0>aR.keepUntil then aR.target=nil end
return false
end
aR.keepUntil=a0+0.15
if aR.target~=a3 then aR.target,aR.since=a3,a0 end
local a6=ax()
if a6~=aR.weapon then aR.weapon,aR.readyAt=a6,a0+0.3 end
if l.AutoEquip and not a6 and aV(a0)then return true end
if a0>=aR.readyAt and a0-aR.since>=l.AutoDelay/1000 and a0-Z.last>=0.12 then
local a7=a6 or(f.Character and f.Character:FindFirstChildOfClass("Tool"))
if a7 then
if not ae(ag())then return true end
Z.force={
pos=a4,part=a5,offset=a5.CFrame:PointToObjectSpace(a4),hold=true,loose=true,
untilT=a0+l.RedirectMs/1000,
}
a7:Activate()
Z.last=a0
end
end
return true
end
local function a0(a1)
local a2=workspace.CurrentCamera
if not(l.TrigEnabled and a2)then
Z.target=nil
return
end
if a1<Z.nextScan then return end
Z.nextScan=a1+0.03
local a3,a4,a5=aQ(a2)
if not a3 then
Z.target=nil
return
end
if Z.target~=a3 then
Z.target,Z.since=a3,a1
Z.allowed=math.random(100)<=l.HitChance
end
if Z.allowed and a1-Z.since>=l.TrigDelay/1000 and a1-Z.last>=0.12 then
local a6=f.Character and f.Character:FindFirstChildOfClass("Tool")
if a6 then
if ae(ag())then
ab.rx,ab.ry=ad(),ad()
local a7,a8,a9=aQ(a2)
local ba,bb=a8 or a4,a9 or a5
if ba then
local bc={pos=ba,untilT=a1+l.RedirectMs/1000}
if bb and bb.Parent then
bc.part,bc.offset=bb,bb.CFrame:PointToObjectSpace(ba)
bc.hold,bc.loose=true,true
end
Z.force=bc
end
end
a6:Activate()
Z.last=a1
end
end
end
local a1=13
local a2=1.5
local a3=math.atan2 or math.atan
local a4={}
local function a5(a6,a7,a8)
local a9=-math.ceil(a8)
if a6=="Corner"then
return{
{0,0,0,0,0,a7,0,a8},{0,0,0,0,0,a8,0,a7},{1,-a7,0,0,0,a7,0,a8},{1,a9,0,0,0,a8,0,a7},
{0,0,1,a9,0,a7,0,a8},{0,0,1,-a7,0,a8,0,a7},{1,-a7,1,a9,0,a7,0,a8},{1,a9,1,-a7,0,a8,0,a7},
}
end
return{{0,0,0,0,1,0,0,a8},{0,0,0,0,0,a8,1,0},false,{1,a9,0,0,0,a8,1,0},
{0,0,1,a9,1,0,0,a8},false,false,false}
end
local function a6(a7,a8)
local a9=a8-a7
return(a7+a8)/2,a9.Magnitude,math.deg(a3(a9.Y,a9.X))
end
local function a7(a8,a9,ba,bb,bc,bd)
local be,bf,bg=a6(a9,ba)
if bd then
local bh,bi,bj,bk=math.floor(be.X+0.5),math.floor(be.Y+0.5),math.floor(bf+0.5),math.floor(bg+0.5)
if bd.mx~=bh or bd.my~=bi then
a8.Position=UDim2.fromOffset(bh,bi)
bd.mx,bd.my=bh,bi
end
if bd.ln~=bj then
a8.Size=UDim2.fromOffset(bj,bc)
bd.ln=bj
end
if bd.rot~=bk then
a8.Rotation=bk
bd.rot=bk
end
if bd.col~=bb then
a8.BackgroundColor3=bb
bd.col=bb
end
if not a8.Visible then a8.Visible=true end
return
end
a8.Position=UDim2.fromOffset(be.X,be.Y)
a8.Size=UDim2.fromOffset(bf,bc)
a8.Rotation=bg
a8.BackgroundColor3=bb
a8.Visible=true
end
local a8={reportAt=0,retryAt=0,px={},py={}}
local function a9(ba,bb,bc,bd,be,bf,bg,bh)
local bi,bj=bd-bb,be-bc
local bk,bl=math.floor((bb+bd)/2+0.5),math.floor((bc+be)/2+0.5)
local bm,bn=math.floor(math.sqrt(bi*bi+bj*bj)+0.5),math.floor(math.deg(a3(bj,bi))+0.5)
if bh.mx~=bk or bh.my~=bl then
ba.Position=UDim2.fromOffset(bk,bl)
bh.mx,bh.my=bk,bl
end
if bh.ln~=bm then
ba.Size=UDim2.fromOffset(bm,bg)
bh.ln=bm
end
if bh.rot~=bn then
ba.Rotation=bn
bh.rot=bn
end
if bh.col~=bf then
ba.BackgroundColor3=bf
bh.col=bf
end
if not ba.Visible then ba.Visible=true end
end
local function ba(bb)
return q("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,Visible=false},bb)
end
local function bb()
local bc=q("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Visible=false},z)
local bd=q("Frame",{BorderSizePixel=0,Visible=false},bc)
local be=q("Frame",{BackgroundTransparency=1,BorderSizePixel=0},bc)
local bf={}
for bg=1,8 do bf[bg]=q("Frame",{BorderSizePixel=0,Visible=false},be)end
return{
root=bc,fill=bd,box=be,edges=bf,tracer=ba(bc),
info=q("TextLabel",{
AnchorPoint=Vector2.new(0.5,1),Size=UDim2.fromOffset(260,a1+2),BackgroundTransparency=1,
Font=Enum.Font.GothamMedium,TextSize=a1,TextStrokeTransparency=0,TextStrokeColor3=Color3.new(0,0,0),
TextColor3=l.EspColor,Text="",Visible=false,
},bc),
}
end
local function bc(bd)
if bd.Visible then bd.Visible=false end
end
local function bd(be)
be.shown=false
pcall(bc,be.root)
end
local function be(bf)
if bf~=f and not a4[bf]then a4[bf]=bb()end
end
local function bf(bg)
J[bg]=nil
local bh=a4[bg]
if not bh then return end
a4[bg]=nil
pcall(bh.root.Destroy,bh.root)
end
local bg={
{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local bh={
{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"},
}
local function bi(bj,bk,bl,bm)
local bn=bj.joints
if not bn or bj.jointChar~=bk then
bn={}
bj.joints,bj.jointChar=bn,bk
end
local bo=bn[bl]
if not(bo and bo.Parent)then
bo=bk:FindFirstChild(bl)
bn[bl]=bo
end
if not bo then return nil end
local bp=bm:WorldToViewportPoint(bo.Position)
if bp.Z<=0 then return nil end
return bp.X,bp.Y
end
local function bj(bk,bl,bm)
local bn=bl:FindFirstChild("UpperTorso")and bg or bh
bk.bones=bk.bones or{}
bk.boneCache=bk.boneCache or{}
local bo,bp=a8.px,a8.py
table.clear(bo)
table.clear(bp)
local bq=0
for br,bs in ipairs(bn)do
local bt,bu=bs[1],bs[2]
if bo[bt]==nil then
local bv,bw=bi(bk,bl,bt,bm)
bo[bt],bp[bt]=bv or false,bw
end
if bo[bu]==nil then
local bv,bw=bi(bk,bl,bu,bm)
bo[bu],bp[bu]=bv or false,bw
end
if bo[bt]and bo[bu]then
bq+=1
local bv=bk.bones[bq]
if not bv then
bv=ba(bk.root)
bk.bones[bq]=bv
end
local bw=bk.boneCache[bq]
if not bw then
bw={}
bk.boneCache[bq]=bw
end
a9(bv,bo[bt],bp[bt],bo[bu],bp[bu],l.EspSkelColor,1,bw)
end
end
for br=bq+1,#bk.bones do
local bs=bk.bones[br]
if bs.Visible then bs.Visible=false end
end
end
local function bk(bl)
bl.x,bl.y,bl.w,bl.h,bl.style,bl.arm,bl.col,bl.fillCol,bl.fillTr=nil,nil,nil,nil,nil,nil,nil,nil,nil
bl.tx,bl.ty,bl.ox,bl.oy,bl.tcol=nil,nil,nil,nil,nil
bl.text,bl.textCol,bl.ix,bl.iy=nil,nil,nil,nil
end
local bl
local function bm(bn)
return bn==bn and bn>-1e6 and bn<1e6
end
local function bn(bo)
local bp,bq=pcall(bb)
if not bp then return end
local br=bo.root
for bs,bt in pairs(bq)do bo[bs]=bt end
bo.shown,bo.bones,bo.bonesOn,bo.boneCache,bo.joints=false,nil,nil,nil,nil
bk(bo)
pcall(br.Destroy,br)
end
local function bo(bp)
local bq=bp.Health
if not(bq>0)then return true end
if bp:GetState()==Enum.HumanoidStateType.Dead then return true end
return not bp:IsDescendantOf(workspace)
end
local function bp(bq,br,bs)
local bt,bu=l.EspMatchTeam,l.EspMatchGame
if br.allowAt and bs<br.allowAt and br.allowTeam==bt and br.allowGame==bu then return br.allowed end
br.allowed=N(bq,bt,bu)
br.allowTeam,br.allowGame=bt,bu
br.allowAt=bs+0.3+(bq.UserId%7)*0.02
return br.allowed
end
local function bq(br,bs,bt,bu,bv,bw,bx,by,bz)
local bA=H(br)
local bB=bA and(bA.RootPart or bA.Parent:FindFirstChild("HumanoidRootPart")or bA.Parent.PrimaryPart)
if not(l.Esp and bB and not bo(bA))or(l.EspTeam and I(br))
or not bp(br,bs,by)then
bd(bs)
return
end
local bC=bB.Position
local bD=(bC-bz).Magnitude
local bE=bt:WorldToViewportPoint(bC+Vector3.new(0,2.8,0))
local bF=bt:WorldToViewportPoint(bC-Vector3.new(0,3.2,0))
if not(bD<=l.MaxDist and bE.Z>0 and bF.Z>0)or not(bm(bE.X)and bm(bE.Y)
and bm(bF.X)and bm(bF.Y))then
bd(bs)
return
end
if not bs.shown then
bs.shown=true
bk(bs)
end
if not bs.root.Visible then bs.root.Visible=true end
local bG=math.floor(bF.Y-bE.Y)
local bH=math.floor(bG*0.55)
local bI,bJ=math.floor(bE.X-bH/2),math.floor(bE.Y)
local bK=bG>0 and bG<8000 and bI+bH>=0 and bI<=bu.X and bJ+bG>=0 and bJ<=bu.Y
local bL,bM,bN,bO=bs.box,bs.fill,bs.info,bs.tracer
local bP=bK and l.Box
if bL.Visible~=bP then bL.Visible=bP end
local bQ=bK and l.BoxFill
if bM.Visible~=bQ then bM.Visible=bQ end
if bK then
if bs.x~=bI or bs.y~=bJ then
local bR=UDim2.fromOffset(bI,bJ)
bM.Position,bL.Position=bR,bR
bs.x,bs.y=bI,bJ
end
if bs.w~=bH or bs.h~=bG then
local bR=UDim2.fromOffset(bH,bG)
bM.Size,bL.Size=bR,bR
bs.w,bs.h=bH,bG
end
local bR=l.BoxStyle=="Corner"and math.floor(math.clamp(math.min(bH,bG)*0.25,4,40)+0.5)or 0
if bs.style~=l.BoxStyle or bs.arm~=bR then
for bS,bT in ipairs(a5(l.BoxStyle,bR,a2))do
local bU=bs.edges[bS]
bU.Visible=bT~=false
if bT then
bU.Position=UDim2.new(bT[1],bT[2],bT[3],bT[4])
bU.Size=UDim2.new(bT[5],bT[6],bT[7],bT[8])
end
end
bs.style,bs.arm=l.BoxStyle,bR
end
if bs.col~=l.EspColor then
for bS,bT in ipairs(bs.edges)do bT.BackgroundColor3=l.EspColor end
bs.col=l.EspColor
end
if bQ then
if bs.fillCol~=l.EspFillColor then
bM.BackgroundColor3=l.EspFillColor
bs.fillCol=l.EspFillColor
end
if bs.fillTr~=l.EspFillTrans then
bM.BackgroundTransparency=l.EspFillTrans
bs.fillTr=l.EspFillTrans
end
end
elseif bs.w then
bk(bs)
end
if l.Tracer then
local bR,bS=math.floor(bF.X),math.floor(bF.Y)
if not bO.Visible or bs.tx~=bR or bs.ty~=bS or bs.ox~=bw or bs.oy~=bx or bs.tcol~=l.EspTracerColor then
a7(bO,bv,Vector2.new(bF.X,bF.Y),l.EspTracerColor,1)
bs.tx,bs.ty,bs.ox,bs.oy,bs.tcol=bR,bS,bw,bx,l.EspTracerColor
end
elseif bO.Visible then
bO.Visible=false
end
local bR,bS,bT=math.floor(bD),math.ceil(bA.Health),br.DisplayName
local bU=bs.built
if not bU or bs.kN~=l.Name or bs.kD~=l.Dist or bs.kH~=l.Health or bs.kDist~=bR or bs.kHp~=bS
or bs.kName~=bT then
bU=""
if l.Name then bU=bT end
if l.Dist then bU=(bU~=""and bU.."  |  "or"")..bR.." st"end
if l.Health then bU=(bU~=""and bU.."  |  "or"")..bS.." hp"end
bs.built,bs.kN,bs.kD,bs.kH,bs.kDist,bs.kHp,bs.kName=bU,l.Name,l.Dist,l.Health,bR,bS,bT
end
local bV=bK and bU~=""
if bN.Visible~=bV then bN.Visible=bV end
if bV then
if bs.text~=bU then
bN.Text=bU
bs.text=bU
end
if bs.textCol~=l.EspTextColor then
bN.TextColor3=l.EspTextColor
bs.textCol=l.EspTextColor
end
local bW,bX=math.floor(bE.X),math.floor(bE.Y)-3
if bs.ix~=bW or bs.iy~=bX then
bN.Position=UDim2.fromOffset(bW,bX)
bs.ix,bs.iy=bW,bX
end
end
if l.Skeleton and bK and br.Character then
bs.bonesOn=true
bj(bs,br.Character,bt)
elseif bs.bonesOn then
bs.bonesOn=false
for bW,bX in ipairs(bs.bones)do
if bX.Visible then bX.Visible=false end
end
end
end
local function br()
local bs=workspace.CurrentCamera
if not bs then return end
E.Visible=l.Watermark
local bt=bs.ViewportSize
local bu=l.SilentAim and ak(bs)or bt/2
if a8.fx~=bu.X or a8.fy~=bu.Y then
B.Position=UDim2.fromOffset(bu.X,bu.Y)
a8.fx,a8.fy=bu.X,bu.Y
end
local bv=Vector2.new(bt.X/2,bt.Y)
if l.TracerOrigin=="Center"then bv=bt/2 elseif l.TracerOrigin=="Top"then bv=Vector2.new(bt.X/2,0)end
local bw,bx=math.floor(bv.X),math.floor(bv.Y)
local by=os.clock()
local bz=bs.CFrame.Position
for bA,bB in pairs(a4)do
if bA.Parent~=a then
bf(bA)
elseif not(bB.skipUntil and by<bB.skipUntil)then
local bC,bD=pcall(bq,bA,bB,bs,bt,bv,bw,bx,by,bz)
if bC then
bB.fails=nil
else
bd(bB)
bB.fails=(bB.fails or 0)+1
if bB.fails>=3 then
bB.fails,bB.skipUntil=nil,by+1
bn(bB)
end
if bl and by-a8.reportAt>5 then
a8.reportAt=by
bl(tostring(bD))
end
end
end
end
end
local bs=q("ScreenGui",{Name="BobaMenu",ResetOnSpawn=false,DisplayOrder=100})
if not y(bs)then
z:Destroy()
error("boba.cc: no GUI parent accepted the menu")
end
local bt=q("Frame",{
Size=UDim2.fromOffset(560,360),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
BackgroundColor3=j.Bg,BorderSizePixel=0,Visible=false,ClipsDescendants=true,
},bs)
r(bt,8)
s(bt,j.Line)
local bu=q("UIScale",{Scale=0.94},bt)
local bv=q("Frame",{Size=UDim2.new(1,0,0,2),BackgroundColor3=j.Accent,BorderSizePixel=0,ZIndex=5},bt)
q("UIGradient",{Color=ColorSequence.new(j.Accent,j.Accent2)},bv)
local bw=q("Frame",{Position=UDim2.fromOffset(0,2),Size=UDim2.new(1,0,0,28),BackgroundTransparency=1},bt)
q("TextLabel",{
Position=UDim2.fromOffset(14,0),Size=UDim2.new(1,-50,1,0),BackgroundTransparency=1,RichText=true,
Text='<font color="rgb(236,112,196)"><b>boba</b></font>.cc   <font color="rgb(135,130,160)">v1.4.2</font>',
Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=j.Text,TextXAlignment=Enum.TextXAlignment.Left,
},bw)
local bx=q("TextButton",{
AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),Size=UDim2.fromOffset(22,22),
BackgroundColor3=j.Panel,Text="X",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=j.Muted,
AutoButtonColor=false,BorderSizePixel=0,
},bw)
r(bx,4)
do
local by,bz,bA
bw.InputBegan:Connect(function(bB)
if u(bB)then
by,bz,bA=true,bB.Position,bt.Position
bB.Changed:Connect(function()
if bB.UserInputState==Enum.UserInputState.End then by=false end
end)
end
end)
i[#i+1]=c.InputChanged:Connect(function(bB)
if by and v(bB)then
local bC=bB.Position-bz
bt.Position=UDim2.new(bA.X.Scale,bA.X.Offset+bC.X,bA.Y.Scale,bA.Y.Offset+bC.Y)
end
end)
end
local by=q("Frame",{
AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-16,1,-16),Size=UDim2.fromOffset(230,300),BackgroundTransparency=1,
},bs)
q("UIListLayout",{
Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,VerticalAlignment=Enum.VerticalAlignment.Bottom,
},by)
local function bz(bA)
if not l.Notifs then return end
local bB=q("Frame",{Size=UDim2.new(1,0,0,28),BackgroundColor3=j.Panel,BorderSizePixel=0},by)
r(bB,5)
s(bB,j.Line)
q("Frame",{Position=UDim2.fromOffset(5,5),Size=UDim2.new(0,3,1,-10),BackgroundColor3=j.Accent,BorderSizePixel=0},bB)
q("TextLabel",{
Position=UDim2.fromOffset(16,0),Size=UDim2.new(1,-20,1,0),BackgroundTransparency=1,Text=bA,
Font=Enum.Font.Gotham,TextSize=12,TextColor3=j.Text,TextXAlignment=Enum.TextXAlignment.Left,
},bB)
task.delay(2.4,function()bB:Destroy()end)
end
local bA=0
bl=function(bB)bz("ESP error: "..string.sub(bB,1,90))end
local function bB(bC,bD)
local bE,bF=pcall(bD)
if bE then return true end
warn("[boba.cc] "..bC.." failed: "..tostring(bF))
bA+=1
q("TextLabel",{
Position=UDim2.new(0.5,0,0,40+bA*18),AnchorPoint=Vector2.new(0.5,0),Size=UDim2.fromOffset(0,16),
AutomaticSize=Enum.AutomaticSize.X,BackgroundColor3=j.Bg,BackgroundTransparency=0.2,BorderSizePixel=0,
Text=" boba.cc: "..bC.." failed: "..string.sub(tostring(bF),1,140).." ",Font=Enum.Font.Gotham,TextSize=12,
TextColor3=Color3.fromRGB(255,110,110),ZIndex=100,
},z)
return false
end
local bC={}
local bD={}
local bE
local bF
local bG
local bH
local bI
local bJ
local function bK()
for bL,bM in ipairs(bD)do bM()end
end
local function bL(bM,bN)
l[bM]=bN
if bC[bM]then bC[bM](bN)end
D()
bK()
if bG then bG()end
bF()
end
Y=function()
local bM=game:GetService("ReplicatedStorage"):FindFirstChild("Client")
local bN=bM and bM:FindFirstChild("Modules")
local bO=bN and bN:FindFirstChild("MatchState")
if not bO then return nil end
local bP,bQ=pcall(require,bO)
if bP and type(bQ)=="table"and type(bQ.sameGame)=="function"and type(bQ.sameTeam)=="function"
and type(bQ.getMatchId)=="function"then
return bQ
end
return nil
end
local bM,bN,bO=nil,-10,false
local bP=setmetatable({},{__mode="k"})
local function bQ()
if bM then return bM end
local bR=os.clock()
if bR-bN<2 then return nil end
bN=bR
local bS=game:GetService("ReplicatedStorage"):FindFirstChild("Client")
local bT=bS and bS:FindFirstChild("Modules")
local bU=bT and bT:FindFirstChild("ClientGlobals")
if bU then pcall(require,bU)end
local bV=bT and bT:FindFirstChild("MatchState")
local bW,bX=false,nil
if bV then bW,bX=pcall(require,bV)end
if bW and type(bX)=="table"and type(bX.getGameId)=="function"and type(bX.sameTeam)=="function"then
bM=bX
end
return bM
end
local bR={id=nil,ok=false,t=-10,nextStep=0,reportAt=0}
local function bS(bT)
if bT==f then return"LocalPlayer"end
local bU=os.clock()
local bV=bP[bT]
if not bV then
bV={v="Unknown",due=0,asked=bU}
bP[bT]=bV
end
bV.asked=bU
return bV.v
end
local function bT(bU,bV,bW)
local bX="Unknown"
local bY,bZ=pcall(bU.getGameId,bV)
if bY and bZ~=nil then
local b_=bW-bR.t
if b_>3 or(b_>0.5 and bR.ok and bZ~=bR.id)then
bR.ok,bR.id=pcall(bU.getGameId,f)
bR.t=bW
end
if bR.ok and bZ~=bR.id then
bX="OtherGame"
elseif bR.ok then
local b0,b1=pcall(bU.sameTeam,bV,f)
if b0 then bX=b1 and"Teammate"or"Enemy"end
end
end
return bX,(bX=="Unknown"and 1.5 or 3)+(bV.UserId%5)*0.2
end
i[#i+1]=b.Heartbeat:Connect(function()
if not h then return end
local bU=os.clock()
if bU<bR.nextStep then return end
bR.nextStep=bU+0.05
local bV,bW
for bX,bY in pairs(bP)do
if bY.due<=bU and bU-bY.asked<2 and bX.Parent==a and(not bW or bY.due<bW.due)then
bV,bW=bX,bY
end
end
if not bV then return end
local bX=bQ()
if not bX then
bW.due=bU+2
return
end
local bY=os.clock()
local bZ,b_,b0=pcall(bT,bX,bV,bU)
if not bZ then b_,b0="Unknown",2 end
local b1=os.clock()-bY
if b1>0.02 then
b0*=4
if bU-bR.reportAt>5 then
bR.reportAt=bU
bz(string.format("Match check: MatchState took %.0f ms for %s",b1*1000,bV.Name))
end
end
bW.v,bW.due=b_,bU+b0
end)
N=function(bU,bV,bW)
if not(bV or bW)then return true end
if not bQ()then
if not bO then
bO=true
bz("Match check: MatchState not found, filter off")
end
return true
end
local bX=bS(bU)
if bW and(bX=="OtherGame"or bX=="Unknown")then return false end
if bV and bX=="Teammate"then return false end
return true
end
ae=function(bU)
if X.hooked[bU]then return true end
if Z.hookFailed[bU]then return false end
local bV=bU=="namecall"and aI or aB
local bW=hookmetamethod and newcclosure and checkcaller and(bU~="namecall"or getnamecallmethod)
if not bW or not pcall(bV)then
Z.hookFailed[bU]=true
bz("Hook unavailable: "..bU)
return false
end
X.hooked[bU]=true
return true
end
local function bU()
X.matchState=X.matchState or Y()
if not X.matchState then
bz("Silent: MatchState not found")
return false
end
if not ae(af())then return false end
if not X.armed then
X.armed=true
bz("Silent Aim armed")
end
return true
end
local function bV(bW,bX)
if not bW then return end
l[bW]=bX
D()
bK()
if bG then bG()end
if bW=="AutoLoad"or bW=="AutoSave"or(bW=="ConfigName"and(l.AutoLoad or l.AutoSave))then
bE()
if bW=="AutoLoad"then bz(bX and("Auto load on: "..l.ConfigName)or"Auto load off")end
if bW=="AutoSave"then
bz(bX and("Auto save on: "..l.ConfigName)or"Auto save off")
if bX then bF()end
end
elseif bW~="ConfigName"then
bF()
end
if bW=="AimMethod"and(l.SilentAim or l.TrigEnabled)then ae(af())end
if bW=="Probe"and bX then
local bY,bZ=ae("index"),ae("namecall")
if bY or bZ then
bz("Probe on: shoot once, read the console")
else
task.defer(bL,"Probe",false)
end
end
if bW=="SilentAim"and bX and not bU()then
task.defer(bL,"SilentAim",false)
end
if bI and string.sub(bW,1,5)=="World"then bI(bW)end
if bJ and string.sub(bW,1,6)=="Avatar"then bJ(bW)end
end
local function bW(bX,bY,bZ)
local b_={Size=UDim2.new(1,0,0,bY),BackgroundTransparency=1,BorderSizePixel=0}
if bZ then b_.Text=""b_.AutoButtonColor=false end
return q(bZ and"TextButton"or"Frame",b_,bX)
end
local function bX(bY,bZ,b_,b0)
return q("TextLabel",{
Size=UDim2.new(1,-(b0 or 24),0,b_ or 20),BackgroundTransparency=1,Text=bZ,Font=Enum.Font.Gotham,
TextSize=12,TextColor3=j.Text,TextXAlignment=Enum.TextXAlignment.Left,
},bY)
end
local function bY(bZ,b_,b0)
local b1=q("TextButton",{
AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),Size=UDim2.fromOffset(b_,20),
BackgroundColor3=j.Side,Text=b0,Font=Enum.Font.Gotham,TextSize=11,TextColor3=j.Muted,
AutoButtonColor=false,BorderSizePixel=0,
},bZ)
r(b1,4)
s(b1,j.Line)
return b1
end
local bZ
local b_={}
local b0={}
function b_.toggle(b1,b2)
local b3=b2[3]
local b4=bW(b1,20,true)
bX(b4,b2[2])
local b5=q("Frame",{
AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),Size=UDim2.fromOffset(14,14),BorderSizePixel=0,
},b4)
r(b5,3)
local b6=s(b5,j.Line)
local b7=l[b3]==true
local function b8(b9)
local ca=b7 and j.Accent or j.Side
if b9 then t(b5,{BackgroundColor3=ca})else b5.BackgroundColor3=ca end
b6.Color=b7 and j.Accent or j.Line
end
b8(false)
bC[b3]=function(b9)
b7=b9==true
b8(true)
end
b4.Activated:Connect(function()
b7=not b7
bV(b3,b7)
b8(true)
end)
end
function b_.slider(b1,b2)
local b3,b4,b5,b6,b7=b2[3],b2[4],b2[6],b2[7]or"",b2[8]or 1
local b8=b7<1
local function b9(ca)
if b8 then return string.format("%.2f",ca)..b6 end
return ca..b6
end
local ca=l[b5]
local cb=bW(b1,32)
bX(cb,b2[2],16,70)
local cc=q("TextLabel",{
AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),Size=UDim2.fromOffset(66,16),
BackgroundTransparency=1,Text=b9(ca),Font=Enum.Font.GothamMedium,TextSize=11,
TextColor3=j.Accent,TextXAlignment=Enum.TextXAlignment.Right,
},cb)
local cd=q("Frame",{Position=UDim2.fromOffset(0,22),Size=UDim2.new(1,0,0,4),BackgroundColor3=j.Side,BorderSizePixel=0},cb)
r(cd,2)
local ce=q("Frame",{Size=UDim2.fromScale((ca-b3)/(b4-b3),1),BackgroundColor3=j.Accent,BorderSizePixel=0},cd)
r(ce,2)
bC[b5]=function(cf)
ce.Size=UDim2.fromScale(math.clamp((cf-b3)/(b4-b3),0,1),1)
cc.Text=b9(cf)
end
local function cf(cg)
local ch=math.clamp((cg-cd.AbsolutePosition.X)/cd.AbsoluteSize.X,0,1)
local ci=b3+math.floor((b4-b3)*ch/b7+0.5)*b7
if b8 then ci=tonumber(string.format("%.4f",ci))end
ce.Size=UDim2.fromScale((ci-b3)/(b4-b3),1)
cc.Text=b9(ci)
bV(b5,ci)
end
local cg=q("TextButton",{Position=UDim2.fromOffset(0,14),Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text=""},cb)
local ch=false
cg.InputBegan:Connect(function(ci)
if u(ci)then
ch=true
cf(ci.Position.X)
end
end)
i[#i+1]=c.InputChanged:Connect(function(ci)
if ch and v(ci)then cf(ci.Position.X)end
end)
i[#i+1]=c.InputEnded:Connect(function(ci)
if u(ci)then ch=false end
end)
end
function b_.drop(b1,b2)
local b3,b4=b2[3],b2[4]
local b5=1
for b6,b7 in ipairs(b3)do
if b7==l[b4]then b5=b6 end
end
local b6=bW(b1,22)
bX(b6,b2[2],22,92)
local b7=bY(b6,84,b3[b5])
b7.Activated:Connect(function()
b5=b5%#b3+1
b7.Text=b3[b5]
bV(b4,b3[b5])
end)
bC[b4]=function(b8)
for b9,ca in ipairs(b3)do
if ca==b8 then b5=b9 end
end
b7.Text=b8
end
end
function b_.bind(b1,b2)
local b3=b2[3]
local b4=bW(b1,22)
bX(b4,b2[2],22,92)
local b5=bY(b4,84,"["..l[b3].Name.."]")
b5.Activated:Connect(function()
b5.Text="[...]"
bZ=function(b6)
b5.Text="["..b6.Name.."]"
bV(b3,b6)
end
end)
end
local function b1(b2,b3,b4)
local b5=bW(b2,20)
q("TextLabel",{
Size=UDim2.fromOffset(14,20),BackgroundTransparency=1,Text=b3,Font=Enum.Font.GothamMedium,TextSize=10,
TextColor3=j.Muted,
},b5)
local b6=q("Frame",{
Position=UDim2.new(0,18,0.5,-4),Size=UDim2.new(1,-18,0,8),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,
},b5)
r(b6,4)
local b7=q("UIGradient",{},b6)
local b8=q("Frame",{
AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),Size=UDim2.fromOffset(6,14),BackgroundColor3=j.Text,
BorderSizePixel=0,ZIndex=3,
},b6)
r(b8,3)
s(b8,j.Bg)
local b9=q("TextButton",{Position=UDim2.fromOffset(18,0),Size=UDim2.new(1,-18,1,0),BackgroundTransparency=1,Text=""},b5)
local ca=false
local function cb(cc)
b4(math.clamp((cc-b6.AbsolutePosition.X)/math.max(b6.AbsoluteSize.X,1),0,1))
end
b9.InputBegan:Connect(function(cc)
if u(cc)then
ca=true
cb(cc.Position.X)
end
end)
i[#i+1]=c.InputChanged:Connect(function(cc)
if ca and v(cc)then cb(cc.Position.X)end
end)
i[#i+1]=c.InputEnded:Connect(function(cc)
if u(cc)then ca=false end
end)
return{grad=b7,knob=b8}
end
function b_.color(b2,b3)
local b4=b3[3]
local b5=bW(b2,22)
bX(b5,b3[2],22,40)
local b6=q("TextButton",{
AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),Size=UDim2.fromOffset(30,14),
BackgroundColor3=l[b4],Text="",AutoButtonColor=false,BorderSizePixel=0,
},b5)
r(b6,3)
s(b6,j.Line)
local b7=q("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Visible=false},b2)
w(b7,4)
local b8,b9,ca=l[b4]:ToHSV()
local cb,cc,cd
local function ce()
local cf=Color3.fromHSV(b8,b9,ca)
b6.BackgroundColor3=cf
cb.knob.Position=UDim2.fromScale(b8,0.5)
cc.knob.Position=UDim2.fromScale(b9,0.5)
cd.knob.Position=UDim2.fromScale(ca,0.5)
cc.grad.Color=ColorSequence.new(Color3.fromHSV(b8,0,ca),Color3.fromHSV(b8,1,ca))
cd.grad.Color=ColorSequence.new(Color3.new(0,0,0),Color3.fromHSV(b8,b9,1))
return cf
end
cb=b1(b7,"H",function(cf)b8=cf bV(b4,ce())end)
cc=b1(b7,"S",function(cf)b9=cf bV(b4,ce())end)
cd=b1(b7,"V",function(cf)ca=cf bV(b4,ce())end)
local cf={}
for cg=0,6 do table.insert(cf,ColorSequenceKeypoint.new(cg/6,Color3.fromHSV(cg/6,1,1)))end
cb.grad.Color=ColorSequence.new(cf)
local cg=bW(b7,18)
q("UIListLayout",{
FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),VerticalAlignment=Enum.VerticalAlignment.Center,
SortOrder=Enum.SortOrder.LayoutOrder,
},cg)
for ch,ci in ipairs(k)do
local cj=q("TextButton",{
Size=UDim2.fromOffset(22,14),BackgroundColor3=ci[2],Text="",AutoButtonColor=false,BorderSizePixel=0,
},cg)
r(cj,3)
cj.Activated:Connect(function()
b8,b9,ca=ci[2]:ToHSV()
bV(b4,ce())
end)
end
ce()
b6.Activated:Connect(function()b7.Visible=not b7.Visible end)
end
function b_.textbox(b2,b3)
local b4=b3[3]
local b5=bW(b2,26)
bX(b5,b3[2],26,126)
local b6=q("TextBox",{
AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),Size=UDim2.fromOffset(116,20),
BackgroundColor3=j.Side,BorderSizePixel=0,Text=l[b4],PlaceholderText=b3[4]or"",PlaceholderColor3=j.Muted,
TextColor3=j.Text,Font=Enum.Font.GothamMedium,TextSize=11,ClearTextOnFocus=false,ClipsDescendants=true,
},b5)
r(b6,4)
s(b6,j.Line)
b6.FocusLost:Connect(function()
local b7=string.sub(b6.Text,1,24)
b6.Text=b7
bV(b4,b7)
end)
bC[b4]=function(b7)b6.Text=b7 end
end
function b_.button(b2,b3)
local b4=q("TextButton",{
Size=UDim2.new(1,0,0,24),BackgroundColor3=j.Side,Text=b3[2],Font=Enum.Font.GothamMedium,TextSize=12,
TextColor3=j.Text,AutoButtonColor=false,BorderSizePixel=0,
},b2)
r(b4,4)
s(b4,j.Line)
b4.Activated:Connect(function()
b4.BackgroundColor3=j.Accent
t(b4,{BackgroundColor3=j.Side},0.3)
local b5=b0[b3[2]]
if b5 then b5()end
end)
end
function b_.preview(b2,b3)
local b4,b5=18,56
local b6=q("Frame",{Size=UDim2.new(1,0,0,172),BackgroundColor3=j.Bg,BorderSizePixel=0,ClipsDescendants=true},b2)
r(b6,5)
s(b6,j.Line)
local b7={
{"head",-0.5,0,0.5,1},{"torso",-1,1,1,3},{"larm",-2,1,-1,3},{"rarm",1,1,2,3},
{"lleg",-1,3,0,5},{"rleg",0,3,1,5},
}
for b8,b9 in ipairs(b7)do
local ca=b9[1]=="head"
local cb=q("Frame",{
AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,(b9[2]+b9[4])/2*b4,0,b5+b9[3]*b4),
Size=UDim2.fromOffset((b9[4]-b9[2])*b4-1,(b9[5]-b9[3])*b4-1),
BackgroundColor3=ca and j.Muted or j.Line,BorderSizePixel=0,
},b6)
r(cb,ca and 999 or 3)
end
local b8=q("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.fromOffset(18,18),BackgroundTransparency=1,ZIndex=5},b6)
local b9=q("Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=4},b6)
r(b9,999)
local ca=s(b9,j.Accent)
local cb={
q("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(1,0,0,1),BorderSizePixel=0,ZIndex=5},b8),
q("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(0,1,1,0),BorderSizePixel=0,ZIndex=5},b8),
q("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(4,4),BorderSizePixel=0,ZIndex=6},b8),
}
local cc=q("TextLabel",{
AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,6,1,-4),Size=UDim2.new(1,-12,0,14),BackgroundTransparency=1,
Font=Enum.Font.Gotham,TextSize=10,TextColor3=j.Muted,TextXAlignment=Enum.TextXAlignment.Left,Text="",ZIndex=7,
},b6)
local function cd()
local ce=l.TargetPart=="Torso"and 2 or 0.5
local cf,cg=l.SilentOffX,ce-l.SilentOffY
b8.Position=UDim2.new(0.5,cf*b4,0,b5+cg*b4)
b9.Position=b8.Position
b9.Size=UDim2.fromOffset(2*l.SilentSpread*b4,2*l.SilentSpread*b4)
b9.Visible=l.SilentSpread>0
ca.Transparency=l.SilentAim and 0.35 or 0.8
local ch=cf*cf+(cg-0.5)^2<=0.25
for ci,cj in ipairs(b7)do
if cj[1]~="head"and cf>=cj[2]and cf<=cj[4]and cg>=cj[3]and cg<=cj[5]then ch=true end
end
for ci,cj in ipairs(cb)do
cj.BackgroundColor3=ch and j.Accent or Color3.fromRGB(255,90,90)
cj.BackgroundTransparency=l.SilentAim and 0 or 0.6
end
cc.Text=string.format("x%+.2f y%+.2f ±%.2f st %s%s",l.SilentOffX,l.SilentOffY,l.SilentSpread,
ch and"on body"or"off body",l.SilentAim and""or" (off)")
end
bD[#bD+1]=cd
cd()
end
local function b2(b3,b4)
local b5=q("Frame",{
Size=UDim2.new(1,-4,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=j.Panel,BorderSizePixel=0,
},b3)
r(b5,6)
s(b5,j.Line)
q("UIPadding",{
PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),
},b5)
w(b5,6)
q("TextLabel",{
Size=UDim2.new(1,0,0,14),BackgroundTransparency=1,Text=b4[1],Font=Enum.Font.GothamBold,TextSize=12,
TextColor3=j.Accent,TextXAlignment=Enum.TextXAlignment.Left,
},b5)
for b6=2,#b4 do b_[b4[b6][1]](b5,b4[b6])end
end
local b3=q("Frame",{
Position=UDim2.fromOffset(0,30),Size=UDim2.new(0,120,1,-30),BackgroundColor3=j.Side,BorderSizePixel=0,
},bt)
q("UIPadding",{PaddingTop=UDim.new(0,8)},b3)
w(b3,2)
q("TextLabel",{
AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,14,1,-8),Size=UDim2.new(1,-20,0,14),BackgroundTransparency=1,
Text=f.DisplayName,Font=Enum.Font.Gotham,TextSize=11,TextColor3=j.Muted,TextXAlignment=Enum.TextXAlignment.Left,
},b3)
local b4=q("Frame",{Position=UDim2.fromOffset(128,38),Size=UDim2.new(1,-136,1,-46),BackgroundTransparency=1},bt)
local b5,b6,b7={},{},1
local function b8(b9)
b7=b9
for ca,cb in ipairs(b5)do
cb.Visible=ca==b9
b6[ca].bar.Visible=ca==b9
t(b6[ca].btn,{
BackgroundTransparency=ca==b9 and 0 or 1,
TextColor3=ca==b9 and j.Accent or j.Muted,
})
end
end
local function b9()
for ca,cb in ipairs(b5)do cb:Destroy()end
b5={}
table.clear(bC)
table.clear(bD)
bZ=nil
for ca,cb in ipairs(o)do
local cc=q("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},b4)
for cd=1,2 do
local ce=q("ScrollingFrame",{
Position=UDim2.new(cd==1 and 0 or 0.5,cd==1 and 0 or 4,0,0),Size=UDim2.new(0.5,-4,1,0),
BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=j.Accent,
CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
},cc)
w(ce,8)
for cf,cg in ipairs(cb[cd+1])do b2(ce,cg)end
end
b5[ca]=cc
end
b8(b7)
end
for ca,cb in ipairs(o)do
local cc=q("TextButton",{
Size=UDim2.new(1,0,0,30),BackgroundColor3=j.Panel,BackgroundTransparency=1,Text=cb[1],
Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=j.Muted,TextXAlignment=Enum.TextXAlignment.Left,
AutoButtonColor=false,BorderSizePixel=0,
},b3)
q("UIPadding",{PaddingLeft=UDim.new(0,16)},cc)
local cd=q("Frame",{
Size=UDim2.new(0,2,1,-8),Position=UDim2.fromOffset(-16,4),BackgroundColor3=j.Accent,BorderSizePixel=0,Visible=false,
},cc)
cc.Activated:Connect(function()b8(ca)end)
b6[ca]={btn=cc,bar=cd}
end
local ca=writefile~=nil and readfile~=nil and isfile~=nil
local cb={ConfigName=true,AutoLoad=true,AutoSave=true,Fly=true,ClickTP=true,Probe=true,AimMethod=true,Avatar=true,AvatarAnimAll=true,WorldSkyAll=true,WorldSoundFind=true}
local function cc()
local cd={}
for ce,cf in pairs(l)do
if not cb[ce]then
local cg=typeof(cf)
if cg=="EnumItem"then
cd[ce]={kc=cf.Name}
elseif cg=="Color3"then
cd[ce]={rgb={math.floor(cf.R*255+0.5),math.floor(cf.G*255+0.5),math.floor(cf.B*255+0.5)}}
else
cd[ce]=cf
end
end
end
return cd
end
local function cd(ce)
for cf,cg in pairs(ce)do
local ch=l[cf]
if ch~=nil and not cb[cf]then
if typeof(ch)=="EnumItem"and type(cg)=="table"and type(cg.kc)=="string"then
local ci,cj=pcall(function()return Enum.KeyCode[cg.kc]end)
if ci and cj then l[cf]=cj end
elseif typeof(ch)=="Color3"and type(cg)=="table"then
local ci=cg.rgb
if type(ci)=="table"and type(ci[1])=="number"and type(ci[2])=="number"and type(ci[3])=="number"then
l[cf]=Color3.fromRGB(math.clamp(ci[1],0,255),math.clamp(ci[2],0,255),math.clamp(ci[3],0,255))
elseif k[cg.pal]then
l[cf]=k[cg.pal][2]
end
elseif type(cg)==type(ch)then
l[cf]=cg
end
end
end
end
local function ce()
if l.SilentAim and not bU()then l.SilentAim=false end
if l.Probe then ae("index")ae("namecall")end
if bG then bG()end
if bI then bI()end
if bJ then bJ()end
b9()
D()
end
local cf="boba_autoload.json"
bE=function()
if not ca then return end
pcall(writefile,cf,e:JSONEncode({enabled=l.AutoLoad==true,autosave=l.AutoSave==true,name=l.ConfigName}))
end
local cg=false
bF=function()
if not(l.AutoSave and ca)or cg then return end
cg=true
task.delay(1.5,function()
cg=false
if h and l.AutoSave then
pcall(writefile,"boba_"..l.ConfigName..".json",e:JSONEncode(cc()))
end
end)
end
local function ch(ci)
local cj="boba_"..ci..".json"
local ck,cl=pcall(isfile,cj)
if not(ck and cl)then return false,"No saved config"end
local cm,cn=pcall(function()return e:JSONDecode(readfile(cj))end)
if not cm or type(cn)~="table"then return false,"Config unreadable"end
cd(cn)
return true
end
b0["Save Config"]=function()
if not ca then
bz("No file access in this environment")
return
end
local ci=pcall(writefile,"boba_"..l.ConfigName..".json",e:JSONEncode(cc()))
if ci and l.AutoLoad then bE()end
bz(ci and"Config saved"or"Save failed")
end
b0["Load Config"]=function()
if not ca then
bz("No file access in this environment")
return
end
local ci,cj=ch(l.ConfigName)
if not ci then
bz(cj)
return
end
ce()
bz("Config loaded")
end
local function ci()
if not ca then return end
local cj,ck=pcall(isfile,cf)
if not(cj and ck)then return end
local cl,cm=pcall(function()return e:JSONDecode(readfile(cf))end)
if not cl or type(cm)~="table"then return end
if cm.name~="default"and cm.name~="legit"and cm.name~="rage"then return end
l.ConfigName=cm.name
l.AutoSave=cm.autosave==true
l.AutoLoad=cm.enabled==true
if not(l.AutoLoad or l.AutoSave)then return end
local cn,co=ch(cm.name)
if cn then
ce()
bz("Auto-loaded config: "..cm.name)
else
bz("Auto load: "..co)
end
end
b0["Zero Offset"]=function()
bL("SilentOffX",0)
bL("SilentOffY",0)
end
b0["Reset Settings"]=function()
for cj,ck in pairs(m)do l[cj]=ck end
bE()
ce()
bz("Settings reset")
end
local cj=false
local function ck(cl)
if cl==cj then return end
cj=cl
if cl then
bt.Visible=true
bu.Scale=0.94
t(bu,{Scale=1},0.18)
else
t(bu,{Scale=0.94},0.14)
task.delay(0.15,function()
if not cj then bt.Visible=false end
end)
end
end
local cl=q("TextButton",{
AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,10,0.5,0),Size=UDim2.fromOffset(46,24),
BackgroundColor3=j.Bg,Text="boba",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=j.Accent,
AutoButtonColor=false,BorderSizePixel=0,
},bs)
r(cl,5)
s(cl,j.Line)
cl.Activated:Connect(function()ck(not cj)end)
bx.Activated:Connect(function()ck(false)end)
i[#i+1]=c.InputBegan:Connect(function(cm,cn)
if bZ then
if cm.UserInputType==Enum.UserInputType.Keyboard then
local co=bZ
bZ=nil
co(cm.KeyCode)
end
return
end
if cn then return end
if cm.KeyCode==l.MenuKey then ck(not cj)end
end)
for cm,cn in ipairs(a:GetPlayers())do be(cn)end
i[#i+1]=a.PlayerAdded:Connect(be)
i[#i+1]=a.PlayerRemoving:Connect(bf)
local cm=0
local cn={sum=0,max=0}
i[#i+1]=b.RenderStepped:Connect(function()
local co=os.clock()
cm+=1
local cp=os.clock()
if cp>=a8.retryAt then
local cq,cr=pcall(br)
if not cq then
a8.retryAt=cp+0.5
for cs,ct in pairs(a4)do bd(ct)end
if bl and cp-a8.reportAt>5 then
a8.reportAt=cp
bl(tostring(cr))
end
end
end
ay()
av(os.clock())
local cq=os.clock()
if not a_(cq)then a0(cq)end
local cr=os.clock()-co
cn.sum+=cr
if cr>cn.max then cn.max=cr end
end)
task.spawn(function()
local co=0
while z.Parent do
task.wait(1)
local cp=math.floor(f:GetNetworkPing()*1000+0.5)
local cq,cr=pcall(collectgarbage,"count")
local cs=cq and co-cr>1024 and string.format("  |  gc -%d MB",(co-cr)/1024)or""
co=cq and cr or 0
F.Text=string.format("boba.cc  |  %s  |  %d fps  |  %d ms  |  script %.1f/%.0f ms  |  %d MB%s",f.Name,cm,cp,
cm>0 and cn.sum/cm*1000 or 0,cn.max*1000,cq and cr/1024 or 0,cs)
cm,cn.sum,cn.max=0,0,0
end
end)
local function co()
if l.AutoSave and ca then
pcall(writefile,"boba_"..l.ConfigName..".json",e:JSONEncode(cc()))
end
h=false
l.SilentAim,l.AutoFire,l.Fly,l.TPWalk,l.Hitbox=false,false,false,false,false
if bH then bH()end
Z.force=nil
if _.conn then pcall(function()_.conn:Disconnect()end)end
for cp,cq in ipairs(i)do pcall(function()cq:Disconnect()end)end
table.clear(i)
pcall(b.UnbindFromRenderStep,b,"BobaAim")
for cp in pairs(a4)do bf(cp)end
z:Destroy()
bs:Destroy()
if g.BobaUnload==co then g.BobaUnload=nil end
end
g.BobaUnload=co
local function cp()
local cq=game:GetService("GuiService")
local cr={active=false,pos=nil,flat=Vector3.new(0,0,-1),up=false,down=false}
local function cs()
local ct=f.Character
return ct and ct:FindFirstChild("HumanoidRootPart"),ct and ct:FindFirstChildOfClass("Humanoid")
end
local ct={}
local function cu(cv)
for cw,cx in ipairs(ct)do
if cx.frame.Visible then cx.grad.Rotation=(cx.grad.Rotation+cv*90)%360 end
end
local cw,cx=cs()
if l.Fly then
local cy=workspace.CurrentCamera
if not(cw and cx and cx.Health>0 and cy)then
bL("Fly",false)
return
end
if not cr.active then cr.active,cr.pos=true,cw.Position end
local cz=cy.CFrame.LookVector
local cA=Vector3.new(cz.X,0,cz.Z)
if cA.Magnitude>0.01 then cr.flat=cA.Unit end
local cB=CFrame.lookAt(Vector3.zero,cr.flat)
local cC=cy.CFrame:VectorToWorldSpace(cB:VectorToObjectSpace(cx.MoveDirection))
local cD=c:GetFocusedTextBox()~=nil
if cr.up or(not cD and c:IsKeyDown(Enum.KeyCode.E))then cC+=Vector3.yAxis end
if cr.down or(not cD and c:IsKeyDown(Enum.KeyCode.Q))then cC-=Vector3.yAxis end
if cC.Magnitude>0 then cr.pos+=cC.Unit*l.FlySpeed*cv end
cw.AssemblyLinearVelocity=Vector3.zero
cw.AssemblyAngularVelocity=Vector3.zero
cw.CFrame=CFrame.lookAt(cr.pos,cr.pos+cr.flat)
return
end
cr.active=false
if l.TPWalk and cw and cx and cx.Health>0 and cx.MoveDirection.Magnitude>0 then
cw.CFrame+=cx.MoveDirection*l.TPWalkSpeed*cv
end
end
local function cv(cw,cx)
if not l.ClickTP then return end
local cy=cs()
local cz=workspace.CurrentCamera
if not(cy and cz)then return end
local cA=cz:ScreenPointToRay(cw,cx)
local cB=RaycastParams.new()
cB.FilterType=Enum.RaycastFilterType.Exclude
cB.FilterDescendantsInstances={f.Character}
local cC=workspace:Raycast(cA.Origin,cA.Direction*2000,cB)
if cC then
local cD=cC.Position+Vector3.new(0,4,0)
if cr.active then cr.pos=cD end
cy.CFrame=cy.CFrame.Rotation+cD
end
end
i[#i+1]=b.Heartbeat:Connect(cu)
i[#i+1]=c.InputBegan:Connect(function(cw,cx)
if cx then return end
if cw.KeyCode==l.FlyKey and c:GetFocusedTextBox()==nil then
bL("Fly",not l.Fly)
elseif cw.UserInputType==Enum.UserInputType.MouseButton1 then
local cy=c:GetMouseLocation()-cq:GetGuiInset()
cv(cy.X,cy.Y)
end
end)
i[#i+1]=c.TouchTapInWorld:Connect(function(cw,cx)
if not cx then cv(cw.X,cw.Y)end
end)
i[#i+1]=f.CharacterAdded:Connect(function()
cr.up,cr.down=false,false
bL("Fly",false)
end)
local cw,cx,cy=Color3.fromRGB(255,240,246),Color3.fromRGB(56,40,66),j.Accent
local function cz(cA,cB,cC,cD,cE)
local cF=q("Frame",{
Size=UDim2.fromOffset(cB,cC),Position=cD,BackgroundColor3=Color3.fromRGB(32,23,40),ClipsDescendants=true,
Active=true,Visible=l[cE],
},bs)
r(cF,14)
local cG=s(cF,Color3.new(1,1,1),1.5)
local cH=q("UIGradient",{
Color=ColorSequence.new({
ColorSequenceKeypoint.new(0,j.Accent),ColorSequenceKeypoint.new(0.5,j.Accent2),ColorSequenceKeypoint.new(1,j.Accent),
}),
},cG)
table.insert(ct,{grad=cH,frame=cF})
local function cI(cJ,cK,cL,cM,cN)
local cO=q("TextButton",{
Text=cJ,Position=UDim2.fromOffset(cK,cL),Size=UDim2.fromOffset(cM,cN),BackgroundColor3=cx,TextColor3=cw,
Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=true,BorderSizePixel=0,
},cF)
r(cO,10)
return cO
end
local cJ=q("TextLabel",{
Text=cA,Size=UDim2.new(1,-56,0,26),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,
TextColor3=j.Accent,Font=Enum.Font.GothamBlack,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Active=true,
},cF)
local cK=cI("–",cB-50,4,20,18)
local cL=cI("×",cB-26,4,20,18)
local cM=false
cK.Activated:Connect(function()
cM=not cM
cK.Text=cM and"+"or"–"
t(cF,{Size=UDim2.fromOffset(cB,cM and 26 or cC)},0.25)
end)
cL.Activated:Connect(function()bL(cE,false)end)
local cN,cO,cP
cJ.InputBegan:Connect(function(cQ)
if cQ.UserInputType==Enum.UserInputType.MouseButton1 or cQ.UserInputType==Enum.UserInputType.Touch then
cN,cO,cP=true,cQ.Position,cF.Position
cQ.Changed:Connect(function()
if cQ.UserInputState==Enum.UserInputState.End then cN=false end
end)
end
end)
i[#i+1]=c.InputChanged:Connect(function(cQ)
if cN and(cQ.UserInputType==Enum.UserInputType.MouseMovement or cQ.UserInputType==Enum.UserInputType.Touch)then
local cR=cQ.Position-cO
cF.Position=UDim2.new(cP.X.Scale,cP.X.Offset+cR.X,cP.Y.Scale,cP.Y.Offset+cR.Y)
end
end)
return cF,cI
end
local cA,cB=cz("🧋 boba fly",170,140,UDim2.new(0,16,0.5,-90),"FlyPanel")
local cC=cB("",10,30,150,28)
local cD=cB("−",10,62,32,24)
local cE=cB("",46,62,78,24)
local cF=cB("+",128,62,32,24)
local cG=cB("",10,90,150,24)
cE.AutoButtonColor=false
local cH=q("TextLabel",{
Position=UDim2.fromOffset(10,118),Size=UDim2.fromOffset(150,16),BackgroundTransparency=1,TextColor3=j.Muted,
Font=Enum.Font.Gotham,TextSize=10,
},cA)
local cI,cJ=cz("🧋 boba tpwalk",170,98,UDim2.new(0,16,0.5,60),"TPWalkPanel")
local cK=cJ("",10,30,150,28)
local cL=cJ("−",10,62,32,24)
local cM=cJ("",46,62,78,24)
local cN=cJ("+",128,62,32,24)
cM.AutoButtonColor=false
local function cO(cP,cQ,cR)
local cS=q("TextButton",{
Text=cP,Position=UDim2.new(1,-66,0.5,cQ),Size=UDim2.fromOffset(48,48),BackgroundColor3=cx,TextColor3=cw,
Font=Enum.Font.GothamBold,TextSize=18,Visible=false,BorderSizePixel=0,
},bs)
r(cS,24)
s(cS,j.Accent,2)
cS.InputBegan:Connect(function(cT)
if cT.UserInputType==Enum.UserInputType.Touch or cT.UserInputType==Enum.UserInputType.MouseButton1 then
cR(true)
cT.Changed:Connect(function()
if cT.UserInputState==Enum.UserInputState.End then cR(false)end
end)
end
end)
return cS
end
local cP=cO("▲",-80,function(cQ)cr.up=cQ end)
local cQ=cO("▼",-26,function(cR)cr.down=cR end)
bG=function()
cA.Visible=l.FlyPanel
cI.Visible=l.TPWalkPanel
local cR=l.FlyKey.Name
cC.Text=l.Fly and("🫧 fly: on ["..cR.."]")or("fly: off ["..cR.."]")
t(cC,{BackgroundColor3=l.Fly and cy or cx},0.2)
cE.Text="speed "..l.FlySpeed
cG.Text=l.ClickTP and"click tp: on"or"click tp: off"
t(cG,{BackgroundColor3=l.ClickTP and cy or cx},0.2)
cH.Text="E up · Q down 🌸"
cK.Text=l.TPWalk and"tpwalk: on"or"tpwalk: off"
t(cK,{BackgroundColor3=l.TPWalk and cy or cx},0.2)
cM.Text="speed "..l.TPWalkSpeed
cP.Visible=l.Fly and c.TouchEnabled
cQ.Visible=cP.Visible
if not l.Fly then cr.up,cr.down=false,false end
end
cC.Activated:Connect(function()bL("Fly",not l.Fly)end)
cD.Activated:Connect(function()bL("FlySpeed",math.clamp(l.FlySpeed-10,20,500))end)
cF.Activated:Connect(function()bL("FlySpeed",math.clamp(l.FlySpeed+10,20,500))end)
cG.Activated:Connect(function()bL("ClickTP",not l.ClickTP)end)
cK.Activated:Connect(function()bL("TPWalk",not l.TPWalk)end)
cL.Activated:Connect(function()bL("TPWalkSpeed",math.clamp(l.TPWalkSpeed-5,10,200))end)
cN.Activated:Connect(function()bL("TPWalkSpeed",math.clamp(l.TPWalkSpeed+5,10,200))end)
b0["Toggle Fly Menu"]=function()bL("FlyPanel",not l.FlyPanel)end
b0["Toggle TPWalk Menu"]=function()bL("TPWalkPanel",not l.TPWalkPanel)end
bG()
end
bB("Movement",cp)
local function cq()
local cr={}
local cs={}
local ct,cu,cv
local function cw()
if ct then return end
ct=q("ScreenGui",{Name="BobaChams",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=40})
local cx=y(ct)
if not cx then
ct:Destroy()
ct=nil
return
end
if cx~=game:GetService("CoreGui")then bz("Hitbox chams: CoreGui refused, mounted in "..cx.Name)end
local cy=q("ViewportFrame",{
Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Ambient=Color3.new(1,1,1),
LightColor=Color3.new(1,1,1),
},ct)
cu=Instance.new("WorldModel")
cu.Parent=cy
cv=Instance.new("Camera")
cv.Parent=cy
cy.CurrentCamera=cv
end
local function cx(cy,cz)
local cA=cy:FindFirstChild("ExpandedHitbox")
if cA then cA:Destroy()end
local cB=Instance.new("Part")
cB.Name="ExpandedHitbox"
cB.Size=Vector3.one*l.HitboxSize
cB.Transparency=1
cB.Anchored=false
cB.CanCollide=false
cB.CanTouch=false
cB.CanQuery=true
cB.Massless=true
cB.CFrame=cz.CFrame
cB.Parent=cy
local cC=Instance.new("WeldConstraint")
cC.Part0,cC.Part1=cz,cB
cC.Parent=cB
return cB
end
local function cy(cz)
cz.fill.Size=Vector3.one*l.HitboxSize
cz.size=l.HitboxSize
end
local function cz(cA)
cA.fill.Color,cA.fill.Transparency=l.HbFill,l.HbFillTrans
cA.fc,cA.ft=l.HbFill,l.HbFillTrans
end
local function cA(cB)
local cC=Instance.new("Part")
cC.Name=cB.Name.."_Chams"
cC.Anchored=true
cC.CanCollide=false
cC.CanTouch=false
cC.CanQuery=false
cC.CastShadow=false
cC.Material=Enum.Material.SmoothPlastic
local cD={fill=cC}
cy(cD)
cz(cD)
cs[cB]=cD
end
local function cB(cC)
local cD=cr[cC]
if cD then pcall(function()cD:Destroy()end)end
cr[cC]=nil
local cE=cs[cC]
if cE then pcall(function()cE.fill:Destroy()end)end
cs[cC]=nil
end
local cC=0
local function cD(cE)
if cE<cC then return end
cC=cE+0.1
for cF,cG in ipairs(a:GetPlayers())do
if cG~=f then
local cH=cG.Character
local cI=cH and cH:FindFirstChildOfClass("Humanoid")
local cJ=cH and cH:FindFirstChild("HumanoidRootPart")
local cK=l.Hitbox and cI~=nil and cJ~=nil and cI.Health>0
and(not l.HbEnemiesOnly or N(cG,true,true))
local cL=cr[cG]
if cK then
if not(cL and cL.Parent==cH)then
cL=cx(cH,cJ)
cr[cG]=cL
end
if cL.Size.X~=l.HitboxSize then cL.Size=Vector3.one*l.HitboxSize end
if l.Chams and not cs[cG]then
cw()
if ct then cA(cG)end
end
elseif cL then
cL:Destroy()
cr[cG]=nil
end
end
end
end
local function cE()
local cF=workspace.CurrentCamera
if not(ct and cF)then return end
cv.CFrame=cF.CFrame
cv.FieldOfView=cF.FieldOfView
for cG,cH in pairs(cs)do
local cI=cr[cG]
if l.Hitbox and l.Chams and cI and cI.Parent then
if cH.size~=l.HitboxSize then cy(cH)end
if cH.fc~=l.HbFill or cH.ft~=l.HbFillTrans then cz(cH)end
if cH.fill.Parent~=cu then cH.fill.Parent=cu end
local cJ,cK=cI.Position,cI.Orientation
if cH.pos~=cJ or cH.ori~=cK then
cH.fill.CFrame=cI.CFrame
cH.pos,cH.ori=cJ,cK
end
else
if cH.fill.Parent then cH.fill.Parent=nil end
end
end
end
i[#i+1]=b.RenderStepped:Connect(function()
cD(os.clock())
cE()
end)
i[#i+1]=a.PlayerRemoving:Connect(cB)
bH=function()
for cF in pairs(cr)do cB(cF)end
for cF in pairs(cs)do cB(cF)end
if ct then ct:Destroy()end
ct=nil
end
end
bB("Hitbox",cq)
local function cr()
local cs=1/24
local ct={}
local cu,cv,cw
local cx,cy
local cz,cA=0,0
local cB,cC=nil,1
local function cD()
if cu then return true end
cu=q("ScreenGui",{Name="BobaEspChams",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=30,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
if not y(cu)then
cu:Destroy()
cu=nil
return false
end
local cE=q("ViewportFrame",{
Name="ChamsViewport",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Active=false,
Selectable=false,Ambient=Color3.new(1,1,1),LightColor=Color3.new(1,1,1),LightDirection=Vector3.new(-1,-1,-1),
},cu)
cv=Instance.new("Camera")
cv.Name="ChamsCamera"
cv.Parent=cE
cE.CurrentCamera=cv
cw=Instance.new("WorldModel")
cw.Name="ChamsWorld"
cw.Parent=cE
cx,cy=nil,nil
return true
end
local function cE(cF)
cF.Material=Enum.Material.SmoothPlastic
cF.Color=l.EspChamsFill
cF.Transparency=l.EspChamsTrans
end
local cF={}
for cG,cH in ipairs({"Head","UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand",
"RightHand","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot","Torso","Left Arm",
"Right Arm","Left Leg","Right Leg"})do
cF[cH]=true
end
local function cG(cH,cI)
if cH.parts[cI]or not cF[cI.Name]or not cI:IsA("BasePart")or cI.Transparency>=1 then return end
local cJ=Instance.new("Part")
cJ.Name="ChamsPart"
cJ.Anchored=true
cJ.CanCollide=false
cJ.CanTouch=false
cJ.CanQuery=false
cJ.CastShadow=false
cJ.Massless=true
cJ.Size=cI.Size
cJ.CFrame=cI.CFrame
cH.lastPos[cI],cH.lastOri[cI]=cI.Position,cI.Orientation
cE(cJ)
cJ.Parent=cH.folder
cH.parts[cI]=cJ
end
local function cH(cI)
for cJ,cK in ipairs(cI.character:GetChildren())do cG(cI,cK)end
end
local function cI(cJ,cK)
local cL=cJ.parts[cK]
if cL then cL:Destroy()end
cJ.parts[cK],cJ.lastPos[cK],cJ.lastOri[cK]=nil,nil,nil
end
local function cJ(cK)
local cL=ct[cK]
if not cL then return end
if cL.folder then cL.folder:Destroy()end
ct[cK]=nil
end
local function cK(cL,cM)
cJ(cL)
local cN=Instance.new("Folder")
cN.Name=cL.Name.."_Chams"
cN.Parent=cw
local cO={character=cM,hum=cM:FindFirstChildOfClass("Humanoid"),folder=cN,parts={},lastPos={},lastOri={}}
ct[cL]=cO
cH(cO)
end
local function cL()
for cM in pairs(ct)do cJ(cM)end
if cu then cu:Destroy()end
cu,cv,cw=nil,nil,nil
end
local function cM(cN)
if cN==f then return false end
local cO=cN.Character
local cP=cO and cO:FindFirstChildOfClass("Humanoid")
if not cP then return false end
if bo(cP)then return false end
if l.EspTeam and I(cN)then return false end
if not N(cN,l.EspMatchTeam,l.EspMatchGame)then return false end
return true,cO
end
i[#i+1]=b.RenderStepped:Connect(function()
local cN=workspace.CurrentCamera
if cv and cN then
cv.CFrame=cN.CFrame
cv.Focus=cN.Focus
cv.FieldOfView=cN.FieldOfView
end
end)
i[#i+1]=b.Heartbeat:Connect(function(cN)
if not h then return end
cz+=cN
if cz<cs then return end
cz=0
if not l.EspChams then
if cu or next(ct)~=nil then cL()end
return
end
if not cD()then return end
local cO=os.clock()
if cO>=cA then
cA=cO+0.05
if not cB or cC>#cB then
cB=a:GetPlayers()
cC=1
end
for cP=1,2 do
local cQ=cB[cC]
cC+=1
if cQ then
local cR,cS=cM(cQ)
local cT=ct[cQ]
if cR then
if not cT or cT.character~=cS then
cK(cQ,cS)
else
cH(cT)
end
elseif cT then
cJ(cQ)
end
end
end
end
local cP=cx~=l.EspChamsFill or cy~=l.EspChamsTrans
cx,cy=l.EspChamsFill,l.EspChamsTrans
for cQ,cR in pairs(ct)do
local cS=cR.hum
if not cR.character.Parent or(cS and cS.Health<=0)then
cJ(cQ)
else
for cT,cU in pairs(cR.parts)do
if cT.Parent and cU.Parent then
local cV,cW=cT.Position,cT.Orientation
if cR.lastPos[cT]~=cV or cR.lastOri[cT]~=cW then
cU.CFrame=cT.CFrame
cR.lastPos[cT],cR.lastOri[cT]=cV,cW
end
if cP then cE(cU)end
else
cI(cR,cT)
end
end
end
end
end)
i[#i+1]=a.PlayerRemoving:Connect(cJ)
local cN=bH
bH=function()
if cN then cN()end
cL()
end
end
bB("Player Chams",cr)
local function cs()
local ct=game:GetService("Lighting")
local cu={"SkyboxBk","SkyboxDn","SkyboxFt","SkyboxLf","SkyboxRt","SkyboxUp"}
local cv={"WorldSkyBk","WorldSkyDn","WorldSkyFt","WorldSkyLf","WorldSkyRt","WorldSkyUp"}
local function cw(cx)
cx=string.match(tostring(cx),"^%s*(.-)%s*$")
if string.match(cx,"^%d+$")then return"rbxassetid://"..cx end
if string.match(cx,"^rbxassetid://%d+$")or string.match(cx,"^rbxasset://")or string.match(cx,"^https?://")then return cx end
return""
end
local cx={}
local cy={}
local cz
local function cA(cB)
if not cx[cB]and cB~=cz then
local cC={}
for cD,cE in ipairs(cu)do cC[cE]=cB[cE]end
cx[cB]=cC
end
for cC,cD in ipairs(cu)do
local cE=cw(l[cv[cC]])
if cE~=""and cB[cD]~=cE then cB[cD]=cE end
end
end
local function cB(cC)
if cy[cC]then return end
local cD={}
for cE,cF in ipairs(cu)do
cD[#cD+1]=cC:GetPropertyChangedSignal(cF):Connect(function()
if h and l.WorldSky then cA(cC)end
end)
end
cy[cC]=cD
end
local function cC()
for cD,cE in pairs(cy)do
for cF,cG in ipairs(cE)do cG:Disconnect()end
end
table.clear(cy)
for cD,cE in pairs(cx)do
if cD.Parent then
for cF,cG in pairs(cE)do cD[cF]=cG end
end
end
table.clear(cx)
if cz then
cz:Destroy()
cz=nil
end
end
local function cD()
if not(h and l.WorldSky)then
if next(cy)~=nil or next(cx)~=nil or cz then cC()end
return
end
local cE=ct:FindFirstChildOfClass("Sky")
if not cE then
cz=Instance.new("Sky")
cz.Name="BobaSky"
cz.Parent=ct
cE=cz
end
cA(cE)
cB(cE)
end
local cE={}
local cF={}
local cG,cH,cI,cJ=nil,nil,0,1
local function cK(cL)
if cL=="shot"then return cw(l.WorldShotId),l.WorldShotVol end
return cw(l.WorldKillId),l.WorldKillVol
end
local function cL(cM,cN)
local cO,cP=cK(cN.kind)
if cO~=""and cM.SoundId~=cO then cM.SoundId=cO end
if cM.Volume~=cP then cM.Volume=cP end
end
local function cM(cN)
local cO=cE[cN]
if not(h and l.WorldSounds and cO and cN.Parent)then return end
local cP=os.clock()
if cP-(cO.lastAt or-1)<0.2 then return end
cO.lastAt=cP
local cQ=cJ
cJ+=1
if cJ>3 then cJ=1 end
local cR=cQ==1 and 0.80 or cQ==2 and 2.00 or 3.00
cO.playToken=(cO.playToken or 0)+1
local cS=cO.playToken
if l.WorldSoundFind then bz("Gunkill played: slice "..cQ)end
pcall(function()cN.TimePosition=cR end)
if not cN.IsLoaded then
local cT
cT=cN.Loaded:Connect(function()
cT:Disconnect()
if cO.playToken==cS and cN.Parent and cN.TimePosition<cR then
pcall(function()cN.TimePosition=cR end)
end
end)
task.delay(5,function()
if cT.Connected then cT:Disconnect()end
end)
end
if cQ~=3 then
task.delay(1.00,function()
if cO.playToken==cS and cN.Parent and cN.IsPlaying then cN:Stop()end
end)
end
end
local function cN(cO)
if not(h and l.WorldSounds)or not cO:IsA("Sound")or cE[cO]then return end
local cP=string.lower(cO.Name)
local cQ=cP=="gunshot"and"shot"or cP=="gunkill"and"kill"or nil
if not cQ then return end
local cR={kind=cQ,id0=cO.SoundId,vol0=cO.Volume,conns={}}
cE[cO]=cR
cL(cO,cR)
if not cF[cQ]then
cF[cQ]=true
bz("Gun sounds: "..(cQ=="kill"and"gunkill"or"gunshot").." found in "..(cO.Parent and cO.Parent.Name or"?"))
end
local cS=cR.conns
cS[#cS+1]=cO:GetPropertyChangedSignal("SoundId"):Connect(function()
local cT=cK(cQ)
if h and l.WorldSounds and cO.Parent and cT~=""and cO.SoundId~=cT then cO.SoundId=cT end
end)
if cQ=="kill"then
cS[#cS+1]=cO:GetPropertyChangedSignal("Volume"):Connect(function()
if h and l.WorldSounds and cO.Parent and cO.Volume~=l.WorldKillVol then cO.Volume=l.WorldKillVol end
end)
cS[#cS+1]=cO.Played:Connect(function()cM(cO)end)
cS[#cS+1]=cO:GetPropertyChangedSignal("Playing"):Connect(function()
if cO.Playing then cM(cO)end
end)
if cO.IsPlaying then cM(cO)end
end
cS[#cS+1]=cO.Destroying:Connect(function()
for cT,cU in ipairs(cS)do cU:Disconnect()end
cE[cO]=nil
end)
end
local function cO()
cI+=1
local cP=cI
task.spawn(function()
for cQ,cR in ipairs(game:GetDescendants())do
if cP~=cI or not(h and l.WorldSounds)then return end
cN(cR)
if cQ%2000==0 then task.wait()end
end
if cP==cI and h and l.WorldSounds and not cF.kill then
bz("Gun sounds: no gunkill sound yet, it is caught when the game creates it")
end
end)
end
local function cP()
for cQ,cR in pairs(cE)do
if cR.kind=="kill"then
local cS=cQ.IsPlaying
if cS and not cR.wasPlaying then cM(cQ)end
cR.wasPlaying=cS
end
end
end
local function cQ()
cI+=1
if cG then
cG:Disconnect()
cG=nil
end
if cH then
cH:Disconnect()
cH=nil
end
for cR,cS in pairs(cE)do
for cT,cU in ipairs(cS.conns)do cU:Disconnect()end
if cR.Parent then pcall(function()cR.SoundId,cR.Volume=cS.id0,cS.vol0 end)end
end
table.clear(cE)
table.clear(cF)
end
local function cR()
if not(h and l.WorldSounds)then
if cG or next(cE)~=nil then cQ()end
return
end
if not cG then
cG=game.DescendantAdded:Connect(cN)
cH=b.Heartbeat:Connect(function()
if h and l.WorldSounds then cP()end
end)
cO()
end
for cS,cT in pairs(cE)do
if cS.Parent then cL(cS,cT)end
end
end
local cS=0
local function cT()
cS+=1
if not(h and l.WorldSoundFind)then return end
local cU=cS
task.spawn(function()
local cV=game:GetService("SoundService")
local cW=setmetatable({},{__mode="k"})
local cX=true
while cU==cS and h and l.WorldSoundFind do
local cY=0
for cZ,c_ in ipairs({workspace,cV,f})do
for c0,c1 in ipairs(c_:GetDescendants())do
if c1:IsA("Sound")then
if c1.IsPlaying then
if not cW[c1]then
cW[c1]=true
if not cX and cY<3 then
cY+=1
bz("Playing: "..c1.Name.." ("..(c1.Parent and c1.Parent.Name or"?")..")")
end
end
else
cW[c1]=nil
end
end
if c0%3000==0 then task.wait()end
end
end
cX=false
task.wait(0.25)
end
end)
end
bI=function(cU)
if cU=="WorldSkyAll"and l.WorldSkyAll~=""then
for cV,cW in ipairs(cv)do
l[cW]=l.WorldSkyAll
if bC[cW]then bC[cW](l[cW])end
end
l.WorldSkyAll=""
if bC.WorldSkyAll then bC.WorldSkyAll("")end
end
cD()
cR()
if cU==nil or cU=="WorldSoundFind"then cT()end
end
i[#i+1]=ct.ChildAdded:Connect(function()
if h and l.WorldSky then task.defer(cD)end
end)
local cU=bH
bH=function()
if cU then cU()end
cC()
cQ()
cS+=1
end
end
bB("World",cs)
bB("Avatar",function()
local ct="BobaAvatarShell"
local cu={
{"AvatarIdle1","idle","Animation1",2},{"AvatarIdle2","idle","Animation2",3},{"AvatarWalk","walk","WalkAnim",4},
{"AvatarRun","run","RunAnim",5},{"AvatarJump","jump","JumpAnim",6},{"AvatarFall","fall","FallAnim",7},
}
local cv={}
for cw,cx in ipairs(n)do cv[cx[1]]=cx end
local cw=setmetatable({},{__mode="k"})
local cx=setmetatable({},{__mode="k"})
local cy,cz=0,0
local cA={
template=nil,templateFor=nil,shell=nil,root=nil,character=nil,parts={},connections={},hidden={},
motorPairs={},mirror={},seen={},animator=nil,animActive=false,c0Dirty=false,offset=CFrame.new(),
lastScan=0,lastMirror=0,firstPerson=false,fails=0,
}
local function cB(cC,cD)
local cE=cC and cC:FindFirstChild("Animate")
if not cE then
if cC and l.AvatarAnims and not cx[cC]then
cx[cC]=true
bz("Animations: this character has no Animate script")
end
return
end
local cF=false
for cG,cH in ipairs(cu)do
local cI=cE:FindFirstChild(cH[2])
local cJ=cI and cI:FindFirstChild(cH[3])
if cJ and cJ:IsA("Animation")then
if cw[cJ]==nil then cw[cJ]=cJ.AnimationId end
local cK=l.AvatarAnims and not cD and cv[l[cH[1]]]
local cL=cK and("rbxassetid://"..cK[cH[4]])or cw[cJ]
if cJ.AnimationId~=cL then
cJ.AnimationId=cL
cF=true
end
end
end
if cF then
cE.Enabled=false
task.wait(0.05)
cE.Enabled=true
local cG=cC:FindFirstChildOfClass("Humanoid")
if cG and cG:GetState()==Enum.HumanoidStateType.Running then cG:ChangeState(Enum.HumanoidStateType.Running)end
end
end
local function cC()
cy+=1
local cD=cy
task.delay(0.15,function()
if cD~=cy or not h then return end
local cE,cF=pcall(cB,f.Character)
if not cE then bz("Animations: "..string.sub(tostring(cF),1,60))end
end)
end
local function cD(cE,cF)
local cG,cH=nil,false
task.spawn(function()
local cI,cJ=pcall(cF)
if cI then cG=cJ end
cH=true
end)
local cI=os.clock()
while not cH and os.clock()-cI<cE do task.wait(0.05)end
return cG
end
local function cE(cF)
for cG,cH in ipairs(cF:GetDescendants())do
if cH:IsA("LuaSourceContainer")or cH:IsA("Tool")or cH:IsA("ForceField")or cH:IsA("Sound")
or cH:IsA("BillboardGui")or cH:IsA("SurfaceGui")then
pcall(cH.Destroy,cH)
end
end
for cG,cH in ipairs(cF:GetDescendants())do
if cH:IsA("BasePart")then
pcall(function()
cH.Anchored,cH.CanCollide,cH.CanTouch,cH.CanQuery,cH.Massless=false,false,false,false,true
end)
end
end
local cG=cF:FindFirstChild("HumanoidRootPart")
if cG then cG.Anchored=true end
local cH=cF:FindFirstChildOfClass("Humanoid")
if cH then
pcall(function()
cH.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
cH.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
cH.BreakJointsOnDeath,cH.RequiresNeck,cH.EvaluateStateMachine=false,false,false
cH.AutoRotate,cH.WalkSpeed,cH.PlatformStand=false,0,true
end)
end
end
local cF={LeftFoot=true,RightFoot=true,LeftLowerLeg=true,RightLowerLeg=true,["Left Leg"]=true,["Right Leg"]=true}
local function cG(cH)
local cI=cH:FindFirstChild("HumanoidRootPart")
if not cI then return nil end
local cJ,cK={[cI]=CFrame.identity},{}
for cL,cM in ipairs(cH:GetDescendants())do
if cM:IsA("Motor6D")and cM.Part0 and cM.Part1 then table.insert(cK,cM)end
end
local cL,cM=true,0
while cL and cM<30 do
cL=false
cM+=1
for cN,cO in ipairs(cK)do
local cP,cQ=cO.Part0,cO.Part1
if cJ[cP]and not cJ[cQ]then
cJ[cQ]=cJ[cP]*cO.C0*cO.C1:Inverse()
cL=true
elseif cJ[cQ]and not cJ[cP]then
cJ[cP]=cJ[cQ]*cO.C1*cO.C0:Inverse()
cL=true
end
end
end
local cN
for cO,cP in pairs(cJ)do
if cF[cO.Name]and cO.Parent==cH then
local cQ=cO.Size
local cR=0.5*(math.abs(cP.RightVector.Y)*cQ.X+math.abs(cP.UpVector.Y)*cQ.Y
+math.abs(cP.LookVector.Y)*cQ.Z)
local cS=cP.Position.Y-cR
if not cN or cS<cN then cN=cS end
end
end
return cN
end
local function cH(cI)
local function cJ(cK)
if cA.hidden[cK]==nil then cA.hidden[cK]=cK.Transparency end
if cK.Transparency~=1 then cK.Transparency=1 end
end
for cK,cL in ipairs(cI:GetChildren())do
if cL:IsA("BasePart")and cL.Name~="HumanoidRootPart"then
cJ(cL)
elseif cL:IsA("Accoutrement")then
for cM,cN in ipairs(cL:GetDescendants())do
if cN:IsA("BasePart")then cJ(cN)end
end
end
end
end
local function cI()
for cJ,cK in ipairs(cA.connections)do pcall(cK.Disconnect,cK)end
cA.connections={}
if cA.shell then pcall(cA.shell.Destroy,cA.shell)end
for cJ,cK in pairs(cA.hidden)do
if cJ.Parent then pcall(function()cJ.Transparency=cK end)end
end
cA.shell,cA.root,cA.character,cA.animator=nil,nil,nil,nil
cA.parts,cA.hidden,cA.motorPairs,cA.mirror={},{},{},{}
cA.animActive,cA.c0Dirty,cA.firstPerson,cA.fails=false,false,false,0
end
local function cJ()
for cK,cL in ipairs(cA.parts)do
if cL.CanCollide then cL.CanCollide=false end
if cL.CanTouch then cL.CanTouch=false end
if cL.CanQuery then cL.CanQuery=false end
end
end
local function cK()
local cL,cM=cA.shell,cA.character
if not cL or not cM or not cM.Parent then return end
if cA.animActive then
if cA.c0Dirty then
for cN,cO in ipairs(cA.motorPairs)do
if cO[2].Parent then cO[2].C0=cO[3]end
end
cA.c0Dirty=false
end
return
end
for cN,cO in ipairs(cA.motorPairs)do
local cP,cQ=cO[1],cO[2]
local cR,cS=cP.Part0,cP.Part1
if cP.Parent and cQ.Parent and cR and cS then
cQ.C0=cO[3]*((cR.CFrame*cP.C0):Inverse()*(cS.CFrame*cP.C1))
end
end
cA.c0Dirty=true
end
local function cL()
local cM,cN,cO=cA.character,cA.shell,cA.animator
if not cM or not cN or not cO then
cA.animActive=false
return
end
local cP=cM:FindFirstChildOfClass("Humanoid")
local cQ=cP and cP:FindFirstChildOfClass("Animator")
if not cQ then
cA.animActive=false
return
end
local cR,cS=pcall(cQ.GetPlayingAnimationTracks,cQ)
if not cR or type(cS)~="table"then
cA.animActive=false
return
end
local cT,cU=cA.seen,0
table.clear(cT)
for cV,cW in ipairs(cS)do
local cX=cW.Animation
if cX and cX.AnimationId~=""then
cT[cW]=true
local cY=math.max(cW.WeightCurrent,0.01)
local cZ=cA.mirror[cW]
if not cZ then
local c_,c0=pcall(cO.LoadAnimation,cO,cX)
if c_ and c0 then
cZ=c0
cA.mirror[cW]=c0
pcall(function()
c0.Priority,c0.Looped=cW.Priority,cW.Looped
c0:Play(0.1,cY,cW.Speed)
end)
end
end
if cZ then
if not cZ.IsPlaying then pcall(cZ.Play,cZ,0.1,cY,cW.Speed)end
cZ.Priority=cW.Priority
pcall(cZ.AdjustWeight,cZ,cY,0)
pcall(cZ.AdjustSpeed,cZ,cW.Speed)
cU+=1
end
end
end
for cV,cW in pairs(cA.mirror)do
if not cT[cV]then
pcall(cW.Stop,cW,0.1)
cA.mirror[cV]=nil
end
end
cA.animActive=cU>0
end
local function cM()
local cN,cO,cP=cA.shell,cA.character,cA.root
if not cN or not cO or not cP or not cO.Parent then return end
local cQ=cO:FindFirstChild("HumanoidRootPart")
if not cQ then return end
local cR=workspace.CurrentCamera or workspace
if cN.Parent~=cR then cN.Parent=cR end
for cS in pairs(cA.hidden)do
if cS.Parent and cS.Transparency~=1 then cS.Transparency=1 end
end
cP.CFrame=cQ.CFrame*cA.offset
local cS=os.clock()
if cS-cA.lastMirror>=0.05 then
cA.lastMirror=cS
cL()
end
cK()
if cS-cA.lastScan>0.3 then
cA.lastScan=cS
cJ()
cH(cO)
end
local cT,cU=workspace.CurrentCamera,cO:FindFirstChild("Head")
if cT and cU then
local cV=(cT.CFrame.Position-cU.Position).Magnitude<1.6
if cV~=cA.firstPerson then
cA.firstPerson=cV
for cW,cX in ipairs(cA.parts)do cX.LocalTransparencyModifier=cV and 1 or 0 end
end
end
end
local function cN()
cz+=1
cI()
end
local function cO(cP,cQ)
cI()
local cR=cP:FindFirstChild("HumanoidRootPart")
if not cR then return false end
local cS=cQ:Clone()
cS.Name=ct
local cT=cS:FindFirstChild("HumanoidRootPart")
if not cT then
cS:Destroy()
return false
end
local cU=cS:FindFirstChildOfClass("Humanoid")
local cV
if cU then
pcall(function()
cU.WalkSpeed,cU.JumpPower,cU.AutoRotate,cU.PlatformStand=0,0,false,true
end)
cV=cU:FindFirstChildOfClass("Animator")or Instance.new("Animator",cU)
end
local cW={}
for cX,cY in ipairs(cP:GetDescendants())do
if cY:IsA("Motor6D")and cY.Parent and cY.Parent.Parent==cP then
local cZ=cS:FindFirstChild(cY.Parent.Name)
local c_=cZ and cZ:FindFirstChild(cY.Name)
if c_ and c_:IsA("Motor6D")then table.insert(cW,{cY,c_,c_.C0})end
end
end
local cX=0
local cY,cZ=cG(cP),cG(cS)
if cY and cZ then cX=math.clamp(cY-cZ,-8,8)end
cA.offset=CFrame.new(0,cX,0)
cT.Anchored=true
cS.PrimaryPart=cT
cS:PivotTo(cR.CFrame*cA.offset)
local c_={}
for c0,c1 in ipairs(cS:GetDescendants())do
if c1:IsA("BasePart")then
pcall(function()c1.CanCollide,c1.CanTouch,c1.CanQuery,c1.Massless=false,false,false,true end)
table.insert(c_,c1)
end
end
cA.shell,cA.root,cA.character,cA.animator=cS,cT,cP,cV
cA.mirror,cA.animActive,cA.c0Dirty,cA.parts,cA.motorPairs,cA.firstPerson={},false,false,c_,cW,false
cS.Parent=workspace.CurrentCamera or workspace
cH(cP)
cA.lastScan=os.clock()
table.insert(cA.connections,b.RenderStepped:Connect(function()
if pcall(cM)then
cA.fails=0
return
end
cA.fails+=1
if cA.fails==5 then
task.defer(function()
cN()
bL("Avatar",false)
bz("Avatar: stopped after repeated errors")
end)
end
end))
return true
end
local function cP(cQ,cR)
if cQ~=cz then return end
bz(cR)
cN()
bL("Avatar",false)
end
local function cQ(cR)
cz+=1
local cS,cT=cz,l.AvatarName
task.spawn(function()
local cU=tonumber(cT)
if not cU then
local cV,cW=pcall(a.GetUserIdFromNameAsync,a,cT)
cU=cV and cW or nil
end
if cS~=cz then return end
if not cU then return cP(cS,"Avatar: user not found: "..cT)end
if cR or cA.templateFor~=cU or not cA.template then
local cV=cD(10,function()return a:GetHumanoidDescriptionFromUserId(cU)end)
if cS~=cz then return end
if not cV then return cP(cS,"Avatar: could not get that avatar")end
local cW=f.Character or f.CharacterAdded:Wait()
local cX=cW:WaitForChild("Humanoid",15)
if cS~=cz then return end
if not cX then return cP(cS,"Avatar: your character was not found")end
local cY=cD(15,function()return a:CreateHumanoidModelFromDescription(cV,cX.RigType)end)
if cS~=cz then
if cY then cY:Destroy()end
return
end
if not cY then return cP(cS,"Avatar: could not build that avatar")end
cE(cY)
if cA.template then cA.template:Destroy()end
cA.template,cA.templateFor=cY,cU
end
local cV=f.Character
if cV and cO(cV,cA.template)then
bz("Avatar copied: "..cT)
else
cP(cS,"Avatar: could not put it on your character")
end
end)
end
bJ=function(cR)
if cR=="AvatarAnimAll"then
for cS,cT in ipairs(cu)do
l[cT[1]]=l.AvatarAnimAll
if bC[cT[1]]then bC[cT[1]](l[cT[1]])end
end
end
if cR==nil or cR=="Avatar"or cR=="AvatarName"then
if not l.Avatar then
cN()
elseif l.AvatarName==""then
bz("Avatar: type a username or id first")
task.defer(bL,"Avatar",false)
elseif cR~=nil or not cA.shell then
cQ(false)
end
else
cC()
end
if cR==nil then cC()end
end
b0["Copy Now"]=function()
if l.AvatarName==""then return bz("Avatar: type a username or id first")end
if not l.Avatar then bL("Avatar",true)end
cQ(true)
end
i[#i+1]=f.CharacterAdded:Connect(function(cR)
task.spawn(function()
local cS=cR:WaitForChild("Humanoid",15)
cR:WaitForChild("HumanoidRootPart",15)
if not h or not cS or cR~=f.Character then return end
if l.AvatarAnims then
cR:WaitForChild("Animate",10)
pcall(cB,cR)
end
if l.Avatar and cA.template and cR==f.Character then cO(cR,cA.template)end
end)
end)
i[#i+1]=f.CharacterRemoving:Connect(function(cR)
if cA.character==cR then cI()end
end)
local cR=bH
bH=function()
if cR then cR()end
cz+=1
cy+=1
cI()
if cA.template then pcall(cA.template.Destroy,cA.template)end
cA.template=nil
if f.Character then task.spawn(pcall,cB,f.Character,true)end
end
end)
bB("Auto load",ci)
l.Hitbox=false
bB("Menu pages",b9)
bB("Open menu",function()ck(true)end)
bz("Loaded boba.cc v1.4.2 ("..A.Name..")")
bz("67")
