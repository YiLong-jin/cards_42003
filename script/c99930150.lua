--[[
星辉奇点 深空联合   卡密 99930150
场地魔法卡 / 「星辉」子字段

这个卡名的卡1回合只能发动1张。这个卡名的②的效果1回合只能使用1次。
①：1回合1次，把自己手卡1张「星辉」卡除外才能发动。
   从卡组把1张「星辉」卡加入手卡。
②：自己有卡被除外的场合才能发动。
   选自己除外1张「星辉」卡回到持有者手卡。

=== 效果标记 ===
①②都不属于"需连锁「星辉」卡效果发动才能发动"，因此本卡不打 flag0 标记。
（①是自己主要阶段的起动效果；②是"自己有卡被除外"的诱发效果。）

=== 实现要点 ===

【①的"1回合1次"与"卡1回合只能发动1张"】
  卡本身：SetCountLimit(1,id) —— 这个卡名的卡1回合只能发动1张
  ①效果：SetCountLimit(1,id*10+1) —— ①自身1回合1次

【②的触发】EVENT_REMOVE，条件为"被除外的卡属于自己"。
  用 eg 组检查控制者/持有者是否为 tp。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- 作为场地魔法的发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,id)			-- 这个卡名的卡1回合只能发动1张
	c:RegisterEffect(e0)

	-- ① 除外手卡1张星辉卡 → 卡组检索1张星辉卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_FZONE)
	e1:SetCountLimit(1,id*10+1)		-- ①1回合1次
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
	e2:SetRange(LOCATION_FZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id*10+2)		-- ②1回合1次
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

------------------------------------------------------------
-- ① 过滤与代价
------------------------------------------------------------
-- 手卡的「星辉」卡
function s.handfilter(c)
	return c.Savior_Wuwa_Star
end

-- 卡组·除外的「星辉」卡（检索目标：卡组）
function s.deckfilter(c)
	return c.Savior_Wuwa_Star
end

function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_HAND,0,1,nil)
			and Duel.IsExistingMatchingCard(s.deckfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.handfilter,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.Remove(g,POS_FACEUP,REASON_COST)
	end
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.deckfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.deckfilter,tp,LOCATION_DECK,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.deckfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

------------------------------------------------------------
-- ② 自己有卡被除外
------------------------------------------------------------
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	-- 被除外的卡中，是否存在属于自己（控制者为自己）的卡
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
