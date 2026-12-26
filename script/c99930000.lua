--[[
归星旅人 漂泊者   卡密 99930000
4星 / 光属性 / 战士族 / 调整 / ATK 1500 / DEF 1500

①：自己·对方回合，这张卡在手卡存在，以自己场上1只怪兽为对象才能发动。
   根据那只怪兽的种类让以下效果适用。
   ●「龙宿」怪兽：从卡组把1张那只怪兽的同名卡加入手卡，这张卡从手卡送去墓地。
   ●「再乡」怪兽：这张卡回到持有者卡组，从卡组把1只「潮声映画」怪兽特殊召唤。
   ●「残星」怪兽：那只怪兽破坏，这张卡从手卡特殊召唤。
   ●「荣冕」怪兽：那只怪兽攻击力·守备力下降1500，这张卡从手卡特殊召唤。
   ●「星辉」怪兽：从卡组把1张「潮声映画」魔法卡加入手卡，这张卡从手卡除外。
   ●「永烬」怪兽：从卡组把1只「潮声映画」怪兽送去墓地，这张卡从手卡特殊召唤。

字段体系：
   六个子字段是纯自定义布尔标记，constant.lua 里没有对应常量。
   标记写在各卡自己的脚本里，如 s.Savior_Wuwa_Goat=true
	  直接读卡对象上的字段即可：tc.Savior_Wuwa_Goat


   主系列「潮声映画」字段码 0x566a 走 cdb setcode。

注意：本脚本不要用 local c 作变量名，以免遮蔽全局常量表 c。
--]]

local s,id=GetID()

local WUWA=0x566a

-- 六个子字段（直接读卡对象上的字段标记，与各卡脚本里的标记名一致）
-- 卡对象的 metatable 就是该卡脚本表，按原卡密绑定，不受 EFFECT_CHANGE_CODE 影响

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(mc)
	local e1=Effect.CreateEffect(mc)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY
		+CATEGORY_REMOVE+CATEGORY_DECKDES+CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)			-- 这个卡名的效果1回合只能使用1次
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	mc:RegisterEffect(e1)
end

------------------------------------------------------------
-- 过滤
------------------------------------------------------------
-- 对象：自己场上、带任意一个子字段的怪兽
function s.tgfilter(tc)
	return tc.Savior_Wuwa_Long or tc.Savior_Wuwa_Home or tc.Savior_Wuwa_Dark
		or tc.Savior_Wuwa_Goat or tc.Savior_Wuwa_Star or tc.Savior_Wuwa_Fire
end

-- 龙宿分支：与对象同名的卡
function s.thfilter(tc,code)
	return tc:IsCode(code)
end

-- 「潮声映画」怪兽 / 魔法
function s.wuwamonster(tc)
	return tc:IsSetCard(WUWA) and tc:IsType(TYPE_MONSTER)
end
function s.wuwaspell(tc)
	return tc:IsSetCard(WUWA) and tc:IsType(TYPE_SPELL)
end
function s.spfilter(tc,e,tp)
	return tc:IsSetCard(WUWA) and tc:IsType(TYPE_MONSTER)
		and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

------------------------------------------------------------
-- 发动条件
------------------------------------------------------------
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_MZONE,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
end

------------------------------------------------------------
-- 效果处理
------------------------------------------------------------
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local hc=e:GetHandler()			-- 自身卡片
	local tc=Duel.GetFirstTarget()	-- 对象怪兽
	if not tc or not tc:IsRelateToEffect(e) then return end

	if tc.Savior_Wuwa_Long then
		-- ●「龙宿」：检索同名卡，这张卡送去墓地
		local code=tc:GetCode()
		if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,code) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,code)
			if g:GetCount()>0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			end
		end
		if hc:IsLocation(LOCATION_HAND) then
			Duel.SendtoGrave(hc,REASON_EFFECT)
		end

	elseif tc.Savior_Wuwa_Home then
		-- ●「再乡」：这张卡回卡组，卡组特召1只「潮声映画」怪兽
		if hc:IsLocation(LOCATION_HAND) then
			Duel.SendtoDeck(hc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
			if g:GetCount()>0 then
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			end
		end

	elseif tc.Savior_Wuwa_Dark then
		-- ●「残星」：破坏对象，这张卡特召
		Duel.Destroy(tc,REASON_EFFECT)
		if hc:IsLocation(LOCATION_HAND) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			Duel.SpecialSummon(hc,0,tp,tp,false,false,POS_FACEUP)
		end

	elseif tc.Savior_Wuwa_Goat then
		-- ●「荣冕」：对象攻守各降1500，这张卡特召
		if tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_MZONE) then
			local e1=Effect.CreateEffect(hc)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(-1500)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=Effect.CreateEffect(hc)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_UPDATE_DEFENSE)
			e2:SetValue(-1500)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
		end
		if hc:IsLocation(LOCATION_HAND) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			Duel.SpecialSummon(hc,0,tp,tp,false,false,POS_FACEUP)
		end

	elseif tc.Savior_Wuwa_Star then
		-- ●「星辉」：检索1张「潮声映画」魔法，这张卡除外
		if Duel.IsExistingMatchingCard(s.wuwaspell,tp,LOCATION_DECK,0,1,nil) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,s.wuwaspell,tp,LOCATION_DECK,0,1,1,nil)
			if g:GetCount()>0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			end
		end
		if hc:IsLocation(LOCATION_HAND) then
			Duel.Remove(hc,POS_FACEUP,REASON_EFFECT)
		end

	elseif tc.Savior_Wuwa_Fire then
		-- ●「永烬」：卡组送1只「潮声映画」怪兽去墓地，这张卡特召
		if Duel.IsExistingMatchingCard(s.wuwamonster,tp,LOCATION_DECK,0,1,nil) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local g=Duel.SelectMatchingCard(tp,s.wuwamonster,tp,LOCATION_DECK,0,1,1,nil)
			if g:GetCount()>0 then
				Duel.SendtoGrave(g,REASON_EFFECT)
			end
		end
		if hc:IsLocation(LOCATION_HAND) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			Duel.SpecialSummon(hc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end