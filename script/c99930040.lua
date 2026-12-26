--[[
星辉巨构 拉海洛   卡密 99930040
超量怪兽 / 光属性 / 12阶 / 「星辉」子字段

光属性12星怪兽×6
这张卡也能在自己场上的持有「溯时星辉 爱弥斯」、「归星旅人 漂泊者」、
「星辉构造 拟制炉芯」作为超量素材的「星辉巨神 巴德尔」上面重叠来超量召唤。
这个卡名的①③的效果1回合分别能使用1次。
①：这张卡超量召唤成功时，对方场上的怪兽全部除外。
②：自己·对方回合，以自己除外的1只「星辉」怪兽为对象才能发动。
   那只怪兽回到持有者卡组，那只怪兽记述的对应「星辉」效果发动才能发动的效果适用。
   这场决斗，这个效果不能以那些怪兽的同名卡为对象发动。
③：对方把卡的效果发动时才能发动。
   那个效果变成「下个自己回合的结束阶段，对方场上所有卡回到持有者卡组。」
]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a
local BAODER_CODE=99930030	-- 星辉巨神 巴德尔
local AEMIS_CODE=99930010	-- 溯时星辉 爱弥斯
local BASE_CODE=99930000	-- 归星旅人 漂泊者
local CORE_CODE=99930050	-- 星辉构造 拟制炉芯

-- 巴德尔必须同时持有的三张超量素材
local REQUIRED_MATERIALS={AEMIS_CODE,BASE_CODE,CORE_CODE}

-- ②记录「这场决斗不能再以该怪兽的同名卡为对象」用的玩家标识。
-- 取一个不会和 ids 计数限制冲突的基址，再按怪兽卡密区分同名卡。
local LOCK_FLAG_BASE=0x56a0000

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()

	-- 召唤手续：
	-- 1. 通常手续：光属性12星怪兽×6
	-- 2. 替代手续：把自己场上持有指定三张素材的巴德尔作为素材叠放
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_LIGHT),12,6,s.ovfilter,aux.Stringid(id,0))

	-- ① 超量召唤成功时，对方场上怪兽全部除外（必发）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id+1)
	e1:SetCondition(s.con1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 除外的「星辉」怪兽回卡组，并适用它标记的「星辉」效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)

	-- ③ 对方把卡的效果发动时，把那个效果的处理替换掉
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+3)
	e3:SetCondition(s.con3)
	e3:SetTarget(s.tg3)
	e3:SetOperation(s.op3)
	c:RegisterEffect(e3)
end

------------------------------------------------------------
-- 超量召唤手续：在满足条件的巴德尔上面重叠
------------------------------------------------------------
-- aux.AddXyzProcedure 的替代素材筛选函数。
-- 只接受自己场上表侧表示、卡密为巴德尔，且同时持有
-- 爱弥斯、漂泊者、拟制炉芯三张卡作为超量素材的怪兽。
-- 注意：不能用 IsExists(...,3) 代替逐张检查，那样会允许
-- 三张同名卡或重复卡，却不能保证三种指定的卡都在。
local function havematerial(g,code)
	return g:IsExists(Card.IsCode,1,nil,code)
end

function s.ovfilter(c)
	if not c:IsFaceup() or not c:IsCode(BAODER_CODE) then return false end
	local og=c:GetOverlayGroup()
	for _,code in ipairs(REQUIRED_MATERIALS) do
		if not havematerial(og,code) then return false end
	end
	return true
end

------------------------------------------------------------
-- ① 对方场上怪兽全部除外
------------------------------------------------------------
function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	if g:GetCount()>0 then
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end

------------------------------------------------------------
-- ② 除外的「星辉」怪兽回卡组，并适用它记载的标记效果
------------------------------------------------------------
-- 取该卡脚本里登记的 flag0 效果（「需连锁星辉效果发动才能发动」的效果）
local function flagof(card)
	if card==nil then return nil end
	return card.flag0_effect
end

local function lockflag(code)
	return LOCK_FLAG_BASE+(code%1000)
end

-- 这张卡的同名卡是否已被本效果禁止取对象（整场决斗有效）
local function islocked(card,tp)
	local code=card:GetOriginalCode()
	return Duel.GetFlagEffect(tp,lockflag(code))>0
end

function s.tgfilter(c,tp)
	if not c:IsFaceup() or not c:IsType(TYPE_MONSTER) then return false end
	if not c.Savior_Wuwa_Star then return false end
	if flagof(c)==nil then return false end
	if islocked(c,tp) then return false end
	return true
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.tgfilter(chkc,tp)
	end
	if chk==0 then
		return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_REMOVED,0,1,nil,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_REMOVED,0,1,1,nil,tp)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end

	local code=tc:GetOriginalCode()
	local te=flagof(tc)
	if te==nil then return end

	-- 那只怪兽回到持有者卡组
	if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end

	-- 这场决斗，这个效果不能再以该怪兽的同名卡为对象发动
	if Duel.GetFlagEffect(tp,lockflag(code))==0 then
		Duel.RegisterFlagEffect(tp,lockflag(code),0,0,1)
	end

	-- 以本卡为发动源，适用那只怪兽记载的「星辉」效果
	local cate=te:GetCategory()
	if cate and cate~=0 then
		Duel.SetOperationInfo(0,cate,nil,1,tp,0)
	end
	local op=te:GetOperation()
	if op then
		op(e,tp,eg,ep,ev,re,r,rp)
	end
	Duel.AdjustAll()
end

------------------------------------------------------------
-- ③ 把对方发动的效果变成延时返回对方全场
------------------------------------------------------------
function s.con3(e,tp,eg,ep,ev,re,r,rp)
	-- 只对应对方发动的卡的效果
	if rp~=1-tp then return false end
	if re==nil then return false end
	return true
end

function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end

function s.op3(e,tp,eg,ep,ev,re,r,rp)
	-- 被改写的效果引用的是原效果发动者的「自己·对方」。
	-- 因此后续延迟处理要记原效果发动者（对方），而不是这张卡的控制者。
	local origin=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_PLAYER)
	if origin==nil then origin=1-tp end
	local src=e:GetHandler()
	Duel.ChangeChainOperation(ev,function(e2,tp2,eg2,ep2,ev2,re2,r2,rp2)
		s.delayedop(origin,src)
	end)
end

-- 原连锁处理被替换成这个函数：登记原效果发动者「下个自己回合结束阶段」的延迟处理
function s.delayedop(origin,src)
	local e1=Effect.CreateEffect(src)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	-- 记录效果适用的回合数：同回合的结束阶段不算「下个自己回合」
	e1:SetLabel(Duel.GetTurnCount())
	e1:SetCondition(s.delaycon)
	e1:SetOperation(s.delayop)
	Duel.RegisterEffect(e1,origin)
end

function s.delaycon(e,tp,eg,ep,ev,re,r,rp)
	-- tp是原效果发动者。只在原效果发动者今后（严格晚于当前回合）的回合结束阶段发动。
	-- 若在对方回合发动并改写，对方当前回合不会触发；我方下一个回合仍可正常游玩，
	-- 直到对方的下一个回合结束时才结算。
	return Duel.GetTurnPlayer()==tp and Duel.GetTurnCount()>e:GetLabel()
end

function s.delayop(e,tp,eg,ep,ev,re,r,rp)
	e:Reset()
	Duel.Hint(HINT_CARD,0,id)
	-- tp是原效果发动者；这里的「对方场上」是原效果发动者的对方，
	-- 也就是改写这个效果的拉海洛控制者的场上。那些卡全部回到持有者卡组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	if g:GetCount()>0 then
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
