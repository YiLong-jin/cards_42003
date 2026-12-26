--地狱龙 断罪神
function c10701989.initial_effect(c)
	--Synchro summon
	aux.AddSynchroProcedure(c,c10701989.tfilter,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	--cannot release
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetTarget(c10701989.rellimit)
	c:RegisterEffect(e1)
	--cannot be target
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	--excavate
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10701989,0))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,10701989)
	e3:SetCondition(c10701989.excon)
	e3:SetTarget(c10701989.extg)
	e3:SetOperation(c10701989.exop)
	c:RegisterEffect(e3)
end
function c10701989.tfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK)
end
function c10701989.rellimit(e,c,tp)
	return c==e:GetHandler()
end
function c10701989.excon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function c10701989.extg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>0
	end
end
function c10701989.actfilter(c,tp)
	if not c:IsType(TYPE_FIELD)
		and Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then
		return false
	end
	local te=c:GetActivateEffect()
	return te and te:IsActivatable(tp,true,true)
end
function c10701989.spellfilter(c,tp)
	return (c:IsCode(59160188)
		or (c:IsSetCard(0x7c0)
		and c:IsType(TYPE_SPELL)
		and c:IsType(TYPE_CONTINUOUS)))
		and (c:IsAbleToHand() or c10701989.actfilter(c,tp))
end
function c10701989.exfilter(c,e,tp)
	if c:IsType(TYPE_MONSTER) then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	elseif c:IsType(TYPE_SPELL) then
		return c:IsAbleToRemove()
			and Duel.IsExistingMatchingCard(
				aux.NecroValleyFilter(c10701989.spellfilter),
				tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp)
	elseif c:IsType(TYPE_TRAP) then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and c:IsSSetable(true)
	end
	return false
end
function c10701989.exop(e,tp,eg,ep,ev,re,r,rp)
	local ct=math.min(5,Duel.GetFieldGroupCount(tp,0,LOCATION_DECK))
	if ct<=0 then return end
	--select number
	local num=1
	if ct>1 then
		local nums={}
		for i=1,ct do
			nums[i]=i
		end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NUMBER)
		num=Duel.AnnounceNumber(tp,table.unpack(nums))
	end
	--excavate
	Duel.ConfirmDecktop(1-tp,num)
	local g=Duel.GetDecktopGroup(1-tp,num)
	local sg=g:Filter(c10701989.exfilter,nil,e,tp)
	if sg:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		if tc:IsType(TYPE_MONSTER) then
			--special summon
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		elseif tc:IsType(TYPE_SPELL) then
			--remove
			if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 then
				c10701989.spellop(e,tp,eg,ep,ev,re,r,rp)
			end
		elseif tc:IsType(TYPE_TRAP) then
			--set
			Duel.SSet(tp,tc)
		end
	end
	--return remaining cards
	local rg=g:Filter(Card.IsLocation,nil,LOCATION_DECK)
	local n=rg:GetCount()
	if n==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
	local op=Duel.SelectOption(tp,
		aux.Stringid(10701989,1),
		aux.Stringid(10701989,2))
	if n>1 then
		Duel.SortDecktop(tp,1-tp,n)
	end
	if op==1 then
		for i=1,n do
			local sc=Duel.GetDecktopGroup(1-tp,1):GetFirst()
			if sc then
				Duel.MoveSequence(sc,SEQ_DECKBOTTOM)
			end
		end
	end
end
function c10701989.spellop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local g=Duel.SelectMatchingCard(tp,
		aux.NecroValleyFilter(c10701989.spellfilter),
		tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,tp)
	local tc=g:GetFirst()
	if not tc then return end
	local te=tc:GetActivateEffect()
	local b1=tc:IsAbleToHand()
	local b2=c10701989.actfilter(tc,tp)
	if b1 and (not b2 or Duel.SelectOption(tp,1190,1150)==0) then
		--add to hand
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,tc)
		end
	elseif b2 then
		--activate
		local loc=LOCATION_SZONE
		if tc:IsType(TYPE_FIELD) then
			loc=LOCATION_FZONE
			local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
			if fc then
				Duel.SendtoGrave(fc,REASON_RULE)
				Duel.BreakEffect()
			end
		end
		if Duel.MoveToField(tc,tp,tp,loc,POS_FACEUP,true) then
			te:UseCountLimit(tp,1,true)
			local cost=te:GetCost()
			if cost then
				cost(te,tp,eg,ep,ev,re,r,rp,1)
			end
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		end
	end
end