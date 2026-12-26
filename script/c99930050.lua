--[[
星辉构造 拟制炉芯   卡密 99930050
速攻魔法卡 / 「潮声映画」系列

这个卡名的卡1回合只能发动1张。这个卡名的②的效果1回合只能使用1次。
①：从卡组把1只「星辉」怪兽除外，那之后，选卡组1只「星辉」怪兽加入手卡，
   自己场上有「星辉」超量怪兽的场合，可以用自己场上的怪兽为素材
   把1只「星辉」超量怪兽超量召唤。
②：这张卡在墓地存在，自己场上有「星辉」超量怪兽特殊召唤的场合才能发动。
   这张卡在那只超量怪兽下面重叠作为超量素材。
]]

local s,id=GetID()

-- 本卡属于「星辉」卡（供其他卡按标记识别）
s.Savior_Wuwa_Star=true

------------------------------------------------------------
-- 效果注册
------------------------------------------------------------
function s.initial_effect(c)
	-- ① 除外 + 检索 + 可以超量召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)			-- 这个卡名的卡1回合只能发动1张
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)

	-- ② 在墓地存在，自己场上有「星辉」超量怪兽特殊召唤的场合，重叠为它的素材
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	-- 这张卡在墓地（或本卡①的连锁处理中仍登记在魔陷区）观察场上的特殊召唤
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	-- 同时保留魔法与陷阱区域的登记：若本卡①的处理中特殊召唤了「星辉」超量怪兽，
	-- 连锁处理结束时本卡已经送去墓地，延迟到此时仍能确认它在墓地并发动②。
	-- 实际能否发动由 s.con2 再次检查「这张卡在墓地存在」。
	e2:SetRange(LOCATION_GRAVE+LOCATION_SZONE)
	e2:SetCountLimit(1,id*10+2)		-- 这个卡名的②的效果1回合只能使用1次
	e2:SetCondition(s.con2)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end

------------------------------------------------------------
-- ① 从卡组除外1只「星辉」怪兽，那之后把1只「星辉」怪兽加入手卡
------------------------------------------------------------
-- 卡组的「星辉」怪兽
function s.starfilter(c)
	return c:IsType(TYPE_MONSTER) and c.Savior_Wuwa_Star
end

function s.starremovefilter(c)
	return s.starfilter(c) and c:IsAbleToRemove()
end

function s.starhandfilter(c)
	return s.starfilter(c) and c:IsAbleToHand()
end

-- 场上的「星辉」超量怪兽（表侧表示）
function s.starxyzfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c.Savior_Wuwa_Star
end

-- 额外卡组里，能够只用mg中的怪兽作为素材超量召唤的「星辉」超量怪兽
function s.xyzselectfilter(c,mg)
	return c:IsType(TYPE_XYZ) and c.Savior_Wuwa_Star
		and c:IsXyzSummonable(mg)
end

-- 只把g中这些场上的怪兽作为素材时，能否按tc自身的手续超量召唤tc
function s.matselect(g,tc)
	return g:GetCount()>0 and tc:IsXyzSummonable(g,g:GetCount(),g:GetCount())
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 需要能除外的1只，并且卡组里还留有另一只可以加入手卡的「星辉」怪兽
		return Duel.IsExistingMatchingCard(s.starremovefilter,tp,LOCATION_DECK,0,1,nil)
			and Duel.IsExistingMatchingCard(s.starfilter,tp,LOCATION_DECK,0,2,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
	-- 从卡组选1只「星辉」怪兽表侧除外
	if not Duel.IsExistingMatchingCard(s.starremovefilter,tp,LOCATION_DECK,0,1,nil) then
		return
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g1=Duel.SelectMatchingCard(tp,s.starremovefilter,tp,LOCATION_DECK,0,1,1,nil)
	if g1:GetCount()==0 then return end
	if Duel.Remove(g1,POS_FACEUP,REASON_EFFECT)==0 then return end

	-- 那之后，选卡组1只「星辉」怪兽加入手卡
	if Duel.IsExistingMatchingCard(s.starhandfilter,tp,LOCATION_DECK,0,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g2=Duel.SelectMatchingCard(tp,s.starhandfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g2:GetCount()>0 then
			Duel.SendtoHand(g2,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g2)
		end
	end

	-- 自己场上有表侧的「星辉」超量怪兽时，可以只用自己场上的怪兽为素材，
	-- 从额外卡组把1只「星辉」超量怪兽超量召唤。
	if not Duel.IsExistingMatchingCard(s.starxyzfilter,tp,LOCATION_MZONE,0,1,nil) then
		return
	end
	local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	if mg:GetCount()==0 then return end
	local xg=Duel.GetMatchingGroup(s.xyzselectfilter,tp,LOCATION_EXTRA,0,nil,mg)
	if xg:GetCount()==0 then return end
	-- 存在合法目标时，先询问玩家是否要进行超量召唤
	if not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=xg:Select(tp,1,1,nil)
	local tc=sg:GetFirst()
	if tc==nil then return end

	-- 由玩家从自己场上的表侧怪兽中选素材，并逐个组合用tc自身的手续校验。
	-- 只有真正能以这些场上怪兽为素材的「星辉」超量怪兽才会进入上面的xg。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local msg=nil
	if mg:GetCount()<=5 then
		msg=mg:SelectSubGroup(tp,s.matselect,false,1,mg:GetCount(),tc)
	else
		-- 场上表侧怪兽正常最多5只；若因特殊规则超过5只，退回让引擎按其手续选择。
		Duel.XyzSummon(tp,tc,mg,1,mg:GetCount())
		return
	end
	if msg==nil or msg:GetCount()==0 then return end
	if not s.matselect(msg,tc) then return end

	Duel.HintSelection(msg)
	-- 传入已经校验过的确切素材组，避免把无关或不合法的场上怪兽当成素材。
	Duel.XyzSummon(tp,tc,msg,msg:GetCount(),msg:GetCount())
end

------------------------------------------------------------
-- ② 这张卡在墓地，自己场上「星辉」超量怪兽特殊召唤成功时成为素材
------------------------------------------------------------
-- tc 是否为这次特殊召唤成功、现在自己场上表侧表示的「星辉」超量怪兽
function s.trigfilter(tc,tp,eg)
	if not eg:IsContains(tc) then return false end
	return tc:IsLocation(LOCATION_MZONE) and tc:IsControler(tp)
		and tc:IsFaceup() and tc:IsType(TYPE_XYZ) and tc.Savior_Wuwa_Star
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsLocation(LOCATION_GRAVE) then return false end
	return eg:IsExists(s.trigfilter,1,nil,tp,eg)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then
		return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp)
			and s.trigfilter(chkc,tp,eg)
	end
	if chk==0 then
		return c:IsLocation(LOCATION_GRAVE) and c:IsCanOverlay()
			and eg:IsExists(s.trigfilter,1,nil,tp,eg)
	end
	-- 从这次特殊召唤成功的怪兽中选那只把这张卡叠在下面的超量怪兽
	if eg:GetCount()==1 then
		Duel.SetTargetCard(eg)
		return
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.trigfilter,tp,LOCATION_MZONE,0,1,1,nil,tp,eg)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	if not c:IsRelateToEffect(e) or not c:IsCanOverlay() then return end
	if tc:IsImmuneToEffect(e) then return end
	if not tc:IsLocation(LOCATION_MZONE) or not tc:IsControler(tp)
		or not tc:IsFaceup() or not tc:IsType(TYPE_XYZ) or not tc.Savior_Wuwa_Star then
		return
	end
	-- 把墓地的这张卡在那只超量怪兽下面重叠，作为它的超量素材
	Duel.Overlay(tc,Group.FromCards(c))
end
