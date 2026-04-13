function onload()
self.shuffle()
end

function onObjectEnterContainer(bag,_)
    if bag == self then
    self.shuffle() end
end