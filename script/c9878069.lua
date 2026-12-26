--优雅礼服 青葉千歳
function c9878069.initial_effect(c)
	 c:SetSPSummonOnce(9878069)
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,99,c9878069.lcheck)
	c:EnableReviveLimit()

	local e21=Effect.CreateEffect(c)
	e21:SetType(EFFECT_TYPE_SINGLE)
	e21:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e21:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e21:SetValue(1)
	c:RegisterEffect(e21)   
	local e22=e21:Clone() 
	e22:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL) 
	c:RegisterEffect(e22)

	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_ALLOW_SYNCHRO_KOISHI)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(6)
	c:RegisterEffect(e3) 


	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9878069,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetTarget(c9878069.thtg)
	e2:SetOperation(c9878069.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
end
function c9878069.lcheck(g)
	return g:IsExists(Card.IsLinkType,1,nil,TYPE_SYNCHRO)
end


function c9878069.spfilter(c,e,tp)
	return c:IsSetCard(0x27eb) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function c9878069.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(c9878069.spfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c9878069.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,c9878069.spfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end