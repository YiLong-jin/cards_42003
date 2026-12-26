--解封灵使 苍岚的薇茵
function c10700429.initial_effect(c)
	--spsummon proc
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10700429,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e1:SetRange(LOCATION_HAND+LOCATION_DECK)
	e1:SetTargetRange(POS_FACEDOWN_DEFENSE,0)
	e1:SetCountLimit(1,10700429)
	e1:SetCondition(c10700429.spcon)
	e1:SetOperation(c10700429.spop)
	e1:SetValue(SUMMON_VALUE_SELF)
	c:RegisterEffect(e1)
	--spsummon proc
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(10700429,1))
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e2:SetRange(LOCATION_HAND+LOCATION_DECK)
	e2:SetTargetRange(POS_FACEDOWN_DEFENSE,0)
	e2:SetCountLimit(1,10700429)
	e2:SetCondition(c10700429.spcon2)
	e2:SetOperation(c10700429.spop2)
	e2:SetValue(SUMMON_VALUE_SELF)
	c:RegisterEffect(e2)
	--②
	local e3=Effect.CreateEffect(c)

	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c10700429.qcon)
	e3:SetCost(c10700429.qcost)
	e3:SetTarget(c10700429.qtg)
	e3:SetOperation(c10700429.qop)
	c:RegisterEffect(e3)
	--flip
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(10700429,2))
	e4:SetCategory(CATEGORY_CONTROL)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e4:SetTarget(c10700429.target)
	e4:SetOperation(c10700429.operation)
	c:RegisterEffect(e4)
end
function c10700429.spfilter1(c,ft)
	return c:IsCode(37744402) and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(c:GetControler())>0
end
function c10700429.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.IsExistingMatchingCard(c10700429.spfilter1,tp,LOCATION_HAND,0,1,nil,tp)
end
function c10700429.spop(e,tp,eg,ep,ev,re,r,rp,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,c10700429.spfilter1,tp,LOCATION_HAND,0,1,1,nil,tp)
	Duel.SendtoGrave(g,REASON_COST)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EVENT_SPSUMMON)
	e1:SetCountLimit(1)
	e1:SetLabelObject(e)
	e1:SetCondition(c10700429.adjustcon)
	e1:SetOperation(c10700429.adjustop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function c10700429.spfilter2(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_WIND) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToRemoveAsCost()
end
function c10700429.fselect(g,tp)
	return Duel.GetMZoneCount(tp,g)>0 and g:IsExists(Card.IsRace,1,nil,RACE_SPELLCASTER)
end
function c10700429.spcon2(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(c10700429.spfilter2,tp,LOCATION_GRAVE+LOCATION_MZONE,0,nil)
	return g:CheckSubGroup(c10700429.fselect,2,2,tp)
end
function c10700429.spop2(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Duel.GetMatchingGroup(c10700429.spfilter2,tp,LOCATION_GRAVE+LOCATION_MZONE,0,nil)
	local rg=g:SelectSubGroup(tp,c10700429.fselect,false,2,2,tp)
	Duel.Remove(rg,POS_FACEUP,REASON_COST)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EVENT_SPSUMMON)
	e1:SetCountLimit(1)
	e1:SetLabelObject(e)
	e1:SetCondition(c10700429.adjustcon)
	e1:SetOperation(c10700429.adjustop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function c10700429.adjustcon(e,tp,eg,ep,ev,re,r,rp)
	return re==e:GetLabelObject()
end
function c10700429.adjustop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetOwner()
	Duel.ConfirmCards(1-tp,c)
end

function c10700429.qcon(e,tp,eg,ep,ev,re,r,rp)
	local function from(cat,loc)
		local ok,g,_,_,v=Duel.GetOperationInfo(ev,cat)
		return ok and (bit.band(v or 0,loc)~=0 or (g and g:IsExists(Card.IsLocation,1,nil,loc)))
	end
	local loc=LOCATION_ONFIELD+LOCATION_GRAVE
	local tg=re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) and Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return (tg and tg:IsExists(Card.IsOnField,1,nil)) or from(CATEGORY_TOHAND,loc)
		or from(CATEGORY_TODECK,loc) or from(CATEGORY_TOEXTRA,loc)
end
function c10700429.qcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsFacedown() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
		and not c:IsHasEffect(EFFECT_CANNOT_CHANGE_POSITION) end
	Duel.ChangePosition(c,POS_FACEUP_ATTACK)
end

function c10700429.qtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(Card.IsAbleToHand),tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,PLAYER_ALL,LOCATION_ONFIELD+LOCATION_GRAVE)
end
function c10700429.qop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToHand),tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,1,1,nil)
	if g:GetCount()==0 then return end
	Duel.SendtoHand(g,nil,REASON_EFFECT)
end
--③
function c10700429.filter(c)
	return c:IsFaceup() and c:IsAbleToChangeControler()
end
function c10700429.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c10700429.filter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(c10700429.filter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
	local g=Duel.SelectTarget(tp,c10700429.filter,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,g:GetCount(),0,0)
end
function c10700429.operation(e,tp,eg,ep,ev,re,r,rp)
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
		e1:SetCondition(c10700429.ctcon)
		tc:RegisterEffect(e1)
	end
end
function c10700429.ctcon(e)
	local c=e:GetOwner()
	local h=e:GetHandler()
	return c:IsHasCardTarget(h)
end
