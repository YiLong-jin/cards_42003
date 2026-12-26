--最佳拍档 凶翼
function c9878068.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,c9878068.matfilter,1,1)
	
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
	e3:SetValue(2)
	c:RegisterEffect(e3) 
	
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(c9878068.indtg)
	e1:SetValue(1)
	c:RegisterEffect(e1)
end
function c9878068.matfilter(c)
	return c:IsSummonType(SUMMON_TYPE_NORMAL) and c:IsType(TYPE_TUNER)
end

function c9878068.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end