-- 快楽の園の浄玻璃
function c10701987.initial_effect(c)
	-- ① 复制自己墓地1张反击陷阱卡发动时的效果
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,10701987+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c10701987.copycon)
	e1:SetCost(c10701987.copycost)
	e1:SetTarget(c10701987.copytarget(EVENT_CHAINING))
	e1:SetOperation(c10701987.copyop)
	c:RegisterEffect(e1)

	-- 与《恐啡肽狂龙逆转》一致，各个发动时点共用①的次数
	local events={
		EVENT_FREE_CHAIN,
		EVENT_SUMMON,
		EVENT_FLIP_SUMMON,
		EVENT_SPSUMMON,
		EVENT_TO_HAND,
		EVENT_ATTACK_ANNOUNCE
	}
	for _,event in ipairs(events) do
		local ex=e1:Clone()
		ex:SetCode(event)
		ex:SetTarget(c10701987.copytarget(event))
		if event==EVENT_FREE_CHAIN then
			ex:SetHintTiming(TIMING_BATTLE_END,TIMING_BATTLE_START+TIMING_BATTLE_END)
		end
		c:RegisterEffect(ex)
	end

	-- ② 除外墓地的这张卡，从卡组把1张反击陷阱卡送去墓地
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,10701988)
	e2:SetHintTiming(TIMINGS_CHECK_MONSTER+TIMING_CHAIN_END+TIMING_END_PHASE)
	e2:SetCost(c10701987.gycost)
	e2:SetTarget(c10701987.gytg)
	e2:SetOperation(c10701987.gyop)
	c:RegisterEffect(e2)
end

function c10701987.darkfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK)
		and c:GetBaseAttack()==2800
end

function c10701987.copycon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(
		c10701987.darkfilter,tp,LOCATION_MZONE,0,1,nil)
end

function c10701987.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if not Duel.CheckLPCost(tp,1000) then return false end
		-- 本卡正常发动时才设置标记，复制检查跳过代价时不会设置
		e:SetLabel(1)
		return true
	end
	Duel.PayLPCost(tp,1000)
end

function c10701987.copyfilter(c,event)
	if not (c:IsType(TYPE_TRAP) and c:IsType(TYPE_COUNTER)) then
		return false
	end
	local te=c:CheckActivateEffect(false,true,false)
	return te and te:GetCode()==event
end

function c10701987.copytarget(event)
	return function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
		if chkc then
			local te=e:GetLabelObject()
			if not te then return false end
			local tg=te:GetTarget()
			return tg and tg(e,tp,eg,ep,ev,re,r,rp,0,chkc)
		end

		if chk==0 then
			-- 检查墓地卡之前先清除标记，阻止复制效果递归
			if e:GetLabel()==0 then return false end
			e:SetLabel(0)
			return Duel.IsExistingTarget(
				c10701987.copyfilter,tp,LOCATION_GRAVE,0,1,nil,event)
		end

		e:SetLabel(0)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
		local g=Duel.SelectTarget(
			tp,c10701987.copyfilter,tp,LOCATION_GRAVE,0,1,1,nil,event)
		local tc=g:GetFirst()
		local te,ceg,cep,cev,cre,cr,crp=tc:CheckActivateEffect(false,true,true)

		-- 墓地卡保留效果关联，被复制效果可以另选自己的对象
		Duel.ClearTargetCard()
		tc:CreateEffectRelation(e)
		e:SetProperty(te:GetProperty())

		local tg=te:GetTarget()
		if tg then
			tg(e,tp,ceg,cep,cev,cre,cr,crp,1)
		end

		te:SetLabelObject(e:GetLabelObject())
		e:SetLabelObject(te)
		Duel.ClearOperationInfo(0)
	end
end

function c10701987.copyop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end

	local tc=te:GetHandler()
	if not tc:IsRelateToEffect(e) or not tc:IsType(TYPE_COUNTER) then
		return
	end

	e:SetLabelObject(te:GetLabelObject())
	local op=te:GetOperation()
	if op then
		op(e,tp,eg,ep,ev,re,r,rp)
	end
end

function c10701987.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

function c10701987.gyfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsType(TYPE_COUNTER)
		and c:IsAbleToGrave()
end

function c10701987.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(
			c10701987.gyfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end

function c10701987.gyop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(
		tp,c10701987.gyfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end