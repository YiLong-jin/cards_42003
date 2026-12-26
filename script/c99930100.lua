--[[
永世灼樱 绯雪   卡密 99930100
超量怪兽 / 3阶 / 「星辉」子字段

3星「星辉」怪兽×3
这个卡名的①②的效果1回合分别能使用1次。
①：自己·对方回合，把自己墓地1张「星辉」卡或自己场上1个超量素材除外才能发动。
   选场上1张卡回到持有者手卡。
②：这张卡超量召唤成功的场合才能发动。
   自己从卡组抽1张，下次自己的抽卡阶段跳过。
   抽到的是「星辉」怪兽的场合，从额外卡组把1只「星辉」超量怪兽
   在这张卡上重叠当作超量召唤特殊召唤。

=== 效果标记 ===
①②都不属于"需连锁「星辉」卡效果发动才能发动"，
因此本卡不打 flag0 标记。
（①是自己·对方回合的自由发动；②是超量召唤成功的诱发效果。）

=== 实现要点 ===

【①二选一代价】与同系列其他卡一致。

【②跳过下次抽卡阶段】用 Duel.SkipPhase 注册
   PHASE_DRAW，reset = RESET_PHASE+PHASE_DRAW, count=2，
   这样跳过的是"下次"自己的抽卡阶段。

【②叠放召唤】抽到的卡是「星辉」怪兽时，可以选额外卡组1只
   「星辉」超量怪兽，叠在本卡上当作超量召唤。
   按官方的叠放式超量召唤写法：先把本卡的超量素材转移给新怪兽，
   再把本卡自身作为超量素材叠在新怪兽下面，以 SUMMON_TYPE_XYZ
   特殊召唤新怪兽并调用 CompleteProcedure() 完成超量召唤手续。
--]]

local s,id=GetID()

s.Savior_Wuwa_Star=true

local WUWA=0x566a

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 标准超量召唤手续：3星怪兽×3
	-- 素材必须含「星辉」字段的限定由 matfilter 在下方自定义手续里保证；
	-- 这里用标准手续 + 素材过滤函数
	aux.AddXyzProcedure(c,s.matfilter,3,3)

	-- ① 除外代价 → 场上1张卡回手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+1)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 超量召唤成功时 → 抽1 + 跳抽卡阶段 + 可能叠放
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id+2)
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

------------------------------------------------------------
-- 召唤手续
------------------------------------------------------------
-- 可作素材：3星「星辉」怪兽
function s.matfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsLevel(3) and c.Savior_Wuwa_Star
end

------------------------------------------------------------
-- ① 过滤
------------------------------------------------------------
-- 墓地的「星辉」卡
function s.gyfilter(c)
	return c.Savior_Wuwa_Star
end

------------------------------------------------------------
-- ① cost：把自己墓地1张「星辉」卡 或 自己场上1个超量素材除外
------------------------------------------------------------

-- 自己场上是否存在可摘除的超量素材
-- 超量素材不在常规区域检索范围内，必须遍历场上的超量怪兽
local function hasoverlay(tp)
	local mg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,nil)
	for tc in aux.Next(mg) do
		if tc:IsType(TYPE_XYZ) then
			local og=tc:GetOverlayGroup()
			if og~=nil and og:GetCount()>0 then return true end
		end
	end
	return false
end

function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- ①只把场上的卡回到手卡，不需要怪兽区有空位；只要代价能支付即可发动
		return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil)
			or hasoverlay(tp)
	end

	local hasgy=Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil)
	local hasov=hasoverlay(tp)

	local usegy
	if hasgy and hasov then
		-- 两种都能支付时，问玩家用哪一种
		usegy=Duel.SelectYesNo(tp,aux.Stringid(id,4))
	else
		usegy=hasgy
	end

	if usegy then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local sg=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_GRAVE,0,1,1,nil)
		if sg:GetCount()>0 then
			Duel.Remove(sg,POS_FACEUP,REASON_COST)
		end
	else
		-- 选择自己场上1个超量素材，把它除外作为代价（不是取除送去墓地）
		local og=Duel.GetOverlayGroup(tp,1,0)
		if og:GetCount()==0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local sg=og:Select(tp,1,1,nil)
		if sg and sg:GetCount()>0 then
			Duel.HintSelection(sg)
			Duel.Remove(sg,POS_FACEUP,REASON_COST)
		end
	end
end

------------------------------------------------------------
-- ① 发动条件与处理
------------------------------------------------------------
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(aux.TRUE,tp,
			LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_ONFIELD)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 then
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end

------------------------------------------------------------
-- ② 超量召唤成功
------------------------------------------------------------
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

-- 可在这张卡上重叠当作超量召唤的「星辉」超量怪兽（额外卡组）
function s.ovfilter(c,e,tp,mc)
	return c:IsType(TYPE_XYZ) and c.Savior_Wuwa_Star
		and (mc==nil or mc:IsCanBeXyzMaterial(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()

	-- 抽1张
	if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
	local dg=Duel.GetOperatedGroup()
	local dc=dg:GetFirst()
	local isstar=false
	if dc~=nil then
		isstar=dc:IsType(TYPE_MONSTER) and dc.Savior_Wuwa_Star
	end

	-- 下次自己的抽卡阶段跳过
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_SKIP_DP)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_DRAW,2)
	Duel.RegisterEffect(e1,tp)

	-- 抽到星辉怪兽时，可以叠放召唤1只星辉超量怪兽
	if not isstar then return end
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_MZONE)
		or not c:IsFaceup() or not c:IsControler(tp) then return end
	if not aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	if not Duel.IsExistingMatchingCard(s.ovfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c) then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.ovfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c)
	local sc=g:GetFirst()
	if sc==nil then return end

	-- 把这张卡自身的超量素材先转移给要出场的怪兽
	local mg=c:GetOverlayGroup()
	if mg:GetCount()>0 then
		Duel.Overlay(sc,mg)
	end
	-- 把「永世灼樱 绯雪」这张卡本身叠在下面作为超量素材
	sc:SetMaterial(Group.FromCards(c))
	Duel.Overlay(sc,Group.FromCards(c))
	-- 从额外卡组特殊召唤并补全手续：当作超量召唤
	if Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then
		sc:CompleteProcedure()
	end
end

-- 供其他「星辉」卡脚本复用
