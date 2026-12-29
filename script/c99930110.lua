--[[
预求星辉 绯雪   卡密 99930110
超量怪兽 / 5阶 / 「星辉」子字段

5星怪兽×3
这个卡名的效果1回合只能使用1次。
①：双方回合准备阶段才能发动。
   选自己手卡最多4张同名卡在自己除外区域的卡除外。
   根据被这个效果除外的卡的数量，以下效果适用。
   ●1张：选自己卡组·除外各1张「星辉」卡加入手卡。
   ●2张：选对方场上·墓地最多2张卡除外。
   ●3张：选自己除外的最多3只「星辉」怪兽特殊召唤。
   ●4张：这个回合对方发动的怪兽效果只有4次无效。
]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

-- 4张分支：本回合还可以无效的对方怪兽效果次数
local NEG_MAX=4

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 标准超量召唤：5星怪兽×3
	aux.AddXyzProcedure(c,nil,5,3)

	-- ① 双方回合的准备阶段，自己的这张卡表侧在场上时才能发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
end

------------------------------------------------------------
-- ① 过滤
------------------------------------------------------------
-- 手卡中可以作为效果除外的卡：能除外，且自己除外区有表侧表示的同名卡
function s.tdfilter(c,tp)
	if not c:IsAbleToRemove() then return false end
	local oc=c:GetOriginalCode()
	return Duel.IsExistingMatchingCard(function(tc)
		return tc:IsFaceup() and (tc:GetOriginalCode()==oc or tc:IsOriginalCodeRule(oc))
	end,tp,LOCATION_REMOVED,0,1,nil)
end

-- 卡组里可以加入手卡的「星辉」卡
function s.deckstarfilter(c)
	return c.Savior_Wuwa_Star and c:IsAbleToHand()
end

-- 自己除外区表侧表示、可以加入手卡的「星辉」卡
function s.remstarfilter(c)
	return c:IsFaceup() and c.Savior_Wuwa_Star and c:IsAbleToHand()
end

-- 对方场上·墓地可以除外的卡
function s.oppfilter(c)
	return c:IsAbleToRemove()
end

-- 自己除外区可以特殊召唤的表侧「星辉」怪兽
function s.remmonsterfilter(c,e,tp)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

------------------------------------------------------------
-- ① 发动条件
------------------------------------------------------------
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 至少要能手卡除外1张与除外区同名的卡
		return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_HAND,0,1,nil,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND)
end

------------------------------------------------------------
-- ① 处理
------------------------------------------------------------
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end

	-- 选手卡最多4张“同名卡在自己除外区域”的卡除外
	if not Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_HAND,0,1,nil,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_HAND,0,1,4,nil,tp)
	if g:GetCount()==0 then return end
	local n=Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	if n<=0 then return end

	-- 根据实际被这个效果除外的数量，适用且只适用对应的一个分支
	if n==1 then
		s.branch1(e,tp,eg,ep,ev,re,r,rp)
	elseif n==2 then
		s.branch2(e,tp,eg,ep,ev,re,r,rp)
	elseif n==3 then
		s.branch3(e,tp,eg,ep,ev,re,r,rp)
	elseif n>=4 then
		s.branch4(e,tp,eg,ep,ev,re,r,rp)
	end
end

------------------------------------------------------------
-- ●1张：从自己卡组·除外各选1张「星辉」卡加入手卡
------------------------------------------------------------
function s.branch1(e,tp,eg,ep,ev,re,r,rp)
	-- 卡组1张
	if Duel.IsExistingMatchingCard(s.deckstarfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local d=Duel.SelectMatchingCard(tp,s.deckstarfilter,tp,LOCATION_DECK,0,1,1,nil)
		if d:GetCount()>0 then
			Duel.SendtoHand(d,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,d)
		end
	end
	-- 除外区1张
	if Duel.IsExistingMatchingCard(s.remstarfilter,tp,LOCATION_REMOVED,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local r=Duel.SelectMatchingCard(tp,s.remstarfilter,tp,LOCATION_REMOVED,0,1,1,nil)
		if r:GetCount()>0 then
			Duel.SendtoHand(r,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,r)
		end
	end
end

------------------------------------------------------------
-- ●2张：选对方场上·墓地最多2张卡除外
------------------------------------------------------------
function s.branch2(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.oppfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local sg=g:Select(tp,1,2,nil)
	if sg and sg:GetCount()>0 then
		Duel.HintSelection(sg)
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end

------------------------------------------------------------
-- ●3张：选自己除外的最多3只「星辉」怪兽特殊召唤
------------------------------------------------------------
function s.branch3(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	local g=Duel.GetMatchingGroup(s.remmonsterfilter,tp,LOCATION_REMOVED,0,nil,e,tp)
	if g:GetCount()==0 then return end
	local maxn=math.min(3,g:GetCount(),ft)
	if maxn<1 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,maxn,nil)
	if sg and sg:GetCount()>0 then
		Duel.HintSelection(sg)
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end

------------------------------------------------------------
-- ●4张：这个回合对方发动的怪兽效果只有4次无效
------------------------------------------------------------
function s.branch4(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()

	-- 本回合有效、由玩家持有的全局连续效果。
	-- 在对手的怪兽效果所在连锁即将处理时（EVENT_CHAIN_SOLVING）把它无效。
	-- 用 Label 记录本回合还能无效的次数，成功无效一次减1，减到0或回合结束失效。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVING)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetLabel(NEG_MAX)
	e1:SetCondition(s.negcon)
	e1:SetOperation(s.negop)
	Duel.RegisterEffect(e1,tp)
end

function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()<=0 then return false end
	if re==nil then return false end
	-- 只针对对方玩家发动的怪兽效果
	if Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_PLAYER)~=1-tp then return false end
	if not re:IsActiveType(TYPE_MONSTER) then return false end
	-- 已经不能无效的连锁不消耗次数
	return Duel.IsChainDisablable(ev)
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()<=0 then return end
	Duel.Hint(HINT_CARD,0,id)
	if Duel.NegateEffect(ev) then
		e:SetLabel(e:GetLabel()-1)
	end
end
