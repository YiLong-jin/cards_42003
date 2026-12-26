--救祓少女哀转咏唱
function c9879401.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_BATTLE_CONFIRM)
	e1:SetCondition(c9879401.con)
	e1:SetTarget(c9879401.target)
	e1:SetOperation(c9879401.activate)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9879401,1))
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	c:RegisterEffect(e2)
end
function c9879401.con(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local a=Duel.GetAttacker()
	local b=Duel.GetAttackTarget()
	if not b then return false end
	if not a:IsControler(tp) then a,b=b,a end
	return a:IsControler(tp) and a:IsRelateToBattle() and b:IsControler(1-tp) and b:IsRelateToBattle() and a:IsSetCard(0x172) and b:GetAttack()>a:GetAttack() and b:IsAbleToRemove()
end
function c9879401.cfilter(c)
	return c:IsSummonLocation(LOCATION_GRAVE)
end
function c9879401.spfilter(c,e,tp,cost)
	return c:IsSetCard(0x172) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,true,false)
		and not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_ONFIELD,0,1,nil,c:GetCode())
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function c9879401.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9879401.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE)
		and Duel.IsExistingMatchingCard(c9879401.cfilter,tp,0,LOCATION_MZONE,1,nil) then
		e:SetProperty(EFFECT_FLAG_CANNOT_INACTIVATE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	else
		e:SetProperty(0)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function c9879401.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,c9879401.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,false)
	if g:GetCount()>0 and Duel.SpecialSummon(g,SUMMON_TYPE_XYZ,tp,tp,true,false,POS_FACEUP)~=0 then
		local a,d=Duel.GetBattleMonster(tp)
		if d and d:IsRelateToBattle() then
			Duel.Remove(d,POS_FACEUP,REASON_EFFECT)
		end	
	end
end