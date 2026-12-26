--闭锁魔法 鹿目圆！？
function c9879515.initial_effect(c)
	aux.AddFusionProcFunRep(c,c9879515.ffilter,2,true)
	c:EnableReviveLimit()
	--cannot release
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UNRELEASABLE_SUM)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	c:RegisterEffect(e2) 
	--indes
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	--to hand  
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9879515,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN) 
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET) 
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,9879515)
	e2:SetTarget(c9879515.thtg)
	e2:SetOperation(c9879515.thop)
	c:RegisterEffect(e2)
	
	
end
function c9879515.ffilter(c,fc,sub,mg,sg)
	return c:IsSetCard(0x676) and c:IsType(TYPE_FUSION) 
end 

function c9879515.thfil(c) 
	return c:IsFaceup() and not c:IsType(TYPE_FUSION) and (c:IsAbleToHand() or c:IsAbleToDeck())  
end 
function c9879515.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c9879515.thfil(chkc) end
	if chk==0 then return Duel.IsExistingTarget(c9879515.thfil,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectTarget(tp,c9879515.thfil,tp,LOCATION_MZONE,0,1,1,nil) 
end
function c9879515.thop(e,tp,eg,ep,ev,re,r,rp) 
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	local b1=tc:IsAbleToHand() 
	local b2=tc:IsAbleToDeck() and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil)
	if tc:IsRelateToEffect(e) and (b1 or b2) then  
		local xtable={} 
		if b1 then table.insert(xtable,aux.Stringid(9879515,1)) end 
		if b2 then table.insert(xtable,aux.Stringid(9879515,2)) end 
		local op=Duel.SelectOption(tp,table.unpack(xtable))+1 
		if xtable[op]==aux.Stringid(9879515,1) and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 then 
			if c:IsRelateToEffect(e) then 
				local e1=Effect.CreateEffect(c) 
				e1:SetType(EFFECT_TYPE_SINGLE) 
				e1:SetCode(EFFECT_UPDATE_ATTACK) 
				e1:SetRange(LOCATION_MZONE) 
				e1:SetValue(1500) 
				e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)  
				c:RegisterEffect(e1) 
			end 
		end 
		if xtable[op]==aux.Stringid(9879515,2) and Duel.SendtoDeck(tc,nil,2,REASON_EFFECT)~=0 then 
			local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil)
			if sg:GetCount()>0 then 
				Duel.SendtoDeck(sg,nil,2,REASON_EFFECT) 
			end 
		end 
	end
end