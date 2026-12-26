--精灵术的凭依
function c10702017.initial_effect(c)
	c:SetUniqueOnField(1,1,10702017)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	--to deck
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(1105)
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,10702017)
	e2:SetCondition(c10702017.tdcon)
	e2:SetTarget(c10702017.tdtg)
	e2:SetOperation(c10702017.tdop)
	c:RegisterEffect(e2)
	--search
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(1109)
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_REMOVE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(2)
	e3:SetCondition(c10702017.thcon)
	e3:SetTarget(c10702017.thtg)
	e3:SetOperation(c10702017.thop)
	c:RegisterEffect(e3)
end
function c10702017.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp
end
function c10702017.tdfilter(c,e)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck() and c:IsCanBeEffectTarget(e)
end
function c10702017.cfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0xbf)
end
function c10702017.tdcheck(g)
	return g:GetClassCount(Card.GetAttribute)==2
end
function c10702017.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	local loc=LOCATION_GRAVE+LOCATION_REMOVED
	local g=Duel.GetMatchingGroup(c10702017.tdfilter,tp,loc,loc,nil,e)
	local cg=g:Filter(c10702017.cfilter,nil)
	if chk==0 then return g:GetCount()>=5 and cg:GetClassCount(Card.GetAttribute)>=2 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=cg:SelectSubGroup(tp,c10702017.tdcheck,false,2,2)
	g:Sub(sg)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local tg=g:Select(tp,3,3,nil)
	sg:Merge(tg)
	Duel.SetTargetCard(sg)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,sg,5,0,0)
end
function c10702017.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tg=g:Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		aux.PlaceCardsOnDeckBottom(tp,tg,REASON_EFFECT)
	end
end
function c10702017.rmfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsRace(RACE_SPELLCASTER)
end
function c10702017.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c10702017.rmfilter,1,nil)
end
function c10702017.thfilter(c,att)
	return (c:IsSetCard(0xbf) or c:IsSetCard(0xc0)
		or (c:IsType(TYPE_MONSTER) and c:IsRace(RACE_SPELLCASTER) and c:IsDefense(1500) and c:IsAttribute(att)))
		and c:IsAbleToHand()
end
function c10702017.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(c10702017.rmfilter,nil)
	local att=0
	for tc in aux.Next(g) do
		att=att|tc:GetAttribute()
	end
	if chk==0 then return Duel.IsExistingMatchingCard(c10702017.thfilter,tp,LOCATION_DECK,0,1,nil,att) end
	Duel.SetTargetParam(att)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c10702017.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	local att=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c10702017.thfilter,tp,LOCATION_DECK,0,1,1,nil,att)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
