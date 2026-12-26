--决意的背叛
function c9877694.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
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
	e1:SetDescription(aux.Stringid(9877694,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH) 
	e1:SetType(EFFECT_TYPE_IGNITION) 
	e1:SetRange(LOCATION_SZONE) 
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)  
	e1:SetCountLimit(1,9877694)
	e1:SetTarget(c9877694.thstg) 
	e1:SetOperation(c9877694.thsop) 
	c:RegisterEffect(e1)

	
	local e12=Effect.CreateEffect(c)
	e12:SetDescription(aux.Stringid(9877694,1))
	e12:SetCategory(CATEGORY_SPECIAL_SUMMON) 
	e12:SetType(EFFECT_TYPE_IGNITION) 
	e12:SetRange(LOCATION_SZONE)
	e12:SetCountLimit(1,9877694+9877694)
	e12:SetCondition(c9877694.spcon)
	e12:SetTarget(c9877694.sptg) 
	e12:SetOperation(c9877694.spop)  
	c:RegisterEffect(e12) 
end
function c9877694.thfil(c,tp) 
	return c:IsAbleToHand() and c:IsFaceup() and c:IsSetCard(0x662)
end 
function c9877694.lthfilter(c)
	return c:IsSetCard(0x662) and c:IsAbleToHand()  
end 
function c9877694.thstg(e,tp,eg,ep,ev,re,r,rp,chk) 
	if chk==0 then return Duel.IsExistingTarget(c9877694.thfil,tp,LOCATION_MZONE,0,1,nil,tp) and Duel.IsExistingMatchingCard(c9877694.lthfilter,tp,LOCATION_DECK,0,1,nil) end 
	local g=Duel.SelectTarget(tp,c9877694.thfil,tp,LOCATION_MZONE,0,1,1,nil,tp) 
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0) 
   Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end 
function c9877694.thsop(e,tp,eg,ep,ev,re,r,rp)  
	local c=e:GetHandler() 
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 then  
	local g=Duel.SelectMatchingCard(tp,c9877694.lthfilter,tp,LOCATION_DECK,0,1,1,nil)
	 if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	 end
   end 
end  




function c9877694.cfilter(c,tp)
	 return c:IsFaceup() and c:IsRace(RACE_SPELLCASTER) and c:IsAttribute(ATTRIBUTE_LIGHT)
end
function c9877694.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(c9877694.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
function c9877694.spfil(c,e,tp) 
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsRace(RACE_SPELLCASTER) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsLevelBelow(4) 
end 
function c9877694.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9877694.spfil,tp,LOCATION_GRAVE,0,1,nil,e,tp) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end  
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE) 
end 
function c9877694.spop(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler() 
	local g=Duel.GetMatchingGroup(c9877694.spfil,tp,LOCATION_GRAVE,0,nil,e,tp) 
	if g:GetCount()>0 then 
		local sg=g:Select(tp,1,1,nil) 
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) 
	end 
end 