--[[
织梦星辉 达妮娅   卡密 99930140
怪兽卡 / 「星辉」子字段

这个卡名的①②③的效果1回合分别能使用1次。
①：这张卡召唤·特殊召唤成功的场合才能发动。
   这张卡回到持有者手卡，从自己卡组把1张「星辉」魔法·陷阱卡加入手卡。
②：这张卡在手卡存在，以自己除外的1只「星辉」超量怪兽为对象才能发动。
   那只怪兽回到额外卡组。那之后，可以把那只怪兽的同名卡超量召唤。
   自己场上或除外区域有「归星旅人 漂泊者」存在的场合，
   这个效果在对方回合也能发动。
③：包含把怪兽特殊召唤的「星辉」卡的效果发动时才能发动。
   自己场上的「星辉」怪兽直到回合结束得到以下效果。
   ●这张卡不会被卡的效果除外。

=== 效果标记 ===
③属于"需连锁「星辉」卡效果发动才能发动"的效果，已标记：
    s.flag0_effect=e3
①②不属于此类。

=== 区域约定 ===
①是召唤·特殊召唤成功时的诱发效果，范围 LOCATION_MZONE。
②写明"这张卡在手卡存在"，说明它在手卡发动，故范围 LOCATION_HAND。
③无特别说明，范围 LOCATION_MZONE。

=== 实现要点 ===

【②的同名卡超量召唤】对象是除外的「星辉」超量怪兽。
  先让它回额外卡组，之后的"同名卡超量召唤"指：
  用场上怪兽为素材，把额外卡组那张同名卡超量召唤出来。
  用 Duel.XyzSummon(tp, sc, nil, mg) 让玩家选素材，
  sc 必须是符合条件的同名卡（从额外卡组取得）。

【③抗性】赋予 "不会被卡的效果除外"：
  EFFECT_INDESTRUCTABLE_EFFECT 不对；正确做法是用
  EFFECT_CANNOT_BE_EFFECT_TARGET? 不是。
  实际应阻止"除外"：用 EFFECT_REMOVE_REPLACE 或
  EFFECT_CANNOT_BE_REMOVED（视引擎支持）。
  这里用 EFFECT_CANNOT_BE_REMOVED 并区分 reason。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a
local BASE_CODE=99930000	-- 归星旅人 漂泊者

-- 是否为「归星旅人 漂泊者」（含规则上当作该卡名的卡）
local function isbase(card)
	return card:GetOriginalCode()==BASE_CODE or card:IsOriginalCodeRule(BASE_CODE)
end

-- 自己场上或除外是否有「归星旅人 漂泊者」
local function hasbase(tp)
	return Duel.IsExistingMatchingCard(isbase,tp,
		LOCATION_ONFIELD+LOCATION_REMOVED,0,1,nil)
end

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- ① 召唤·特殊召唤成功 → 自身回手卡 + 检索星辉魔陷
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id*10+1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)

	-- ② 手卡：除外星辉超量怪兽回额外卡组 + 可同名卡超量召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_HAND)
	e2:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e2:SetCountLimit(1,id*10+2)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)

	-- ③ 包含特殊召唤的星辉卡效果发动时 → 星辉怪兽不被效果除外
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id*10+3)
	e3:SetCondition(s.con3)
	e3:SetTarget(s.tg3)
	e3:SetOperation(s.op3)
	c:RegisterEffect(e3)

	-- 效果标记：③属于"需连锁「星辉」卡效果发动才能发动"的效果
	s.flag0_effect=e3
end

------------------------------------------------------------
-- ① 检索星辉魔法·陷阱
------------------------------------------------------------
function s.stfilter(c)
	return c.Savior_Wuwa_Star and (c:IsType(TYPE_SPELL) or c:IsType(TYPE_TRAP))
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这张卡回到持有者手卡
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_MZONE) then
		if Duel.SendtoHand(c,nil,REASON_EFFECT)==0 then return end
	end
	-- 从卡组把1张「星辉」魔法·陷阱卡加入手卡
	if not Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_DECK,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.stfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

------------------------------------------------------------
-- ② 除外星辉超量怪兽回额外卡组
------------------------------------------------------------
-- 对象：自己除外的「星辉」超量怪兽
function s.cpfilter(c)
	return c:IsType(TYPE_XYZ) and c.Savior_Wuwa_Star
end

-- 自己回合，或场上有/除外有「归星旅人 漂泊者」时对方回合也能发动
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetTurnPlayer()==tp then return true end
	return hasbase(tp)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.cpfilter(chkc)
	end
	if chk==0 then
		return Duel.IsExistingTarget(s.cpfilter,tp,LOCATION_REMOVED,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.cpfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,nil,1,tp,LOCATION_REMOVED)
end

-- 额外卡组中与对象同名的「星辉」超量怪兽
function s.samefilter(c,code,e,tp)
	if c:GetOriginalCode()~=code and not c:IsOriginalCodeRule(code) then return false end
	return c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,true,false)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end

	local code=tc:GetOriginalCode()

	-- 那只怪兽回到额外卡组
	if Duel.SendtoExtraP(tc,nil,REASON_EFFECT)==0 then return end

	-- 那之后，可以把那只怪兽的同名卡超量召唤
	if Duel.GetLocationCountFromEx(tp,tp,e:GetHandler())<=0 then return end
	if not Duel.IsExistingMatchingCard(s.samefilter,tp,LOCATION_EXTRA,0,1,nil,code,e,tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.samefilter,tp,LOCATION_EXTRA,0,1,1,nil,code,e,tp)
	local sc=g:GetFirst()
	if sc==nil then return end

	-- 用自己场上的怪兽为素材进行超量召唤
	local mg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,nil)
	Duel.XyzSummon(tp,sc,nil,mg)
end

------------------------------------------------------------
-- ③ 星辉怪兽不被效果除外
------------------------------------------------------------
function s.con3(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if rc==nil then return false end
	-- 必须是「星辉」卡的效果
	if not rc.Savior_Wuwa_Star then return false end
	-- 且必须包含"把怪兽特殊召唤"
	return re:IsHasCategory(CATEGORY_SPECIAL_SUMMON)
end

-- 可被赋予抗性的对象：自己场上「星辉」怪兽
function s.armfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
end

function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.armfilter,tp,LOCATION_MZONE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,0)
end

function s.op3(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.armfilter,tp,LOCATION_MZONE,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_CARD,0,id)

	-- 给自己场上全部「星辉」怪兽赋予"不会被卡的效果除外"
	-- 用 EFFECT_REMOVE_REPLACE：value 返回 true 表示"替换掉这次除外，不执行"
	for tc in aux.Next(g) do
		local e1=Effect.CreateEffect(hc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_REMOVE_REPLACE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(s.rmval)
		tc:RegisterEffect(e1)
	end
end

-- 仅拦截"因卡的效果除外"，不拦截 cost 等
-- 签名：(e,re,r,rp)  re=造成这次除外的效果，r=原因
function s.rmval(e,re,r,rp)
	if r and (r & REASON_EFFECT)~=0 then
		return true		-- 替换掉，不除外
	end
	return false
end

-- 供其他「星辉」卡脚本复用
