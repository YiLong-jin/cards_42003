--妖精獣 ユニコーン
function c10702030.initial_effect(c)
	aux.AddCodeList(c,25862681)
	--①从手卡·墓地特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,10702030)
	e1:SetCondition(c10702030.spcon)
	e1:SetCost(c10702030.spcost)
	e1:SetTarget(c10702030.sptg)
	e1:SetOperation(c10702030.spop)
	c:RegisterEffect(e1)
	--②不会被对方效果破坏
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetCondition(c10702030.procon)
	e2:SetValue(c10702030.indval)
	c:RegisterEffect(e2)
	--②不能被对方效果除外
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_REMOVE)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,1)
	e3:SetCondition(c10702030.procon)
	e3:SetTarget(c10702030.rmlimit)
	c:RegisterEffect(e3)
	--③回收自身或特殊召唤
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_HAND)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,10702031)
	e4:SetCondition(c10702030.thcon)
	e4:SetTarget(c10702030.thtg)
	e4:SetOperation(c10702030.thop)
	c:RegisterEffect(e4)
end

--①场上·墓地存在古代妖精龙
function c10702030.afdfilter(c)
	return c:IsCode(25862681)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end

function c10702030.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(c10702030.afdfilter,
		tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
end

--丢弃自身
function c10702030.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end

--古代妖精龙及有其卡名记述的怪兽
function c10702030.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER)
		and (c:IsCode(25862681) or aux.IsCodeListed(c,25862681))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function c10702030.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(c10702030.spfilter,
				tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,
		tp,LOCATION_HAND+LOCATION_GRAVE)
end

function c10702030.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,c10702030.spfilter,
		tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--②自己场上存在龙族同调怪兽
function c10702030.synfilter(c)
	return c:IsFaceup()
		and c:IsRace(RACE_DRAGON)
		and c:IsType(TYPE_SYNCHRO)
end

function c10702030.procon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.IsExistingMatchingCard(c10702030.synfilter,
		tp,LOCATION_MZONE,0,1,nil)
end

--对方效果破坏耐性
function c10702030.indval(e,re,rp)
	return rp~=e:GetHandlerPlayer()
end

--对方效果除外耐性
function c10702030.rmlimit(e,c,rp,r,re)
	return c:IsControler(e:GetHandlerPlayer())
		and c:IsLocation(LOCATION_MZONE)
		and r&REASON_EFFECT~=0
end

--③装备魔法卡加入自己手卡
function c10702030.thfilter(c,tp)
	return c:IsControler(tp)
		and c:IsLocation(LOCATION_HAND)
		and c:IsType(TYPE_SPELL)
		and c:IsType(TYPE_EQUIP)
end

function c10702030.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c10702030.thfilter,1,nil,tp)
end

function c10702030.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local b1=c:IsAbleToHand()
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	if chk==0 then return b1 or b2 end
	if b1 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
	end
	if b2 then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	end
end

function c10702030.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end

	local b1=c:IsAbleToHand()
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)

	if not b1 and not b2 then return end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,1190,1152)
	elseif b2 then
		op=1
	end

	if op==0 then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	else
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end