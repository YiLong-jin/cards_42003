--剧化魔 浮士特林格
function c10701971.initial_effect(c)
	--fusion material
	c:EnableReviveLimit()
	c:SetSPSummonOnce(10701971)
	aux.AddFusionProcCode3(c,10701960,10701961,10701965,true,true)
	aux.AddContactFusionProcedure(c,c10701971.cffilter,LOCATION_ONFIELD+LOCATION_GRAVE,0,c10701971.cfop,c)
	--spsummon condition
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c10701971.splimit)
	c:RegisterEffect(e1)
	--deck destruction
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(1107)
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DECKDES+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c10701971.tgtg)
	e2:SetOperation(c10701971.tgop)
	c:RegisterEffect(e2)
	--spsummon
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(1118)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1)
	e3:SetCondition(c10701971.spcon)
	e3:SetCost(c10701971.spcost)
	e3:SetTarget(c10701971.sptg)
	e3:SetOperation(c10701971.spop)
	c:RegisterEffect(e3)
end
function c10701971.splimit(e,se,sp,st)
	return not e:GetHandler():IsLocation(LOCATION_EXTRA) or bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
function c10701971.cffilter(c)
	return c:IsAbleToHandAsCost() or c:IsAbleToExtraAsCost()
end
function c10701971.cfop(g,c)
	local hidden=g:Filter(Card.IsFacedown,nil)
	if hidden:GetCount()>0 then
		Duel.ConfirmCards(1-c:GetControler(),hidden)
	end
	local gy=g:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	if gy:GetCount()>0 then
		Duel.HintSelection(gy)
	end
	Duel.SendtoHand(g,nil,REASON_COST)
end
function c10701971.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,5) and Duel.IsPlayerCanDiscardDeck(1-tp,5) end
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,PLAYER_ALL,5)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,10,PLAYER_ALL,LOCATION_DECK)
end
function c10701971.tgfilter(c,e,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_DECK)
		and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE,1-tp)
end
function c10701971.tgop(e,tp,eg,ep,ev,re,r,rp)
	local g=Group.CreateGroup()
	for p=0,1 do
		for i=0,math.min(5,Duel.GetFieldGroupCount(p,LOCATION_DECK,0))-1 do
			local tc=Duel.GetFieldCard(p,LOCATION_DECK,i)
			if tc then g:AddCard(tc) end
		end
	end
	if g:GetCount()==0 then return end
	Duel.DisableShuffleCheck()
	Duel.SendtoGrave(g,REASON_EFFECT)
	local pool=Duel.GetOperatedGroup():Filter(aux.NecroValleyFilter(c10701971.tgfilter),nil,e,tp)
	if pool:GetCount()==0 or Duel.GetLocationCount(1-tp,LOCATION_MZONE)<=0 or not Duel.SelectYesNo(tp,1118) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=pool:Select(tp,1,1,nil):GetFirst()
	if not Duel.SpecialSummonStep(tc,0,tp,1-tp,false,false,POS_FACEDOWN_DEFENSE) then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_SET_AVAILABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	tc:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EFFECT_CANNOT_CHANGE_POS_E)
	tc:RegisterEffect(e3)
	Duel.SpecialSummonComplete()
end
function c10701971.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end
function c10701971.cfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsType(TYPE_NORMAL) and c:IsDiscardable()
end
function c10701971.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c10701971.cfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.DiscardHand(tp,c10701971.cfilter,1,1,REASON_COST+REASON_DISCARD)
end
function c10701971.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function c10701971.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(c10701971.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,PLAYER_ALL,LOCATION_GRAVE)
end
function c10701971.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c10701971.spfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
