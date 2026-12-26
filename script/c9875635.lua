--你所存在的世界
local m=9875635
local cm=_G["c"..m]
function c9875635.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetCountLimit(1,9875635)
	c:RegisterEffect(e0)

	local e03=Effect.CreateEffect(c)
	e03:SetType(EFFECT_TYPE_FIELD)
	e03:SetRange(LOCATION_SZONE)
	e03:SetTargetRange(LOCATION_MZONE,0)
	e03:SetCode(EFFECT_UPDATE_DEFENSE)
	e03:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_SPELLCASTER))
	e03:SetValue(500)
	c:RegisterEffect(e03)

	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,m+1500)
	e2:SetCondition(cm.condition)
	e2:SetTarget(cm.target)
	e2:SetOperation(cm.operation)
	c:RegisterEffect(e2)

	 local e4=Effect.CreateEffect(c) 
	e4:SetType(EFFECT_TYPE_IGNITION) 
	e4:SetRange(LOCATION_SZONE) 
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET) 
	e4:SetCountLimit(1,1875635)
	e4:SetTarget(c9875635.lvtg) 
	e4:SetOperation(c9875635.lvop) 
	c:RegisterEffect(e4) 
end
function cm.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x662) and c:IsType(TYPE_FUSION)
end
function c9875635.spfilter(c,e,tp)
	return c:IsSetCard(0x662) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function cm.condition(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(cm.cfilter,1,nil)
end
function cm.target(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	and Duel.IsExistingMatchingCard(c9875629.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
  end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function cm.operation(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,c9875629.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

function c9875635.lvfil(c)
	return c:IsFaceup() and c:IsSetCard(0x662) and not c:IsLevel(2) and c:IsLevelAbove(1)
end
function c9875635.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc) 
	if chk==0 then return Duel.IsExistingTarget(c9875635.lvfil,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,c9875635.lvfil,tp,LOCATION_MZONE,0,1,1,nil)
end
function c9875635.lvop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end