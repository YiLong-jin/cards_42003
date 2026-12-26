-- 断罪神 斩魇
function c10701983.initial_effect(c)
	-- ① 从手卡丢弃，检索同名卡以外的「断罪神」怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10701983,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,10701983)
	e1:SetCost(c10701983.discost)
	e1:SetTarget(c10701983.montg)
	e1:SetOperation(c10701983.monop)
	c:RegisterEffect(e1)
	-- ② 特殊召唤的场合，等级上升或下降1星
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10701983,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetOperation(c10701983.lvop)
	c:RegisterEffect(e2)
	-- ③ 作为同调素材送去墓地，检索「断罪神」魔法·陷阱卡
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10701983,2))
	e3:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,10701984)
	e3:SetCondition(c10701983.stcon)
	e3:SetTarget(c10701983.sttg)
	e3:SetOperation(c10701983.stop)
	c:RegisterEffect(e3)
end
function c10701983.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end
function c10701983.monfilter(c)
	return c:IsType(TYPE_MONSTER) and not c:IsCode(10701983)
		and (c:IsSetCard(0x7c0) or c:IsCode(24857466,10701979))
		and c:IsAbleToHand()
end
function c10701983.montg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(c10701983.monfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c10701983.monop(e,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c10701983.monfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
	end
end
function c10701983.lvop(e,tp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end

	local lv=c:GetLevel()
	if lv<1 then return end
	local change=1
	if lv>1 then
		local newlv=Duel.AnnounceNumber(tp,lv+1,lv-1)
		change=newlv-lv
	end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_LEVEL)
	e1:SetValue(change)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
end
function c10701983.stcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_MATERIAL) and c:IsReason(REASON_SYNCHRO)
end
function c10701983.stfilter(c)
	return c:IsSetCard(0x7c0) and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and c:IsAbleToHand()
end
function c10701983.sttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(c10701983.stfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c10701983.stop(e,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c10701983.stfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
	end
end