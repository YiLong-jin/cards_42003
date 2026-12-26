--[[
星辉解弦 朽叶千咲   卡密 99930090
怪兽卡 / 「星辉」子字段

这个卡名的①②③的效果1回合分别能使用1次。
①：把自己墓地1张「星辉」卡或自己场上1个超量素材除外才能发动。
   这张卡从手卡回到持有者卡组，选自己手卡·场上1张卡破坏。
②：这张卡召唤·特殊召唤的场合才能发动。
   选自己手卡·墓地1只「星辉」怪兽特殊召唤。
③：包含抽卡的「星辉」卡的效果发动时才能发动。
   选场上1张魔法·陷阱卡直到回合结束效果无效化。

=== 效果标记 ===
③属于"需连锁「星辉」卡效果发动才能发动"的效果，已标记：
    s.flag0_effect=e3
①②不属于此类，不打标记。

=== 区域约定 ===
卡文未特别说明 → 该效果必须本卡在场上才能发动。
①写明"这张卡从手卡回到持有者卡组"，说明它在手卡发动，
  故①的范围为 LOCATION_HAND（与卡文一致，非放宽）。
②是召唤·特殊召唤成功时的诱发效果，范围 LOCATION_MZONE。
③无特别说明，范围为 LOCATION_MZONE。

=== 实现要点 ===

【①自身回卡组】处理时把自身从手卡回卡组（洗切），再破坏1张卡。
顺序要紧：先回卡组，再破坏；破坏的对象限"自己手卡·场上"。

【③无效魔法陷阱】用 EFFECT_DISABLE + EFFECT_DISABLE_EFFECT，
reset 到回合结束。与 c99930010 ③ 的做法一致，但对象限魔法·陷阱。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

-- 【手卡发动】手卡里的起动效果必须写成 EFFECT_TYPE_QUICK_O + EVENT_FREE_CHAIN，
-- 用 EFFECT_TYPE_IGNITION 不会出现在手卡的发动列表里（IGNITION 只在怪兽区生效）。

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- ① 除外代价 → 自身回卡组 + 破坏1张卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_DESTROY+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+1)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 召唤·特殊召唤成功时 → 手卡·墓地星辉怪兽特召
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2b)

	-- ③ 包含抽卡的星辉卡效果发动时 → 无效魔法·陷阱
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+3)
	e3:SetCondition(s.con3)
	e3:SetTarget(s.tg3)
	e3:SetOperation(s.op3)
	c:RegisterEffect(e3)

	-- 效果标记：③属于"需连锁「星辉」卡效果发动才能发动"的效果
	s.flag0_effect=e3
end

------------------------------------------------------------
-- ① 过滤
------------------------------------------------------------
-- 墓地的「星辉」卡
function s.gyfilter(c)
	return c.Savior_Wuwa_Star
end

-- 可被破坏的卡：自己手卡·场上的卡
function s.destfilter(c)
	return true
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
		usegy=Duel.SelectYesNo(tp,aux.Stringid(id,3))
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
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsLocation(LOCATION_HAND)
			and Duel.IsExistingMatchingCard(s.destfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_HAND) then return end

	-- 这张卡从手卡回到持有者卡组
	if Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end

	-- 选自己手卡·场上1张卡破坏
	if not Duel.IsExistingMatchingCard(s.destfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,s.destfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end

------------------------------------------------------------
-- ② 召唤·特殊召唤成功时
------------------------------------------------------------
function s.sp2filter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.sp2filter,tp,
				LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,
		LOCATION_HAND+LOCATION_GRAVE)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local loc=LOCATION_HAND+LOCATION_GRAVE
	if not Duel.IsExistingMatchingCard(s.sp2filter,tp,loc,0,1,nil,e,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.sp2filter,tp,loc,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

------------------------------------------------------------
-- ③ 包含抽卡的「星辉」卡效果发动时
------------------------------------------------------------
function s.con3(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if rc==nil then return false end
	-- 必须是「星辉」卡的效果
	if not rc.Savior_Wuwa_Star then return false end
	-- 且必须包含"抽卡"
	return re:IsHasCategory(CATEGORY_DRAW)
end

-- 可无效的对象：场上1张魔法·陷阱卡
-- 不用 IsType(TYPE_SPELL+TYPE_TRAP) 的位或写法，分开判断更明确
function s.negfilter(c)
	return c:IsType(TYPE_SPELL) or c:IsType(TYPE_TRAP)
end

function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 卡文为"选场上1张魔法·陷阱卡"，不取对象，此处只做发动预检
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.negfilter,tp,
			LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,0,LOCATION_ONFIELD)
end

function s.op3(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()
	if not Duel.IsExistingMatchingCard(s.negfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectMatchingCard(tp,s.negfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	local tc=g:GetFirst()
	if tc==nil then return end

	-- 直到回合结束效果无效化
	local e1=Effect.CreateEffect(hc)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1)
	local e2=Effect.CreateEffect(hc)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DISABLE_EFFECT)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e2)
end

-- 供其他「星辉」卡脚本复用
