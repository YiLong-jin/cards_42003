--圣诞夜想曲的赠礼
function c10702020.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,10702020+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c10702020.cost)
	e1:SetTarget(c10702020.target)
	e1:SetOperation(c10702020.activate)
	c:RegisterEffect(e1)
end

function c10702020.pubfilter(c)
	return not c:IsPublic()
end

function c10702020.public(e,c)
	if not c:IsLocation(LOCATION_HAND) then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_PUBLIC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
end

function c10702020.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.IsExistingMatchingCard(
			c10702020.pubfilter,tp,LOCATION_HAND,0,1,c)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local tc=Duel.SelectMatchingCard(
		tp,c10702020.pubfilter,tp,LOCATION_HAND,
		0,1,1,c):GetFirst()
	if tc then
		c10702020.public(e,tc)
	end
end

function c10702020.spfilter(c,e,tp)
	return c:IsCode(46565218)
		and c:IsCanBeSpecialSummoned(
			e,0,tp,false,false,POS_FACEUP,1-tp)
end

function c10702020.santafilter(c)
	return c:IsFaceup() and c:IsCode(46565218)
end

function c10702020.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA)
		and not c:IsType(TYPE_XYZ)
end

function c10702020.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local loc=LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE
	if chk==0 then
		return Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0
			and Duel.IsExistingMatchingCard(
				c10702020.spfilter,tp,loc,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(
		0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
	Duel.SetOperationInfo(
		0,CATEGORY_DESTROY,nil,1,0,LOCATION_ONFIELD)
	Duel.SetOperationInfo(
		0,CATEGORY_DRAW,nil,0,tp,1)
end

function c10702020.desop(e,tp)
	local g=Duel.GetMatchingGroup(
		Card.IsDestructable,tp,
		LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local sg=g:Select(tp,1,1,nil)
	Duel.Destroy(sg,REASON_EFFECT)
end

function c10702020.drawop(e,tp)
	if Duel.Draw(tp,1,REASON_EFFECT)>0 then
		local tc=Duel.GetOperatedGroup():GetFirst()
		if tc and tc:IsLocation(LOCATION_HAND) then
			c10702020.public(e,tc)
		end
	end
end

function c10702020.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()

	--超量自肃
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c10702020.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)

	--特殊召唤撒旦老人
	if Duel.GetLocationCount(
		1-tp,LOCATION_MZONE,tp)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(
		tp,aux.NecroValleyFilter(c10702020.spfilter),
		tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,
		0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(
		tc,0,tp,1-tp,false,false,POS_FACEUP)==0 then
		return
	end

	--两个效果全部适用
	if Duel.IsExistingMatchingCard(
		c10702020.santafilter,tp,0,LOCATION_MZONE,1,nil) then
		c10702020.desop(e,tp)
		c10702020.drawop(e,tp)
		return
	end

	--选择其中一个效果
	local b1=Duel.IsExistingMatchingCard(
		Card.IsDestructable,tp,
		LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	local b2=Duel.IsPlayerCanDraw(tp,1)

	if b1 and b2 then
		local op=Duel.SelectOption(
			tp,aux.Stringid(10702020,0),
			aux.Stringid(10702020,1))
		if op==0 then
			c10702020.desop(e,tp)
		else
			c10702020.drawop(e,tp)
		end
	elseif b1 then
		c10702020.desop(e,tp)
	elseif b2 then
		c10702020.drawop(e,tp)
	end
end