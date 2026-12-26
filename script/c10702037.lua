--ASSIST！
function c10702037.initial_effect(c)
	--卡的发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	--①救援ACE队怪兽被解放时特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10702037,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_RELEASE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,10702037)
	e2:SetCondition(c10702037.spcon)
	e2:SetTarget(c10702037.sptg)
	e2:SetOperation(c10702037.spop)
	c:RegisterEffect(e2)
	--②魔法·陷阱效果无效
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10702037,1))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,10702038)
	e3:SetCondition(c10702037.discon)
	e3:SetCost(c10702037.discost)
	e3:SetTarget(c10702037.distg)
	e3:SetOperation(c10702037.disop)
	c:RegisterEffect(e3)
end

--①被解放的救援ACE队怪兽
function c10702037.cfilter(c,tp)
	if not c:IsPreviousControler(tp) then return false end
	if c:IsPreviousLocation(LOCATION_HAND) then
		return c:IsSetCard(0x18b)
			and c:IsType(TYPE_MONSTER)
	elseif c:IsPreviousLocation(LOCATION_MZONE) then
		return c:IsPreviousSetCard(0x18b)
	end
	return false
end

--①发动条件
function c10702037.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c10702037.cfilter,1,nil,tp)
end

--记录被解放怪兽的卡名
function c10702037.getcodes(eg,tp)
	local g=eg:Filter(c10702037.cfilter,nil,tp)
	local codes={}
	for tc in aux.Next(g) do
		local code1,code2
		if tc:IsPreviousLocation(LOCATION_MZONE) then
			code1,code2=tc:GetPreviousCodeOnField()
		else
			code1,code2=tc:GetCode()
		end
		if code1 and code1~=0 then
			table.insert(codes,code1)
		end
		if code2 and code2~=0 then
			table.insert(codes,code2)
		end
	end
	return codes
end

--①特殊召唤对象
function c10702037.spfilter(c,e,tp,...)
	return c:IsSetCard(0x18b)
		and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and not c:IsCode(...)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

--①特殊召唤发动处理
function c10702037.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local codes=c10702037.getcodes(eg,tp)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(
				aux.NecroValleyFilter(c10702037.spfilter),
				tp,LOCATION_GRAVE+LOCATION_REMOVED,0,
				1,nil,e,tp,table.unpack(codes))
	end
	--保存发动时被解放怪兽的卡名
	e:SetLabel(table.unpack(codes))
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,
		nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end

--①特殊召唤效果处理
function c10702037.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e)
		or not c:IsFaceup()
		or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then
		return
	end
	local codes={e:GetLabel()}
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,
		aux.NecroValleyFilter(c10702037.spfilter),
		tp,LOCATION_GRAVE+LOCATION_REMOVED,0,
		1,1,nil,e,tp,table.unpack(codes))
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--②指定种族的救援ACE队怪兽
function c10702037.racefilter(c,race)
	return c:IsFaceup()
		and c:IsSetCard(0x18b)
		and c:IsRace(race)
end

--②魔法·陷阱效果无效的发动条件
function c10702037.discon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
		and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
		and Duel.IsChainDisablable(ev)
		and Duel.IsExistingMatchingCard(
			c10702037.racefilter,tp,
			LOCATION_MZONE,0,1,nil,RACE_WARRIOR)
		and Duel.IsExistingMatchingCard(
			c10702037.racefilter,tp,
			LOCATION_MZONE,0,1,nil,RACE_MACHINE)
end

--②解放对象
function c10702037.relfilter(c,tp)
	return c:IsSetCard(0x18b)
		and c:IsLocation(LOCATION_MZONE)
		and c:IsControler(tp)
end

--②解放1只救援ACE队怪兽作为代价
function c10702037.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.CheckReleaseGroup(
			tp,c10702037.relfilter,1,nil,tp)
	end
	local g=Duel.SelectReleaseGroup(
		tp,c10702037.relfilter,1,1,nil,tp)
	Duel.Release(g,REASON_COST)
end

--②无效效果
function c10702037.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end

--②效果处理
function c10702037.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		Duel.NegateEffect(ev)
	end
end