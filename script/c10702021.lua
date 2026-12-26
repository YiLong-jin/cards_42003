--圣诞夜想曲 姜饼军团
function c10702021.initial_effect(c)
	--flip
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_ADJUST)
	e0:SetRange(LOCATION_HAND)
	e0:SetOperation(c10702021.adjustop)
	c:RegisterEffect(e0)
	--record
	local er=Effect.CreateEffect(c)
	er:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	er:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	er:SetCode(EVENT_FLIP)
	er:SetOperation(c10702021.fliprecord)
	c:RegisterEffect(er)
	--draw
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetTarget(c10702021.postg)
	e1:SetOperation(c10702021.posop)
	c:RegisterEffect(e1)
	--specialsummon
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_CUSTOM+10702021)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,10702021)
	e2:SetTarget(c10702021.sptg)
	e2:SetOperation(c10702021.spop)
	c:RegisterEffect(e2)
	--③三倍超量素材
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)

	if EFFECT_DOUBLE_XYZ_MATERIAL then
		--EDOPro原生接口
		e3:SetCode(EFFECT_DOUBLE_XYZ_MATERIAL)
		e3:SetValue(2)
		e3:SetOperation(c10702021.xyzfilter)
		e3:SetCountLimit(1,{10702021,1})
		c:RegisterEffect(e3)
	elseif EFFECT_DOUBLE_XMATERIAL then
		--YGOPro旧版兼容接口
		if c10702021.initxyz() then
			e3:SetCode(EFFECT_DOUBLE_XMATERIAL)
			e3:SetTarget(c10702021.xyzfilter)
			e3:SetValue(10702021)
			e3:SetCountLimit(1,10702021+100000000)
			c:RegisterEffect(e3)
		end
	end
end

--记录反转状态
function c10702021.fliprecord(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetFlagEffect(10702021+200000000)==0 then
		c:RegisterFlagEffect(
			10702021+200000000,
			RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET,
			0,1)
	end
end

--公开状态检测
function c10702021.adjustop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsPublic() then
		if c:GetFlagEffect(10702021)==0 then
			c:RegisterFlagEffect(
				10702021,RESET_EVENT+RESETS_STANDARD,0,1)
			Duel.RaiseSingleEvent(
				c,EVENT_CUSTOM+10702021,e,0,tp,tp,0)
		end
	elseif c:GetFlagEffect(10702021)>0 then
		c:ResetFlagEffect(10702021)
	end
end

--①表示形式变更
function c10702021.posfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end

function c10702021.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(
			c10702021.posfilter,tp,
			LOCATION_MZONE,LOCATION_MZONE,
			1,e:GetHandler())
			and Duel.IsPlayerCanDraw(tp,1)
			and Duel.IsPlayerCanDraw(1-tp,1)
	end
	Duel.SetOperationInfo(
		0,CATEGORY_POSITION,nil,1,0,LOCATION_MZONE)
	Duel.SetOperationInfo(
		0,CATEGORY_DRAW,nil,0,PLAYER_ALL,1)
end

function c10702021.posop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
	local g=Duel.SelectMatchingCard(
		tp,c10702021.posfilter,tp,
		LOCATION_MZONE,LOCATION_MZONE,
		1,2,e:GetHandler())
	if #g>0 and Duel.ChangePosition(
		g,POS_FACEDOWN_DEFENSE)>0 then
		Duel.Draw(tp,1,REASON_EFFECT)
		Duel.Draw(1-tp,1,REASON_EFFECT)
	end
end

--②特殊召唤
function c10702021.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and c:IsCanBeSpecialSummoned(
				e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
	end
	Duel.SetOperationInfo(
		0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
end

function c10702021.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e)
		and c:IsLocation(LOCATION_HAND)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		if Duel.SpecialSummon(
			c,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)>0 then
			Duel.ConfirmCards(1-tp,c)
		end
	end
end

--③素材条件
function c10702021.xyzfilter(e,xc)
	local c=e:GetHandler()
	if not xc or not c:IsFaceup()
		or c:GetFlagEffect(10702021+200000000)==0
		or c:IsStatus(STATUS_BATTLE_DESTROYED) then
		return false
	end
	if EFFECT_DOUBLE_XYZ_MATERIAL then
		return xc.minxyzct and xc.minxyzct>=3
	end
	return true
end

--------------------------------------------------
--旧版YGOPro三倍超量素材兼容处理
--------------------------------------------------

function c10702021.triplefilter(c,tp,xc)
	local te=c:IsHasEffect(EFFECT_DOUBLE_XMATERIAL,tp)
	if not te or te:GetValue()~=10702021 then
		return false
	end
	local tg=te:GetTarget()
	return not tg or tg(te,xc,tp)
end

--计算合法的多倍素材组合
function c10702021.getplan(g,tp,xc,minc,maxc)
	maxc=maxc or 99
	local effects={}
	for tc in aux.Next(g) do
		local te=tc:IsHasEffect(EFFECT_DOUBLE_XMATERIAL,tp)
		if te then
			local tg=te:GetTarget()
			if not tg or tg(te,xc,tp) then
				local value=te:GetValue()
				effects[#effects+1]={
					effect=te,
					key=value or te,
					bonus=value==10702021 and 2 or 1
				}
			end
		end
	end
	table.sort(effects,function(a,b)
		return a.bonus>b.bonus
	end)
	return c10702021.plancheck(
		effects,1,#g,minc,maxc,{},{})
end

function c10702021.plancheck(
	effects,index,count,minc,maxc,used,selected)

	if count>=minc and count<=maxc then
		local result={}
		for i,te in ipairs(selected) do
			result[i]=te
		end
		return result
	end

	if count>maxc then return nil end

	for i=index,#effects do
		local entry=effects[i]
		if not used[entry.key] then
			used[entry.key]=true
			selected[#selected+1]=entry.effect

			local result=c10702021.plancheck(
				effects,i+1,count+entry.bonus,
				minc,maxc,used,selected)

			selected[#selected]=nil
			used[entry.key]=nil

			if result then return result end
		end
	end
	return nil
end

--运行期间扩展超量手续
function c10702021.initxyz()

	if c10702021.xyz_initialized then
		return true
	end

	if not Auxiliary.Xyz2XMaterialGoal
		or not Auxiliary.Xyz2XMaterialOperation
		or not Group.CheckSubGroup
		or not Group.SelectSubGroup then
		return false
	end

	c10702021.xyz_initialized=true

	local oldgoal=Auxiliary.Xyz2XMaterialGoal
	local oldoperation=Auxiliary.Xyz2XMaterialOperation
	local oldcheck=Group.CheckSubGroup
	local oldselect=Group.SelectSubGroup

	--素材数量检查
	Auxiliary.Xyz2XMaterialGoal=function(g,tp,xc,minc,maxc)
		if not g:IsExists(
			c10702021.triplefilter,1,nil,tp,xc) then
			return oldgoal(g,tp,xc,minc)
		end

		if Duel.GetLocationCountFromEx(tp,tp,g,xc)<=0 then
			return false
		end

		local lg=g:Filter(
			Card.IsHasEffect,nil,EFFECT_XYZ_MIN_COUNT,tp)

		for tc in aux.Next(lg) do
			local te=tc:IsHasEffect(EFFECT_XYZ_MIN_COUNT)
			if #g<te:GetValue() then
				return false
			end
		end

		return c10702021.getplan(
			g,tp,xc,minc,maxc)~=nil
	end

	--允许单张姜饼军团满足素材数量要求
	Group.CheckSubGroup=function(g,f,minct,maxct,...)
		if f==Auxiliary.Xyz2XMaterialGoal then
			local tp,xc,minc=...
			if g:IsExists(
				c10702021.triplefilter,1,nil,tp,xc) then
				return oldcheck(
					g,f,1,maxct,tp,xc,minc,
					math.max(minc,maxct))
			end
		end
		return oldcheck(g,f,minct,maxct,...)
	end

	--修改实际素材选择的数量下限
	Group.SelectSubGroup=function(
		g,tp,f,cancel,minct,maxct,...)

		if f==Auxiliary.Xyz2XMaterialGoal then
			local player,xc,minc=...
			if g:IsExists(
				c10702021.triplefilter,1,nil,player,xc) then
				return oldselect(
					g,tp,f,cancel,1,maxct,
					player,xc,minc,
					math.max(minc,maxct))
			end
		end

		return oldselect(
			g,tp,f,cancel,minct,maxct,...)
	end

	--实际使用多倍素材效果并消耗次数
	Auxiliary.Xyz2XMaterialOperation=function(
		tp,mg,xc,minct,maxct)

		if not mg:IsExists(
			c10702021.triplefilter,1,nil,tp,xc) then
			return oldoperation(tp,mg,xc,minct,maxct)
		end

		local plan=c10702021.getplan(
			mg,tp,xc,minct,maxct)

		assert(plan,"10702021: Invalid Xyz material count")

		for _,te in ipairs(plan) do
			Duel.Hint(HINT_CARD,0,te:GetHandler():GetCode())
			te:UseCountLimit(tp)
		end
	end

	return true
end