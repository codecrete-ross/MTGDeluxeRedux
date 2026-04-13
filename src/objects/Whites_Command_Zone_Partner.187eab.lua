MIN_VALUE = 0
MAX_VALUE = 99

function updateSave()
    local data_to_save = {value1, value2, value3, value4, value5, value6, value7, value8, value9, value10, value11, value12}
    saved_data = JSON.encode(data_to_save)
    self.script_state = saved_data
end


function onLoad(saved_data)
    if saved_data ~= "" then
        local loaded_data = JSON.decode(saved_data)
        --Set up information off of loaded_data
        value1 = loaded_data[1]
        value2 = loaded_data[2]
        value3 = loaded_data[3]
        value4 = loaded_data[4]
        value5 = loaded_data[5]
        value6 = loaded_data[6]
        value7 = loaded_data[7]
        value8 = loaded_data[8]
        value9 = loaded_data[9]
        value10 = loaded_data[10]
        value11 = loaded_data[11]
        value12 = loaded_data[12]
    else
        --Set up information for if there is no saved saved data
        value1 = 0
        value2 = 0
        value3 = 0
        value4 = 0
        value5 = 0
        value6 = 0
        value7 = 0
        value8 = 0
                value9 = 40
                        value10 = 0
                                value11 = 0
                                        value12 = 0
    end

    createBtns()
end


--Beginning Setup

--Make setup button
function createBtns()

local pos = {-1.98,0.1,-0.61}	-- tax1= horizontal, 0.1, hauteur

local pos3 = {-1.98,0.1,0.24}    -- cmd gauche
local pos5 = {-1.98,0.1,0.66}    -- cmd gauche
local pos7 = {-1.98,0.1,1.07}    -- cmd gauche

local pos2 = {2,0.1,-0.61}    -- tax2

local pos4 = {2,0.1,0.24}    -- cmd
local pos6 = {2,0.1,0.66}    -- cmd
local pos8 = {2,0.1,1.07}    -- cmd

local pos9 = {-0.91,0.1,-1.16}    -- life
local pos10 = {-0.22,0.1,-1.16}    -- experience
local pos11 = {0.46,0.1,-1.16}    -- energy
local pos12 = {1.15,0.1,-1.16}    -- poison

    local rot = {0,0,0}
    local h = 150
    local w = 150
    local f_size = 110
    local f_color = {105,105,105,105}
	local bg_color = {0,0,0,0}
	local diff = 0.8

	--center display
	self.createButton({
tooltip='Tax',
        label=tostring(value1),
        click_function="add_subtract",
        function_owner=self,
        position=pos,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color = f_color,
        color = bg_color
    })

    --second display
	self.createButton({
tooltip='Tax',
        label=tostring(value2),
        click_function="add_subtract_2",
        function_owner=self,
        position=pos2,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Commander Damage',
        label=tostring(value3),
        click_function="add_subtract_3",
        function_owner=self,
        position=pos3,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Commander Damage',
        label=tostring(value4),
        click_function="add_subtract_4",
        function_owner=self,
        position=pos4,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Commander Damage',
        label=tostring(value5),
        click_function="add_subtract_5",
        function_owner=self,
        position=pos5,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Commander Damage',
        label=tostring(value6),
        click_function="add_subtract_6",
        function_owner=self,
        position=pos6,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Commander Damage',
        label=tostring(value7),
        click_function="add_subtract_7",
        function_owner=self,
        position=pos7,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Commander Damage',
        label=tostring(value8),
        click_function="add_subtract_8",
        function_owner=self,
        position=pos8,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })


    --second display
  self.createButton({
tooltip='Life',
        label=tostring(value9),
        click_function="add_subtract_9",
        function_owner=self,
        position=pos9,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Experience',
        label=tostring(value10),
        click_function="add_subtract_10",
        function_owner=self,
        position=pos10,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Energy',
        label=tostring(value11),
        click_function="add_subtract_11",
        function_owner=self,
        position=pos11,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

    --second display
  self.createButton({
tooltip='Poison',
        label=tostring(value12),
        click_function="add_subtract_12",
        function_owner=self,
        position=pos12,
        rotation=rot,
        height=h,
        width=w,
        font_size=f_size,
        scale={x=1, y=1, z=1},
        font_color=f_color,
        color = bg_color
    })

end

function add_subtract(_obj, _color, alt_click)
  mod = alt_click and -2 or 2
  new_value = math.min(math.max(value1 + mod, MIN_VALUE), MAX_VALUE)
  if value1 ~= new_value then
    value1 = new_value
    updateDisplay(value1, 0)
    updateSave()
  end
end

function add_subtract_2(_obj, _color, alt_click)
    mod = alt_click and -2 or 2
    new_value = math.min(math.max(value2 + mod, MIN_VALUE), MAX_VALUE)
    if value2 ~= new_value then
      value2 = new_value
      updateDisplay(value2, 1)
      updateSave()
    end
  end

  function add_subtract_3(_obj, _color, alt_click)
      mod = alt_click and -1 or 1
      new_value = math.min(math.max(value3 + mod, MIN_VALUE), MAX_VALUE)
      if value3 ~= new_value then
        value3 = new_value
        updateDisplay(value3, 2)
        updateSave()
      end
    end

    function add_subtract_4(_obj, _color, alt_click)
        mod = alt_click and -1 or 1
        new_value = math.min(math.max(value4 + mod, MIN_VALUE), MAX_VALUE)
        if value4 ~= new_value then
          value4 = new_value
          updateDisplay(value4, 3)
          updateSave()
        end
      end

      function add_subtract_5(_obj, _color, alt_click)
          mod = alt_click and -1 or 1
          new_value = math.min(math.max(value5 + mod, MIN_VALUE), MAX_VALUE)
          if value5 ~= new_value then
            value5 = new_value
            updateDisplay(value5, 4)
            updateSave()
          end
        end

        function add_subtract_6(_obj, _color, alt_click)
            mod = alt_click and -1 or 1
            new_value = math.min(math.max(value6 + mod, MIN_VALUE), MAX_VALUE)
            if value6 ~= new_value then
              value6 = new_value
              updateDisplay(value6, 5)
              updateSave()
            end
          end

          function add_subtract_7(_obj, _color, alt_click)
              mod = alt_click and -1 or 1
              new_value = math.min(math.max(value7 + mod, MIN_VALUE), MAX_VALUE)
              if value7 ~= new_value then
                value7 = new_value
                updateDisplay(value7, 6)
                updateSave()
              end
            end

            function add_subtract_8(_obj, _color, alt_click)
                mod = alt_click and -1 or 1
                new_value = math.min(math.max(value8 + mod, MIN_VALUE), MAX_VALUE)
                if value8 ~= new_value then
                  value8 = new_value
                  updateDisplay(value8, 7)
                  updateSave()
                end
              end

            function add_subtract_9(_obj, _color, alt_click)
                mod = alt_click and -1 or 1
                new_value = math.min(math.max(value9 + mod, MIN_VALUE), MAX_VALUE)
                if value9 ~= new_value then
                  value9 = new_value
                  updateDisplay(value9, 8)
                  updateSave()
                end
              end

            function add_subtract_10(_obj, _color, alt_click)
                mod = alt_click and -1 or 1
                new_value = math.min(math.max(value10 + mod, MIN_VALUE), MAX_VALUE)
                if value10 ~= new_value then
                  value10 = new_value
                  updateDisplay(value10, 9)
                  updateSave()
                end
              end

            function add_subtract_11(_obj, _color, alt_click)
                mod = alt_click and -1 or 1
                new_value = math.min(math.max(value11 + mod, MIN_VALUE), MAX_VALUE)
                if value11 ~= new_value then
                  value11 = new_value
                  updateDisplay(value11, 10)
                  updateSave()
                end
              end

            function add_subtract_12(_obj, _color, alt_click)
                mod = alt_click and -1 or 1
                new_value = math.min(math.max(value12 + mod, MIN_VALUE), MAX_VALUE)
                if value12 ~= new_value then
                  value12 = new_value
                  updateDisplay(value12, 11)
                  updateSave()
                end
              end

function updateDisplay(value, index)
  	self.editButton({index = index, label = tostring(value)})
end