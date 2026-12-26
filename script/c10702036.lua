--阻まれし者の矛盾
function c10702036.initial_effect(c)
	--允许放置矛盾指示物
	c:EnableCounterPermit(0x536)
	--卡的发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c10702036.acttg)
	c:RegisterEffect(e1)
	--①破坏怪兽、抽卡、放置指示物
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10702036,0))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c10702036.destg)
	e2:SetOperation(c10702036.desop)
	c:RegisterEffect(e2)
	--②矛盾指示物达到3个时强制发动
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10702036,3))
	e3:SetCategory(CATEGORY_REMOVE+CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_ADD_COUNTER+0x536)
	e3:SetCondition(c10702036.discon)
	e3:SetTarget(c10702036.distg)
	e3:SetOperation(c10702036.disop)
	c:RegisterEffect(e3)
end

--矛盾指示物声明
c10702036.mentioned_counter={
	[0x536]=true
}

--攻击力高于守备力的表侧守备表示怪兽
function c10702036.filter1(c)
	return c:IsPosition(POS_FACEUP_DEFENSE)
		and c:GetAttack()>c:GetDefense()
end

--守备力高于攻击力的攻击表示怪兽
function c10702036.filter2(c)
	return c:IsPosition(POS_FACEUP_ATTACK)
		and not c:IsType(TYPE_LINK)
		and c:GetDefense()>c:GetAttack()
end

--陷阱卡发动时可以同时使用①效果
function c10702036.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if c10702036.destg(e,tp,eg,ep,ev,re,r,rp,0)
		and Duel.SelectYesNo(tp,aux.Stringid(10702036,0)) then
		e:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_COUNTER)
		e:SetOperation(c10702036.desop)
		c10702036.destg(e,tp,eg,ep,ev,re,r,rp,1)
	else
		e:SetCategory(0)
		e:SetOperation(nil)
	end
end

--①发动条件及选项选择
function c10702036.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local b1=Duel.IsExistingMatchingCard(
		c10702036.filter1,tp,
		LOCATION_MZONE,LOCATION_MZONE,1,nil)
	local b2=Duel.IsExistingMatchingCard(
		c10702036.filter2,tp,
		LOCATION_MZONE,LOCATION_MZONE,1,nil)
	if chk==0 then
		return (b1 or b2)
			and Duel.IsPlayerCanDraw(tp,1)
			and c:GetFlagEffect(10702036)==0
	end
	--每张卡每回合只能使用1次
	c:RegisterFlagEffect(10702036,
		RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	--选择效果
	local op
	if b1 and b2 then
		op=Duel.SelectOption(tp,
			aux.Stringid(10702036,1),
			aux.Stringid(10702036,2))
	elseif b1 then
		op=0
		Duel.SelectOption(tp,aux.Stringid(10702036,1))
	else
		op=1
		Duel.SelectOption(tp,aux.Stringid(10702036,2))
	end
	e:SetLabel(op)
	--向对方公开选择的效果
	Duel.Hint(HINT_OPSELECTED,1-tp,
		aux.Stringid(10702036,op+1))
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,
		nil,1,PLAYER_ALL,LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

--①效果处理
function c10702036.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e)
		or not c:IsFaceup() then return end
	local op=e:GetLabel()
	local f
	if op==0 then
		f=c10702036.filter1
	else
		f=c10702036.filter2
	end
	--不取对象选择怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,f,tp,
		LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	if g:GetCount()>0 then
		Duel.HintSelection(g)
		--破坏成功后抽1张
		if Duel.Destroy(g,REASON_EFFECT)>0
			and Duel.Draw(tp,1,REASON_EFFECT)>0 then
			Duel.BreakEffect()
			--那之后放置1个矛盾指示物
			if c:IsRelateToEffect(e) and c:IsFaceup() then
				c:AddCounter(0x536,1)
			end
		end
	end
end

--②指示物数量变为3
function c10702036.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsFaceup()
		and c:IsLocation(LOCATION_SZONE)
		and c:GetCounter(0x536)==3
		and ev>0
end

--②发动处理
function c10702036.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,
		e:GetHandler(),1,0,0)
end

--②除外自身并无效对方全部表侧表示卡
function c10702036.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e)
		or not c:IsFaceup() then return end
	if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)==0 then
		return
	end
	local g=Duel.GetMatchingGroup(
		aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	local tc=g:GetFirst()
	while tc do
		--卡的效果无效化
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		--已发动的效果无效化处理
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		--陷阱怪兽的无效化处理
		if tc:IsType(TYPE_TRAPMONSTER) then
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
		tc=g:GetNext()
	end
end