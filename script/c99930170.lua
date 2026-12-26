--[[
星辉灾害 虚质磁暴   卡密 99930170
陷阱卡 / 「星辉」子字段

这个卡名的卡1回合只能发动1张。这个卡名的②的效果1回合只能使用1次。
①：自己场上·除外有「星辉」卡存在的场合才能发动。
   双方场上的卡直到回合结束前除外。
②：把墓地的这张卡除外才能发动。
   选自己除外1只「星辉」怪兽回到持有者手卡。

=== 效果标记 ===
①②都不属于"需连锁「星辉」卡效果发动才能发动"，因此本卡不打 flag0 标记。
（①是满足条件即可发动的通常陷阱效果；②是墓地发动的起动效果。）

=== 实现要点 ===

【①"直到回合结束前除外"】按"临时除外、回合结束返回"处理：
  用 Duel.Remove(...,REASON_TEMPORARY) 把场上卡临时除外，
  再注册一个回合结束的返回效果（Duel.ReturnToField）。
  注意：临时除外的卡在返回时恢复原区域与原表示形式。

【①不包含本卡自己】发动中的陷阱卡仍在场上，
  所以选择除外对象时必须把本卡排除 (exclude)。

【①的发动条件】"自己场上·除外有「星辉」卡" —— 两者满足其一即可。

【②】把墓地的这张卡除外作为 cost，然后从除外区选1只
  「星辉」怪兽回手卡。因为②是墓地发动，SetRange 用 LOCATION_GRAVE。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- 作为陷阱卡的发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id)			-- 这个卡名的卡1回合只能发动1张
	c:RegisterEffect(e0)

	-- ① 双方场上卡临时除外，回合结束返回
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 除外墓地的这张卡 → 除外区1只星辉怪兽回手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id*10+2)		-- ②1回合1次
	e2:SetCost(s.cost2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

------------------------------------------------------------
-- ① 发动条件
------------------------------------------------------------
-- 自己场上或除外的「星辉」卡
function s.starfieldfilter(c)
	return c.Savior_Wuwa_Star
end

function s.con1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 「自己场上·除外有星辉卡」：场上部分排除本卡自身
	-- （本卡发动中就在场上，若不排除，条件会因自己恒成立）
	local tg=Duel.GetMatchingGroup(s.starfieldfilter,tp,
		LOCATION_ONFIELD+LOCATION_REMOVED,0,c)
	return tg:GetCount()>0
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		-- 排除本卡自身后，场上还有卡才处理
		return Duel.IsExistingMatchingCard(aux.TRUE,tp,
			LOCATION_ONFIELD,LOCATION_ONFIELD,1,c)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,0,LOCATION_ONFIELD)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 双方场上的卡，排除本卡自己
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
	if g:GetCount()==0 then return end

	-- 临时除外，回合结束返回
	Duel.Remove(g,POS_FACEUP,REASON_TEMPORARY)

	-- 注册回合结束的返回处理
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetOperation(s.retop)
	e1:SetLabelObject(g)
	Duel.RegisterEffect(e1,tp)
end

function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	if g==nil then return end
	for tc in aux.Next(g) do
		if tc:IsLocation(LOCATION_REMOVED) and tc:IsFaceup() then
			Duel.ReturnToField(tc)
		end
	end
end

------------------------------------------------------------
-- ② 除外墓地本卡 → 回收星辉怪兽
------------------------------------------------------------
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsLocation(LOCATION_GRAVE) and c:IsAbleToRemoveAsCost()
	end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

-- 除外区可回收的「星辉」怪兽
function s.remfilter(c)
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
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
