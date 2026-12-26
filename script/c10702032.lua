--妖精獣のホーン
function c10702032.initial_effect(c)
	--装备魔法的发动
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c10702032.eqtg)
	e1:SetOperation(c10702032.eqop)
	c:RegisterEffect(e1)
	--装备限制
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	--①选择效果并回复1000基本分
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10702032,0))
	e3:SetCategory(CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,10702032)
	e3:SetTarget(c10702032.efftg)
	e3:SetOperation(c10702032.effop)
	c:RegisterEffect(e3)
	--②攻击力上升700
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(700)
	c:RegisterEffect(e4)
	--②守备力上升700
	local e5=e4:Clone()
	e5:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e5)
	--③结束阶段回收
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(10702032,5))
	e6:SetCategory(CATEGORY_TOHAND)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_PHASE+PHASE_END)
	e6:SetRange(LOCATION_GRAVE)
	e6:SetCountLimit(1,10702033)
	e6:SetCondition(c10702032.thcon)
	e6:SetTarget(c10702032.thtg)
	e6:SetOperation(c10702032.thop)
	c:RegisterEffect(e6)
end

--装备对象
function c10702032.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_MZONE)
			and chkc:IsFaceup()
	end
	if chk==0 then
		return Duel.IsExistingTarget(Card.IsFaceup,tp,
			LOCATION_MZONE,LOCATION_MZONE,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,
		LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,
		e:GetHandler(),1,0,0)
end

function c10702032.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e)
		and tc:IsRelateToEffect(e)
		and tc:IsFaceup() then
		Duel.Equip(tp,c,tc)
	end
end

--①场地魔法卡筛选
function c10702032.ffilter(c,tp)
	return c:IsType(TYPE_FIELD)
		and not c:IsForbidden()
		and c:CheckUniqueOnField(tp)
end

--①发动及效果选择
function c10702032.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler():GetEquipTarget()
	local b1=tc and tc:IsFaceup()
		and tc:IsLevelAbove(1)
	local b2=Duel.IsExistingMatchingCard(
		c10702032.ffilter,tp,LOCATION_GRAVE,0,1,nil,tp)
	if chk==0 then
		return tc~=nil and (b1 or b2)
	end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,
			aux.Stringid(10702032,1),
			aux.Stringid(10702032,2))
	elseif b1 then
		op=0
		Duel.SelectOption(tp,aux.Stringid(10702032,1))
	else
		op=1
		Duel.SelectOption(tp,aux.Stringid(10702032,2))
	end
	e:SetLabel(op)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1000)
end

--①效果处理
function c10702032.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e)
		or not c:IsFaceup() then return end
	local op=e:GetLabel()
	local success=false
	if op==0 then
		--装备怪兽等级上升或下降1星
		local tc=c:GetEquipTarget()
		if not tc or not tc:IsFaceup()
			or not tc:IsLevelAbove(1) then return end
		local lv=tc:GetLevel()
		local val=1
		if lv>1 then
			local sel=Duel.SelectOption(tp,
				aux.Stringid(10702032,3),
				aux.Stringid(10702032,4))
			if sel==1 then val=-1 end
		end
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(val)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		success=tc:GetLevel()~=lv
	else
		--从墓地放置场地魔法卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local g=Duel.SelectMatchingCard(tp,
			c10702032.ffilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
		local fc=g:GetFirst()
		if fc then
			local old=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
			if old then
				Duel.SendtoGrave(old,REASON_RULE)
				Duel.BreakEffect()
			end
			success=Duel.MoveToField(fc,tp,tp,
				LOCATION_FZONE,POS_FACEUP,true)
		end
	end
	--那之后，回复1000基本分
	if success then
		Duel.BreakEffect()
		Duel.Recover(tp,1000,REASON_EFFECT)
	end
end

--③自己的场地区域有卡存在
function c10702032.thcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFieldCard(tp,LOCATION_FZONE,0)~=nil
end

--③回收目标
function c10702032.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return e:GetHandler():IsAbleToHand()
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,
		e:GetHandler(),1,0,0)
end

--③回收处理
function c10702032.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	end
end