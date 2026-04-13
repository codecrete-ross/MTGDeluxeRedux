MIN_VALUE = 0
MAX_VALUE = 99

function updateSave()
    local data_to_save = {value1, value2}
    saved_data = JSON.encode(data_to_save)
    self.script_state = saved_data
end


function onLoad(saved_data)
    if saved_data ~= "" then
        local loaded_data = JSON.decode(saved_data)
        --Set up information off of loaded_data
        value1 = loaded_data[1]
        value2 = loaded_data[2]
    else
        --Set up information for if there is no saved saved data
        value1 = 0
        value2 = 0
    end

    createBtns()
end


--Beginning Setup


--Make setup button
function createBtns()
    local pos = {-0.8,0.1,0.1}
    local pos2 = {1.4,0.1,0.1}    -- position Ã  ajuster
    local rot = {0,0,0}
    local h = 250
    local w = 250
    local f_size = 150
    local f_color = {1,1,1,255}
    local bg_color = {0,0,0,0}
    local diff = 0.8
	
	--center display
	self.createButton({
        label=tostring(value1),
        click_function="add_subtract",
        function_owner=self,
        position=pos,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=3, y=3, z=3},
        font_color = f_color,
        color = bg_color
    })

    --second display
	self.createButton({
        label=tostring(value2),
        click_function="add_subtract_2",
        function_owner=self,
        position=pos2,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=3, y=3, z=3},
        font_color=f_color, 
        color = bg_color
    })
	
end

function add_subtract(_obj, _color, alt_click)
  mod = alt_click and -1 or 1
  new_value = math.min(math.max(value1 + mod, MIN_VALUE), MAX_VALUE)
  if value1 ~= new_value then
    value1 = new_value
    updateDisplay(value1, 0)
    updateSave()
  end
end

function add_subtract_2(_obj, _color, alt_click)
    mod = alt_click and -1 or 1
    new_value = math.min(math.max(value2 + mod, MIN_VALUE), MAX_VALUE)
    if value2 ~= new_value then
      value2 = new_value
      updateDisplay(value2, 1)
      updateSave()
    end
  end

function updateDisplay(value, index)
  	self.editButton({index = index, label = tostring(value)})
end