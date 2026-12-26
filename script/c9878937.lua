--制造！『破碎之落穴』
function c9878937.initial_effect(c)
	 aux.AddCodeList(c,9877801)

	--9878062陷阱【创造Ⅰ】
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9878937,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCost(c9878937.cost)
	e1:SetCountLimit(1,9878937)
	e1:SetCondition(c9878937.spcon)
	e1:SetTarget(c9878937.target)
	e1:SetOperation(c9878937.operation)
	c:RegisterEffect(e1)

	 local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(9878937,1))
	e5:SetCategory(CATEGORY_TOHAND)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetHintTiming(0,TIMING_END_PHASE)
	e5:SetRange(LOCATION_GRAVE)
	e5:SetCost(aux.bfgcost)
	e5:SetCountLimit(1,1878937)
	e5:SetTarget(c9878937.sptg2)
	e5:SetOperation(c9878937.spop2)
	c:RegisterEffect(e5)
	
end

function c9878937.f(c)
	return c:IsFaceup() and aux.IsCodeListed(c,9877801)
end
function c9878937.spcon(e)
	local tp=e:GetHandlerPlayer()
	local g=Duel.GetMatchingGroup(c9878937.f,tp,LOCATION_MZONE,0,nil)
	return #g>0 
end
function c9878937.costsfilter(c)
	return c:IsCode(9877801) and c:IsDiscardable()
end
function c9878937.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	 if chk==0 then return Duel.IsExistingMatchingCard(c9878937.costsfilter,tp,0x02,0,1,nil) end
	Duel.DiscardHand(tp,c9878937.costsfilter,1,1,REASON_COST+REASON_DISCARD,nil)
end
function c9878937.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return  end  
	if chk==0 then return Duel.IsExistingTarget(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil) end  
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  
	local g=Duel.SelectTarget(tp,aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
function c9878937.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and not tc:IsDisabled() and tc:IsControler(1-tp) then
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end


function c9878937.spfilter1(c,e,tp)
	return c:IsCode(9877801)
end
function c9878937.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9878937.spfilter1,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function c9878937.spop2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c9878937.spfilter1,tp,LOCATION_GRAVE,0,1,2,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end