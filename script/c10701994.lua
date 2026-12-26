--沉默圣域
function c10701994.initial_effect(c)
	--setcard mentioned
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e0:SetCode(EVENT_ADJUST)
	e0:SetRange(0xff)
	e0:SetOperation(c10701994.adjustop)
	c:RegisterEffect(e0)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,10701994+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c10701994.cost)
	e1:SetTarget(c10701994.target)
	e1:SetOperation(c10701994.activate)
	c:RegisterEffect(e1)
end
c10701994.setcard_table={}
c10701994.global_check={}
c10701994.card_function={
	"IsAbleToChangeControler","IsAbleToDeck","IsAbleToDeckAsCost","IsAbleToDeckOrExtraAsCost","IsAbleToDecreaseAttackAsCost",
	"IsAbleToDecreaseDefenseAsCost","IsAbleToExtra","IsAbleToExtraAsCost","IsAbleToGrave","IsAbleToGraveAsCost",
	"IsAbleToHand","IsAbleToHandAsCost","IsAbleToRemove","IsAbleToRemoveAsCost","IsAllColumn",
	"IsAttack","IsAttackable","IsAttackAbove","IsAttackBelow","IsAttackPos",
	"IsAttribute","IsCanAddCounter","IsCanBeBattleTarget","IsCanBeEffectTarget","IsCanBeFusionMaterial",
	"IsCanBeLinkMaterial","IsCanBeRitualMaterial","IsCanBeSpecialSummoned","IsCanBeSynchroMaterial","IsCanBeXyzMaterial",
	"IsCanChangePosition","IsCanRemoveCounter","IsCanTurnSet","IsChainAttackable","IsCode",
	"IsControler","IsControlerCanBeChanged","IsDefense","IsDefenseAbove","IsDefenseBelow",
	"IsDefensePos","IsDestructable","IsDirectAttacked","IsDisabled","IsDiscardable",
	"IsDualState","IsExtraLinkState","IsFacedown","IsFaceup","IsForbidden",
	"IsFusionAttribute","IsFusionCode","IsFusionSetCard","IsFusionSummonableCard","IsFusionType",
	"IsHasCardTarget","IsImmuneToEffect","IsLevel","IsLevelAbove","IsLevelBelow",
	"IsLink","IsLinkAbove","IsLinkAttribute","IsLinkBelow","IsLinkCode",
	"IsLinkMarker","IsLinkRace","IsLinkSetCard","IsLinkState","IsLinkType",
	"IsLocation","IsMSetable","IsNotTuner","IsOnField","IsPosition",
	"IsPreviousLocation","IsPreviousPosition","IsPreviousSetCard","IsPublic","IsRace",
	"IsRank","IsRankAbove","IsRankBelow","IsReason","IsRelateToBattle",
	"IsRelateToCard","IsRelateToChain","IsRelateToEffect","IsReleasable","IsReleasableByEffect",
	"IsRitualType","IsSpecialSummonable","IsSSetable","IsStatus","IsSummonable",
	"IsSummonableCard","IsSummonType","IsSynchroSummonable","IsSynchroType","IsType",
	"IsXyzLevel","IsXyzSummonable","IsXyzSummonableByRose","IsXyzType"
}
function c10701994.checkset(c,...)
	for i=1,select("#",...) do
		local sc=select(i,...)
		if type(sc)=="number" and (sc==0xe7 or sc==0xe8) then
			c10701994.mentioned=true
		end
	end
	return false
end
function c10701994.adjustop(e,tp,eg,ep,ev,re,r,rp)
	if c10701994.global_check[tp] then
		e:Reset()
		return
	end
	c10701994.global_check[tp]=true
	local g=Duel.GetMatchingGroup(aux.NOT(Card.IsCode),tp,0xff,0,nil,10701994)
	local codes={}
	for tc in aux.Next(g) do
		codes[tc:GetOriginalCode()]=true
	end
	local register=Card.RegisterEffect
	local setcard=Card.IsSetCard
	local istarget=Duel.IsExistingTarget
	local ismatching=Duel.IsExistingMatchingCard
	local location=Duel.GetLocationCount
	local saved={}
	local te=Effect.CreateEffect(e:GetHandler())
	local function scan()
		for _,name in ipairs(c10701994.card_function) do
			if Card[name] then
				saved[name]=Card[name]
				Card[name]=aux.TRUE
			end
		end
		Card.IsSetCard=c10701994.checkset
		Duel.GetLocationCount=function() return 5 end
		Duel.IsExistingMatchingCard=function(f,p,loc1,loc2,ct,ex,...)
			return ismatching(f,p,0xff,0xff,ct,ex,...)
		end
		Duel.IsExistingTarget=Duel.IsExistingMatchingCard
		Card.RegisterEffect=function(tc,ef,flag)
			if not ef or not ef:IsActivated() then return end
			local cost=ef:GetCost()
			local tg=ef:GetTarget()
			local mg=Group.CreateGroup()
			register(tc,ef,flag)
			if cost then pcall(cost,ef,tp,mg,tp,0,te,0,tp,0) end
			if tg then pcall(tg,ef,tp,mg,tp,0,te,0,tp,0) end
			ef:Reset()
		end
		for code in pairs(codes) do
			if code~=10701994 and c10701994.setcard_table[code]==nil then
				c10701994.mentioned=false
				local ok=pcall(Duel.CreateToken,tp,code)
				if ok then c10701994.setcard_table[code]=c10701994.mentioned end
			end
		end
	end
	local ok,err=pcall(scan)
	for name,func in pairs(saved) do Card[name]=func end
	Card.IsSetCard=setcard
	Card.RegisterEffect=register
	Duel.IsExistingTarget=istarget
	Duel.IsExistingMatchingCard=ismatching
	Duel.GetLocationCount=location
	e:Reset()
	if not ok then error(err) end
end
function c10701994.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
function c10701994.thfilter1(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_LIGHT)
		and c:IsRace(RACE_SPELLCASTER+RACE_WARRIOR) and (c:IsAttack(1000) or c:IsDefense(1000))
		and c:IsAbleToHand()
end
function c10701994.thfilter2(c)
	return not c:IsCode(10701994) and c10701994.setcard_table[c:GetOriginalCode()] and c:IsAbleToHand()
end
function c10701994.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,nil)
	local g1=Duel.GetMatchingGroup(c10701994.thfilter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	local g2=Duel.GetMatchingGroup(c10701994.thfilter2,tp,LOCATION_DECK,0,nil)
	if chk==0 then return g:GetCount()>0 or g1:GetCount()>0 or g2:GetCount()>0 end
	local b1=g:GetCount()>0
	local b2=g1:GetCount()>0
	local b3=g2:GetCount()>0
	local both=b2 and b3 and (g1:GetCount()>1 or g2:GetCount()>1 or g1:GetFirst()~=g2:GetFirst())
	local maxct=1
	if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>Duel.GetFieldGroupCount(tp,0,LOCATION_HAND) then
		maxct=3
	end
	local op=0
	for i=1,maxct do
		if not (b1 or b2 or b3) then break end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)
		local sel=aux.SelectFromOptions(tp,{b1,1112,1},{b2,1190,2},{b3,1109,4},{i>1,1296,8})
		if sel==8 then break end
		op=op+sel
		if sel==1 then
			b1=false
		elseif sel==2 then
			b2=false
			if not both then b3=false end
		else
			b3=false
			if not both then b2=false end
		end
	end
	e:SetLabel(op)
	local cat=0
	if op&1~=0 then
		cat=CATEGORY_CONTROL
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	end
	if op&6~=0 then
		cat=cat+CATEGORY_TOHAND+CATEGORY_SEARCH
		local loc=LOCATION_DECK
		if op&2~=0 then loc=loc+LOCATION_GRAVE end
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,op&6==6 and 2 or 1,tp,loc)
	end
	e:SetCategory(cat)
end
function c10701994.activate(e,tp,eg,ep,ev,re,r,rp)
	local op=e:GetLabel()
	if op&1~=0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)
		local g=Duel.SelectMatchingCard(tp,Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,1,1,nil)
		if g:GetCount()>0 then
			Duel.HintSelection(g)
			Duel.GetControl(g:GetFirst(),tp,PHASE_END,1)
		end
	end
	if op&2~=0 then
		if op&1~=0 then Duel.BreakEffect() end
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c10701994.thfilter1),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
		--保留第三项唯一可检索的卡
		if op&4~=0 and g:GetCount()>1 then
			local sg=Duel.GetMatchingGroup(c10701994.thfilter2,tp,LOCATION_DECK,0,nil)
			if sg:GetCount()==1 then g:Sub(sg) end
		end
		if g:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local sg=g:Select(tp,1,1,nil)
			if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then
				Duel.ConfirmCards(1-tp,sg)
			end
		end
	end
	if op&4~=0 then
		if op&3~=0 then Duel.BreakEffect() end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,c10701994.thfilter2,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
