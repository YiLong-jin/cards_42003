--黑色魔法 晓美焰
function c9879512.initial_effect(c)
	aux.AddFusionProcFunRep(c,c9879512.ffilter,2,true)
	c:EnableReviveLimit()
	
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9877717,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE) 
	e2:SetCountLimit(1,9879512)
	e2:SetTarget(c9879512.target)
	e2:SetOperation(c9879512.operation)
	c:RegisterEffect(e2)
end
function c9879512.ffilter(c,fc,sub,mg,sg)
	return c:IsSetCard(0x676) 
end 

function c9879512.spfil(c,e,tp)
	return c:IsSetCard(0x676)  and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function c9879512.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc) 
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(c9879512.spfil,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,c9879512.spfil,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function c9879512.operation(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler() 
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end