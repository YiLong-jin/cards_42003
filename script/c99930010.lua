--[[
溯时星辉 爱弥斯   卡密 99930010
怪兽卡 / 「星辉」子字段

这个卡名的①②③的效果1回合分别能使用1次。
①：这张卡召唤·特殊召唤成功的场合才能发动。
   这张卡回到持有者手卡，从自己卡组把1只「星辉」怪兽特殊召唤。
②：这张卡在手卡存在，以自己场上1只「星辉」超量怪兽为对象才能发动。
   选自己场上·除外1张「潮声映画」卡和这张卡在那只超量怪兽下面重叠作为超量素材。
   自己场上或除外区域有「归星旅人 漂泊者」存在的场合，这个效果在对方回合也能发动。
③：包含把卡破坏的「星辉」卡的效果发动时才能发动。
   选场上1只怪兽直到回合结束效果无效化。

=== 字段 ===
本卡属于「星辉」子字段，用内置布尔标记：s.Savior_Wuwa_Star=true
「潮声映画」主系列 0x566a 走 cdb setcode。
「归星旅人 漂泊者」= 99930000。卡名判定用 IsOriginalCodeRule + IsCode 双保险，
  以便覆盖「溯时星辉 漂泊者」(99930001) 这类"规则上卡名当作"的卡
  （前提是其 cdb 的 alias 已填 99930000）。

=== 关于卡组的卡读标记 ===
直接读卡对象上的字段：c.Savior_Wuwa_Star。
卡对象的 metatable 在 register_card 时被设为本卡脚本表（按原卡密绑定），所以任何区域都能读到。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a
local BASE_CODE=99930000	-- 「归星旅人 漂泊者」

-- 是否为「归星旅人 漂泊者」（含规则上当作该卡名的卡）
local function isbase(c)
	return c:IsCode(BASE_CODE) or c:IsOriginalCodeRule(BASE_CODE)
end

-- 自己场上或除外是否有「归星旅人 漂泊者」
local function hasbase(tp)
	return Duel.IsExistingMatchingCard(isbase,tp,
		LOCATION_ONFIELD+LOCATION_REMOVED,0,1,nil)
end

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- ① 召唤·特殊召唤成功
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id*10+1)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)

	-- ② 手卡：把「潮声映画」卡与本卡叠成超量素材
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_HAND)
	e2:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e2:SetCountLimit(1,id*10+2)
	e2:SetCondition(s.xcon)
	e2:SetTarget(s.xtg)
	e2:SetOperation(s.xop)
	c:RegisterEffect(e2)

	-- ③ 「星辉」卡的破坏效果发动时
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id*10+3)
	e3:SetCondition(s.negcon)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)

	-- 效果标记：仅③属于"需连锁「星辉」卡效果发动才能发动"的效果
	s.flag0_effect=e3
end

------------------------------------------------------------
-- ① 召唤·特殊召唤成功
------------------------------------------------------------
-- 卡组里的「星辉」怪兽
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end

function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()
	-- 这张卡回到持有者手卡
	if not hc:IsRelateToEffect(e) or not hc:IsLocation(LOCATION_MZONE) then return end
	if Duel.SendtoHand(hc,nil,REASON_EFFECT)==0 then return end
	-- 从卡组把1只「星辉」怪兽特殊召唤
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

------------------------------------------------------------
-- ② 叠超量素材
------------------------------------------------------------
-- 对象：自己场上1只「星辉」超量怪兽
function s.xfilter(c)
	return c:IsType(TYPE_XYZ) and c.Savior_Wuwa_Star
end

-- 「潮声映画」卡
function s.wuwafilter(c)
	return c:IsSetCard(WUWA)
end

-- 自己回合，或场上有/除外有「归星旅人 漂泊者」时对方回合也能发动
function s.xcon(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetTurnPlayer()==tp then return true end
	return hasbase(tp)
end

function s.xtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local loc=LOCATION_ONFIELD+LOCATION_REMOVED
	if chkc then
		return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.xfilter(chkc)
	end
	if chk==0 then
		return Duel.IsExistingTarget(s.xfilter,tp,LOCATION_MZONE,0,1,nil)
			and Duel.IsExistingMatchingCard(s.wuwafilter,tp,loc,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.xfilter,tp,LOCATION_MZONE,0,1,1,nil)
end

function s.xop(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	if not hc:IsLocation(LOCATION_HAND) then return end

	local loc=LOCATION_ONFIELD+LOCATION_REMOVED
	if not Duel.IsExistingMatchingCard(s.wuwafilter,tp,loc,0,1,nil) then
		-- 没有「潮声映画」卡时效果不处理
		return
	end

	-- 选1张自己场上·除外的「潮声映画」卡（排除对象那只超量怪兽自身）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local g=Duel.SelectMatchingCard(tp,s.wuwafilter,tp,loc,0,1,1,tc)
	if g:GetCount()==0 then return end

	-- 与手卡的这张卡一起，叠到对象怪兽下面作为超量素材
	g:AddCard(hc)
	Duel.Overlay(tc,g)
end

------------------------------------------------------------
-- ③ 无效场上1只怪兽
------------------------------------------------------------
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	-- 必须是包含"把卡破坏"的效果
	if not re:IsHasCategory(CATEGORY_DESTROY) then return false end
	-- 必须是「星辉」卡的效果
	local rc=re:GetHandler()
	if rc==nil then return false end
	return rc.Savior_Wuwa_Star
end

-- 可无效的对象：场上表侧表示的怪兽
function s.negfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end

function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 卡文为"选场上1只怪兽"，不取对象，故此处只做发动预检
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.negfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,0,0)
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()
	if not Duel.IsExistingMatchingCard(s.negfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) then
		return
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectMatchingCard(tp,s.negfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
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
