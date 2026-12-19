AddCSLuaFile()
vch=vch or {}

if(SERVER)then
    util.AddNetworkString('vch.spawnplayer')
    hook.Add('PlayerSpawn','vch.spawndetect',function(ply)
        net.Start('vch.spawnplayer')
        net.Send(ply)
    end)

    util.AddNetworkString('vch.dieplayer')
    hook.Add('PlayerDeath','vch.deathdetect',function(ply)
        net.Start('vch.dieplayer')
        net.Send(ply)
    end)

    util.AddNetworkString('vch.selweapon')
    hook.Add( "PlayerSwitchWeapon", "vch.switchdetect", function(ply)
        net.Start('vch.selweapon')
        net.Send(ply)
    end)
end

if(CLIENT)then
    -- local hp=Material('materials/vgui/health.png') мы тебя не забудем, черепок
    local ovr,HP
    local hptext,colarmor=Color(226,226,226),Color(105,240,250)
    local colors={
        Color(73,255,216),
        Color(163,255,139),
        Color(233,255,111),
        Color(255,200,82),
        Color(241,50,50),
        Color(184,184,184),
        Color(115,255,87)
    }
    local high,high2=1.14,1.09
    
    CreateClientConVar('vch_show_model',1,true,false,'This ConVar is responsible for displaying of your model on the screen.',0,1)
    CreateClientConVar('vch_show_entity',1,true,false,'This ConVar is responsible for displaying of your weapon model on the screen.',0,1)
    CreateClientConVar('vch_show_ragmodhealth',1,true,false,'This ConVar is responsible for displaying of your health via RagMod.',0,1)
    hook.Add("AddToolMenuTabs",'vch.toolmenu',function()
        spawnmenu.AddToolMenuOption('Utilities','User','vch.hud_opt','VERY COOL HUD','','',function(panel)
            panel:CheckBox('#vch.shmodel','vch_show_model')
            panel:CheckBox('#vch.shwmodel','vch_show_entity')
            panel:CheckBox('#vch.shrghealth','vch_show_ragmodhealth')
        end)
    end)

    hook.Add("HUDShouldDraw","vch.hidehud",function(name)if(name=="CHudHealth" or name=="CHudBattery" or name=='CHudAmmo' or name=='CHudSecondaryAmmo')then return false end end)-- убираем дефолтный HUD
    hook.Add('HUDPaint','vch.FREEMANNUTKOPORN',function()
        local LP = LocalPlayer()
        local Health = LP:Health()
        if !LP:IsValid() or !LP:Alive() then return end
        if Health>100 then HP='OVERHEALTH' else HP='HEALTH' end
        if Health>100 then ovr=colors[1] elseif Health<=100 and Health>=81 then ovr=colors[2] elseif Health<=80 and Health>=51 then ovr=colors[3] elseif Health<=50 and Health>=21 then ovr=colors[4] elseif Health<=20 and Health>=11 then ovr=colors[5] elseif Health<=10 then ovr=colors[6]end
        if LP:Armor()>0 then colarmor=Color(105,240,250) else colarmor=Color(0,0,0,0) end
        -- Здоровье
        draw.SimpleText(Health,'HPFONT',ScrW()/4*1.3,(ScrH()/high)-(high*30)-ScrH()/100,ovr)
        draw.SimpleText(HP,'HPFONT',ScrW()/4*1.3,ScrH()/high-ScrH()/100,ovr)
        -- Арморка
        draw.SimpleText(LP:Armor(),'HPFONT',ScrW()/4*1.3,(ScrH()/high2)+(high2*30)-ScrH()/100,colarmor)
        draw.SimpleText('ARMOR','HPFONT',ScrW()/4*1.3,ScrH()/high2-ScrH()/100,colarmor)
        -- Оружие
        if IsValid(LP:GetActiveWeapon())then
            if LP:GetAmmoCount(LP:GetActiveWeapon():GetSecondaryAmmoType())== 0 then
                draw.SimpleText('','HudDefault',ScrW()/1.15,ScrH()/1.09,ovr,TEXT_ALIGN_CENTER)
            elseif LP:GetAmmoCount(LP:GetActiveWeapon():GetSecondaryAmmoType())>=1 then
                draw.SimpleText(LP:GetAmmoCount(LP:GetActiveWeapon():GetSecondaryAmmoType()),'HPFONT',ScrW()/1.2,ScrH()/1.08,ovr,TEXT_ALIGN_CENTER)
            end
            if LP:GetActiveWeapon():Clip1()==-1 and LP:GetAmmoCount(LP:GetActiveWeapon():GetPrimaryAmmoType())!=0 then
                draw.SimpleText(LP:GetAmmoCount(LP:GetActiveWeapon():GetPrimaryAmmoType()), "HPFONT",ScrW()/1.2,ScrH()/1.1,ovr,TEXT_ALIGN_CENTER)
            elseif LP:GetActiveWeapon():Clip1()!=-1 then
                draw.SimpleText(LP:GetActiveWeapon():Clip1().." / "..LP:GetAmmoCount(LP:GetActiveWeapon():GetPrimaryAmmoType()), "HPFONT",ScrW()/1.2,ScrH()/1.125,ovr,TEXT_ALIGN_CENTER)
            end
        end
    end)

    net.Receive('vch.spawnplayer',function()
        timer.Simple(0.5,function()
            if LocalPlayer():Alive() and LocalPlayer():IsValid() then
                vch.weap=vgui.Create('DModelPanel')
                vch.weap:SetPos(ScrW()/2.8,ScrH()/12)
                vch.weap:SetSize(ScrW()/1.05,ScrH()/1.05)
                vch.weap:SetCamPos(Vector(100,180,90))
                if GetConVar('vch_show_entity'):GetBool() then
                    vch.weap:SetModel(LocalPlayer():GetActiveWeapon():GetModel())
                end

                vch.skeletik=vgui.Create('DModelPanel')
                vch.skeletik:SetCamPos(Vector(130,0,35))
                vch.skeletik:SetAnimated(true)
                vch.skeletik:SetPos(ScrW()/8,ScrH()/1.35)
                vch.skeletik:SetSize(ScrW()/3.2,ScrH()/3)
                if GetConVar('vch_show_model'):GetBool() then
                    vch.skeletik:SetModel(LocalPlayer():GetModel())
                    vch.skeletik.Entity:SetSkin(LocalPlayer():GetSkin())
                    for k, value in ipairs(LocalPlayer():GetBodyGroups()) do
                        vch.skeletik.Entity:SetBodygroup(value.id, LocalPlayer():GetBodygroup(value.id))end
                    function vch.skeletik.Entity:GetPlayerColor() return Vector(LocalPlayer():GetPlayerColor())end
                end
            end
        end)
    end)

    timer.Simple(4,function()
        hook.Add('Think','vch.think',function()
            if !GetConVar('vch_show_entity'):GetBool() or LocalPlayer():InVehicle() then
                if vch.weap:IsValid() and LocalPlayer():IsValid() and LocalPlayer():Alive() then vch.weap:SetModel('')end
            else
                if vch.weap:IsValid() and LocalPlayer():IsValid() and LocalPlayer():Alive() and LocalPlayer():GetActiveWeapon():IsValid() then vch.weap:SetModel(LocalPlayer():GetActiveWeapon():GetModel())end
            end
            if !GetConVar('vch_show_model'):GetBool() then
                if vch.skeletik:IsValid() and LocalPlayer():IsValid() and LocalPlayer():Alive() then vch.skeletik:SetModel('')end
            else
                if vch.skeletik:IsValid() and LocalPlayer():IsValid() and LocalPlayer():Alive() then vch.skeletik:SetModel(LocalPlayer():GetModel())
                vch.skeletik.Entity:SetSkin(LocalPlayer():GetSkin())
                for k, value in ipairs(LocalPlayer():GetBodyGroups()) do
                    vch.skeletik.Entity:SetBodygroup(value.id, LocalPlayer():GetBodygroup(value.id))end
                function vch.skeletik.Entity:GetPlayerColor() return Vector(LocalPlayer():GetPlayerColor())end
                end
            end
        end)
    end)

    net.Receive('vch.dieplayer',function()
        if vch.skeletik then vch.skeletik:Remove()end if vch.weap then vch.weap:Remove()end
    end)

    net.Receive('vch.selweapon',function()
        timer.Simple(0.2,function()
            if LocalPlayer():Alive() and vch.weap then
                if not vch.weap:IsValid()then return end
                if LocalPlayer():GetActiveWeapon():IsValid() then vch.weap:SetModel(LocalPlayer():GetActiveWeapon():GetModel())end

                if not LocalPlayer():GetActiveWeapon():IsValid()then return end
                if LocalPlayer():GetActiveWeapon():GetClass()=='gmod_camera' then
                    if vch.weap then
                        vch.weap:SetPos(ScrW()*2,ScrH()*2) vch.skeletik:SetPos(ScrW()*2,ScrH()*2)
                    end
                else
                    if vch.weap then
                        vch.weap:SetPos(ScrW()/2.8,ScrH()/12)
                    end
                    if vch.skeletik then
                        vch.skeletik:SetPos(ScrW()/8,ScrH()/1.35)
                    end
                end
            end
        end)
    end)

    -- Very simple RagMod support
    if ragmod then
        if GetConVar("vch_show_ragmodhealth"):GetBool() then
            RunConsoleCommand("rm_show_health",0)
        end
        hook.Add("Think", "vch.RagModsupport", function()
            if ragmod:IsRagdoll(LocalPlayer()) then
                vch.skeletik:Remove()
                vch.weap:Remove()
            end
        end)
    end
end