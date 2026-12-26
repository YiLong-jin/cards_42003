--损坏的古代机械酱
local cm,m=GetID()

function cm.initial_effect(c)
	aux.AddCodeList(c,9877801)
    --
    local e4=Effect.CreateEffect(c)
    e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
    e4:SetCode(EVENT_SPSUMMON_SUCCESS)
    e4:SetProperty(EFFECT_FLAG_DELAY)
    e4:SetCountLimit(1,m*10)
    e4:SetCondition(cm.thcon)
	e4:SetTarget(cm.thtg)
	e4:SetOperation(cm.thop)
	c:RegisterEffect(e4)
    --9878060怪兽【创造Ⅰ】
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(0x04)
	e2:SetCountLimit(1,9878060)
    e2:SetCost(cm.spcost)
	e2:SetTarget(cm.sptg)
	e2:SetOperation(cm.spop)
	c:RegisterEffect(e2)
end

function cm.thcon(e,tp,eg,ep,ev,re,r,rp)
    return re and re:GetHandler():IsCode(9878063)
end

function cm.tgtfilter(c)
    return aux.IsCodeListed(c,9877801) and c:IsAbleToHand()
end

function cm.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.tgtfilter,tp,0x11,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,4,tp,0x11)
end

function cm.optfilter(c)
    return c:IsCode(9877801) and c:IsAbleToHand()
end

function cm.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local exg=Duel.SelectMatchingCard(tp,cm.tgtfilter,tp,0x11,0,1,1,nil)
    if #exg>0 then
        local g=Duel.GetMatchingGroup(cm.optfilter,tp,0x11,0,nil)
        if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(m,0)) then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
            g=g:Select(tp,1,math.min(#g,3),nil)
            exg:Merge(g)
        end
        if exg:FilterCount(Card.IsLocation,nil,0x10)>0 then Duel.HintSelection(exg:Filter(Card.IsLocation,nil,0x10)) end
        Duel.SendtoHand(exg,nil,REASON_EFFECT)
        if exg:FilterCount(Card.IsLocation,nil,0x02)>0 then Duel.ConfirmCards(1-tp,exg:Filter(Card.IsLocation,nil,0x02)) end
    end
end

function cm.costsfilter(c)
    return c:IsCode(9877801) and c:IsDiscardable()
end

function cm.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.costsfilter,tp,0x02,0,1,nil) end
    Duel.DiscardHand(tp,cm.costsfilter,1,1,REASON_COST+REASON_DISCARD,nil)
end

function cm.tgsfilter(c,e,tp)
    return c:IsCode(9878063) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false,POS_FACEUP,1-tp)
end

function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
	if chk==0 then return c:IsAbleToDeck() and Duel.IsExistingMatchingCard(cm.tgsfilter,tp,0x10,0,1,nil,e,tp) and Duel.GetMZoneCount(1-tp)>0 end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0x10)
end

function cm.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToChain() and Duel.SendtoDeck(c,nil,2,REASON_EFFECT) and Duel.GetMZoneCount(1-tp)>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,cm.tgsfilter,tp,0x10,0,1,1,nil,e,tp)
        if #g>0 then
            Duel.SpecialSummon(g,SUMMON_TYPE_SYNCHRO,tp,1-tp,false,false,POS_FACEUP)
        end
    end
end