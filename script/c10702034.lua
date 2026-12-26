--忍虫 土蜘蛛
function c10702034.initial_effect(c)
	--①召唤·特殊召唤成功时融合召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10702034,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,10702034)
	e1:SetTarget(c10702034.fustg)
	e1:SetOperation(c10702034.fusop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	--②作为发动代价被解放
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10702034,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_RELEASE)
	e3:SetCountLimit(1,10702035)
	e3:SetCondition(c10702034.relcon)
	e3:SetTarget(c10702034.sptg)
	e3:SetOperation(c10702034.spop)
	c:RegisterEffect(e3)
	--②作为发动代价送去墓地
	local e4=e3:Clone()
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCondition(c10702034.tgcon)
	c:RegisterEffect(e4)
end

--①融合素材筛选
function c10702034.matfilter(c)
	return c:IsType(TYPE_MONSTER)
		and c:IsCanBeFusionMaterial()
		and c:IsAbleToDeck()
end

function c10702034.matfilter2(c,e)
	return c10702034.matfilter(c)
		and not c:IsImmuneToEffect(e)
end

--「忍者」融合怪兽筛选
function c10702034.fusfilter(c,e,tp,mg,f,chkf)
	return c:IsSetCard(0x2b)
		and c:IsType(TYPE_FUSION)
		and (not f or f(c))
		and c:IsCanBeSpecialSummoned(
			e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(mg,nil,chkf)
end

--①发动条件
function c10702034.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local mg=Duel.GetMatchingGroup(
			c10702034.matfilter,tp,
			LOCATION_MZONE+LOCATION_GRAVE,0,nil)
		local res=Duel.IsExistingMatchingCard(
			c10702034.fusfilter,tp,
			LOCATION_EXTRA,0,1,nil,e,tp,mg,nil,chkf)
		--兼容连锁素材
		if not res then
			local ce=Duel.GetChainMaterial(tp)
			if ce then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				res=Duel.IsExistingMatchingCard(
					c10702034.fusfilter,tp,
					LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,
		nil,1,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,
		nil,1,tp,LOCATION_MZONE+LOCATION_GRAVE)
end

--①融合召唤处理
function c10702034.fusop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	--取得场上·墓地可以使用的融合素材
	local mg=Duel.GetMatchingGroup(
		aux.NecroValleyFilter(c10702034.matfilter2),tp,
		LOCATION_MZONE+LOCATION_GRAVE,0,nil,e)
	local sg1=Duel.GetMatchingGroup(
		c10702034.fusfilter,tp,
		LOCATION_EXTRA,0,nil,e,tp,mg,nil,chkf)
	--兼容连锁素材
	local ce=Duel.GetChainMaterial(tp)
	local mg2=nil
	local sg2=nil
	if ce then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		sg2=Duel.GetMatchingGroup(
			c10702034.fusfilter,tp,
			LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2 and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then
			sg:Merge(sg2)
		end
		--选择融合怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		if not tc then return end
		if sg1:IsContains(tc)
			and (not sg2 or not sg2:IsContains(tc)
			or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			--选择融合素材
			local mat=Duel.SelectFusionMaterial(
				tp,tc,mg,nil,chkf)
			if not mat or mat:GetCount()==0 then return end
			tc:SetMaterial(mat)
			--确认里侧表示的融合素材
			local fd=mat:Filter(Card.IsFacedown,nil)
			if fd:GetCount()>0 then
				Duel.ConfirmCards(1-tp,fd)
			end
			local fg=mat:Filter(Card.IsFaceup,nil)
			if fg:GetCount()>0 then
				Duel.HintSelection(fg)
			end
			--融合素材回到持有者卡组
			Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,
				REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			Duel.BreakEffect()
			--正规融合召唤
			if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,
				tp,tp,false,false,POS_FACEUP)>0 then
				tc:CompleteProcedure()
			end
		else
			--连锁素材处理
			local mat2=Duel.SelectFusionMaterial(
				tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
			tc:CompleteProcedure()
		end
	end
end

--②判断是否作为「忍者」或「忍法」的发动代价
function c10702034.costcheck(e,re)
	local c=e:GetHandler()
	return c:IsReason(REASON_COST)
		and re~=nil
		and re:IsActivated()
		and (re:GetHandler():IsSetCard(0x2b)
			or re:GetHandler():IsSetCard(0x61))
end

--被解放的场合
function c10702034.relcon(e,tp,eg,ep,ev,re,r,rp)
	return c10702034.costcheck(e,re)
end

--送去墓地的场合
function c10702034.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return c10702034.costcheck(e,re)
		and not e:GetHandler():IsReason(REASON_RELEASE)
end

--②特殊召唤对象
function c10702034.spfilter(c,e,tp)
	return c:IsSetCard(0x2b)
		and c:IsType(TYPE_MONSTER)
		and not c:IsCode(10702034)
		and c:IsCanBeSpecialSummoned(
			e,0,tp,false,false,POS_FACEUP_ATTACK)
end

--②发动条件
function c10702034.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(
				c10702034.spfilter,tp,
				LOCATION_DECK,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,
		nil,1,tp,LOCATION_DECK)
end

--②特殊召唤处理
function c10702034.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then
		return
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(
		tp,c10702034.spfilter,tp,
		LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,
			false,false,POS_FACEUP_ATTACK)
	end
end