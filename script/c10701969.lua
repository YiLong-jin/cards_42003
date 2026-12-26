--剧化魔 皮格玛丽奥涅特
function c10701969.initial_effect(c)
	--fusion material
	c:EnableReviveLimit()
	c:SetSPSummonOnce(10701969)
	aux.AddFusionProcFun2(c,c10701969.ffilter1,c10701969.ffilter2,true)
	aux.AddContactFusionProcedure(c,c10701969.cffilter,LOCATION_ONFIELD+LOCATION_GRAVE,0,c10701969.cfop,c)
	--spsummon condition
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c10701969.splimit)
	c:RegisterEffect(e1)
	--search
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(1109)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCost(c10701969.cost)
	e2:SetTarget(c10701969.target)
	e2:SetOperation(c10701969.operation)
	c:RegisterEffect(e2)
	--fusion substitute
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_FUSION_SUBSTITUTE)
	e3:SetCondition(c10701969.subcon)
	c:RegisterEffect(e3)
end
function c10701969.ffilter2(c)
	return c:IsType(TYPE_MONSTER) and c:IsType(TYPE_NORMAL)
end
function c10701969.ffilter1(c)
	return c10701969.ffilter2(c) and c:IsFusionSetCard(0x7c2)
end
function c10701969.splimit(e,se,sp,st)
	return not e:GetHandler():IsLocation(LOCATION_EXTRA) or bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
function c10701969.cffilter(c)
	return c:IsAbleToHandAsCost() or c:IsAbleToExtraAsCost()
end
function c10701969.cfop(g,c)
	local hidden=g:Filter(Card.IsFacedown,nil)
	if hidden:GetCount()>0 then
		Duel.ConfirmCards(1-c:GetControler(),hidden)
	end
	local gy=g:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	if gy:GetCount()>0 then
		Duel.HintSelection(gy)
	end
	Duel.SendtoHand(g,nil,REASON_COST)
end
function c10701969.subcon(e)
	return e:GetHandler():IsLocation(LOCATION_ONFIELD+LOCATION_GRAVE)
end
function c10701969.cfilter(c)
	return c10701969.ffilter2(c) and c:IsAbleToGraveAsCost()
end
function c10701969.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=LOCATION_HAND+LOCATION_DECK
	if chk==0 then return Duel.IsExistingMatchingCard(c10701969.cfilter,tp,loc,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,c10701969.cfilter,tp,loc,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function c10701969.thfilter(c)
	return c:IsSetCard(0x7c2) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
function c10701969.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c10701969.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c10701969.operation(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c10701969.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
	end
end
