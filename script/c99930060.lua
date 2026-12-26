--[[
星辉昭日 西格莉卡   卡密 99930060
怪兽卡 / 「星辉」子字段

这个卡名的①②的效果1回合分别能使用1次。
①：把自己墓地1张「星辉」卡或自己场上1个超量素材除外才能发动。
   这张卡从手卡特殊召唤，从自己卡组·除外把1张「星辉」魔法卡
   在自己场上盖放。
②：包含把卡从卡组加入手卡的「星辉」卡的效果发动时才能发动。
   选自己手卡·除外1只「星辉」怪兽特殊召唤。

=== 效果标记 ===
②属于"需连锁「星辉」卡效果发动才能发动"的效果，已标记：
    s.flag0_effect=e2
①不属于此类，不打标记。

=== 实现要点 ===

【①的"或"】两个代价是二选一：
   · 自己墓地1张「星辉」卡
   · 自己场上1个超量素材
  任意一个成立即可。因为是 cost，需要在 cost 阶段完成移除，
  且要保证至少有一种可选。

【①的盖放】"从自己卡组·除外把1张「星辉」魔法卡在自己场上盖放"，
  用 Duel.SSet 直接把卡从卡组/除外盖到场上（不经过手卡）。

【②】与同系列其他卡一致：判定 = 星辉卡 + IsHasCategory(CATEGORY_TOHAND)，
  然后从手卡·除外特召1只「星辉」怪兽。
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
	-- ① 除外代价 → 自身特召 + 盖放星辉魔法
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+1)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 「星辉」卡的检索效果发动时，手卡/除外特召星辉怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	-- 卡文未特别说明，本卡必须在场上才能发动
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+2)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)

	-- 效果标记：②属于"需连锁「星辉」卡效果发动才能发动"的效果
	s.flag0_effect=e2
end

------------------------------------------------------------
-- ① 过滤
------------------------------------------------------------
-- 墓地的「星辉」卡
function s.gyfilter(c)
	return c.Savior_Wuwa_Star
end

-- 卡组·除外的「星辉」魔法卡
function s.spellfilter(c)
	return c:IsSetCard(WUWA) and c:IsType(TYPE_SPELL) and c.Savior_Wuwa_Star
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
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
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
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
			and Duel.IsExistingMatchingCard(s.spellfilter,tp,
				LOCATION_DECK+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_HAND) then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return end

	-- 这张卡从手卡特殊召唤
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end

	-- 从卡组·除外把1张「星辉」魔法卡在自己场上盖放
	local loc=LOCATION_DECK+LOCATION_REMOVED
	if not Duel.IsExistingMatchingCard(s.spellfilter,tp,loc,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.spellfilter,tp,loc,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SSet(tp,g,tp)
	end
end

------------------------------------------------------------
-- ② 「星辉」卡的检索效果发动时
------------------------------------------------------------
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if rc==nil then return false end
	-- 必须是「星辉」卡的效果
	if not rc.Savior_Wuwa_Star then return false end
	-- 且必须包含"把卡从卡组加入手卡"
	return re:IsHasCategory(CATEGORY_TOHAND)
end

function s.sp2filter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.sp2filter,tp,
				LOCATION_HAND+LOCATION_REMOVED,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,
		LOCATION_HAND+LOCATION_REMOVED)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local loc=LOCATION_HAND+LOCATION_REMOVED
	if not Duel.IsExistingMatchingCard(s.sp2filter,tp,loc,0,1,nil,e,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.sp2filter,tp,loc,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

-- 供其他「星辉」卡脚本复用
