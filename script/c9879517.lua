--叛逆之音 美树沙耶加
function c9879517.initial_effect(c) 
	--special summon
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9879517,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,9879517)
	e1:SetCondition(c9879517.spcon)
	e1:SetTarget(c9879517.sptg)
	e1:SetOperation(c9879517.spop)
	c:RegisterEffect(e1)
	--position
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9879517,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,9879517+15000)
	e2:SetTarget(c9879517.postg)
	e2:SetOperation(c9879517.posop)
	c:RegisterEffect(e2)
end
function c9879517.mgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x676) and c:IsType(TYPE_MONSTER)
end
function c9879517.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(c9879517.mgfilter,tp,LOCATION_MZONE,0,1,nil)
end
function c9879517.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function c9879517.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
function c9879517.thfilter(c)
	return (c:IsSetCard(0x676) or c:IsSetCard(0x3ead)) and c:IsAbleToHand()
end
function c9879517.fusfilter(c,e,tp,m,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x676)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end
function c9879517.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local loc=3
	if c:IsPreviousLocation(LOCATION_HAND) then
		loc=1
	elseif c:IsPreviousLocation(LOCATION_GRAVE) then
		loc=2
	end
	if chk==0 then
		if loc==1 then
			return Duel.IsExistingMatchingCard(c9879517.thfilter,tp,LOCATION_DECK,0,1,nil)
		elseif loc==2 then
			local mg=Duel.GetFusionMaterial(tp)
			return Duel.IsExistingMatchingCard(c9879517.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,tp)
		end
		return Duel.IsPlayerCanDraw(tp,1)
	end
	e:SetLabel(loc)
	if loc==1 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	elseif loc==2 then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	else
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	end
end
function c9879517.posop(e,tp,eg,ep,ev,re,r,rp)
	local loc=e:GetLabel()
	if loc==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,c9879517.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	elseif loc==2 then
		local mg=Duel.GetFusionMaterial(tp)
		local sg=Duel.GetMatchingGroup(c9879517.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,tp)
		if sg:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local tc=sg:Select(tp,1,1,nil):GetFirst()
			local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
			tc:SetMaterial(mat)
			Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			Duel.BreakEffect()
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			tc:CompleteProcedure()
		end
	else
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
