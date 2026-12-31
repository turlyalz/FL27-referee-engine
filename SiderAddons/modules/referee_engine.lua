local m = {version="0.12.0"}
local function hex(s) return (s:gsub("..",function(x) return string.char(tonumber(x,16)) end)) end
local function addr(p) return tonumber(ffi.cast("uintptr_t",p)) end
local function u64(v) return ffi.string(ffi.new("uint64_t[1]",v),8) end
local function u32(v) return ffi.string(ffi.new("uint32_t[1]",v),4) end
local function info(s) log("referee_engine: "..s) end
local hooks = {
    {name="delayed", expected=0x1405103e0, n=20, signature=hex("488bc4574881ec3004000048c7442420feffffff4889581048897018"), stub=hex("9c837924050f8517010000837928020f850d01000083792c030f8503010000833d2a010000000f84c40000005051524150415141528b411483f8160f83a40000004531c083f80b410f93c0448b0dfe0000004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0b415a415941585a5958eb325052518b0d4f00000083f96473180f3131d2b964000000f7f13b1539000000595a58730eeb03595a58f0ff052c0000009dc39d4889e0574881ec3004000048c7442420feffffffff25000000008877665544332211906690000000000000000000000000"), counters={delayed_cancelled=332}, settings={delayed_probability=328,delayed_cards_team=336}},
    {name="adv", expected=0x14050f7e0, n=15, signature=hex("488bc44488482044884018488950104889480855535657"), stub=hex("9c5048b86f045140010000004839442410580f85f2000000837a14020f85e8000000837a10050f85de000000833df9000000000f84c30000005051524150415141528b0283f8160f83a40000004531c083f80b410f93c0448b0dce0000004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0b415a415941585a5958eb0ef0ff05250000009db800000000c39d4889e0448848204488401848895010ff250000000088776655443322110000000000000000"), counters={adv_rejected=296}, settings={advantage_team=300}},
    {name="off", expected=0x143f546f0, n=15, signature=hex("48895c240848896c24104889742418574883ec40448b0231db4889d74889cd45"), stub=hex("9c837a14010f85f6000000837a10050f8545030000833d60030000000f8438030000833d67030000000f84c60000005051524150415141528b0283f8160f83a40000004531c083f80b410f93c0448b0d3c0300004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0e415a415941585a5958e965020000f0ff057c020000e945020000837a14020f854f020000837a10060f8431010000837a10050f853b020000837a18010f8231020000837a18040f8727020000833d5a020000000f84c60000005051524150415141528b0283f8160f83a40000004531c083f80b410f93c0448b0d2f0200004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0e415a415941585a5958e9540100005052518b0d7101000083f964731c0f3131d2b964000000f7f13b155b010000595a580f832c010000eb03595a58f0ff054e010000c7421802000000e900010000833d4b010000000f84c30000005051524150415141528b0283f8160f83a40000004531c083f80b410f93c0448b0d200100004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0b415a415941585a5958eb445052518b0d6500000083f96473180f3131d2b964000000f7f13b154f000000595a587320eb03595a58f0ff0546000000c6410800c7410c00000000c74110000000009dc39d48895c240848896c24104889742418ff25000000008877665544332211000000000000000000000000000000000000000000000000000000000000000000000000"), counters={off_count=888,foul_cancelled=904,penalty_cancelled=908}, settings={off_enabled=892,foul_probability=896,penalty_probability=900,offside_team=912,fouls_team=916,penalties_team=920}},
    {name="rev", expected=0x1404223e1, n=14, signature=hex("488d9610290000488d8b54150000e8fc986100"), stub=hex("9c83be10290000050f85ad01000083be44290000020f85a001000083be14290000010f879301000083be48290000020f828601000083be48290000040f8779010000833da7010000000f84ca0000005051524150415141528b864c29000083f8160f83a40000004531c083f80b410f93c0448b0d780100004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0e415a415941585a5958e9a2000000f0ff05c0000000833db5000000007454508b861829000025ffffff7f3d0000524277373d00001042721b8b862029000025ffffff7f3d00000842771e3dae47a1417617eb128b862029000025ffffff7f3d00000842770358eb0af0ff056a00000058eb3ef0ff05640000005052518b0d4b00000083f96473180f3131d2b964000000f7f13b1535000000595a587313eb03595a58f0ff053800000083b614290000019d488d9610290000488d8b54150000ff2500000000887766554433221144332211554433220000000000000000000000000000000000000000"), counters={rev_eligible=480,rev_protected_count=484,rev_trials=488,rev_changed=492}, settings={rev_probability=472,protect=476,reversal_team=496}},
    {name="card", expected=0x1404223f4, n=14, signature=hex("0f108640290000488d8e8c2900004c8dbbc01500000f118384150000498d9780"), stub=hex("9c83be1029000005741a83be10290000060f85c1010000833ddb010000000f84b401000083be44290000020f85a701000083be48290000020f829a01000083be48290000040f878d010000833dc2010000000f84ca0000005051524150415141528b864c29000083f8160f83a40000004531c083f80b410f93c0448b0d930100004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0e415a415941585a5958e9b6000000f0ff05e30000005052518b0dc300000083f964731c0f3131d2b964000000f7f13b15ad000000595a580f8387000000eb03595a585051528b86482900008b0d9b00000083f901744383f902744583f903744783f904742283f90574260f3131d2b964000000f7f13b1575000000721c3b1571000000721beb2083f8047320ffc0eb1c83f8027617ffc8eb13b802000000eb0cb803000000eb05b8040000003b8648290000740df0ff05410000008986482900005a59589d0f108640290000488d8e8c290000ff250000000088776655443322114433221155443322906690000000000000000000000000000000000000000000000000"), counters={card_trials=524,card_changed=528}, settings={card_probability=501,penalty=505,card_mode=512,random_none=516,random_yellow_end=520,cards_team=532}},
    {name="second", expected=0x14042294f, n=22, signature=hex("83eb03740783fb01750ceb07fe004438287203fe40014c8d65c0488dbebc0a0000"), stub=hex("83eb03740e83fb010f8531010000e929010000fe009c8038020f8217010000833d3a010000000f84c70000005051524150415141528b864c29000083f8160f83a40000004531c083f80b410f93c0448b0d0b0100004183f903737948b8c83d6f4301000000488b004885c0747b488b80800100004885c0746f31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb1c4183f901740beb144183e9034539c1750b415a415941585a5958eb0b415a415941585a5958eb43f0ff055a0000005052518b0d4d00000083f96473180f3131d2b964000000f7f13b1537000000595a587311eb03595a58c60001f0ff052b000000eb07f0ff05260000009d4438287203fe4001ff250000000088776655443322119066900000000000000000000000000000000000000000"), counters={second_yellow_trials=340,second_yellow_prevented=344,second_yellow_allowed=348}, settings={second_prevent_probability=336,second_yellow_team=352}},
    {name="pending", expected=0x14050b490, n=16, signature=hex("48895c2420565741544883ec20488bd94533e48b89cc00000083e9010f845003"), stub=hex("9c504150415148b8c83d6f4301000000488b004885c0745f4c8b80c00200004d85c074534531c9833d9a01000000742d416bc10be8b800000085c0742043807c086e00742943c644086e00f0440fab0d84010000f0ff0579010000eb11f0440fb30d72010000730643c644086e0141ffc14183f90272b04159415880790800743383792801752d837924057527833d340100000074538b4114e85300000085c07412c6410800c7411000000000f0ff051c01000083790c00742f83796c017529837968057523833dfb00000000741a8b4158e81a00000085c0740ec7410c00000000f0ff05e7000000589dff25cf000000833dd4000000000f84bc000000515241504151415283f8160f83a00000004531c083f80b410f93c0448b0dac0000004183f903737948b8c83d6f4301000000488b004885c07477488b80800100004885c0746b31c94989c241807a0600753441807a0d00752d418b522083fa16732483fa0b0f93c20fb6d24439c275168b9488e810000083fa047505410fb6526883fa047c134983c274ffc183f91872ba4183f9027413eb184183f901740beb104183e9034539c17507b801000000eb0231c0415a415941585a59c3b801000000c388776655443322110000000000000000000000000000000000000000"), counters={off_pending=464,off_rule=468}, settings={off_enabled=456,offside_team=460}, chain=true},
    {name="list", expected=0x140a7bdd5, n=25, signature=hex("488bbd900000004a8d14a8b801000000418bccd3e00944974ceb07488bbd9000"), stub=hex("488bbd900000004a8d14a8b801000000418bccd3e04983fd0273325048b8c83d6f4301000000488b004885c0741e488b80c00200004885c0741242807c286e00750a58f0ff0516000000eb05580944974cff250100000090887766554433221100000000"), counters={off_listed=96}, settings={}, single=true},
    {name="trap", expected=0x1409c5d4b, n=18, signature=hex("488b6c2458488bc3488b5c2450488b7424604883c420415f415e415d415c5fc3"), stub=hex("83fe15776d83ff0a776848b8c83d6f4301000000488b004885c07456488b88c00200004885c9744a31d283fe0b0f93c2807c116e00753b81c2a10000008d1492488b0cd04885c9742989fac1e2064801d18b816c02000089038b81700200008943048b8174020000894308f0ff0526000000488b6c2458488bc3488b5c2450488b742460ff2506000000909090909090887766554433221100000000"), counters={off_trap=152}, settings={}, single=true},
    {name="line", expected=0x14045d760, n=19, signature=hex("488b8708050000f3440f59c2f3440f114410448b8510010000488b4c2438ffc0"), stub=hex("9c4983fd0273485048b8c83d6f4301000000488b004885c07434488b80c00200004885c074284c01e849f7c501000000750680786f00eb0480786d007510450f57c0f3450f5cc5f0ff052a000000589d488b8708050000f3440f59c2f3440f11441044ff250700000090909090909090887766554433221100000000"), counters={off_line=120}, settings={}, single=true},
}
local function replace(s, marker, value)
    local a,b = s:find(marker,1,true)
    assert(a and not s:find(marker,b+1,true),"invalid stub marker")
    return s:sub(1,a-1)..value..s:sub(b+1)
end
-- Sider's module sandbox has no pcall, so the parser must not throw:
-- it returns profiles on success, or nil and an error message.
-- Accepted values, defaults and required keys are unchanged from v0.6.2.
local function config(raw)
    local c={}
    local sections={home={},away={}}
    local target=c
    local split=false
    for line in (raw.."\n"):gmatch("([^\n]*)\n") do
        if not line:match("^%s*$") and not line:match("^%s*[;#]") then
            local section=line:match("^%s*%[([%w_]+)%]%s*$")
            if section then
                if not sections[section] then return nil,"unknown section: "..section end
                target=sections[section]; split=true
            else
                local k,v=line:match("^%s*([%w_]+)%s*=%s*([%w_]+)%s*$")
                if not k or target[k] then return nil,"invalid or duplicate config line: "..line end
                target[k]=v
            end
        end
    end
    local function validate(c)
    local function choice(k,a,b) if c[k]~=a and c[k]~=b then return "invalid setting: "..k end end
    local function probability(k)
        local v=tonumber(c[k])
        if not (v and v>=0 and v<=100 and v==math.floor(v)) then return "invalid probability: "..k end
        c[k]=v
    end
    local e
    for _,k in ipairs({"fouls","penalties","delayed_cards"}) do
        c[k]=c[k] or "original"
        if c[k]~="original" and c[k]~="disabled" and c[k]~="random" then return nil,"invalid mode: "..k end
        c[k.."_cancel_probability"]=c[k.."_cancel_probability"] or "50"
        e=probability(k.."_cancel_probability"); if e then return nil,e end
    end
    c.advantage=c.advantage or "original"
    e=choice("advantage","original","disabled"); if e then return nil,e end
    e=choice("offside","original","disabled"); if e then return nil,e end
    local modes={original=0,none=1,yellow=2,red=3,strict=4,lenient=5,random=6}
    if modes[c.cards]==nil then return nil,"invalid cards mode" end
    c.card_mode=modes[c.cards]
    c.random_card_none=c.random_card_none or "20"
    c.random_card_yellow=c.random_card_yellow or "50"
    c.random_card_red=c.random_card_red or "30"
    for _,k in ipairs({"random_card_none","random_card_yellow","random_card_red"}) do
        e=probability(k); if e then return nil,e end
    end
    if c.random_card_none+c.random_card_yellow+c.random_card_red~=100 then return nil,"random card weights must sum to 100" end
    c.second_yellow=c.second_yellow or "original"
    c.second_yellow_probability=c.second_yellow_probability or "25"
    if c.second_yellow~="original" and c.second_yellow~="disabled" and c.second_yellow~="random" then return nil,"invalid second_yellow mode" end
    e=probability("second_yellow_probability"); if e then return nil,e end
    e=choice("card_penalties","true","false"); if e then return nil,e end
    e=choice("protect_defensive_box","true","false"); if e then return nil,e end
    if c.reverse_penalties ~= "false" then info("WARNING: penalty reversal unsupported; preserving penalties"); c.reverse_penalties="false" end
    local teams={both=0,user=1,cpu=2,home=3,away=4}
    for _,k in ipairs({"offside","fouls","penalties","reversal","cards","second_yellow","delayed_cards","advantage"}) do
        local key=k.."_team"
        c[key]=c[key] or c.team or "both"
        if teams[c[key]]==nil then return nil,"invalid team filter: "..key end
        c[key]=teams[c[key]]
    end
    e=probability("card_probability"); if e then return nil,e end
    e=probability("reversal_probability"); if e then return nil,e end
    return c
    end
    if not split then
        local v,err=validate(c)
        if not v then return nil,err end
        return {v}
    end
    local result={}
    for i,side in ipairs({"home","away"}) do
        local merged={}
        for k,v in pairs(c) do merged[k]=v end
        for k,v in pairs(sections[side]) do merged[k]=v end
        for _,k in ipairs({"offside","fouls","penalties","reversal","cards","second_yellow","delayed_cards","advantage"}) do
            merged[k.."_team"]=side
        end
        local v,err=validate(merged)
        if not v then return nil,"["..side.."] "..err end
        result[i]=v
    end
    return result
end
-- Throwing variant, used only at init where a failure must stop installation.
local function write_verified(a,s)
    memory.write(a,s)
    assert(memory.read(a,#s)==s,"write verification failed")
end
-- Non-throwing variant for runtime callbacks (overlay, keys).
local function write_checked(a,s)
    memory.write(a,s)
    return memory.read(a,#s)==s
end
local counters, installed = {}, {}
local path, last_raw, last_bad, status, profiles
local scope, selected_key, confirm_split = 1, "offside", nil
local scopes={"global","home","away"}
-- Overlay keys. They avoid Sider's own overlay keys (1 = next module,
-- ` = previous module, space = toggle).
local KEY_SCOPE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT = 0x38, 0x26, 0x28, 0x25, 0x27
local KEY_DEC, KEY_INC, KEY_PAGE_UP, KEY_PAGE_DOWN = 0xbd, 0xbb, 0x21, 0x22
local pages={"Offside & fouls","Cards","Free kicks","Team filters"}
local MODES={"original","disabled","random"}
-- {config key, values (nil = percentage 0-100 in steps of 5), default, page, label, shown-when}
-- shown-when {key, value} = only while key==value; {key, value, true} = only while key~=value.
local fields={
 {"offside",{"original","disabled"},nil,1,"Offside"},
 {"fouls",MODES,nil,1,"Fouls"},
 {"fouls_cancel_probability",nil,50,1,"   Foul cancel chance",{"fouls","random"}},
 {"penalties",MODES,nil,1,"Penalties"},
 {"penalties_cancel_probability",nil,50,1,"   Penalty cancel chance",{"penalties","random"}},
 {"advantage",{"original","disabled"},nil,1,"Advantage"},
 {"cards",{"original","none","yellow","red","strict","lenient","random"},nil,2,"Card decisions"},
 {"card_probability",nil,100,2,"   Card change chance",{"cards","original",true}},
 {"card_penalties",{"true","false"},nil,2,"   Also on penalties",{"cards","original",true}},
 {"second_yellow",MODES,nil,2,"Second yellow dismissal"},
 {"second_yellow_probability",nil,25,2,"   Dismissal chance",{"second_yellow","random"}},
 {"delayed_cards",MODES,nil,2,"Delayed cards"},
 {"delayed_cards_cancel_probability",nil,50,2,"   Delayed card cancel chance",{"delayed_cards","random"}},
 {"reversal_probability",nil,0,3,"Free kick reversal chance"},
 {"protect_defensive_box",{"true","false"},nil,3,"Protect defensive box"},
}
for _,t in ipairs({{"offside","Offside"},{"fouls","Fouls"},{"penalties","Penalties"},{"cards","Card changes"},
  {"second_yellow","Second yellow"},{"delayed_cards","Delayed cards"},{"advantage","Advantage"},{"reversal","Reversals"}}) do
 fields[#fields+1]={t[1].."_team",{"both","user","cpu","home","away"},nil,4,t[2].." apply to"}
end
local field_by_key={}
for _,f in ipairs(fields) do field_by_key[f[1]]=f end
local function read_raw()
 local f=io.open(path,"r"); if not f then return nil end
 local raw=f:read("*a"); f:close(); return raw
end
local function reload()
 local raw=read_raw(); if not raw then status="Config missing"; return false end
 if raw==last_raw then return true end
 if raw==last_bad then return false end
 local p,err=config(raw)
 if not p then
  last_bad=raw; status="Invalid config (keeping last good): "..err; info(status); return false
 end
 for _,h in ipairs(installed) do
  for i=1,2 do
   local payload=h.make(p[i] or p[1]); local base=h.base+h.prefix+(i-1)*h.size
   for _,offset in pairs(h.settings) do
    local value=payload:sub(offset+1,offset+4)
    if memory.read(base+offset,4)~=value and not write_checked(base+offset,value) then
     status="Native update failed; will retry"; info(status); return false
    end
   end
  end
 end
 profiles=p; last_raw=raw; last_bad=nil; status="Loaded shared config"; info(status); return true
end
local function raw_values(raw)
 local maps={global={},home={},away={}}; local side="global"
 for line in (raw.."\n"):gmatch("([^\n]*)\n") do
  local sec=line:match("^%s*%[([%w_]+)%]%s*$")
  if sec then side=sec else
   local k,v=line:match("^%s*([%w_]+)%s*=%s*([%w_]+)%s*$")
   if k then maps[side][k]=v end
  end
 end
 return maps
end
-- Returns the effective value and, when not set in the current scope, where it comes from.
local function current(field,maps)
 local k=field[1]; local side=scopes[scope]
 if maps[side][k] then return maps[side][k] end
 local from=side~="global" and "inherited" or nil
 if maps.global[k] then return maps.global[k],from end
 if k:match("_team$") and maps.global.team then return maps.global.team,from end
 return tostring(field[3] or field[2][1]),"default"
end
-- A field is listed only where it has an effect: team filters need a flat
-- config (no [home]/[away] sections) in global scope, and chance settings
-- only matter for the mode that uses them.
local function shown(f,maps)
 if f[1]:match("_team$") and (scopes[scope]~="global" or (profiles and #profiles==2)) then return false end
 local cond=f[6]
 if not cond then return true end
 local v=current(field_by_key[cond[1]],maps)
 if cond[3] then return v~=cond[2] end
 return v==cond[2]
end
local function visible_fields(maps)
 local v={}
 for _,f in ipairs(fields) do if shown(f,maps) then v[#v+1]=f end end
 return v
end
local function selection(maps)
 local vis=visible_fields(maps); local idx=1
 for i,f in ipairs(vis) do if f[1]==selected_key then idx=i end end
 return vis,idx
end
local function display(f,v)
 if not f[2] then return v.."%" end
 return v
end
local function save_change(delta)
 if not reload() then return end
 local maps=raw_values(last_raw)
 local vis,idx=selection(maps); local field=vis[idx]; selected_key=field[1]
 local k=field[1]; local side=scopes[scope]
 -- First edit in home/away scope on a flat config creates side sections, which
 -- replaces all *_team filters with fixed home/away targeting. Ask for a second
 -- press when that would discard a non-default filter.
 if side~="global" and #profiles==1 then
  local lost={}
  for _,f in ipairs(fields) do
   if f[1]:match("_team$") then
    local v=maps.global[f[1]] or maps.global.team or "both"
    if v~="both" then lost[#lost+1]=f[1].."="..v end
   end
  end
  if #lost>0 and confirm_split~=k then
   confirm_split=k
   status="Press again to create side sections; ignores "..table.concat(lost,", ")
   return
  end
 end
 confirm_split=nil
 local v=current(field,maps)
 if field[2] then
  local i=1; for j,x in ipairs(field[2]) do if x==v then i=j end end
  v=field[2][(i-1+delta)%#field[2]+1]
 else v=tostring(math.max(0,math.min(100,tonumber(v)+delta*5))) end
 maps[side][k]=v
 local lines={}
 for _,sec in ipairs(scopes) do
  local keys={}; for key in pairs(maps[sec]) do keys[#keys+1]=key end; table.sort(keys)
  if #keys>0 then
   if sec~="global" then lines[#lines+1]="["..sec.."]" end
   for _,key in ipairs(keys) do lines[#lines+1]=key.."="..maps[sec][key] end
  end
 end
 local raw=table.concat(lines,"\n").."\n"
 local ok,err=config(raw); if not ok then status="Not saved: "..err; return end
 local backup=io.open(path..".overlay.bak","w"); if not backup then status="Backup failed"; return end
 local written=backup:write(last_raw); local closed=backup:close(); if not written or not closed then status="Backup failed"; return end
 local f=io.open(path,"w"); if not f then status="Save failed"; return end
 written=f:write(raw); closed=f:close(); if not written or not closed then status="Save failed; see backup"; return end
 if reload() then
  status="Saved: "..field[5]:gsub("^%s+","").." = "..display(field,v)..(side~="global" and " ["..side.."]" or "")
 end
end
local function move(delta)
 local vis,i=selection(raw_values(last_raw or ""))
 i=(i-1+delta)%#vis+1
 selected_key=vis[i][1]; confirm_split=nil
end
-- Jump to the first visible field of the next/previous page that has fields.
local function turn_page(delta)
 local vis,i=selection(raw_values(last_raw or ""))
 local page=vis[i][4]
 for _=1,#pages do
  page=(page-1+delta)%#pages+1
  for _,f in ipairs(vis) do
   if f[4]==page then selected_key=f[1]; confirm_split=nil; return end
  end
 end
end
local function key_down(ctx,key)
 if key==KEY_SCOPE then scope=scope%3+1; confirm_split=nil
 elseif key==KEY_UP then move(-1)
 elseif key==KEY_DOWN then move(1)
 elseif key==KEY_PAGE_UP then turn_page(-1)
 elseif key==KEY_PAGE_DOWN then turn_page(1)
 elseif key==KEY_LEFT or key==KEY_DEC then save_change(-1)
 elseif key==KEY_RIGHT or key==KEY_INC then save_change(1) end
end
-- Right stick, as in camera.lua: RSy 1 up / -1 down, RSx -1 left / 1 right.
-- Other inputs are logged once each so buttons can be mapped later.
local seen_inputs={}
local function gamepad_input(ctx,inputs)
 for k,v in pairs(inputs) do
  if k~="RSx" and k~="RSy" and not seen_inputs[k] then
   seen_inputs[k]=true; info("gamepad input seen: "..tostring(k).."="..tostring(v))
  end
 end
 local y=inputs["RSy"]
 if y==1 then move(-1) elseif y==-1 then move(1) end
 local x=inputs["RSx"]
 if x==-1 then save_change(-1) elseif x==1 then save_change(1) end
end
local function overlay(ctx)
 reload()
 local maps=raw_values(last_raw or "")
 local vis,idx=selection(maps)
 local page=vis[idx][4]
 local present,seen,page_no={},{},0
 for _,f in ipairs(vis) do
  if not seen[f[4]] then seen[f[4]]=true; present[#present+1]=f[4] end
 end
 for i,p in ipairs(present) do if p==page then page_no=i end end
 local out={string.format("Referee Engine v%s | Scope: %s | Page %d/%d: %s",
  m.version,scopes[scope]:upper(),page_no,#present,pages[page])}
 out[#out+1]=status or ""
 if profiles and #profiles==2 then
  out[#out+1]="Home/away sections active: unset values inherit global."
 elseif scopes[scope]~="global" then
  out[#out+1]="Editing here creates home/away sections (team filters are then ignored)."
 end
 for i,f in ipairs(vis) do
  if f[4]==page then
   local v,from=current(f,maps)
   local text=f[5]..": "..display(f,v)..(from and " ("..from..")" or "")
   if i==idx then out[#out+1]="---> "..text.." <---" else out[#out+1]="      "..text end
  end
 end
 local switched,unlisted,trapped,lined=0,0,0,0
 for _,c in ipairs(counters) do
  if c.name:match("_off_rule$") then switched=switched+tonumber(ffi.cast("uint32_t *",c.address)[0]) end
  if c.name=="off_listed" then unlisted=tonumber(ffi.cast("uint32_t *",c.address)[0]) end
  if c.name=="off_trap" then trapped=tonumber(ffi.cast("uint32_t *",c.address)[0]) end
  if c.name=="off_line" then lined=tonumber(ffi.cast("uint32_t *",c.address)[0]) end
 end
 out[#out+1]=string.format("Offside rule switched off in the match: %d times | kept off the offside list: %d | offside trap steps dropped: %d | AI offside line at the goal: %d",switched,unlisted,trapped,lined)
 out[#out+1]="Up/Down select | Left/Right change | PgUp/PgDn page | 8 scope | Gamepad: right stick"
 return table.concat(out,"\n")
end
local frames=0
function m.display_frame()
    frames=frames+1
    if frames%120==0 then reload() end
end
function m.init(ctx)
 info("INITIALIZING v"..m.version)
 path=ctx.sider_dir:gsub("[\\/]+$", "").."\\referee_engine\\config.ini"
 local raw=assert(read_raw(),"config missing: "..path)
 local parsed,err=config(raw)
 if not parsed then error("invalid config: "..err) end
 profiles=parsed; last_raw=raw; status="Loaded shared config"
    local plan={}
    for _,h in ipairs(hooks) do
        do
            local a=addr(assert(memory.search_process(h.signature),"signature missing: "..h.name))
            assert(a==h.expected,"unexpected hook address: "..h.name)
            assert(memory.read(a,#h.signature)==h.signature,"signature mismatch: "..h.name)
            local function make_payload(c)
            local function cancel(k) return c[k]=="disabled" and 100 or (c[k]=="random" and c[k.."_cancel_probability"] or 0) end
            local payload=h.stub
            local function put(offset,value) payload=payload:sub(1,offset)..value..payload:sub(offset+#value+1) end
            for key,offset in pairs(h.settings) do
                local values={off_enabled=c.offside=="disabled" and 1 or 0,foul_probability=cancel("fouls"),penalty_probability=cancel("penalties"),delayed_probability=cancel("delayed_cards"),rev_probability=c.reversal_probability,protect=c.protect_defensive_box=="true" and 1 or 0,card_probability=c.card_probability,penalty=c.card_penalties=="true" and 1 or 0,card_mode=c.card_mode,random_none=c.random_card_none,random_yellow_end=c.random_card_none+c.random_card_yellow,second_prevent_probability=c.second_yellow=="disabled" and 100 or 100-c.second_yellow_probability}
                local value=values[key] or c[key]
                if key=="card_probability" and c.cards=="original" then value=0 end
                if key=="second_prevent_probability" and c.second_yellow=="original" then value=0 end
                if key=="advantage_team" and c.advantage=="original" then value=5 end
                put(offset,u32(assert(value,"missing setting: "..key)))
            end
            if not h.chain then payload=replace(payload,hex("8877665544332211"),u64(a+h.n)) end
            return payload
            end
            local payload, counter_offsets, cave
            if h.chain then
                -- Two position-independent blocks (home and away settings), then the
                -- displaced instructions and the jump back.
                local size=#h.stub
                local tail=h.signature:sub(1,h.n)..hex("ff2500000000")..u64(a+h.n)
                cave=assert(memory.allocate_codecave(2*size+#tail),"allocation failed")
                assert(addr(cave)~=0,"null cave")
                local blocks, offsets = {}, {}
                for i,side in ipairs({"home","away"}) do
                    blocks[i]=replace(make_payload(profiles[i] or profiles[1]),hex("8877665544332211"),u64(addr(cave)+i*size))
                    for name,offset in pairs(h.counters) do offsets[side.."_"..name]=(i-1)*size+offset end
                end
                payload=blocks[1]..blocks[2]..tail
                h.prefix_size=0; h.payload_size=size; counter_offsets=offsets
                write_verified(cave,payload)
            elseif h.single then
                -- No settings: one block that ends with the jump back.
                payload=make_payload(profiles[1])
                counter_offsets=h.counters
                h.prefix_size=0; h.payload_size=#payload
                cave=assert(memory.allocate_codecave(#payload),"allocation failed")
                assert(addr(cave)~=0,"null cave")
                write_verified(cave,payload)
            else
                payload=make_payload(profiles[1])
                counter_offsets=h.counters
                do
                    -- cmp offender,11; jb home; popfq; jmp away; home: popfq; jmp home
                    local comparisons={off="833a0b",adv="833a0b",delayed="8379140b",rev="83be4c2900000b",card="83be4c2900000b",second="83be4c2900000b"}
                    local prefix=hex("9c"..comparisons[h.name].."72069de9")..u32(6+#payload)..hex("9de900000000")
                    local offsets={}
                    for name,offset in pairs(h.counters) do
                        offsets["home_"..name]=#prefix+offset
                        offsets["away_"..name]=#prefix+#payload+offset
                    end
                    local size=#payload
                    payload=prefix..payload..make_payload(profiles[2] or profiles[1])
                    h.prefix_size=#prefix; h.payload_size=size
                    counter_offsets=offsets
                end
                cave=assert(memory.allocate_codecave(#payload),"allocation failed")
                assert(addr(cave)~=0,"null cave")
                write_verified(cave,payload)
            end
            local patch=hex("ff2500000000")..u64(addr(cave))..string.rep("\144",h.n-14)
            assert(#patch==h.n,"patch size mismatch")
            plan[#plan+1]={name=h.name,a=a,original=h.signature:sub(1,h.n),patch=patch,cave=cave,counters=counter_offsets}
            installed[#installed+1]={base=addr(cave),prefix=h.prefix_size,size=h.payload_size,settings=h.settings,make=make_payload}
            info("PREPARED "..h.name.." at "..memory.hex(a))
        end
    end
    for _,p in ipairs(plan) do assert(memory.read(p.a,#p.original)==p.original,"site changed: "..p.name) end
    for _,p in ipairs(plan) do
        write_verified(p.a,p.patch)
        for name,offset in pairs(p.counters) do counters[#counters+1]={name=name,address=addr(p.cave)+offset} end
        info("INSTALLED "..p.name.." at "..memory.hex(p.a))
    end
    ctx.register("overlay_on",overlay)
    ctx.register("key_down",key_down)
    ctx.register("gamepad_input",gamepad_input)
    -- v0.11.1: the config file is also checked about every 2 seconds (display_frame), so a change made outside the
    -- overlay (menu_rows.lua's in-game row, the Studio) applies without opening the overlay page. reload() is a
    -- no-op while the file is unchanged and keeps the last good values when the file is invalid.
    -- (a field of m, not an anonymous function: a handler only Sider refers to can be garbage collected
    -- and Sider then crashes calling it; found 2026-12-24, sider.dll+2FF8)
    ctx.register("display_frame",m.display_frame)
    info("INITIALIZATION COMPLETE. Active hooks: "..#plan)
end
return m
