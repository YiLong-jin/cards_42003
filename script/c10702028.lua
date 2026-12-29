--強制閉幕－バイバイ！
function c10702028.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c10702028.cost)
	e1:SetOperation(c10702028.activate)
	c:RegisterEffect(e1)
end

--幻想魔族怪兽
function c10702028.cfilter(c,tp)
	return c:IsRace(RACE_ILLUSION)
		and c:IsControler(tp)
		and c:IsLocation(LOCATION_MZONE)
end

--解放1只幻想魔族怪兽作为代价
function c10702028.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.CheckReleaseGroup(tp,c10702028.cfilter,1,nil,tp)
	end
	local g=Duel.SelectReleaseGroup(tp,c10702028.cfilter,1,1,nil,tp)
	Duel.Release(g,REASON_COST)
end

--注册结束阶段处理
function c10702028.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetOperation(c10702028.rmop)
	Duel.RegisterEffect(e1,tp)
end

--这个回合没有攻击宣言的怪兽
function c10702028.rmfilter(c)
	return c:GetAttackAnnouncedCount()==0
		and c:IsAbleToRemove()
end

--结束阶段全部除外
function c10702028.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(c10702028.rmfilter,
		tp,0,LOCATION_MZONE,nil)
	if g:GetCount()>0 then
		Duel.Hint(HINT_CARD,0,10702028)
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
	e:Reset()
end