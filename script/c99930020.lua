--[[
星辉兵装 爱弥斯   卡密 99930020
超量怪兽 / 3阶 / 「星辉」子字段

3星「星辉」怪兽×2只以上
这张卡超量召唤的场合，可以让自己的除外的「溯时星辉 爱弥斯」来成为超量素材。
这个卡名的②③的效果1回合分别能使用1次。
①：这张卡在场上·墓地·额外卡组存在的场合，卡名也当作「溯时星辉 爱弥斯」使用。
②：自己·对方回合，把场上的这张卡直到回合结束除外才能发动。
   自己从卡组抽1张。除外的这张卡持有超量素材的场合，
   可以再从额外卡组把1只「星辉巨神 巴德尔」特殊召唤。
③：包含把卡的效果无效的「星辉」卡的效果发动时才能发动。选场上1张卡除外。
]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local AEMIS_CODE=99930010	-- 溯时星辉 爱弥斯
local BAODER_CODE=99930030	-- 星辉巨神 巴德尔

-- 这张卡的召唤素材最低数量与素材上限
local MIN_MATERIAL=2
local MAX_MATERIAL=99

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()

	-- 召唤手续：场上的3星「星辉」怪兽，以及自己除外的「溯时星辉 爱弥斯」
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(1165)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.spcon)
	e0:SetTarget(s.sptg)
	e0:SetOperation(s.spop)
	e0:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e0)

	-- ① 卡名也当作「溯时星辉 爱弥斯」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_MZONE+LOCATION_GRAVE+LOCATION_EXTRA)
	e1:SetValue(AEMIS_CODE)
	c:RegisterEffect(e1)

	-- ② 直到回合结束除外，抽1，视素材情况特召巴德尔
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+2)
	e2:SetCost(s.bancost)
	e2:SetTarget(s.bantg)
	e2:SetOperation(s.banop)
	c:RegisterEffect(e2)

	-- ③ 「星辉」卡的效果无效效果发动时，除外场上1张卡
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+3)
	e3:SetCondition(s.negcon)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)

	-- 效果标记：③属于"需连锁「星辉」卡效果发动才能发动"的效果
	s.flag0_effect=e3
end

------------------------------------------------------------
-- 召唤手续
------------------------------------------------------------
-- 可成为素材的卡：
--   1. 自己场上表侧表示、3星（超量用等级为3）的「星辉」怪兽
--   2. 自己表侧除外、卡名是「溯时星辉 爱弥斯」的怪兽
function s.matfilter(mc,xyzc,tp)
	if not mc:IsCanBeXyzMaterial(xyzc) then return false end
	if mc:IsLocation(LOCATION_MZONE) then
		return mc:IsFaceup() and mc:IsType(TYPE_MONSTER)
			and mc.Savior_Wuwa_Star and mc:IsXyzLevel(xyzc,3)
	end
	if mc:IsLocation(LOCATION_REMOVED) then
		return mc:IsFaceup()
			and (mc:IsCode(AEMIS_CODE) or mc:IsOriginalCodeRule(AEMIS_CODE))
	end
	return false
end

-- 取得本次召唤可以使用的全部素材。
-- og 不为 nil 时是规则/其他效果指定的素材范围，只从其中筛出合法卡。
function s.getmaterial(xyzc,tp,og)
	if og then
		return og:Filter(s.matfilter,nil,xyzc,tp)
	end
	return Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE+LOCATION_REMOVED,0,nil,xyzc,tp)
end

-- 结合引擎传入的 min/max 计算本次可选素材的最小、最大数量
function s.getrange(mg,min,max)
	local minc=MIN_MATERIAL
	local maxc=MAX_MATERIAL
	if min and min>minc then minc=min end
	if max and max<maxc then maxc=max end
	if maxc>mg:GetCount() then maxc=mg:GetCount() end
	return minc,maxc
end

-- 条件：素材数量足够，且额外卡组怪兽有可放置的区域
function s.spcon(e,c,og,min,max)
	if c==nil then return true end
	local tp=c:GetControler()
	local mg=s.getmaterial(c,tp,og)
	local minc,maxc=s.getrange(mg,min,max)
	if minc>maxc then return false end
	return Duel.GetLocationCountFromEx(tp,tp,mg,c)>0
end

-- 选择素材：可以从场上与除外合计选择 minc～maxc 张
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c,og,min,max)
	if og and not min then return true end
	local xyzc=c or e:GetHandler()
	local mg=s.getmaterial(xyzc,tp,og)
	local minc,maxc=s.getrange(mg,min,max)
	if minc>maxc then return false end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local sg=mg:Select(tp,minc,maxc,nil)
	if sg and sg:GetCount()>=minc
		and Duel.GetLocationCountFromEx(tp,tp,sg,xyzc)>0 then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end

-- 处理：把选中的场上怪兽和除外的爱弥斯一起作为本卡的超量素材
function s.spop(e,tp,eg,ep,ev,re,r,rp,c,og,min,max)
	local forced=(og and not min)
	local mg=nil
	if forced then
		mg=og
	else
		mg=e:GetLabelObject()
	end
	if mg==nil or mg:GetCount()==0 then return end

	-- 若作为素材的场上怪兽自身持有超量素材，那些卡按规则送去墓地
	local sendg=Group.CreateGroup()
	local tc=mg:GetFirst()
	while tc do
		if tc:IsLocation(LOCATION_MZONE) and tc:GetOverlayCount()>0 then
			sendg:Merge(tc:GetOverlayGroup())
		end
		tc=mg:GetNext()
	end
	if sendg:GetCount()>0 then
		Duel.SendtoGrave(sendg,REASON_RULE)
	end

	Duel.HintSelection(mg)
	c:SetMaterial(mg)
	Duel.Overlay(c,mg)

	if not forced then
		mg:DeleteGroup()
	end
end

------------------------------------------------------------
-- ② 直到回合结束除外
------------------------------------------------------------
function s.bancost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 只要这张卡表侧在场且可以作为代价除外，就能发动②；
	-- 与它当前有没有超量素材无关。
	if chk==0 then return c:IsFaceup() and c:IsAbleToRemoveAsCost() end

	-- 素材数必须在离场前记录（离场后素材送墓，除外中的卡不再持有素材）
	e:SetLabel(c:GetOverlayCount())
	-- 「直到回合结束除外」必须带 REASON_TEMPORARY，
	-- 否则结束阶段不能用 Duel.ReturnToField 回到场上。
	if Duel.Remove(c,0,REASON_COST+REASON_TEMPORARY)>0 then
		-- 回合结束时把被除外的这张卡送回场上
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetLabelObject(c)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetOperation(s.retop)
		Duel.RegisterEffect(e1,tp)
	end
end

function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject()
	if c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() then
		Duel.ReturnToField(c)
	end
end

function s.bantg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.bdfilter(c,e,tp)
	return c:IsCode(BAODER_CODE) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end

function s.banop(e,tp,eg,ep,ev,re,r,rp)
	-- 无论除外前有没有超量素材，都先抽1张
	Duel.Draw(tp,1,REASON_EFFECT)

	-- 只有除外前持有超量素材的场合，才可以再选择从额外卡组特召巴德尔。
	-- 没有素材时到此为止，②仍然正常发动并抽卡。
	if e:GetLabel()<=0 then return end
	if Duel.GetLocationCountFromEx(tp)<=0 then return end
	if not Duel.IsExistingMatchingCard(s.bdfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.bdfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end

------------------------------------------------------------
-- ③ 「星辉」卡的效果无效效果发动时，除外场上1张卡
------------------------------------------------------------
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	if rc==nil then return false end
	-- 必须是「星辉」卡的效果
	if not rc.Savior_Wuwa_Star then return false end
	-- 且必须包含"把卡的效果无效"
	return re:IsHasCategory(CATEGORY_DISABLE)
end

function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 卡文为"选场上1张卡"，不取对象，此处只做发动预检
	if chk==0 then
		return Duel.IsExistingMatchingCard(aux.TRUE,tp,
			LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,0,LOCATION_ONFIELD)
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 then
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end
