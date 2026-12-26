--[[
星辉秘仪 换日庆典   卡密 99930160
永续魔法卡 / 「星辉」子字段

这个卡名的卡1回合只能发动1张。这个卡名的②的效果1回合只能使用1次。
①：1回合1次，把自己墓地1张「星辉」卡或自己场上1个超量素材除外才能发动。
   选自己除外1只「星辉」怪兽特殊召唤。
②：自己有卡被除外的场合才能发动。
   选自己除外1张「星辉」卡回到持有者手卡。

=== 效果标记 ===
①②都不属于"需连锁「星辉」卡效果发动才能发动"，因此本卡不打 flag0 标记。
（①是自己主要阶段的起动效果；②是"自己有卡被除外"的诱发效果。）

=== 实现要点 ===

【计数】
  卡本身：SetCountLimit(1,id) —— 这个卡名的卡1回合只能发动1张
  ①效果：SetCountLimit(1,id+1) —— ①1回合1次
  ②效果：SetCountLimit(1,id+2) —— ②1回合1次

【①二选一代价】墓地1张「星辉」卡 或 场上1个超量素材，
  与同系列其他卡一致的 hasoverlay 写法。

【②与 c99930150 ② 相同逻辑】
  触发条件：EVENT_REMOVE，且被除外的卡中有属于自己的。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- 作为永续魔法的发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id)			-- 这个卡名的卡1回合只能发动1张
	c:RegisterEffect(e0)

	-- ① 除外代价 → 除外区星辉怪兽特召
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,id+1)		-- ①1回合1次
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 自己有卡被除外时 → 除外区1张星辉卡回手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+2)		-- ②1回合1次
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

------------------------------------------------------------
-- ① 过滤与代价
------------------------------------------------------------
-- 墓地的「星辉」卡
function s.gyfilter(c)
	return c.Savior_Wuwa_Star
end

------------------------------------------------------------
-- ① cost：把自己墓地1张「星辉」卡 或 自己场上1个超量素材除外
------------------------------------------------------------

-- 自己场上是否存在可摘除的超量素材
-- 超量素材不在常规区域检索范围内，必须遍历场上的超量怪兽
local function hasoverlay(tp)
	local mg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,nil)
	for tc in aux.Next(mg) do
		if tc:IsType(TYPE_XYZ) then
			local og=tc:GetOverlayGroup()
			if og~=nil and og:GetCount()>0 then return true end
		end
	end
	return false
end

function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil)
			or hasoverlay(tp)
	end

	local hasgy=Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil)
	local hasov=hasoverlay(tp)

	local usegy
	if hasgy and hasov then
		-- 两种都能支付时，问玩家用哪一种
		usegy=Duel.SelectYesNo(tp,aux.Stringid(id,2))
	else
		usegy=hasgy
	end

	if usegy then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local sg=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_GRAVE,0,1,1,nil)
		if sg:GetCount()>0 then
			Duel.Remove(sg,POS_FACEUP,REASON_COST)
		end
	else
		-- 选择自己场上1个超量素材，把它除外作为代价。
		-- 注意：不能用 Duel.RemoveOverlayCard/RemoveOverlayCard，那是"取除"，
		-- 素材会被送去墓地；这里要的是"除外"，必须对素材卡本身使用 Duel.Remove。
		local og=Duel.GetOverlayGroup(tp,1,0)
		if og:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local sg=og:Select(tp,1,1,nil)
		if sg and sg:GetCount()>0 then
			Duel.HintSelection(sg)
			Duel.Remove(sg,POS_FACEUP,REASON_COST)
		end
	end
end

------------------------------------------------------------
-- ① 发动条件与处理
------------------------------------------------------------
-- 除外区可特召的「星辉」怪兽
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

------------------------------------------------------------
-- ② 自己有卡被除外
------------------------------------------------------------
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if eg==nil then return false end
	for tc in aux.Next(eg) do
		if tc:IsControler(tp) then return true end
	end
	return false
end

-- 除外区可回收的「星辉」卡
function s.remfilter(c)
	return c.Savior_Wuwa_Star
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.remfilter,tp,LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.remfilter,tp,LOCATION_REMOVED,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.remfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- 供其他「星辉」卡脚本复用
