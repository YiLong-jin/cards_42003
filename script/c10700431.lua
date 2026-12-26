--解封灵使 蚀夜的达克
function c10700431.initial_effect(c)
	--spsummon proc
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10700431,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e1:SetRange(LOCATION_HAND+LOCATION_DECK)
	e1:SetTargetRange(POS_FACEDOWN_DEFENSE,0)
	e1:SetCountLimit(1,10700431)
	e1:SetCondition(c10700431.spcon)
	e1:SetOperation(c10700431.spop)
	e1:SetValue(SUMMON_VALUE_SELF)
	c:RegisterEffect(e1)
	--spsummon proc
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10700431,1))
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e2:SetRange(LOCATION_HAND+LOCATION_DECK)
	e2:SetTargetRange(POS_FACEDOWN_DEFENSE,0)
	e2:SetCountLimit(1,10700431)
	e2:SetCondition(c10700431.spcon2)
	e2:SetOperation(c10700431.spop2)
	e2:SetValue(SUMMON_VALUE_SELF)
	c:RegisterEffect(e2)
	--②
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(10700431,3))
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c10700431.qcon)
	e3:SetCost(c10700431.qcost)
	e3:SetTarget(c10700431.qtg)
	e3:SetOperation(c10700431.qop)
	c:RegisterEffect(e3)
	--flip
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(10700431,2))
	e4:SetCategory(CATEGORY_CONTROL)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e4:SetTarget(c10700431.target)
	e4:SetOperation(c10700431.operation)
	c:RegisterEffect(e4)
end
function c10700431.spfilter1(c,ft)
	return c:IsCode(19327348) and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(c:GetControler())>0
end
function c10700431.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.IsExistingMatchingCard(c10700431.spfilter1,tp,LOCATION_HAND,0,1,nil,tp)
end
function c10700431.spop(e,tp,eg,ep,ev,re,r,rp,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,c10700431.spfilter1,tp,LOCATION_HAND,0,1,1,nil,tp)
	Duel.SendtoGrave(g,REASON_COST)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EVENT_SPSUMMON)
	e1:SetCountLimit(1)
	e1:SetLabelObject(e)
	e1:SetCondition(c10700431.adjustcon)
	e1:SetOperation(c10700431.adjustop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function c10700431.spfilter2(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_DARK) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToRemoveAsCost()
end
function c10700431.fselect(g,tp)
	return Duel.GetMZoneCount(tp,g)>0 and g:IsExists(Card.IsRace,1,nil,RACE_SPELLCASTER)
end
function c10700431.spcon2(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(c10700431.spfilter2,tp,LOCATION_GRAVE+LOCATION_MZONE,0,nil)
	return g:CheckSubGroup(c10700431.fselect,2,2,tp)
end
function c10700431.spop2(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Duel.GetMatchingGroup(c10700431.spfilter2,tp,LOCATION_GRAVE+LOCATION_MZONE,0,nil)
	local rg=g:SelectSubGroup(tp,c10700431.fselect,false,2,2,tp)
	Duel.Remove(rg,POS_FACEUP,REASON_COST)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EVENT_SPSUMMON)
	e1:SetCountLimit(1)
	e1:SetLabelObject(e)
	e1:SetCondition(c10700431.adjustcon)
	e1:SetOperation(c10700431.adjustop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function c10700431.adjustcon(e,tp,eg,ep,ev,re,r,rp)
	return re==e:GetLabelObject()
end
function c10700431.adjustop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetOwner()
	Duel.ConfirmCards(1-tp,c)
end

function c10700431.qcon(e,tp,eg,ep,ev,re,r,rp)
	local function has(cat)
		return Duel.GetOperationInfo(ev,cat) or re:IsHasCategory(cat)
	end
	local function from(cat,loc)
		local ok,g,_,_,v=Duel.GetOperationInfo(ev,cat)
		return ok and (bit.band(v or 0,loc)~=0 or (g and g:IsExists(Card.IsLocation,1,nil,loc)))
	end
	return has(CATEGORY_DRAW) or has(CATEGORY_SEARCH) or from(CATEGORY_TOHAND,LOCATION_DECK)
		or has(CATEGORY_REMOVE)
end
function c10700431.qcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsFacedown() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
		and not c:IsHasEffect(EFFECT_CANNOT_CHANGE_POSITION) end
	Duel.ChangePosition(c,POS_FACEUP_ATTACK)
end

function c10700431.qtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,1,tp,1)
end
function c10700431.qop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Draw(tp,1,REASON_EFFECT)
end
--③
function c10700431.filter(c)
	return c:IsFaceup() and c:IsAbleToChangeControler()
end
function c10700431.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c10700431.filter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(c10700431.filter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
	local g=Duel.SelectTarget(tp,c10700431.filter,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,g:GetCount(),0,0)
end
function c10700431.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc and tc:IsRelateToEffect(e)
		and not tc:IsImmuneToEffect(e) then
		c:SetCardTarget(tc)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_CONTROL)
		e1:SetValue(tp)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCondition(c10700431.ctcon)
		tc:RegisterEffect(e1)
	end
end
function c10700431.ctcon(e)
	local c=e:GetOwner()
	local h=e:GetHandler()
	return c:IsHasCardTarget(h)
end
