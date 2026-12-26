--弦墨之音 美树沙耶加
function c9879530.initial_effect(c)
	--fusion material
	c:EnableReviveLimit()
	aux.AddFusionProcFunRep(c,c9879530.ffilter,2,true) 
	--banish and set
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9879530,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,9879530)
	e1:SetTarget(c9879530.rmtg)
	e1:SetOperation(c9879530.rmop)
	c:RegisterEffect(e1)
	--send set card
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9879530,1))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DISABLE+CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,9879630+15000)
	e2:SetTarget(c9879530.fstg)
	e2:SetOperation(c9879530.fsop)
	c:RegisterEffect(e2)
	--set from grave
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(9879530,2))
	e3:SetCategory(CATEGORY_GRAVE_ACTION)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,9879730)
	e3:SetCondition(c9879530.setcon)
	e3:SetTarget(c9879530.settg)
	e3:SetOperation(c9879530.setop)
	c:RegisterEffect(e3)
end
function c9879530.ffilter(c,fc,sub,mg,sg)
	return c:IsSetCard(0x676) and (c:IsType(TYPE_FUSION) or c:IsType(TYPE_XYZ))
end
function c9879530.rmfilter(c)
	return c:IsSetCard(0x676) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
function c9879530.stfilter(c)
	return c:IsSetCard(0x676) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function c9879530.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c9879530.rmfilter),tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
end
function c9879530.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if ft<=0 then return end
	if ft>2 then ft=2 end 
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c9879530.rmfilter),tp,LOCATION_GRAVE,0,1,ft,nil)
	if g:GetCount()==0 then return end 
	local ct=Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	if ct==0 then return end  
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c9879530.stfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	ft=math.min(ft,ct)
	if ft<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local setg=sg:Select(tp,ft,ft,nil)
	if Duel.SSet(tp,setg)==0 then return end
	Duel.ShuffleSetCard(setg)
	Duel.ShuffleDeck(tp)
	for tc in aux.Next(setg) do
		if tc:IsLocation(LOCATION_SZONE) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
			e1:SetCode(EFFECT_CANNOT_TRIGGER)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
		end
	end
end
function c9879530.fsfilter(c)
	return c:IsFacedown() and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGrave()
end
function c9879530.fstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
		and Duel.IsExistingMatchingCard(c9879530.fsfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
end
function c9879530.fsop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
	local g=Duel.GetMatchingGroup(c9879530.fsfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)
	local sg=g:Select(1-tp,1,1,nil)
	if sg:GetCount()==0 then return end
	Duel.HintSelection(sg)
	local sc=sg:GetFirst()
	if Duel.SendtoGrave(sc,REASON_EFFECT)==0 then return end
	if sc:IsType(TYPE_SPELL) then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		tc:RegisterEffect(e2)
		Duel.AdjustInstantly()
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		if tc:IsRelateToEffect(e) then
			Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
		end
	elseif sc:IsType(TYPE_TRAP) then
		if tc:IsRelateToEffect(e) then
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_UPDATE_ATTACK)
			e3:SetValue(1000)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
	end
end
function c9879530.gfilter(c)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEDOWN)
end
function c9879530.setcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c9879530.gfilter,1,nil)
end
function c9879530.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c9879530.stfilter),tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)
end
function c9879530.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c9879530.stfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	if Duel.SSet(tp,tc)==0 then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	if tc:IsType(TYPE_TRAP) then
		e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	else
		e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
	end
	tc:RegisterEffect(e1)
end

