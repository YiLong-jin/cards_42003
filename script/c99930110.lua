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
   ●3张：选自己除外的3只「星辉」怪兽特殊召唤。
   ●4张：这个回合对方发动的怪兽效果只有4次无效。

=== 效果标记 ===
①是"准备阶段才能发动"的诱发效果，不属于"需连锁「星辉」卡效果发动
才能发动"，因此本卡不打 flag0 标记。

=== 实现要点 ===

【①的条件】"同名卡在自己除外区域的卡"：
  手卡的卡必须与自己除外区某张卡同名，才可以被除外。
  用 tdfilter 检查：手卡卡 c 的名字，在自己除外区存在同名卡。

【①的分支数量】被除外的张数决定适用哪一条。
  按卡文是"根据数量"，所以只适用对应条数的那一条（不是累计）。
  实际由玩家选择除外的张数（0~4），数量决定效果。

【●4张：怪兽效果4次无效】
  用 EFFECT_CANNOT_ACTIVATE + 计数器实现：
  注册一个持续本回合的 flag，在对方发动怪兽效果时判定，
  前 4 次强制无效。用 Duel.NegateEffect 处理。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

-- 无效次数的 flag 代码与计数
local NEG_FLAG=id*100+1
local NEG_MAX=4

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 标准超量召唤：5星怪兽×3
	aux.AddXyzProcedure(c,nil,5,3)

	-- ① 双方回合准备阶段发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_TRIGGER_O)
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
-- 手卡中"与自己除外区某张卡同名"的卡
-- 注：区域已由检索参数限定为 LOCATION_HAND，故此处不再判位置
function s.tdfilter(c,tp)
	local oc=c:GetOriginalCode()
	return Duel.IsExistingMatchingCard(function(tc)
		-- 原卡密相同即视为同名（覆盖规则上卡名被当作的情况）
		return tc:GetOriginalCode()==oc or tc:IsOriginalCodeRule(oc)
	end,tp,LOCATION_REMOVED,0,1,nil)
end

-- 卡组·除外的「星辉」卡
function s.starfilter(c)
	return c.Savior_Wuwa_Star
end

-- 对方场上·墓地的卡
function s.oppfilter(c)
	return true
end

-- 自己除外的「星辉」怪兽
function s.remmonsterfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

------------------------------------------------------------
-- ① 发动条件
------------------------------------------------------------
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 至少要能除外1张同名卡
		return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_HAND,0,1,nil,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND)
end

------------------------------------------------------------
-- ① 处理
------------------------------------------------------------
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end

	-- 选手卡最多4张"与除外区同名"的卡除外
	if not Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_HAND,0,1,nil,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_HAND,0,1,4,nil,tp)
	if g:GetCount()==0 then return end
	local n=Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	if n<=0 then return end

	-- 按除外的张数适用其一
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
-- ●1张：卡组·除外各1张「星辉」卡加入手卡
------------------------------------------------------------
function s.branch1(e,tp,eg,ep,ev,re,r,rp)
	-- 卡组1张
	if Duel.IsExistingMatchingCard(s.starfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local d=Duel.SelectMatchingCard(tp,s.starfilter,tp,LOCATION_DECK,0,1,1,nil)
		if d:GetCount()>0 then
			Duel.SendtoHand(d,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,d)
		end
	end
	-- 除外1张
	if Duel.IsExistingMatchingCard(s.starfilter,tp,LOCATION_REMOVED,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local r=Duel.SelectMatchingCard(tp,s.starfilter,tp,LOCATION_REMOVED,0,1,1,nil)
		if r:GetCount()>0 then
			Duel.SendtoHand(r,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,r)
		end
	end
end

------------------------------------------------------------
-- ●2张：对方场上·墓地最多2张卡除外
------------------------------------------------------------
function s.branch2(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.oppfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local sg=g:Select(tp,1,2,nil)
	if sg:GetCount()>0 then
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end

------------------------------------------------------------
-- ●3张：自己除外的3只「星辉」怪兽特殊召唤
------------------------------------------------------------
function s.branch3(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(s.remmonsterfilter,tp,LOCATION_REMOVED,0,nil,e,tp)
	if g:GetCount()<1 then return end
	local maxn=math.min(3,g:GetCount(),Duel.GetLocationCount(tp,LOCATION_MZONE))
	if maxn<1 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,maxn,maxn,nil)
	if sg:GetCount()>0 then
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end

------------------------------------------------------------
-- ●4张：本回合对方怪兽效果前4次无效
------------------------------------------------------------
function s.branch4(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()

	-- 用 setlabel 记录剩余可无效次数（4次）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetLabel(NEG_MAX)			-- 剩余次数
	e1:SetCondition(s.negcon)
	e1:SetOperation(s.negop)
	Duel.RegisterEffect(e1,tp)
end

function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	-- 只针对对方发动的怪兽效果
	if rp==tp then return false end
	if not re:IsActiveType(TYPE_MONSTER) then return false end
	-- 还有剩余次数才处理
	return e:GetLabel()>0
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()<=0 then return end
	e:SetLabel(e:GetLabel()-1)
	Duel.Hint(HINT_CARD,0,id)
	Duel.NegateEffect(ev)
end

-- 供其他「星辉」卡脚本复用
