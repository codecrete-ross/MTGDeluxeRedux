function updateSave()
    local data_to_save = {value}
    saved_data = JSON.encode(data_to_save)
    self.script_state = saved_data
end

local scriptingZone = ""
local tes = "56ac72"
local objectCount = 0
local handObjects = ""
local watchedColor = "White"
	local f_color = {1,1,1,255}
	local bg_color = {0,0,0,0}
local timerID = ""
local buttonScale = {x =1, y =1, z =1}
local allColors = {"White","Brown","Red","Orange","Yellow","Green","Teal","Blue","Purple","Pink"}

--saves the color of the player to count the cards of
function onSave()
    return JSON.encode({color = watchedColor})
end
function onLoad(save_state)
    --vvv reload the color of the player to count the cards of. vvv
    if save_state ~= nil and save_state ~= "" then
        local saved_data = JSON.decode(save_state)
        if saved_data ~= nil and saved_data.color ~= nil then
            watchedColor = saved_data.color
        end
    end

    --vvv error check. If matching hand zone doesn't exist, print that error message with fix in chat
    if Player[watchedColor].getHandTransform(1) == nil then
        Wait.time(function()
            broadcastToAll("!! The Hand Cards counter couldn't find a "..watchedColor.." hand zone !! \nSee the chat.", "Red")
            print("Delete the counter without a number, create a "..watchedColor.." hand zone, then reimport the counter.")
            print("After that, you can change the color the counter is watching (right-click it), and remove the "..watchedColor.." hand zone you just created.")
        end, 2, 0)
        return true
    end

    local handTransform = Player[watchedColor].getHandTransform(1)
    destroyPreviousScriptingZonesOnHands(handTransform)

    local data = {
        click_function = "null", function_owner = self,
        label = "0", tooltip = objectCount.." cards in your hand",
        position = {0, 0.12, -0.1}, scale = buttonScale,
        width = 900, height = 800, font_size = 1100,
        color = {1,1,1,0},
        font_color = {255,255,255,255},
    }
    self.createButton(data)

    --vvv adding all the context menu buttons
    self.addContextMenuItem("INCREASE size", increaseScale, true)
    self.addContextMenuItem("[cccccc]decrease[-] size", decreaseScale, true)
    --vvv check that that hand zone exists before creating the matching context menu button
    if Player["White"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count White's Hand", watchWhite, false) end
    if Player["Brown"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [703A16]Brown's[-] Hand", watchBrown, false) end
    if Player["Red"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [DA1917]Red's[-] Hand", watchRed, false) end
    if Player["Orange"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [F3631C]Orange's[-] Hand", watchOrange, false) end
    if Player["Yellow"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [E6E42B]Yellow's[-] Hand", watchYellow, false) end
    if Player["Green"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [30B22A]Green's[-] Hand", watchGreen, false) end
    if Player["Teal"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [20B09A]Teal's[-] Hand", watchTeal, false) end
    if Player["Blue"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [1E87FF]Blue's[-] Hand", watchBlue, false) end
    if Player["Purple"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [9F1FEF]Purple's[-] Hand", watchPurple, false) end
    if Player["Pink"].getHandTransform(1) ~= nil then
        self.addContextMenuItem("Count [F46FCD]Pink's[-] Hand", watchPink, false) end

    scriptingZone = spawnObject({
        type              = "ScriptingTrigger",
        position          = handTransform.position,
        rotation          = handTransform.rotation,
        scale             = handTransform.scale,
    })
end

--get every objects/zones, and destroy any scripting zone in (approximately) the same spot as a hand zone. used to prevent extra build up of an ever-growing number of scripting zones
function destroyPreviousScriptingZonesOnHands(handTransform)
    local allHandPos = {}
    --vvv build a table of all (first) hand positions vvv
    for i, color in ipairs(allColors) do
        local handTrans = Player[color].getHandTransform(1)
        if handTrans ~= nil then
            table.insert(allHandPos, handTrans.position)
        end
    end


    local oldZoneGUIDs = {}
    for i, obj in ipairs(getAllObjects()) do
        if obj.tag == "Scripting" then
            table.insert(oldZoneGUIDs, obj.getGUID())
        end
    end

    local timerrID = ""
    if Global.getVar("timerrID") == nil then --this check is to make sure that another card counter tool isn't also trying to destroy previously-existing zones
        timerrID = Wait.time(function() --Waiting before checking in order to give time for someone to delete the tool, in case it erroneously destroys useful scripting zones
            for i, guid in ipairs(oldZoneGUIDs) do
                local obj = getObjectFromGUID(guid)
                if obj ~= nil then
                    --vvv compare the zone's XY position to every hand zones'
                    local pos = obj.getPosition()
                    for j, handPos in ipairs(allHandPos) do
                        if  pos.x < handPos.x +1 and --scripting zone is too far right
                            pos.x > handPos.x -1 and --scripting zone is too far left
                            pos.z < handPos.z +1 and --scripting zone is too far forward
                            pos.z > handPos.z -1 then --scripting zone is too far back
                                obj.destruct()
                                break
                        end
                    end
                end
            end
        end, 10, 0)

        Global.setVar("timerrID", timerrID) --set timerrID to make sure that zones are destroyed only once
    end
end

function null() end

function increaseScale()
    buttonScale = {
        x = buttonScale.x +0.1,
        y = buttonScale.y +0.1,
        z = buttonScale.z +0.1
    }
    self.editButton({index = 0, scale = buttonScale})
end
function decreaseScale()
    buttonScale = {
        x = buttonScale.x -0.1,
        y = buttonScale.y -0.1,
        z = buttonScale.z -0.1,
    }
    self.editButton({index = 0, scale = buttonScale})
end

function watchWhite()
    watchedColor = "White"
    setNameAndTint(255, 255, 255)
    repositionScriptingZone() end
function watchBrown()
    watchedColor = "Brown"
    setNameAndTint(158, 118, 90)
    repositionScriptingZone() end
function watchRed()
    watchedColor = "Red"
    setNameAndTint(240, 115, 115)
    repositionScriptingZone() end
function watchOrange()
    watchedColor = "Orange"
    setNameAndTint(236, 138, 89)
    repositionScriptingZone() end
function watchYellow()
    watchedColor = "Yellow"
    setNameAndTint(210, 209, 104)
    repositionScriptingZone() end
function watchGreen()
    watchedColor = "Green"
    setNameAndTint(109, 165, 107)
    repositionScriptingZone() end
function watchTeal()
    watchedColor = "Teal"
    setNameAndTint(113, 200, 187)
    repositionScriptingZone() end
function watchBlue()
    watchedColor = "Blue"
    setNameAndTint(124, 177, 237)
    repositionScriptingZone() end
function watchPurple()
    watchedColor = "Purple"
    setNameAndTint(196, 100, 255)
    repositionScriptingZone() end
function watchPink()
    watchedColor = "Pink"
    setNameAndTint(255, 146, 223)
    repositionScriptingZone() end

function setNameAndTint(rColor, gColor, bColor)
    self.setName(watchedColor.."'s Hand Cards counter")
    self.setColorTint({rColor/255, gColor/255, bColor/255})
end

--repositions the scripting zone to a new hand's position/rotation/scale.
function repositionScriptingZone()
    local handTransform = Player[watchedColor].getHandTransform(1)
    if handTransform ~= nil then
        scriptingZone.setPosition(handTransform.position)
        scriptingZone.setRotation(handTransform.rotation)
        scriptingZone.setScale(handTransform.scale)
    end
end


function onObjectEnterScriptingZone(zone, enter_object)
    if zone == scriptingZone then
        if timerID ~= "" then --checks so we don't try to stop a non ID and get an error
            Wait.stop(timerID)
        end
        timerID = Wait.time(|| countHandCards(), 0.15, 0) --Add a timer to prevent errors of cards being counted while still in transit
    end
end
function onObjectLeaveScriptingZone(zone, leave_object)
    if zone == scriptingZone then
        if timerID ~= "" then --checks so we don't try to stop a non ID and get an error
            Wait.stop(timerID)
        end
        timerID = Wait.time(|| countHandCards(), 0.15, 0) --Add a timer to prevent errors of cards being counted while still in transit
    end
end
function countHandCards()
    handObjects = Player[watchedColor].getHandObjects(1)
    objectCount = 0 --set to -1 because an object is still counted as being in hand when it leaves the zone
    for j, obj in ipairs(handObjects) do
        if obj.tag == "Card" then
            objectCount = objectCount+1
        end
    end
    if objectCount > 9 then
        self.editButton({
            index = 0,
            label = objectCount,
  color=bg_color,
  font_color=f_color,
            tooltip = objectCount.." cards in hand",
            width = 900
        })
    else
        self.editButton({
            index = 0,
            label = objectCount,
  color=bg_color,
  font_color=f_color, 
            tooltip = objectCount.." cards in hand",
            width = 600
        })
    end
end