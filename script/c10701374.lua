--附赠的G
function c10701374.initial_effect(c)
	--①对方从额外卡组特殊召唤时
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10701374,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c10701374.spcon)
	e1:SetTarget(c10701374.sptg)
	e1:SetOperation(c10701374.spop)
	c:RegisterEffect(e1)

	--②双方的特殊召唤限制
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(1,1)
	e2:SetCondition(c10701374.con)
	e2:SetTarget(c10701374.splimit)
	c:RegisterEffect(e2)

	--③从额外卡组特殊召唤的场合自身破坏
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c10701374.descon)
	e3:SetTarget(c10701374.destg)
	e3:SetOperation(c10701374.desop)
	c:RegisterEffect(e3)
end

--①对方从额外卡组特殊召唤
function c10701374.cfilter(c,tp)
	return c:IsSummonPlayer(tp)
		and c:IsSummonLocation(LOCATION_EXTRA)
end

function c10701374.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c10701374.cfilter,1,nil,1-tp)
end

function c10701374.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	Duel.SetOperationInfo(
		0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function c10701374.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end

	if Duel.SpecialSummonStep(
		c,0,tp,tp,false,false,POS_FACEUP) then

		--记录由自身①效果特殊召唤
		c:RegisterFlagEffect(
			10701374,
			RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD,
			0,1)
	end
	Duel.SpecialSummonComplete()
end

--②仅由自身①的效果特殊召唤时适用
function c10701374.con(e)
	return e:GetHandler():GetFlagEffect(10701374)~=0
end

--②分别判断双方场上的怪兽种类
function c10701374.splimit(e,c,sump,sumtype,sumpos,targetp,se)

	--取得进行特殊召唤的玩家场上的表侧表示怪兽
	local g=Duel.GetMatchingGroup(
		Card.IsFaceup,sump,LOCATION_MZONE,0,nil)

	--存在融合怪兽，不能融合召唤
	if bit.band(sumtype,SUMMON_TYPE_FUSION)
		==SUMMON_TYPE_FUSION then
		return g:IsExists(Card.IsType,1,nil,TYPE_FUSION)
	end

	--存在同调怪兽，不能同调召唤
	if bit.band(sumtype,SUMMON_TYPE_SYNCHRO)
		==SUMMON_TYPE_SYNCHRO then
		return g:IsExists(Card.IsType,1,nil,TYPE_SYNCHRO)
	end

	--存在超量怪兽，不能超量召唤
	if bit.band(sumtype,SUMMON_TYPE_XYZ)
		==SUMMON_TYPE_XYZ then
		return g:IsExists(Card.IsType,1,nil,TYPE_XYZ)
	end

	--存在连接怪兽，不能连接召唤
	if bit.band(sumtype,SUMMON_TYPE_LINK)
		==SUMMON_TYPE_LINK then
		return g:IsExists(Card.IsType,1,nil,TYPE_LINK)
	end

	return false
end

--③双方从额外卡组特殊召唤
function c10701374.cfilter2(c)
	return c:IsSummonLocation(LOCATION_EXTRA)
end

function c10701374.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c10701374.cfilter2,1,nil)
end

function c10701374.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(
		0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end

function c10701374.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.Destroy(c,REASON_EFFECT)
	end
end