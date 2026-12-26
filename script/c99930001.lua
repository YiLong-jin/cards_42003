--[[
溯时星辉 漂泊者   卡密 99930001
怪兽卡 / 「星辉」子字段

这张卡规则上卡名当作「归星旅人 漂泊者」(99930000) 来使用。
这个卡名的效果1回合只能使用1次。

①：自己·对方回合，这张卡在手卡存在，以自己除外1只「星辉」怪兽为对象才能发动。
   那只怪兽特殊召唤，手卡的这张卡除外。

=== 规则上卡名 ===
必须在 cards.cdb 的 alias 字段填 99930000，脚本无法实现"规则上"。
  理由：脚本的 EFFECT_CHANGE_CODE 是"效果"，可被无效，还会改写 GetCode()，
        
        而 alias 是卡牌数据层面的固化属性，不能被无效，也不影响 GetCode()。

  注意 abs(alias-id) < 20 会被内核判定为"异画"而非"规则同名卡"。
  99930001-99930000=1，落在异画区间。两者规则上仍是同一张卡（同名、卡组合计3张），
  但 GetOriginalCode() 会返回 99930000。若要严格当作"另一张卡的同名卡"，
  请把本卡卡密改为 99930020 以上（差值 > 20）。

=== 子字段 ===
「星辉」走内置布尔标记：本卡脚本开头 s.Savior_Wuwa_Star=true
直接读卡对象上的字段即可：c.Savior_Wuwa_Star，constant.lua 无对应常量。

=== 关于子字段标记读取 ===
直接读卡对象上的字段：card.Savior_Wuwa_Star。
卡对象的 metatable 在 register_card 时被设为本卡脚本表（按原卡密绑定），
所以任何区域都能读到，且不受 EFFECT_CHANGE_CODE 影响。
--]]

local s,id=GetID()

-- 本卡属于「星辉」子字段
s.Savior_Wuwa_Star=true

-- 规则上卡名对应的卡密（同时用于共享"1回合1次"限制）
local BASE_CODE=99930000

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	-- 规则上卡名是 99930000，故与那张卡共享"1回合只能使用1次"
	e1:SetCountLimit(1,BASE_CODE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)

		-- ① 卡名也当作「溯时星辉 爱弥斯」
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_CHANGE_CODE)
	e2:SetRange(LOCATION_MZONE+LOCATION_GRAVE+LOCATION_DECK)
	e2:SetValue(99930000)
	c:RegisterEffect(e2)
end

------------------------------------------------------------
-- 过滤
------------------------------------------------------------
-- 可成为对象的卡：除外的「星辉」怪兽
function s.tgfilter(tc)
	return tc:IsType(TYPE_MONSTER) and tc.Savior_Wuwa_Star
end

------------------------------------------------------------
-- 发动条件
------------------------------------------------------------
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.tgfilter(chkc)
	end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_REMOVED,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_REMOVED,0,1,1,nil):GetFirst()
	if not tc then return end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,tp,LOCATION_REMOVED)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND)
end

------------------------------------------------------------
-- 效果处理
------------------------------------------------------------
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end

	-- 那只怪兽特殊召唤
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end

	-- 手卡的这张卡除外
	if hc:IsLocation(LOCATION_HAND) then
		Duel.Remove(hc,POS_FACEUP,REASON_EFFECT)
	end
end