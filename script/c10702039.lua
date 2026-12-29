--R－ACEクロスレスポンダー
function c10702039.initial_effect(c)
	--连接召唤
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,nil,2,2,c10702039.lcheck)
	--①连接召唤成功时检索·回收
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10702039,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,10702039)
	e1:SetCondition(c10702039.thcon)
	e1:SetTarget(c10702039.thtg)
	e1:SetOperation(c10702039.thop)
	c:RegisterEffect(e1)
	--②记录连接端怪兽被解放
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_RELEASE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c10702039.regcon)
	e2:SetOperation(c10702039.regop)
	c:RegisterEffect(e2)
	--②特殊召唤消防栓
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10702039,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_CUSTOM+10702039)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,10702039+100)
	e3:SetTarget(c10702039.sptg)
	e3:SetOperation(c10702039.spop)
	c:RegisterEffect(e3)
end

--连接素材条件
function c10702039.lcheck(g,lc)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x18b)
end

--①连接召唤成功
function c10702039.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

--①检索对象
function c10702039.thfilter(c)
	return c:IsSetCard(0x18b)
		and c:IsType(TYPE_MONSTER)
		and c:IsRace(RACE_WARRIOR)
		and c:IsAbleToHand()
end

--①发动条件
function c10702039.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(
			c10702039.thfilter,tp,
			LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,
		nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

--①检索·回收处理
function c10702039.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,
		aux.NecroValleyFilter(c10702039.thfilter),
		tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--②判断被解放怪兽原本所在区域
function c10702039.cfilter(c,tp,zone)
	if not c:IsPreviousLocation(LOCATION_MZONE) then
		return false
	end
	local seq=c:GetPreviousSequence()
	if c:IsPreviousControler(1-tp) then
		seq=seq+16
	end
	return bit.extract(zone,seq)~=0
end

--②连接端有怪兽被解放
function c10702039.regcon(e,tp,eg,ep,ev,re,r,rp)
	local zone=e:GetHandler():GetLinkedZone()
	return eg:IsExists(c10702039.cfilter,1,nil,tp,zone)
end

--②记录事件并另开连锁
function c10702039.regop(e,tp,eg,ep,ev,re,r,rp)
	Duel.RaiseSingleEvent(e:GetHandler(),
		EVENT_CUSTOM+10702039,e,0,tp,0,0)
end

--②消防栓筛选
function c10702039.spfilter(c,e,tp)
	return c:IsCode(37617348)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

--②特殊召唤发动条件
function c10702039.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(
				c10702039.spfilter,tp,
				LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,
				0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,
		nil,1,tp,
		LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end

--②特殊召唤处理
function c10702039.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then
		return
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,
		aux.NecroValleyFilter(c10702039.spfilter),
		tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,
		0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end