--剧化魔 永不终止的幕间转剧
function c10701966.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	--act in set turn
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	c:RegisterEffect(e2)
	--search
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(1109)
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_ACTIVATE)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetCountLimit(1,10701966)
	e3:SetCost(c10701966.thcost)
	e3:SetTarget(c10701966.thtg)
	e3:SetOperation(c10701966.thop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e4)
	--draw
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(1108)
	e5:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e5:SetType(EFFECT_TYPE_ACTIVATE)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetCountLimit(1,10701967)
	e5:SetTarget(c10701966.drtg)
	e5:SetOperation(c10701966.drop)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e6)
end
function c10701966.normal(c)
	return c:IsType(TYPE_MONSTER) and c:IsType(TYPE_NORMAL)
end
function c10701966.thfilter(c,code)
	return c:IsCode(code) and c:IsAbleToHand()
end
function c10701966.cfilter(c,tp)
	return c10701966.normal(c) and c:IsAbleToGraveAsCost()
		and Duel.IsExistingMatchingCard(c10701966.thfilter,tp,LOCATION_DECK,0,1,c,c:GetCode())
end
function c10701966.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c10701966.cfilter,tp,LOCATION_DECK,0,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,c10701966.cfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	e:SetLabel(tc:GetCode())
	Duel.SendtoGrave(tc,REASON_COST)
end
function c10701966.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c10701966.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c10701966.thfilter,tp,LOCATION_DECK,0,1,1,nil,e:GetLabel())
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
	end
end
function c10701966.tdfilter(c)
	return c10701966.normal(c) and c:IsAbleToDeck()
end
function c10701966.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp)
		and Duel.IsExistingMatchingCard(c10701966.tdfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,1,tp,1)
end
function c10701966.setfilter(c,tp)
	if not c:IsSetCard(0x7c2) or c:IsCode(10701966) then return false end
	if c:IsType(TYPE_MONSTER) then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanMSet(tp,SUMMON_TYPE_NORMAL,c)
	end
	return c:IsSSetable()
end
function c10701966.ctfilter(c,tp)
	return c:IsLocation(LOCATION_DECK) and c:IsControler(tp)
end
function c10701966.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	local pool=Duel.GetMatchingGroup(c10701966.tdfilter,tp,LOCATION_HAND,0,nil)
	if pool:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=pool:Select(tp,1,pool:GetCount(),nil)
	Duel.ConfirmCards(1-tp,g)
	aux.PlaceCardsOnDeckBottom(tp,g,REASON_EFFECT)
	local n=g:FilterCount(c10701966.ctfilter,nil,tp)
	if n==0 then return end
	Duel.BreakEffect()
	Duel.Draw(tp,n,REASON_EFFECT)
	if n>=2 and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil)
		and Duel.SelectYesNo(tp,1104) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
		local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,n,nil)
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
	if n<3 then return end
	local f=aux.NecroValleyFilter(c10701966.setfilter)
	local loc=LOCATION_DECK+LOCATION_GRAVE
	if Duel.IsExistingMatchingCard(f,tp,loc,0,1,nil,tp) and Duel.SelectYesNo(tp,1153) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local tc=Duel.SelectMatchingCard(tp,f,tp,loc,0,1,1,nil,tp):GetFirst()
		if not tc then return end
		Duel.ConfirmCards(1-tp,tc)
		if tc:IsType(TYPE_MONSTER) then
			Duel.MoveToField(tc,tp,tp,LOCATION_MZONE,POS_FACEDOWN_DEFENSE,false)
		else
			Duel.SSet(tp,tc)
		end
	end
end
