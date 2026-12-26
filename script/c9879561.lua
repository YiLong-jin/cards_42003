--肃声之圣 始龙
function c9879561.initial_effect(c)
	c:EnableReviveLimit()
	
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9877915,0))
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(1,9879561)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c9879561.discon1)
	e2:SetTarget(c9879561.distg)
	e2:SetOperation(c9879561.disop)
	c:RegisterEffect(e2)
	local e12=e2:Clone() 
	e12:SetType(EFFECT_TYPE_QUICK_O)
	e12:SetCode(EVENT_CHAINING)
	e12:SetCountLimit(1,9879561)
	e12:SetRange(LOCATION_HAND)
	e12:SetCondition(c9879561.discon2) 
	c:RegisterEffect(e12) 
	
	
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,9879561+9879561)
	e3:SetTarget(c9879561.target)
	e3:SetOperation(c9879561.operation)
	c:RegisterEffect(e3)
end
function c9879561.discfilter(c,tp)
	return c:IsControler(tp) and c:IsOnField()
end
function c9879561.ckfil(c) 
	return c:IsFaceup() and c:IsCode(25801745)   
end 
function c9879561.discon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	if rp~=1-tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return tg and tg:IsExists(c9879561.discfilter,1,nil,tp) and Duel.IsChainDisablable(ev)
end
function c9879561.discon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(c9879561.ckfil,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	if rp~=1-tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) or #g==0 then return false end
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return tg and tg:IsExists(c9879561.discfilter,1,nil,tp) and Duel.IsChainDisablable(ev)
end
function c9879561.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function c9879561.disop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Destroy(eg,REASON_EFFECT)
	end
end

function c9879561.filter(c)
	return (c:IsSetCard(0x1a6) or c:IsCode(9879560)) and c:IsAbleToHand()
end

function c9879561.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9879561.filter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function c9879561.operation(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c9879561.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>=0 then 
		Duel.SendtoHand(g,tp,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end