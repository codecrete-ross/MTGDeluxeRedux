local side , text , plr = '' , '' , 'Black'
local timesRolled , randomized = 0 , false

function onObjectRandomize( Object , player_color )
 if Object.getGUID() == self.getGUID() then
  if player_color ~= plr then
   changePlayer(player_color)
  end
  if not randomized then
   randomized = true
   startLuaCoroutine(self, 'whileDrop')
  end
 end
end

function whileDrop()
 while not self.resting do
  coroutine.yield(0) -- Always yield 0 to resume
 end
 randomized = false
 printDiceFace()
 coroutine.yield(1) -- Yield anything other than 0 to break out
end

function printDiceFace()
 local value = self.getValue()
 --You can customize the message per Value
 if value == 1 then
  side = ' rolled a 1!'
 elseif value == 2 then
  side = ' rolled a 2!'
 elseif value == 3 then
  side = ' rolled a 3!'
 elseif value == 4 then
  side = ' rolled a 4!'
 elseif value == 5 then
  side = ' rolled a 5!'
 elseif value == 6 then
  side = ' rolled a 6!'
 elseif value == 7 then
  side = ' rolled a 7!'
 elseif value == 8 then
  side = ' rolled a 8!'
 elseif value == 9 then
  side = ' rolled a 9!'
 elseif value == 10 then
  side = ' rolled a 10!'
 elseif value == 11 then
  side = ' rolled a 11!'
 elseif value == 12 then
  side = ' rolled a 12!'
 elseif value == 13 then
  side = ' rolled a 13!'
 elseif value == 14 then
  side = ' rolled a 14!'
 elseif value == 15 then
  side = ' rolled a 15!'
 elseif value == 16 then
  side = ' rolled a 16!'
 elseif value == 17 then
  side = ' rolled a 17!'
 elseif value == 18 then
  side = ' rolled a 18!'
 elseif value == 19 then
  side = ' rolled a 19!'
 elseif value == 20 then
  side = ' rolled a 20!'
 else
 --Or Remove the If block to make a generic message about what value they rolled
  side = ' made noise in corridor '..value
 end
 text = plr..side
 printToAll(text, self.getColorTint())
 --For if you need to know how many times a player has rolled the dice (optional)
 timesRolled = timesRolled + 1
end

function changePlayer(new)
 plr = new
 timesRolled = 0
 --This changes the color of the Dice to whom ever rolled it
 local rgb = stringColorToRGB(plr)
 local color = {rgb["r"], rgb["g"], rgb["b"]}
end