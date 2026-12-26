--[[
星辉众愿 洛瑟拉   卡密 99930120
连接怪兽 / 「潮声映画」系列 / 「星辉」子字段

「潮声映画」怪兽2只以上
这个卡名的①②的效果1回合分别能使用1次。
①：这张卡特殊召唤的场合，以自己除外的3张「星辉」卡为对象才能发动。
   从额外卡组把1只「星辉」超量怪兽当作超量召唤特殊召唤，
   那之后，作为对象的卡在特殊召唤的怪兽下面重叠作为超量素材。
②：包含让卡从场上回到手卡的「星辉」的卡的效果发动时才能发动。
   从卡组把1张同名卡在自己除外区域的卡加入手卡。

=== 效果标记 ===
②属于"需连锁「星辉」卡效果发动才能发动"的效果，已标记：
    s.flag0_effect=e2
①是特殊召唤成功时的诱发效果，不属于此类。

=== 区域约定 ===
①是特殊召唤成功时触发，范围 LOCATION_MZONE。
②无特别说明，范围 LOCATION_MZONE。

=== 实现要点 ===

【连接素材】「潮声映画」怪兽2只以上，用 Link.AddProcedure。
  注意：「潮声映画」是主系列字段 0x566a，不是「星辉」子字段。

【①当作超量召唤】从额外卡组选1只「星辉」超量怪兽，
  用 Duel.SpecialSummon 并以 SUMMON_TYPE_XYZ 标记为超量召唤，
  再由玩家选素材（这里素材由效果指定为对象卡）。
  实现：先 SpecialSummonStep 到场上，再 Duel.Overlay 把对象卡叠上去。
  用 SpecialSummonStep + SpecialSummonComplete 保证"先出场再叠素材"。

【②同名卡检索】卡组里找与"自己除外区某张卡同名"的卡加入手卡。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 连接召唤：「潮声映画」怪兽2只以上
	aux.AddLinkProcedure(c,s.linkfilter,2,99)

	-- ① 特殊召唤成功 → 星辉超量怪兽当作超量召唤 + 除外卡叠为素材
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id+1)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 包含"回到手卡"的星辉卡效果发动时 → 检索同名卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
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
-- 连接素材：「潮声映画」怪兽
------------------------------------------------------------
function s.linkfilter(c)
	return c:IsSetCard(WUWA) and c:IsType(TYPE_MONSTER)
end

------------------------------------------------------------
-- ① 过滤
------------------------------------------------------------
-- 除外的「星辉」卡（作为对象）
function s.remfilter(c)
	return c:IsFaceup() and c.Savior_Wuwa_Star
end

-- 额外卡组可特殊召唤的「星辉」超量怪兽
function s.xyzfilter(c,e,tp)
	return c:IsType(TYPE_XYZ) and c.Savior_Wuwa_Star
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end

------------------------------------------------------------
-- ① 条件与处理
------------------------------------------------------------
function s.con1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup() and c:IsControler(tp)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.remfilter(chkc)
	end
	if chk==0 then
		return Duel.IsExistingTarget(s.remfilter,tp,LOCATION_REMOVED,0,3,nil)
			and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.remfilter,tp,LOCATION_REMOVED,0,3,3,nil)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 以「那之后」连接的两段处理并非同时处理：
	-- 先尽可能特殊召唤超量怪兽，再把仍留在除外区并表侧表示的对象卡叠为素材。
	if not Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local sc=g:GetFirst()
	if sc==nil then return end

	-- 不经过正常素材召唤手续，以SUMMON_TYPE_XYZ特殊召唤并补全超量召唤手续，
	-- 这样会被视为「当作超量召唤特殊召唤」。
	sc:SetMaterial(nil)
	if Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)==0 then return end
	sc:CompleteProcedure()

	-- 收集对象中仍表侧除外、仍与效果相关的「星辉」卡，在召唤成功的怪兽下面重叠
	local og=Group.CreateGroup()
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if tg~=nil then
		for tc in aux.Next(tg) do
			if tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_REMOVED) and tc:IsFaceup() then
				og:AddCard(tc)
			end
		end
	end
	if og:GetCount()>0 then
		Duel.HintSelection(og)
		Duel.Overlay(sc,og)
	end
end

------------------------------------------------------------
-- ② 包含"回到手卡"效果的星辉卡发动时
------------------------------------------------------------
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if rc==nil then return false end
	-- 必须是「星辉」卡的效果
	if not rc.Savior_Wuwa_Star then return false end
	-- 且必须包含"让卡从场上回到手卡"
	return re:IsHasCategory(CATEGORY_TOHAND)
end

-- 卡组里"与自己除外区某张卡同名"的卡
function s.basefilter(c,tp)
	local oc=c:GetOriginalCode()
	return Duel.IsExistingMatchingCard(function(tc)
		return tc:GetOriginalCode()==oc or tc:IsOriginalCodeRule(oc)
	end,tp,LOCATION_REMOVED,0,1,nil)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.basefilter,tp,LOCATION_DECK,0,1,nil,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.basefilter,tp,LOCATION_DECK,0,1,nil,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.basefilter,tp,LOCATION_DECK,0,1,1,nil,tp)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- 供其他「星辉」卡脚本复用
