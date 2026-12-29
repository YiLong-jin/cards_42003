--Evil★Twin ハイジャック
function c10702025.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL+CATEGORY_DRAW+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,10702025+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c10702025.cost)
	e1:SetTarget(c10702025.target)
	e1:SetOperation(c10702025.activate)
	c:RegisterEffect(e1)
end

--解放邪恶★双子怪兽
function c10702025.cfilter(c,tp)
	return c:IsSetCard(0x2151)
		and c:IsControler(tp)
		and c:IsLocation(LOCATION_MZONE)
		and Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0
end

function c10702025.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.CheckReleaseGroup(tp,c10702025.cfilter,1,nil,tp)
	end
	local g=Duel.SelectReleaseGroup(tp,c10702025.cfilter,1,1,nil,tp)
	local tc=g:GetFirst()
	local label=0

	--记录解放怪兽的字段
	if tc:IsSetCard(0x152) then
		label=label+1
	end
	if tc:IsSetCard(0x153) then
		label=label+2
	end
	e:SetLabel(label)
	Duel.Release(g,REASON_COST)
end

--控制权夺取对象
function c10702025.filter(c)
	return c:IsFaceup() and c:IsControlerCanBeChanged(true)
end

function c10702025.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_MZONE)
			and chkc:IsControler(1-tp)
			and c10702025.filter(chkc)
	end
	if chk==0 then
		return Duel.IsExistingTarget(c10702025.filter,
			tp,0,LOCATION_MZONE,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
	local g=Duel.SelectTarget(tp,c10702025.filter,
		tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)

	local label=e:GetLabel()
	if label==1 or label==3 then
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	end
	if label==2 or label==3 then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,LOCATION_ONFIELD)
	end
end

function c10702025.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	local label=e:GetLabel()

	--直到下个回合结束时得到控制权
	if not tc or not tc:IsRelateToEffect(e) then return end
	if Duel.GetControl(tc,tp,PHASE_END,2)==0 then return end

	Duel.BreakEffect()

	--姬丝基勒：抽1张卡
	if label==1 or label==3 then
		Duel.Draw(tp,1,REASON_EFFECT)
	end

	--璃拉：破坏场上1张卡
	if label==2 or label==3 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local g=Duel.SelectMatchingCard(tp,aux.TRUE,
			tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then
			Duel.Destroy(g,REASON_EFFECT)
		end
	end
end