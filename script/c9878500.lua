--晓美焰
local cm,m=GetID()
if not require and dofile then function require(str) return dofile(str..".lua") end end
if not pcall(function() require("expansions/script/c42624999") end) then require("script/c42624999") end

function cm.initial_effect(c)
	aux.AddCodeList(c,9877934)
	--
	local e2=Effect.CreateEffect(c)
	e2:SetCTCRPC(CATEGORY_SPECIAL_SUMMON,"eti",nil,0x02,nil,1,m)
	e2:SetCCTO(cm.spcon,nil,cm.sptg,cm.spop)
	c:RegisterEffect(e2)
	--
	local e3=Effect.CreateEffect(c)
	e3:SetCTCRPC(nil,"etqo",EVENT_FREE_CHAIN,0x04,0x00010,1,m)
	e3:SetCCTO(nil,nil,cm.mvtg,cm.mvop)
	c:RegisterEffect(e3)
end

function cm.consfilter(c)
	return c:IsSetCard(0x662) or c:IsSetCard(0x663)
end

function cm.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(mR.FaceupFilter(cm.consfilter),tp,0x04,0,1,nil)
end

function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return aux.mzctcheck(nil,tp) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

function cm.f1(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,aux.TRUE,tp,0x04,0,1,1,nil)
end

function cm.f2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,aux.TRUE,tp,0,0x04,1,1,nil)
end

function cm.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local b1=Duel.IsExistingTarget(aux.TRUE,tp,0x04,0,1,nil) and Duel.GetLocationCount(tp,0x04,2,0)>0
	local b2=Duel.IsExistingTarget(aux.TRUE,1-tp,0x04,0,1,nil) and Duel.GetLocationCount(1-tp,0x04,2,0)>0
	if chkc then return (chkc:Chkc(0x04,tp) and Duel.GetLocationCount(tp,0x04,2,0)>0) or (chkc:Chkc(0x04,1-tp) and Duel.GetLocationCount(1-tp,0x04,2,0)>0) end
	if chk==0 then return b1 or b2 end
	mR.SelectFilterOperaion(b1,b2,cm.f1,cm.f2,true,aux.Stringid(m,0),aux.Stringid(m,1),e,tp,eg,ep,ev,re,r,rp)
end

function cm.mvop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		local mp=tp
		if e:GetLabel()==1 then mp=1-tp end
		if Duel.GetLocationCount(mp,0x04,2,0)>0 then
			local p1,p2
			if mp==tp then
				p1=LOCATION_MZONE
				p2=0
			else
				p1=0
				p2=LOCATION_MZONE
			end
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
			local s=Duel.SelectDisableField(tp,1,p1,p2,0)
			Duel.Hint(HINT_ZONE,tp,s)
			local nseq=math.log(s,2)
			if mp==1-tp then nseq=nseq-16 end
			Duel.MoveSequence(tc,nseq)
		end
	end
end