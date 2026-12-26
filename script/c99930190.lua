--[[
星炬不熄   卡密 99930190
魔法卡 / 规则上也当作「星辉」卡

这张卡规则上也当作「星辉」卡来使用。
这个卡名的卡1回合只能发动1张。这个卡名的②的效果1回合只能使用1次。
①：选自己除外1张「星辉」卡回到卡组。
   从卡组把1只「星辉」怪兽加入手卡。
②：这张卡在墓地存在，自己有卡被除外的场合才能发动。
   这张卡回到持有者卡组。

=== 关于"规则上也当作「星辉」卡" ===
本项目里「星辉」子字段统一用脚本布尔标记实现：
    s.Savior_Wuwa_Star=true
写在文件顶层（不在 initial_effect 内），因此：
  · 不依赖 initial_effect 是否执行过
  · 不是 Effect，不会被无效化
  · 在卡组·墓地·除外等任何区域都能被 card.Savior_Wuwa_Star 读到
这正好对应卡文"规则上"的语义。

=== 效果标记 ===
①②都不属于"需连锁「星辉」卡效果发动才能发动"，因此本卡不打 flag0 标记。
（①是这张卡发动时的效果；②是"自己有卡被除外"的墓地诱发效果。）

=== 实现要点 ===

【①的两段处理】卡文是「A。B。」（句号分隔），不是「A，那之后B」。
  第一段（选除外1张星辉卡回卡组）是前提，第二段（检索星辉怪兽）独立处理。
  因此 chk 只要求第一段可行；检索在第二段按可行与否处理。

【①的发动限制】整张卡1回合只能发动1张，用 SetCountLimit(1,id)。

【②】墓地诱发。若这张卡本身是被除外的卡之一，则它已离开墓地，
  SetRange(LOCATION_GRAVE) 会让它无法发动，符合规则。
--]]

local s,id=GetID()

-- 规则上也当作「星辉」卡（顶层赋值，非 Effect）
s.Savior_Wuwa_Star=true

local WUWA=0x566a

------------------------------------------------------------
-- 过滤
------------------------------------------------------------
-- 除外的「星辉」卡（回卡组用，任意种类）
function s.remfilter(c)
	return c.Savior_Wuwa_Star
end

-- 卡组的「星辉」怪兽（检索用）
-- 显式判断区域，避免其他区域的同名筛选误判
function s.deckfilter(c)
	if not c:IsLocation(LOCATION_DECK) then return false end
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
end

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- ① 这张卡发动时：除外1张星辉卡回卡组 → 检索星辉怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)			-- 这个卡名的卡1回合只能发动1张
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 墓地：自己有卡被除外 → 这张卡回卡组
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id*10+2)		-- ②1回合1次
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

------------------------------------------------------------
-- ① 发动条件与处理
------------------------------------------------------------
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.remfilter,tp,LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local g1=nil
	-- 第一段：选除外1张「星辉」卡回到卡组
	if Duel.IsExistingMatchingCard(s.remfilter,tp,LOCATION_REMOVED,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		g1=Duel.SelectMatchingCard(tp,s.remfilter,tp,LOCATION_REMOVED,0,1,1,nil)
		if g1:GetCount()>0 then
			Duel.SendtoDeck(g1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end

	-- 第二段：从卡组把1只「星辉」怪兽加入手卡
	if not Duel.IsExistingMatchingCard(s.deckfilter,tp,LOCATION_DECK,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	-- 排除第一段刚回卡组的那张，避免同一张卡被重复处理
	local ex=nil
	if g1~=nil and g1:GetCount()>0 and g1:GetFirst():IsLocation(LOCATION_DECK) then
		ex=g1:GetFirst()
	end
	local g2=Duel.SelectMatchingCard(tp,s.deckfilter,tp,LOCATION_DECK,0,1,1,ex)
	if g2:GetCount()>0 then
		Duel.SendtoHand(g2,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g2)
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

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsLocation(LOCATION_GRAVE)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,tp,LOCATION_GRAVE)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if not c:IsLocation(LOCATION_GRAVE) then return end
	-- 这张卡回到持有者卡组
	Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end

-- 供其他「星辉」卡脚本复用
