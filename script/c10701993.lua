--神狱防护罩－断罪神之力－
function c10701993.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_RELEASE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCountLimit(1,10701993+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c10701993.condition)
	e1:SetTarget(c10701993.target)
	e1:SetOperation(c10701993.activate)
	c:RegisterEffect(e1)
	--Activate from hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10701993,0))
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e2:SetCondition(c10701993.handcon)
	c:RegisterEffect(e2)
end
function c10701993.handfilter(c)
	return c:IsFaceup()
		and c:IsAttribute(ATTRIBUTE_DARK)
		and c:GetBaseAttack()==2800
end
function c10701993.handcon(e)
	return Duel.IsExistingMatchingCard(c10701993.handfilter,
		e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function c10701993.condition(e,tp,eg,ep,ev,re,r,rp)
	local ac=Duel.GetAttacker()
	return ac and ac:IsControler(1-tp)
end
function c10701993.relfilter(c)
	return c:IsAttackPos() and c:IsReleasableByEffect()
end
function c10701993.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER)
		and c:IsAttribute(ATTRIBUTE_DARK)
		and c:GetBaseAttack()==2800
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function c10701993.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(c10701993.relfilter,
			tp,0,LOCATION_MZONE,1,nil)
	end
	local g=Duel.GetMatchingGroup(c10701993.relfilter,
		tp,0,LOCATION_MZONE,nil)
	Duel.SetOperationInfo(0,CATEGORY_RELEASE,g,g:GetCount(),0,0)
end
function c10701993.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(c10701993.relfilter,
		tp,0,LOCATION_MZONE,nil)
	if g:GetCount()==0 then return end
	if Duel.Release(g,REASON_EFFECT)==0 then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local loc=LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE
	if Duel.IsExistingMatchingCard(
		aux.NecroValleyFilter(c10701993.spfilter),
		tp,loc,0,1,nil,e,tp)
		and Duel.SelectYesNo(tp,aux.Stringid(10701993,1)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=Duel.SelectMatchingCard(tp,
			aux.NecroValleyFilter(c10701993.spfilter),
			tp,loc,0,1,1,nil,e,tp)
		if sg:GetCount()>0 then
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end