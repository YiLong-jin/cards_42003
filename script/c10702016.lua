--精灵术的伴兽
function c10702016.initial_effect(c)
	--link summon
	local e0=aux.AddLinkProcedure(c,c10702016.matfilter,1,1)
	e0:SetProperty(e0:GetProperty()|EFFECT_FLAG_SET_AVAILABLE)
	c:EnableReviveLimit()
	--place
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(HINTMSG_TOFIELD)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(c10702016.tfcon)
	e1:SetTarget(c10702016.tftg)
	e1:SetOperation(c10702016.tfop)
	c:RegisterEffect(e1)
	--add attribute
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_ADD_ATTRIBUTE)
	e2:SetRange(LOCATION_ONFIELD+LOCATION_GRAVE)
	e2:SetCondition(c10702016.atcon)
	e2:SetValue(ATTRIBUTE_DARK+ATTRIBUTE_EARTH+ATTRIBUTE_WATER+ATTRIBUTE_FIRE+ATTRIBUTE_WIND)
	c:RegisterEffect(e2)
end
function c10702016.matfilter(c)
	return c:IsLinkRace(RACE_SPELLCASTER) and c:IsDefense(1500)
end
function c10702016.tfcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function c10702016.tffilter(c,tp)
	return c:IsCode(10702017) and not c:IsForbidden() and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
function c10702016.tftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(c10702016.tffilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
function c10702016.tfop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g=Duel.SelectMatchingCard(tp,c10702016.tffilter,tp,LOCATION_DECK,0,1,1,nil,tp)
	local tc=g:GetFirst()
	if tc then
		Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end
function c10702016.atfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x10c0)
end
function c10702016.atcon(e)
	return Duel.IsExistingMatchingCard(c10702016.atfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
