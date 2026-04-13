--Manifest
--Modified by π

pID = 'Manifest'
version = '3.14159'

function onload()
  self.createButton({
  label="+", click_function='registerModule', function_owner=self,
  position={0,0.2,-0.5}, height=120, width=120, font_size=100,
  rotation={0,0,0},tooltip="register "..pID,
  color={0.1,0.1,0.1},font_color={1,1,1}
  })
  Wait.condition(registerModule,function() return Global.getVar('Encoder') ~= nil and true or false end)
end

manifestURL = 'http://cloud-3.steamusercontent.com/ugc/1754682557224978180/6349076AC8C43E2DAE374272421A8D9E19F41641/'

function registerModule()
  enc = Global.getVar('Encoder')
  if enc ~= nil then
		properties = {
  		propID = pID,
  		name = 'Manifest',
  		values = {'mtg_manifested','cardName','cardDesc'},
  		funcOwner = self,
  		tags="tool,face_prop",
  		activateFunc ='toggleManifest',
      visible_in_hand=1
		}
		enc.call("APIregisterProperty",properties)
    value = {
      valueID = 'mtg_manifested',
      validType = 'boolean',
      desc = 'is it manifested?',
      default = false
    }
    enc.call("APIregisterValue",value)
    value = {
      valueID = 'cardName',
      validType = 'string',
      desc = 'save a cards name here',
      default = 'test'
    }
    enc.call("APIregisterValue",value)
    value = {
      valueID = 'cardDesc',
      validType = 'string',
      desc = 'save a cards description here',
      default = 'test'
    }
    enc.call("APIregisterValue",value)
  end
end

function createButtons(t)
  enc = Global.getVar('Encoder')
  if enc ~= nil then
    t.obj.createButton({
      label='',tooltip="[b]Manifest[/b]\nIf the manifested card is a creature, turn it face up by paying its mana cost",
      click_function='toggleManifest', function_owner=self,
      position={0,-0.28,-1.30},rotation={0,0,180},
      scale={0.4,0.4,0.4}, height=250, width=2320, font_size=190,
      color={0.5,0.5,0.5,1}, font_color={1,1,1,1},
    })
    t.obj.createButton({
      label='< Manifest >',tooltip="[b]Manifest[/b]\nIf the manifested card is a creature, turn it face up by paying its mana cost",
      click_function='toggleManifest', function_owner=self,
      position={0,-0.28,-1.29},rotation={0,0,180},
      scale={0.4,0.4,0.4}, height=0, width=0, font_size=190,
      color={0.5,0.5,0.5,1}, font_color={1,1,1,1},
    })
  end
end

function toggleManifest(obj)
  enc = Global.getVar('Encoder')
  if enc ~= nil then

    flip = enc.call("APIgetFlip",{obj=obj})
    data = enc.call("APIobjGetPropData",{obj=obj,propID=pID})

    enc.call("APItoggleProperty",{obj=obj,propID=pID})

    if enc.call("APIobjIsPropEnabled",{obj=obj,propID=pID}) then
      if enc.call("APIobjIsPropEnabled",{obj=obj,propID="Morph"}) then
        enc.call("APIobjDisableProp",{obj=obj,propID="Morph"})
      end
      if flip>0 then
        enc.call("APIFlip",{obj=obj})
        obj.flip()
      end
      data.mtg_manifested = true
      data.cardName=obj.getName()
      data.cardDesc=obj.getDescription()
      obj.setName('Manifest\nColorless Typeless Creature 0CMC')
      obj.setDescription("A manifested permanent is a 2/2 colorless, typeless creature. A manifested creature card may be turned face up for its mana cost any time you have priority. A manifested noncreature card can't be turned face up this way.\n[b]2/2[/b]")
      local decals = obj.getDecals()
      obj.setDecals({})
      if decals ~= nil then
        for k,v in pairs(decals) do
          if v.name ~= "Morph" and v.name ~= "Manifest" then
            obj.addDecal(v)
          end
        end
      end
      obj.addDecal({name='Manifest',url=manifestURL,position={0,-0.28,0},rotation={-90,0,0},scale={2.15,3.05,1}})
    else
      if flip<0 then
        enc.call("APIFlip",{obj=obj})
        obj.flip()
      end
      data.mtg_manifested = false
      obj.setName(data.cardName)
      obj.setDescription(data.cardDesc)
      obj.hide_when_face_down=true
      local decals = obj.getDecals()
      obj.setDecals({})
      if decals ~= nil then
        for k,v in pairs(decals) do
          if v.name ~= "Morph" and v.name ~= "Manifest" then
            obj.addDecal(v)
          end
        end
      end
    end

    local tData=enc.call("APIobjGetValueData",{obj=obj,valueID='tyrantUnified'})
    if tData ~= nil and tData.tyrantUnified~=nil then
      tData.tyrantUnified.hasParsed=false
      enc.call("APIobjSetValueData",{obj=obj,valueID='tyrantUnified',data=tData})
    end

    enc.call("APIobjSetPropData",{obj=obj,propID=pID,data=data})
    enc.call("APIrebuildButtons",{obj=obj})

  end
end