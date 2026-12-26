--[[
星辉溢彩 琳奈   卡密 99930070
怪兽卡 / 「星辉」子字段

这个卡名的①②的效果1回合分别能使用1次。
①：把自己墓地1张「星辉」卡或自己场上1个超量素材除外才能发动。
   这张卡从手卡特殊召唤，从自己卡组·除外把1张「归星旅人 漂泊者」加入手卡。
②：以卡为对象的「星辉」卡的效果发动时才能发动。
   选自己场上1只「星辉」怪兽直到回合结束得到以下效果。
   ●这张卡不会成为对方卡的效果对象。

=== 效果标记 ===
②属于"需连锁「星辉」卡效果发动才能发动"的效果，已标记：
    s.flag0_effect=e2
①不属于此类，不打标记。

=== 区域约定 ===
卡文未特别说明 → 该效果必须本卡在场上才能发动。
①的"从手卡特殊召唤"说明它在手卡发动，故范围 LOCATION_HAND。
②无特别说明，范围为 LOCATION_MZONE。

=== 实现要点 ===

【②"以卡为对象"判定】用 Duel.GetChainInfo(CHAININFO_TARGET_CARDS)
取当前连锁的对象卡，非空即表示该效果取对象。

【②赋予抗性】给对象怪兽注册
   EFFECT_CANNOT_BE_EFFECT_TARGET + 只对对方效果生效
直到回合结束。用 RESET_PHASE+PHASE_END。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a
local BASE_CODE=99930000	-- 归星旅人 漂泊者

-- 【手卡发动】手卡里的起动效果必须写成 EFFECT_TYPE_QUICK_O + EVENT_FREE_CHAIN，
-- 用 EFFECT_TYPE_IGNITION 不会出现在手卡的发动列表里（IGNITION 只在怪兽区生效）。

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- ① 除外代价 → 自身特召 + 检索「归星旅人 漂泊者」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+1)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 以卡为对象的星辉卡效果发动时 → 赋予抗性
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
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

-- 卡组·除外的「归星旅人 漂泊者」
function s.basefilter(c)
	return c:IsCode(BASE_CODE) or c:IsOriginalCodeRule(BASE_CODE)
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
			and Duel.IsExistingMatchingCard(s.basefilter,tp,
				LOCATION_DECK+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_HAND) then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return end

	-- 这张卡从手卡特殊召唤
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end

	-- 从卡组·除外把1张「归星旅人 漂泊者」加入手卡
	local loc=LOCATION_DECK+LOCATION_REMOVED
	if not Duel.IsExistingMatchingCard(s.basefilter,tp,loc,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.basefilter,tp,loc,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

------------------------------------------------------------
-- ② 以卡为对象的「星辉」卡效果发动时
------------------------------------------------------------
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if rc==nil then return false end
	-- 必须是「星辉」卡的效果
	if not rc.Savior_Wuwa_Star then return false end
	-- 必须是以卡为对象的效果
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return tg~=nil and tg:GetCount()>0
end

-- 可被赋予抗性的对象：自己场上1只「星辉」怪兽
function s.armfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.armfilter,tp,LOCATION_MZONE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,0)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()
	if not Duel.IsExistingMatchingCard(s.armfilter,tp,LOCATION_MZONE,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectMatchingCard(tp,s.armfilter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g:GetFirst()
	if tc==nil then return end

	-- 直到回合结束，不会成为对方卡的效果对象
	local e1=Effect.CreateEffect(hc)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e1:SetValue(aux.tgoval)
	tc:RegisterEffect(e1)
end

-- 供其他「星辉」卡脚本复用
