--[[
星辉巨神 巴德尔   卡密 99930030
超量怪兽 / 9阶 / 「星辉」子字段

9星怪兽×3
这张卡超量召唤的场合，可以让自己的手卡·场上的
「溯时星辉 爱弥斯」(99930010)、「归星旅人 漂泊者」(99930000)、
「星辉构造 拟制炉芯」(99930050) 作为9星怪兽来成为素材。
这个卡名的②③的效果1回合分别能使用1次。
①：这张卡没有超量素材的场合，不能把效果发动，不能发起攻击宣言。
②：自己·对方回合，以自己除外的1只「星辉」怪兽为对象才能发动。
   那只怪兽记述的对应「星辉」效果发动才能发动的效果适用。
③：包含把卡从场上除外的「星辉」卡的效果发动时才能发动。
   选自己卡组·除外的1只「潮声映画」怪兽特殊召唤。

=== 实现说明 ===

【效果标记约定】
每张卡最多只给一个效果打标记，统一命名 flag0：
    s.flag0_effect=eX
条件：该效果必须是"需连锁「星辉」卡效果发动才能发动"的效果。
其他效果一律不打标记。取用时只取 flag0：
	    local te=卡对象.flag0_effect

本卡③属于这类效果，已标记为 flag0_effect。

【召唤手续】手卡怪兽不能走标准 Xyz.AddProcedure（它的素材池固定为场上），
所以这里手写 EFFECT_SPSUMMON_PROC：
  素材 = 场上任意9星怪兽 ∪ 手卡/场上三张指定卡
  「作为9星」通过绕过等级检查实现，不强改卡片等级值。

【②】以除外的「星辉」怪兽为对象，取它身上的标记效果（即"需连锁星辉
效果发动才能发动"的效果）并以本卡为发动源适用。因标记只打在这类效果上，
取用范围与卡文一致。

【③】判定 = 「星辉」卡的效果 + re:IsHasCategory(CATEGORY_REMOVE)。

=== 字段 ===
本卡 s.Savior_Wuwa_Star=true
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a
local BASE_CODE=99930000	-- 归星旅人 漂泊者
local AEMIS_CODE=99930010	-- 溯时星辉 爱弥斯
local CORE_CODE=99930050	-- 星辉构造 拟制炉芯

-- 可作为超量素材的三张指定卡
local SPECIAL={AEMIS_CODE,BASE_CODE,CORE_CODE}

-- 是否为三张指定卡之一（含规则上卡名当作的情况）

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()

	-- 召唤手续：手卡·场上的指定卡可作9星素材
	--xyz summon
	c:EnableReviveLimit()
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(1165)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetCondition(c99930030.XyzCondition)
	e0:SetTarget(c99930030.XyzTarget)
	e0:SetOperation(c99930030.XyzOperation)
	e0:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e0)  
		--lv change
	local e0_1=Effect.CreateEffect(c)
	e0_1:SetType(EFFECT_TYPE_FIELD)
	e0_1:SetCode(EFFECT_XYZ_LEVEL)
	e0_1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0_1:SetRange(LOCATION_EXTRA)
	e0_1:SetTargetRange(LOCATION_HAND,0)
	e0_1:SetTarget(c99930030.lvtg)
	e0_1:SetValue(c99930030.lvval)
	c:RegisterEffect(e0_1)  
	-- ① 没有超量素材时不能攻击
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetCondition(s.nomatcon)
	c:RegisterEffect(e1)

	-- ① 没有超量素材时不能把效果发动
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(1,1)
	e2:SetCondition(s.nomatcon)
	e2:SetValue(s.aclimit)
	c:RegisterEffect(e2)

	-- ② 复制除外「星辉」怪兽的效果
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id*10+2)
	e3:SetTarget(s.cptg)
	e3:SetOperation(s.cpop)
	c:RegisterEffect(e3)

	-- ③ 「星辉」卡的除外效果发动时
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id*10+3)
	e4:SetCondition(s.remcon)
	e4:SetTarget(s.remtg)
	e4:SetOperation(s.remop)
	c:RegisterEffect(e4)

	-- 效果标记：③属于"需连锁「星辉」卡效果发动才能发动"的效果
	s.flag0_effect=e4
end
--Xyz Summon(normal)
function c99930030.Xyzfilter2(c,sc)
	return (c:IsCode(99930000) or c:IsCode(99930010)) and c:IsCanBeXyzMaterial(sc) and c:IsXyzLevel(sc,9)
end
function c99930030.Xyzfilter(c,sc)
	return c:IsFaceup() and c:IsCanBeXyzMaterial(sc) and c:IsXyzLevel(sc,9)
end
function c99930030.XyzCondition(e,c,og)
	if c==nil then return true end
	if c:IsType(TYPE_PENDULUM) and c:IsFaceup() then return false end
	local tp=c:GetControler()
	if og then return Duel.CheckXyzMaterial(c,aux.TRUE,9,2,99,og)
	else
		local mg=Duel.GetMatchingGroup(c99930030.Xyzfilter,tp,LOCATION_MZONE,0,nil,c)
		local og=Duel.GetMatchingGroup(c99930030.Xyzfilter2,tp,LOCATION_HAND,0,nil,c)
		og:Merge(mg)
		return Duel.CheckXyzMaterial(c,aux.TRUE,9,2,99,og)
	end
	
end
function c99930030.XyzTarget(e,tp,eg,ep,ev,re,r,rp,chk,c,og)
	local g=Group.CreateGroup()
	if og then 
		g=Duel.SelectXyzMaterial(tp,c,aux.TRUE,9,2,99,og)
	else
		local mg=Duel.GetMatchingGroup(c99930030.Xyzfilter,tp,LOCATION_MZONE,0,nil,c)
		local og=Duel.GetMatchingGroup(c99930030.Xyzfilter2,tp,LOCATION_HAND,0,nil,c)
		og:Merge(mg)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
		g=og:Select(tp,2,99,nil)
	end
	if g then
		g:KeepAlive()
		e:SetLabelObject(g)
		return true
	else return false end
end
function c99930030.XyzOperation(e,tp,eg,ep,ev,re,r,rp,c,og)
	if og and not min then
		local sg=Group.CreateGroup()
		local tc=og:GetFirst()
		while tc do
			local sg1=tc:GetOverlayGroup()
			sg:Merge(sg1)
			tc=og:GetNext()
		end
		Duel.SendtoGrave(sg,REASON_RULE)
		c:SetMaterial(og)
		Duel.Overlay(c,og)
	else
		e:SetLabel(0)
		local mg=e:GetLabelObject()
		if mg:Filter(Card.IsLocation,nil,LOCATION_HAND):GetCount()~=0 then 
			e:SetLabel(1)
		end
		local sg=Group.CreateGroup()
		local tc=mg:GetFirst()
		while tc do
			local sg1=tc:GetOverlayGroup()
			sg:Merge(sg1)
			tc=mg:GetNext()
		end
		Duel.SendtoGrave(sg,REASON_RULE)
		c:SetMaterial(mg)
		Duel.Overlay(c,mg)
		if e:GetLabel()==1 then Duel.ShuffleHand(tp) end
		mg:DeleteGroup()
	end
end
function c99930030.lvtg(e,c)
	return (c:IsCode(99930000) or c:IsCode(99930010))
end
function c99930030.lvval(e,c,rc)
	local lv=c:GetLevel()
	if rc==e:GetHandler() then return 9
	else return lv end
end
------------------------------------------------------------
-- 召唤手续
------------------------------------------------------------
-- 三张指定卡的可用位置：手卡、怪兽区、魔法陷阱区
-- （「星辉构造 拟制炉芯」是速攻魔法，在场时位于魔法陷阱区）

------------------------------------------------------------
-- ① 无素材限制
------------------------------------------------------------
function s.nomatcon(e)
	local c=e:GetHandler()
	return c:IsType(TYPE_XYZ) and c:GetOverlayCount()==0
end

function s.aclimit(e,re,tp)
	return re:GetHandler()==e:GetHandler()
end

------------------------------------------------------------
-- ② 适用除外「星辉」怪兽记述的效果
------------------------------------------------------------
-- 取该怪兽的 flag0 标记效果
-- 每张卡只给一个效果打 flag0 标记（即"需连锁「星辉」效果发动才能发动"的那个）
local function flagof(card)
	if card==nil then return nil end
	return card.flag0_effect
end

-- 该怪兽是否有可适用的标记效果
function s.cpfilter(c)
	if not c:IsType(TYPE_MONSTER) then return false end
	if not c.Savior_Wuwa_Star then return false end
	return flagof(c)~=nil
end

function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.cpfilter(chkc)
	end
	if chk==0 then
		return Duel.IsExistingTarget(s.cpfilter,tp,LOCATION_REMOVED,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.cpfilter,tp,LOCATION_REMOVED,0,1,1,nil)
end

function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end

	-- 每张卡只有一个 flag0 标记效果，直接取用
	local te=flagof(tc)
	if te==nil then return end

	-- 以本卡为发动源，适用该效果
	local cate=te:GetCategory()
	if cate and cate~=0 then
		Duel.SetOperationInfo(0,cate,nil,1,tp,0)
	end
	local op=te:GetOperation()
	if op then
		-- 保证操作函数里 e:GetHandler() 仍指向本卡
		op(e,tp,eg,ep,ev,re,r,rp)
	end
	Duel.AdjustAll()
end

------------------------------------------------------------
-- ③ 除外效果发动时，卡组/除外特召「潮声映画」怪兽
------------------------------------------------------------
-- 是否为「星辉」卡的效果（靠各卡脚本里的字段标记判断）

function s.remcon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	-- 必须是「星辉」卡的效果
	if rc==nil or not rc.Savior_Wuwa_Star then return false end
	-- 且必须包含"把卡除外"
	return re:IsHasCategory(CATEGORY_REMOVE)
end

function s.remspfilter(c,e,tp)
	return c:IsSetCard(WUWA) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.remtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.remspfilter,tp,
				LOCATION_DECK+LOCATION_REMOVED,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,
		LOCATION_DECK+LOCATION_REMOVED)
end

function s.remop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local loc=LOCATION_DECK+LOCATION_REMOVED
	if not Duel.IsExistingMatchingCard(s.remspfilter,tp,loc,0,1,nil,e,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.remspfilter,tp,loc,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end