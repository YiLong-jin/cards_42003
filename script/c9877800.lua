--奇创妙造
function c9877800.initial_effect(c)
	aux.AddCodeList(c,9877801)

	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c9877800.negcost1)
	e1:SetTarget(c9877800.target)
	e1:SetOperation(c9877800.activate)
	c:RegisterEffect(e1)
end
function c9877800.filter(c)
	return  c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function c9877800.filter1(c)
	return  c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
function c9877800.thfilter(c)
	return c:IsCode(9877801) and c:IsDiscardable()
end
function c9877800.negcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9877800.thfilter,tp,LOCATION_HAND,0,1,nil) end
	local ct=Duel.DiscardHand(tp,c9877800.thfilter,1,99,REASON_COST+REASON_DISCARD)
	 e:SetLabel(ct)
end
function c9877800.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9877800.filter,tp,LOCATION_DECK,0,1,nil) or Duel.IsExistingMatchingCard(c9877800.filter1,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c9877800.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabel()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 if ct==1 then
	local g=Duel.SelectMatchingCard(tp,c9877800.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
 end
 if ct==2 then
	local g=Duel.SelectMatchingCard(tp,c9877800.filter1,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
 end
if ct>=3 then
	local g=Duel.SelectMatchingCard(tp,c9877800.filter,tp,LOCATION_DECK,0,1,1,nil)
	local g1=Duel.SelectMatchingCard(tp,c9877800.filter1,tp,LOCATION_DECK,0,1,1,nil)
	local g2=g+g1
	if g2:GetCount()>0 then
		Duel.SendtoHand(g2,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g2)
	end
 end
end
