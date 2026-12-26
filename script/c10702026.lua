--ディメンション・サモン
function c10702026.initial_effect(c)
	--①检索LV怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,10702026+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c10702026.thtg)
	e1:SetOperation(c10702026.thop)
	c:RegisterEffect(e1)

	--②手卡交换
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,10702027)
	e2:SetCondition(c10702026.drcon)
	e2:SetCost(c10702026.drcost)
	e2:SetTarget(c10702026.drtg)
	e2:SetOperation(c10702026.drop)
	c:RegisterEffect(e2)
end

--①检索LV怪兽
function c10702026.thfilter(c)
	return c:IsSetCard(0x41)
		and c:IsType(TYPE_MONSTER)
		and c:IsAbleToHand()
end

function c10702026.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(c10702026.thfilter,
			tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function c10702026.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c10702026.thfilter,
		tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--②送去墓地的回合不能发动
function c10702026.drcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetTurnID()~=Duel.GetTurnCount()
end

--除外这张卡作为代价
function c10702026.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

--可以回到卡组的LV怪兽
function c10702026.tdfilter(c)
	return c:IsSetCard(0x41)
		and c:IsType(TYPE_MONSTER)
		and c:IsAbleToDeck()
end

function c10702026.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsPlayerCanDraw(tp,1)
			and Duel.IsExistingMatchingCard(c10702026.tdfilter,
				tp,LOCATION_HAND,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end

function c10702026.drop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(c10702026.tdfilter,
		tp,LOCATION_HAND,0,nil)
	local ct=g:GetCount()
	if ct==0 then return end

	--选择任意数量的LV怪兽，至少1张
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=g:Select(tp,1,ct,nil)
	Duel.ConfirmCards(1-tp,sg)

	--返回卡组最下面
	Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_EFFECT)

	--计算实际回到卡组的数量
	local ct2=sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)
	if ct2>0 then
		Duel.BreakEffect()
		Duel.Draw(tp,ct2+1,REASON_EFFECT)
	end
end