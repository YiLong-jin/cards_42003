--[[
星辉环曜 陆赫斯   卡密 99930130
超量怪兽 / 4阶 / 「星辉」子字段

4星「潮声映画」怪兽×2
这个卡名的①②的效果1回合分别能使用1次。
①：这张卡超量召唤的场合才能发动。
   选自己卡组·除外1张4星「潮声映画」怪兽加入手卡。
②：包含让卡除外的「星辉」的卡的效果发动时才能发动。
   选自己除外·墓地最多5张「星辉」卡回到持有者卡组。

=== 效果标记 ===
②属于"需连锁「星辉」卡效果发动才能发动"的效果，已标记：
    s.flag0_effect=e2
①是超量召唤成功时的诱发效果，不属于此类。

=== 区域约定 ===
①是超量召唤的场合触发，范围 LOCATION_MZONE。
②无特别说明，范围 LOCATION_MZONE。

=== 实现要点 ===

【召唤素材】4星「潮声映画」怪兽×2，
  用「潮声映画」主系列字段 0x566a 判断，不是「星辉」子字段。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 超量召唤手续：4星「潮声映画」怪兽×2
	aux.AddXyzProcedure(c,s.matfilter,4,2)

	-- ① 超量召唤的场合 → 检索4星「潮声映画」怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id*10+1)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 包含"让卡除外"的星辉卡效果发动时 → 除外·墓地星辉卡回卡组
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id*10+2)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)

	-- 效果标记：②属于"需连锁「星辉」卡效果发动才能发动"的效果
	s.flag0_effect=e2
end

------------------------------------------------------------
-- 召唤素材：4星「潮声映画」怪兽
------------------------------------------------------------
function s.matfilter(c)
	return c:IsSetCard(WUWA) and c:IsType(TYPE_MONSTER) and c:IsLevel(4)
end

------------------------------------------------------------
-- ① 检索4星「潮声映画」怪兽
------------------------------------------------------------
function s.thfilter(c)
	return c:IsSetCard(WUWA) and c:IsType(TYPE_MONSTER) and c:IsLevel(4)
end

function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,
			LOCATION_DECK+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,
		LOCATION_DECK+LOCATION_REMOVED)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local loc=LOCATION_DECK+LOCATION_REMOVED
	if not Duel.IsExistingMatchingCard(s.thfilter,tp,loc,0,1,nil) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,loc,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

------------------------------------------------------------
-- ② 包含"让卡除外"的「星辉」卡效果发动时
------------------------------------------------------------
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if rc==nil then return false end
	-- 必须是「星辉」卡的效果
	if not rc.Savior_Wuwa_Star then return false end
	-- 且必须包含"让卡除外"
	return re:IsHasCategory(CATEGORY_REMOVE)
end

-- 除外·墓地的「星辉」卡
function s.remgyfilter(c)
	return c.Savior_Wuwa_Star
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.remgyfilter,tp,
			LOCATION_REMOVED+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,
		LOCATION_REMOVED+LOCATION_GRAVE)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local loc=LOCATION_REMOVED+LOCATION_GRAVE
	local g=Duel.GetMatchingGroup(s.remgyfilter,tp,loc,0,nil)
	if g:GetCount()==0 then return end
	local maxn=math.min(5,g:GetCount())
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,1,maxn,nil)
	if sg:GetCount()>0 then
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end

-- 供其他「星辉」卡脚本复用
