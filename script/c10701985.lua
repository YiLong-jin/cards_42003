-- 最终的审判
function c10701985.initial_effect(c)
	-- 永续魔法的卡片发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- ① 自己为发动反击陷阱卡而支付的基本分变为0
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_LPCOST_CHANGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_SZONE)
	e1:SetTargetRange(1,0)
	e1:SetValue(c10701985.lpcost)
	c:RegisterEffect(e1)

	-- ② 自己回合，原本攻击力2800的暗属性怪兽特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10701985,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c10701985.condition)
	e2:SetTarget(c10701985.target)
	e2:SetOperation(c10701985.operation)
	c:RegisterEffect(e2)
end

function c10701985.lpcost(e,re,rp,val)
	if re and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and re:GetHandler():IsType(TYPE_COUNTER) then
		return 0
	end
	return val
end

function c10701985.summonfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK)
		and c:GetBaseAttack()==2800
end

function c10701985.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp
		and eg:IsExists(c10701985.summonfilter,1,nil)
end

function c10701985.cansummon(c,e,tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- 第一项检查的是卡组·墓地中的攻击力
function c10701985.monsterfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_DARK)
		and c:GetAttack()==2800
		and (c:IsAbleToHand() or c10701985.cansummon(c,e,tp))
end

function c10701985.options(e,tp,filter)
	local first=Duel.GetFlagEffect(tp,10701985)==0
		and Duel.IsExistingMatchingCard(filter,tp,
			LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	local second=Duel.GetFlagEffect(tp,110701985)==0
		and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,
			0,LOCATION_ONFIELD,1,nil)
	return first,second
end

function c10701985.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local first,second=c10701985.options(e,tp,c10701985.monsterfilter)
		return first or second
	end
end

function c10701985.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end

	local filter=aux.NecroValleyFilter(c10701985.monsterfilter)
	local first,second=c10701985.options(e,tp,filter)
	if not first and not second then return end

	-- 只有一项可用时，直接处理该项
	local usefirst=first
	if first and second then
		usefirst=Duel.SelectOption(tp,
			aux.Stringid(10701985,1),aux.Stringid(10701985,2))==0
	end

	if usefirst then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
		local tc=Duel.SelectMatchingCard(tp,filter,tp,
			LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
		if not tc then return end

		-- 加入手卡和特殊召唤共用第一项的记录
		Duel.RegisterFlagEffect(tp,10701985,RESET_PHASE+PHASE_END,0,1)
		local tohand=tc:IsAbleToHand()
		if tohand and c10701985.cansummon(tc,e,tp) then
			tohand=Duel.SelectOption(tp,
				aux.Stringid(10701985,3),aux.Stringid(10701985,4))==0
		end
		if tohand then
			if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
				Duel.ConfirmCards(1-tp,tc)
			end
		else
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	else
		-- 处理时选对方场上的卡，不取对象
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,
			0,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()==0 then return end
		Duel.RegisterFlagEffect(tp,110701985,RESET_PHASE+PHASE_END,0,1)
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end