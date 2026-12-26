--轮回的尽头-神滨
function c9875631.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,9875631+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e0)

	local e03=Effect.CreateEffect(c)
	e03:SetType(EFFECT_TYPE_FIELD)
	e03:SetRange(LOCATION_SZONE)
	e03:SetTargetRange(LOCATION_MZONE,0)
	e03:SetCode(EFFECT_UPDATE_ATTACK)
	e03:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_SPELLCASTER))
	e03:SetValue(500)
	c:RegisterEffect(e03)

	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,1875631)
	e1:SetCondition(c9875631.drcon)
	e1:SetTarget(c9875631.drtg)
	e1:SetOperation(c9875631.drop)
	c:RegisterEffect(e1)

	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,2875631)
	e2:SetCondition(c9875631.condition)
	e2:SetTarget(c9875631.target)
	e2:SetOperation(c9875631.activate)
	c:RegisterEffect(e2)
end
function c9875631.cfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsRace(RACE_SPELLCASTER)
end
function c9875631.drcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c9875631.cfilter,1,nil,tp)
end
function c9875631.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function c9875631.drop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Draw(p,d,REASON_EFFECT)
end


function c9875631.condition(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_MONSTER)
end
function c9875631.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x676) and c:IsAbleToGrave()
end
function c9875631.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9875631.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function c9875631.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,c9875631.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end