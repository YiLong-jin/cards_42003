--オペラモルフの試着部屋
function c10702024.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,10702024+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c10702024.cost)
	e1:SetTarget(c10702024.target)
	e1:SetOperation(c10702024.activate)
	c:RegisterEffect(e1)
end

--支付800基本分
function c10702024.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckLPCost(tp,800) end
	Duel.PayLPCost(tp,800)
end

--剧化魔融合怪兽
function c10702024.fusfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x7c2)
		and c:IsType(TYPE_FUSION)
end

--卡组最下面的6张卡
function c10702024.bottomfilter(c)
	return c:GetSequence()<6
end

--通常怪兽
function c10702024.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsType(TYPE_NORMAL)
end

--发动条件
function c10702024.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=6
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end

--效果处理
function c10702024.activate(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<6 then return end

	local op=0

	--存在剧化魔融合怪兽时，可以选择从卡组下面翻开
	if Duel.IsExistingMatchingCard(c10702024.fusfilter,
		tp,LOCATION_MZONE,0,1,nil) then
		op=Duel.SelectOption(tp,
			aux.Stringid(10702024,0),
			aux.Stringid(10702024,1))
	end

	local g

	--从卡组上面或下面翻开6张卡
	if op==0 then
		Duel.ConfirmDecktop(tp,6)
		g=Duel.GetDecktopGroup(tp,6)
	else
		g=Duel.GetMatchingGroup(c10702024.bottomfilter,
			tp,LOCATION_DECK,0,nil)
		Duel.ConfirmCards(tp,g)
		Duel.ConfirmCards(1-tp,g)
	end

	--筛选通常怪兽
	local tg=g:Filter(c10702024.tgfilter,nil)

	--剩余卡片
	local rg=g:Clone()
	rg:Sub(tg)

	--将通常怪兽全部送去墓地，不洗切卡组
	if tg:GetCount()>0 then
		Duel.DisableShuffleCheck()
		Duel.SendtoGrave(tg,REASON_EFFECT)
	end

	rg=rg:Filter(Card.IsLocation,nil,LOCATION_DECK)
	local ct=rg:GetCount()
	if ct==0 then return end

	--选择剩余卡片返回卡组上面或下面
	local sel=Duel.SelectOption(tp,
		aux.Stringid(10702024,2),
		aux.Stringid(10702024,3))

	--将剩余卡片集中到卡组最上面
	local tc=rg:GetFirst()
	while tc do
		Duel.MoveSequence(tc,SEQ_DECKTOP)
		tc=rg:GetNext()
	end

	--由玩家自由排列顺序
	if ct>1 then
		Duel.SortDecktop(tp,tp,ct)
	end

	--选择返回卡组下面时，保持排列顺序移动
	if sel==1 then
		for i=1,ct do
			local bg=Duel.GetDecktopGroup(tp,1)
			local bc=bg:GetFirst()
			if bc then
				Duel.MoveSequence(bc,SEQ_DECKBOTTOM)
			end
		end
	end
end