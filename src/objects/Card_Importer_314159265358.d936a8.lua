-- this thingy has been modified by π for his table
-- if you take it and try to use it AS-IS it might not work and break other stuff on your table
-- get the vanilla version from the original un-modified mod here, by Amuzet:
-- https://steamcommunity.com/sharedfiles/filedetails/?id=1838051922
-- if you do take my modified version, please let me know
-- just in case, I might have it set to non-interactable to filter out folks who can't script at all

--By Amuzet
mod_name,version='Card Importer',3.14159265358
self.setName('[854FD9]'..mod_name..' [49D54F]'..version)
author,WorkshopID,GITURL='76561198045776458','https://steamcommunity.com/sharedfiles/filedetails/?id=1838051922','https://raw.githubusercontent.com/Amuzet/Tabletop-Simulator-Scripts/master/Magic/Importer.lua'

--[[Classes]]
local TBL={__call=function(t,k)if k then return t[k] end return t.___ end,__index=function(t,k)if type(t.___)=='table'then rawset(t,k,t.___())else rawset(t,k,t.___)end return t[k] end}
function TBL.new(d,t)if t then t.___=d return setmetatable(t,TBL)else return setmetatable(d,TBL)end end

textItems={}

newText=setmetatable(   --pieHere, txt rotation
  {type='3DText',
  position={0,2,0},
  rotation={90,0,0}},
  {__call=function(t,c,p,text,f)
    t.position=p
    t.rotation=Vector(90,Player[c].getPointerRotation()+180,0)
    local o=spawnObject(t)
    table.insert(textItems,o)
    o.TextTool.setValue(text)
    o.TextTool.setFontSize(f or 50)
    o.TextTool.setFontColor(c)
    return function(t)
      if t then
        o.TextTool.setValue(t)
      else
        for i,oo in ipairs(textItems) do
          if oo==o then
            table.remove(textItems,i)
          end
        end
        o.destruct()
      end
    end
  end})

--[[Variables]]
local Deck,Tick,Test,Quality,Back=1,0.01,false,TBL.new('large',{}),TBL.new('http://cloud-3.steamusercontent.com/ugc/1647720103762682461/35EF6E87970E2A5D6581E7D96A99F8A575B7A15F/',{})
--[[Card Spawning Class]]

local Card=setmetatable({n=1,image=false},
  {__call=function(t,c,qTbl,all_parts_json)
    success,errorMSG=pcall(function()

      if all_parts_json==nil then all_parts_json='' end

      --NeededFeilds in c:name,type_line,cmc,card_faces,oracle_text,power,toughness,loyalty
      c.face,c.oracle,c.back='','',Back[qTbl.player] or Back.___
      local n,state,qual=t.n,false,Quality[qTbl.player]

      local imagesuffix=''
      if c.image_status~='highres_scan' then      -- cache buster for low quality images
        imagesuffix='?'..tostring(os.date("%x")):gsub('/', '')
      end

      t.n=n+1
      --Check for card's spoiler image quality
      --Oracle text Handling for Split then DFC then Normal
      if c.card_faces and c.image_uris then
        for i,f in ipairs(c.card_faces) do
          if c.cmc then
            f.name=f.name:gsub('"','')..'\n'..f.type_line..' '..c.cmc..'CMC'
          else
            f.name=f.name:gsub('"','')..'\n'..f.type_line..' '..f.cmc..'CMC'
          end
          if i==1 then cardName=f.name end
          c.oracle=c.oracle..f.name..'\n'..setOracle(f)..(i==#c.card_faces and''or'\n')
        end
      elseif c.card_faces then
        local f=c.card_faces[1]
        if c.cmc then
          cardName=f.name:gsub('"','')..'\n'..f.type_line..' '..c.cmc..'CMC DFC'
        else
          cardName=f.name:gsub('"','')..'\n'..f.type_line..' '..f.cmc..'CMC DFC'
        end
        c.oracle=setOracle(f)
      else
        cardName=c.name:gsub('"','')..'\n'..c.type_line..' '..c.cmc..'CMC'
        c.oracle=setOracle(c)
      end
      local backDat=nil
      --Image Handling
      if qTbl.deck and qTbl.image and qTbl.image[n] then
        c.face=qTbl.image[n]
      elseif c.card_faces and not c.image_uris then --DFC REWORKED for STATES!
        local faceAddress=c.card_faces[1].image_uris.normal:gsub('%?.*',''):gsub('normal',qual)..imagesuffix
        local backAddress=c.card_faces[2].image_uris.normal:gsub('%?.*',''):gsub('normal',qual)..imagesuffix
        if faceAddress:find('/back/') and backAddress:find('/front/') then
          local temp=faceAddress;faceAddress=backAddress;backAddress=temp
        end
        if t.image then faceAddress,backAddress=t.image,t.image end
        c.face=faceAddress
        local f=c.card_faces[2]
        local name
        if c.cmc then
          name=f.name:gsub('"','')..'\n'..f.type_line..' '..c.cmc..'CMC DFC'
        else
          name=f.name:gsub('"','')..'\n'..f.type_line..' '..f.cmc..'CMC DFC'
        end

        local oracle=setOracle(f)
        local b=n
        if qTbl.deck then b=qTbl.deck+n end
        backDat={
          Transform={posX=0,posY=0,posZ=0,rotX=0,rotY=0,rotZ=0,scaleX=1,scaleY=1,scaleZ=1},
          Name="Card",
          Nickname=name,
          Description=oracle,
          Memo=c.oracle_id,
          CardID=b*100,
          CustomDeck={[b]={FaceURL=backAddress,BackURL=c.back,NumWidth=1,NumHeight=1,Type=0,BackIsHidden=true,UniqueBack=false}},
          LuaScriptState=all_parts_json,
          LuaScript=not(all_parts_json=='') and cardScript or ''
        }
      elseif t.image then --Custom Image
        c.face=t.image
        t.image=false
      elseif c.image_uris then
        c.face=c.image_uris.normal:gsub('%?.*',''):gsub('normal',qual)..imagesuffix
        if cardName:lower():match('geralf') then
          c.face=c.image_uris.normal:gsub('%?.*',''):gsub('normal','png'):gsub('jpg','png')..imagesuffix
        end
      end

      -- prepare cardDat
      local cardDat={
        Transform={posX=0,posY=0,posZ=0,rotX=0,rotY=0,rotZ=0,scaleX=1,scaleY=1,scaleZ=1},
        Name="Card",
        Nickname=cardName,
        Description=c.oracle,
        Memo=c.oracle_id,
        CardID=n*100,
        CustomDeck={[n]={FaceURL=c.face,BackURL=c.back,NumWidth=1,NumHeight=1,Type=0,BackIsHidden=true,UniqueBack=false}},
        LuaScriptState=all_parts_json,
        LuaScript=not(all_parts_json=='') and cardScript or ''
      }
      if backDat then
        cardDat.States={[2]=backDat}
      end

      -- Spawn
      if not(qTbl.deck) or qTbl.deck==1 then        --Spawn solo card
        local spawnDat={
          data=cardDat,
          position=qTbl.position or {0,2,0},
          rotation=Vector(0,Player[qTbl.color].getPointerRotation(),0)
        }
        spawnObjectData(spawnDat)
        uLog(qTbl.color..' spawned '..c.name:gsub('\n.*',''))
        endLoop()
      else                          --Spawn deck
        if Deck==1 then             --initialize deckDat
          deckDat={}
          deckDat={
            Transform={posX=0,posY=0,posZ=0,rotX=0,rotY=0,rotZ=0,scaleX=1,scaleY=1,scaleZ=1},
            Name="Deck",
            Nickname=Player[qTbl.color].steam_name or "Deck",
            Description=qTbl.full or "Deck",
            DeckIDs={},
            CustomDeck={},
            ContainedObjects={},
          }
        end
        deckDat.DeckIDs[Deck]=cardDat.CardID      -- add card info into deckDat
        deckDat.CustomDeck[n]=cardDat.CustomDeck[n]
        deckDat.ContainedObjects[Deck]=cardDat
        if Deck<qTbl.deck then
          qTbl.text('Spawning here\n'..Deck..' cards loaded')
          Deck=Deck+1
        elseif Deck==qTbl.deck then
          local ctrlRot=vector(0,0,0)
          if qTbl.rot and qTbl.rot=='facedown' then
            ctrlRot=vector(0,0,180)
          end
          local spawnDat={
            data=deckDat,
            position=qTbl.position or {0,2,0},
            rotation=Vector(0,Player[qTbl.color].getPointerRotation(),0)+ctrlRot
          }
          spawnObjectData(spawnDat)
          Player[qTbl.color].broadcast('All '..Deck..' cards loaded!',{0.5,0.5,0.5})
          Deck=1
          endLoop()
        end
      end
    end)
    if not success then
      printToAll('\nSomething went wrong and the importer crashed, giving the error:',{1,0,0})
      printToAll(errorMSG,{0.8,0,0})
      printToAll("If you were doing everything you were supposed to, please let Pie know on discord or the workshop page (please remember what you typed to get the error, and the error message itself).\n",{0,1,1})
      restart()
    end
  end})

function setOracle(c)local n='\n[b]'
  if c.power then
    n=n..c.power..'/'..c.toughness
  elseif c.loyalty then
    n=n..tostring(c.loyalty)
  else
    n=false
  end
  return c.oracle_text..(n and n..'[/b]'or'')
end

function restart()
  Wait.frames(function() printToAll('Restarting Importer...',{0,0.5,1}) end, 1)
  Importer.request={}
  for i,o in ipairs(textItems) do
    if o~=nil then
      o.destruct()
    end
  end
  reloading=true
  endLoop()
  self.reload()
  Wait.frames(function() printToAll('Importer restarted',{0,0.5,1}) end, 1)
  return
end

function setCard(wr,qTbl,nCards,redo)
  if reloading==true then return end

  success,errorMSG=pcall(function()

    if nCards==nil then nCards=1 end

    if wr.error then
      if wr.error:lower():match('service unavailable') then
        if n404==nil then n404=0 end
        n404=n404+1
        if n404<3 then
          printToAll('\n[sup]When quering scryfall: \n[i][add8e6]'..wr.url..'[-][/i][/sup]\n'..
                     'the servers timed out... trying the query one more time\n',{1,0.5,0})
          WebRequest.get(wr.url,function(a)setCard(a,qTbl,nCards)end)
          return
        else
          printToAll(' ')
          broadcastToAll('[i][add8e6]api.scryfall.com[-][/i] servers are offline or unresponsive\n(timing out on requests)\n'..
                         'Please try again in a few minutes\n',{0.8,0,0})
          endLoop()
          restart()
          return
        end
      elseif originalData==nil and not(wr.text) then
        printToAll('\n[sup]When quering scryfall: \n[i][add8e6]'..wr.url..'[-][/i][/sup]\n'..
                   '[b][i]Scryfall[/i][/b] servers are giving the error:\n'..
                   wr.error..'\n',{0.8,0,0})
        endLoop()
        restart()
        return
      end
    else
      n404=0
    end

    if wr.text then
      local json=JSONdecode(wr.text)

      if json.object=='list' and json.data then
        json=json.data[1]
      end

      redoSearch=false
      searchStr=''
      if json.lang~='en' then         -- ensure english language prints
        redoSearch=true
      elseif json.image_status~='highres_scan' then    -- ensure high-quality image scans
        redoSearch=true
      elseif json.set=='tsr' or json.set=='afr' then     -- I don't like TSR old-school style images
        redoSearch=true
      end
      if redo~=nil then               -- set to "true" when spawning a list, or contains data from original search
        redoSearch=redo
      end

      if redoSearch then
        searchStr=searchStr..'+lang%3Aen+is%3Ahires+-set%3Atsr+-set%3Aafr'
      end

      if json.object=='card' and json.name and redoSearch then
        local cardName=json.name:gsub('%W','')
        WebRequest.get('https://api.scryfall.com/cards/search?q='..'!'..cardName..searchStr,function(wr)
          local st=wr.text:find('{"object":"card"')
          local en=findClosingBracket(wr.text,st)
          if st and en then
            wr={text=wr.text:sub(st,en)}
            setCard(wr,qTbl,nCards,false)
          else    -- alternative search gave no results, load original card
            getTokensMakeCard(json,qTbl,nCards)
            return
          end
        end)
        return
      elseif json.object=='card' and json.name then
        getTokensMakeCard(json,qTbl,nCards)
        return
      elseif json.object=='error' then
        printToColor(json.details,qTbl.color,{0.8,0,0})
        endLoop()
        return
      end
    else
      error('error in setCard(): No wr.text returned. Contact Pie.')
    end
    endLoop()

  end)
  if not success then
    if wr.url then printToAll('\nWhen quering scryfall: \n[i][add8e6]'..wr.url..'[-][/i]',{1,0,0}) end
    printToAll(' \nImporter crashed, giving the error:',{1,0,0})
    printToAll(errorMSG,{0.8,0,0})
    printToAll("If you were doing everything you were supposed to, please let Pie know on the workshop page (please remember what you typed to get the error, and the error message itself).",{0,1,1})
    restart()
  end
end

function getTokensMakeCard(json,qTbl,nCards)

  local oracle=''
  if json.card_faces then
    oracle=oracle..'\n'..json.card_faces[1].oracle_text
    oracle=oracle..'\n'..json.card_faces[2].oracle_text
  else
    oracle=json.oracle_text
  end
  oracle=oracle:lower()

  local ntp=0
  local ntd=0
  local all_parts_json=''
  local token_uris={}
  if json.all_parts and not(json.layout=='token' or json.layout=='emblem') then
    for iii,t in ipairs(json.all_parts) do
      if t.type_line:lower():find('emblem') or (t.component and t.component == "token") then
        table.insert(token_uris,t.uri)
      end
    end
  elseif (oracle:find('create') and oracle:find(' token')) or oracle:find(' emblem') then
    token_uris=parseForToken(oracle,qTbl,true)
  end

  for iii,tokenUri in ipairs(token_uris) do
    ntp=ntp+1
    WebRequest.get(tokenUri,function(wrt)
      local txt=wrt.text
      local cardStart=string.find(txt,'{"object":"card"',0)
      local cardEnd = findClosingBracket(txt,cardStart)
      if cardStart~=nil and cardEnd~=nil then
        txt=txt:sub(cardStart,cardEnd)
        local rmfields={'multiverse_ids','colors','color_identity','keywords','all_parts','legalities','games','artist_ids','promo_types','prices','related_uris','purchase_uris'}
        for _,rmfield in ipairs(rmfields) do
          local st=txt:find('"'..rmfield..'"'..':')
          if st~=nil then
            local en=findClosingBracket(txt,st+string.len('"'..rmfield..'"'..':'))
            txt=txt:sub(1,st-1)..txt:sub(en+2,-1)
          end
        end
        txt=txt:sub(1,-2)..'}'
        local comma=''
        if ntd>0 then
          comma=','
        end
        all_parts_json=all_parts_json..comma..txt
        ntd=ntd+1
      else
        ntp=ntp-1
      end

      if ntd==ntp and ntp>0 then
        all_parts_json='{"object":"list","total_cards":'..ntd..',"data":['..all_parts_json..']}'
      end

    end)
    if iii>5 then break end
  end

  Wait.condition(function()
    for nCard=1,nCards do
      -- addNotebookTab({title='json',body=all_parts_json})
      Card(json,qTbl,all_parts_json)
    end
  end, function() return ntp==ntd end)
end

function parseForToken(oracle,qTbl,returnURLs)

  oracle=oracle:lower()
  oracle=oracle:gsub(' and ',' ')     -- easier parsing without this
  oracle=oracle:gsub('%."','".')      -- move periods outside of quotes
  if not((oracle:find('create') and oracle:find(' token')) or oracle:find(' emblem')) then
    Player[qTbl.color].broadcast('No tokens found',{0.9,0.9,0.9})
    endLoop()
    return
  end

  local token_uris={}
  local nSpawned=0

  ------------------------------------------------------------------------------
  -- emblem parsing
  local in1=oracle:find('emblem with "')
  if in1~=nil then
    in1=in1+12
    if qTbl.target then
      local cName=qTbl.target.getName():gsub('\n.*','')
      nSpawned=nSpawned+1
      if returnURLs==true then
        table.insert(token_uris,'https://api.scryfall.com/cards/search?q=t:emblem+'..cName)
      else
        WebRequest.get('https://api.scryfall.com/cards/search?q=t:emblem+'..cName,function(wr)spawnList(wr,qTbl)end)
      end
    else
      in2=oracle:find('"',in1+1)
      local eOracle=oracle:sub(in1,in2)
      nSpawned=nSpawned+1
      if returnURLs==true then
        table.insert(token_uris,'https://api.scryfall.com/cards/search?q=t:emblem+oracle:'..eOracle)
      else
        WebRequest.get('https://api.scryfall.com/cards/search?q=t:emblem+oracle:'..eOracle,function(wr)spawnList(wr,qTbl)end)
      end
    end
  end

  ------------------------------------------------------------------------------
  -- token parsing

  -- indoracle: processed oracle text to look for indexes, start and end of token description chunk
  local indoracle=oracle

  while indoracle:find('"') do            -- 1. blank out text within quotes
    i1=indoracle:find('"')
    i2=indoracle:find('"',i1+1)
    indoracle=indoracle:sub(1,i1-1)
    for i=i1,i2 do
      indoracle=indoracle..'_'
    end
    indoracle=indoracle..oracle:sub(i2+1,-1)
  end
  indoracle:gsub('. it has','  it has')   -- 2. combine sentences if a sentence starts with "It has"


  local ind1,ind2,ind3=nil,nil,0
  ind3=indoracle:find('create[sd]?')      -- 'create' must appear first
  -- the following words always start (or end) a token description chunk
  local startWords={'create[sd]?','that many','or more','tapped','a number of','a','an','twice','x',
                  'one','two','three','four','five','six','seven','eight','nine','ten'}
  local keepParsing=true

  while keepParsing do

    ind1=nil
    ind2=indoracle:find('token',ind3)   -- find 'token'
    if ind2 then
      ind1=ind3                         -- start of chunk is the end of the previous one
      ind3=indoracle:find('%.',ind2)    -- default end of chunk is a period

      local rind1=indoracle:len()-ind1+1    --reverse string ind1
      local rind2=indoracle:len()-ind2+1    --reverse string ind2

      for _,word in ipairs(startWords) do

        -- ind1: look for a starting word, searching *back* from 'token'
        local r1=indoracle:reverse():find(' '..word:reverse()..' ',rind2)
        if r1 and r1<rind1 then
          rind1=r1
          ind1=indoracle:len()-rind1+1
          ind1=indoracle:find(' ',ind1)
        end

        -- ind2: look for a starting word, searching *forward* from 'token'
        local i3=indoracle:find(' '..word..' ',ind2)
        if i3 and i3<ind3 then
          ind3=i3
        end
      end

    end

    if not(ind1 and ind2 and ind3) then

      keepParsing=false
      if returnURLs==true then
        return token_uris
      elseif nSpawned==0 then
        Player[qTbl.color].broadcast('No tokens found',{0.9,0.9,0.9})
        endLoop()
      end

    else

      local searchStr='t:token+-is:dfc'   -- don't want dfc tokens
      local foundType=false
      local preToken = oracle:sub(ind1,ind2-1)
      local postToken = oracle:sub(ind2,ind3)

      -- remove any descriptive/count words in prefix, only want color,type and pow/tou
      for _,div in pairs(startWords) do
        preToken=preToken:gsub(' '..div..' ',' ')
      end

      -- are there colors listsed in prefix?
      local colors=''
      for k,v in pairs({w='white',u='blue',b='black',r='red',g='green',c='colorless'})do
        if preToken:find(v)then
          preToken=preToken:gsub(v,'')
          colors=colors..k
        end
      end
      if colors~='' then
        searchStr=searchStr..'+c='..colors
      end

      -- is there pow/tou in prefix?
      local power,toughness=nil,nil
      if preToken:find('%d/%d')then
        power,toughness=preToken:match('(%d+)/(%d+)')
        preToken=preToken:gsub('%d+/%d+','')
        searchStr=searchStr..'+pow='..power..'+tou='..toughness
      end
      if preToken:find('x/x')then
        power,toughness='x','x'
        searchStr=searchStr..'+pow='..power..'+tou='..toughness
        preToken=preToken:gsub('x/x','')
      end

      -- all remaining words in prefix should be type
      local crOn,enOn,arOn=false,false,false
      for type in preToken:gmatch('%S+') do
        success,errorMSG=pcall(function()
          preToken=preToken:gsub(type,'')
        end)
        if success then
          if type:match('%a') then
            searchStr=searchStr..'+t:'..type
            if type=='creature' then crOn=true end
            if type=='enchantment' then enOn=true end
            if type=='artifact' then arOn=true end
            foundType=true   -- only do the search if some sort of type is detected
          end
        end
      end
      if crOn then      -- it's a creature, specify if it's also an artifact or enchantment
        if not(enOn) then
          searchStr=searchStr..'+-t:enchantment'
        end
        if not(arOn) then
          searchStr=searchStr..'+-t:artifact'
        end
      else
        searchStr=searchStr..'+-t:creature'
      end

      -- is there a name for the token?
      if postToken:find('named ') then
        local st=postToken:find('named ')+6
        local en=postToken:find('%.',st)
        local en2=postToken:find(' with ',st)
        if en2 and en2<en then en=en2 end
        local name=postToken:sub(st,en-1)
        if name then
          searchStr=searchStr..'+name:"'..name..'"'
          if name:find('festering goblin') or name:find('goldmeadow harrier') then
            searchStr=searchStr:gsub('t:token+','')
          end
        end
      end

      -- is there a quote of text after 'token', e.g. token with "this creature gets +1/+1"
      if postToken:find('"') then
        local q1=postToken:find('"')
        local q2=postToken:find('"',q1+1)
        if q1 and q2 then
          local tOracle=postToken:sub(q1,q2)
          -- searchStr=searchStr..'+oracle:'..tOracle   -- can't get this to work
          -- look for each word in oracle text separately
          tOracle=tOracle:sub(2,-2):gsub('%{.-%}','')..'.'
          for word in tOracle:gmatch("([%a']+)[%s%.]") do
            searchStr=searchStr..'+oracle:'..word
          end
        end
      end

      -- look for any keywords in stuff after 'token'
      local keywords={'deathtouch','defender','devour','double strike','flying','haste','infect',
          'hexproof','indestructible','lifelink','menace','reach','trample','vigilance','decayed','training'}
      for _,v in pairs(keywords)do
        if postToken:find(v) then
          searchStr=searchStr..'+keyword:"'..v..'"'
          postToken:gsub(v,'')
        else
          searchStr=searchStr..'+-keyword:"'..v..'"'
        end
      end

      -- creature with no other data at all?
      local badStr='t:token+-is:dfc+t:creature+-t:enchantment+-t:artifact+-keyword:"deathtouch"+-keyword:"defender"+-keyword:"devour"+-keyword:"double strike"+-keyword:"flying"+-keyword:"haste"+-keyword:"infect"+-keyword:"hexproof"+-keyword:"indestructible"+-keyword:"lifelink"+-keyword:"menace"+-keyword:"reach"+-keyword:"trample"+-keyword:"vigilance"+-keyword:"decayed"+-keyword:"training"'

      if searchStr:match('zombie') or searchStr:match('treasure') or searchStr:match('clue') then
        searchStr=searchStr..'-set:sld'
      end
      if foundType and searchStr~=badStr then
        -- addNotebookTab({title='token',body='https://api.scryfall.com/cards/search?q='..searchStr})
        nSpawned=nSpawned+1
        local searchStr0=searchStr --..'+prefer:newest+is:hires'
        if returnURLs==true then
          table.insert(token_uris,'https://api.scryfall.com/cards/search?q='..searchStr0)
        else
          WebRequest.get('https://api.scryfall.com/cards/search?q='..searchStr0,function(wr)    -- look for hires first
            if wr.text:find('"object": "error"') then   -- if no hires try all
              WebRequest.get('https://api.scryfall.com/cards/search?q='..searchStr,function(wr)spawnList(wr,qTbl)end)
            else
              local txt=wr.text
              local cardStart=string.find(txt,'{"object":"card"',startHere)
              local cardEnd = findClosingBracket(txt,cardStart)
              if cardStart~=nil and cardEnd~=nil then
                setCard({text=txt:sub(cardStart,cardEnd)},qTbl,1,false)
              end
            end
          end)
        end
      end

    end
  end

  if returnURLs==true then
    return token_uris
  end

end

function spawnList(wr,qTbl)

  success,errorMSG=pcall(function()
    uLog(wr.url)
    txt=wr.text

    -- addNotebookTab({title='wr',body=wr.text})

    if txt then
      local txtStart = txt:sub(1,20)
      local jsonType = txtStart:match('{"object":"(%w+)"')
      if jsonType=='list' then
        local nCards=txt:match('"total_cards":(%d+)')
        local hasMore  = txt:match('"has_more":true')
        if nCards~=nil then nCards=tonumber(nCards) else return end
        if tonumber(nCards)>200 or hasMore then
          Player[qTbl.color].broadcast('This search gives too many results and would likely crash TTS.\n'..
                                       'Please refine your search to be more narrow.\n'..
                                       'You could check out [i][add8e6]https://scryfall.com/docs/syntax[-][/i] to see the search syntax options.',{1,0,0})
          if textItems[#textItems] then
            textItems[#textItems].destruct()
            table.remove(textItems,#textItems)
          end
          endLoop()
          return
        end
        local last=0
        local cards={}
        for i=1,nCards do
          start=string.find(txt,'{"object":"card"',last+1)
          if start==nil then return end
          last=findClosingBracket(wr.text,start)
          if last==nil then return end
          table.insert(cards,txt:sub(start,last))
          qTbl.deck=i
          Wait.time(function()
            setCard({text=cards[i]},qTbl,1,false)
          end, i*Tick)
        end
        return

      elseif jsonType=='card' then
        setCard({text=txt},qTbl,1)
        return

      elseif jsonType=='error' then
        local json=JSONdecode(txt)
        printToAll('\nWhen quering scryfall: \n[i][add8e6]'..wr.url..'[-][/i] \n'..
                   '[b][i]Scryfall[/i][/b] JSON returns error:\n'..
                   json.details,{0.8,0,0})
      end
    end
    endLoop()
  end)
  if not success then
    printToAll('Importer crashed, giving the error:',{1,0,0})
    printToAll(errorMSG,{0.8,0,0})
    printToAll("If you were doing everything you were supposed to, please let Pie know on the workshop page (please remember what you typed to get the error, and the error message itself).",{0,1,1})
    restart()
  end
end

--[[DeckFormatHandle]]
local sOver={['10ED']='10E',DAR='DOM',MPS_AKH='MP2',MPS_KLD='MPS',FRF_UGIN='UGIN'}
local dFile={
  uidCheck=',%w+-%w+-%w+-%w+-%w+',uid=function(line)
    local num,uid=string.match('__'..line..'__','__%a+,(%d+).+,([%w%-]+)__')
    return num,'https://api.scryfall.com/cards/'..uid end,

  dckCheck='%[[%w_]+:%w+%]',dck=function(line)
    local num,set,col,name=line:match('(%d+).%W+([%w_]+):(%w+)%W+(%w.*)')
    local alter=name:match(' #(http%S+)')or false
    name=name:gsub(' #.+','')
    if set:find('DD3_')then set=set:gsub('DD3_','')
    elseif sOver[set]then set=sOver[set]end
    set=set:gsub('_.*',''):lower()
    return num,'https://api.scryfall.com/cards/'..set..'/'..col,alter end,

  decCheck='%[[%w_]+%]',dec=function(line)
    local num,set,name=line:match('(%d+).%W+([%w_]+)%W+(%w.*)')
    if num==nil or name==nil then
      return 0,'',''
    end
    local alter=name:match(' #(http%S+)')or false
    name=name:gsub(' #.+','')
    if set:find('DD3_')then set=set:gsub('DD3_','')
    elseif sOver[set]then set=sOver[set]end
    set=set:gsub('_.*',''):lower()
    name=name:gsub('%(.+',''):gsub('%s',''):lower()
    return num,'https://api.scryfall.com/cards/named?fuzzy='..name..'&set='..set,alter end,

  -- pie's attempt to spawn set/cnum (removed due to websites using weird set codes)
  -- mtgaCheck='%d+ .- %(%w+%) %d+',mtg=function(line)
  --   local num,name,set,cnum=line:match('(%d+) (.-) %((%w+)%) (%d+)')
  --   print(num,' ',name,' ',set,' ',cnum)
  --   name=name:gsub(' #.+',''):gsub('%(.+',''):gsub('%s',''):lower()
  --   set=set:gsub('_.*',''):lower()
  --   return num,'https://api.scryfall.com/cards/named?fuzzy='..name..'&set='..set,alter end,
  --   -- return num,'https://api.scryfall.com/cards/'..set..'/'..cnum,false end,

  defCheck='%d+.%w+',def=function(line)
    local num,name=line:match('(%d+).(.*)')
    local alter=name:match(' #(http%S+)') or false
    name=name:gsub(' #.+',''):gsub('%(.+',''):gsub('%s',''):lower()
    return num,'https://api.scryfall.com/cards/named?fuzzy='..name,alter end
  }

--[[Deck spawning]]
function spawnDeck(wr,qTbl)
  success,errorMSG=pcall(function()
    if wr.text:find('!DOCTYPE')then
      uLog(wr.url,'Mal Formated Deck '..qTbl.color)
      Player[qTbl.color].broadcast('Your deck list could not be found\nMake sure the deck is set to PUBLIC',{1,0.5,0})
      if textItems[#textItems] then
        textItems[#textItems].destruct()
        table.remove(textItems,#textItems)
      end
      endLoop()
    else
      uLog(wr.url,'Deck Spawned by '..qTbl.color)
      local sideboard=''
      qTbl.image={}
      local deck,list={},wr.text:gsub('\n%S*Sideboard(.*)',function(a)sideboard=a return ''end)
      if sideboard~=''then
        Player[qTbl.color].broadcast('Sideboard and maybeboard found and pasted into notebook.\nType [i]scryfall deck[/i] into chat to spawn it.')
        uNotebook(qTbl.url,sideboard)
      end

      local nDeck=0
      for b in list:gmatch('([^\r\n]+)')do
        for k,v in pairs(dFile)do
          if type(v)=='string'and b:find(v) then
            local n,url,r=dFile[k:sub(1,3)](b)
            table.insert(deck,{n,url})
            nDeck=nDeck+n
            break
          end
        end
      end
      qTbl.deck=nDeck

      for i,dat in ipairs(deck) do
        local nCards=dat[1]
        local url=dat[2]
        Wait.time(function()
          WebRequest.get(url,function(c)setCard(c,qTbl,nCards)end)
        end,i*Tick)
      end

    end
  end)
  if not success then
    printToAll('Importer crashed, giving the error:',{1,0,0})
    printToAll(errorMSG,{0.8,0,0})
    printToAll("If you were doing everything you were supposed to, please let Pie know on the workshop page (please remember what you typed to get the error, and the error message itself).",{0,1,1})
    restart()
  end
end

setCSV=4
function spawnCSV(wr,qTbl)
  local side,deck,list='',{},wr.text
  local nDeck=0
  for line in list:gmatch('([^\r\n]+)')do
    local tbl,l={},','..line:gsub(',("[^"]+"),',function(g)return','..g:gsub(',','')..','end)
    l=l:gsub(',',', ')
    for csv in l:gmatch(',([^,]+)')do
      if csv:len()==1 then
        break
      else
        table.insert(tbl,csv:sub(2))
      end
    end
    if #tbl<setCSV-1 then
      uLog(tbl)printToAll('Tell Pie that an Error occored in spawnCSV:\n'..qTbl.full)
      return
      endLoop()
    elseif not tbl[2]:find('%d+')then--FirstCSVLine
    elseif (setCSV==3) or (setCSV==4 and tbl[1]:find('main')) or (setCSV==7 and not tbl[1]:find('board')) then
      local b='https://api.scryfall.com/cards/named?fuzzy='..tbl[3]
      if tbl[setCSV] and tbl[setCSV]~='000'then
        b=b..'&set='..tbl[setCSV]
      end
      local nCards=tbl[2]
      table.insert(deck,{nCards,b})
      nDeck=nDeck+nCards
    else--Side/Maybe
      side=side..tbl[2]..' '..tbl[3]..'\n'
      uLog(side)
    end
  end
  if side~='' then
    Player[qTbl.color].broadcast('Sideboard and maybeboard found and pasted into notebook.\nType [i]scryfall deck[/i] into chat to spawn it.')
    uNotebook(qTbl.url,side)
  end
  qTbl.deck=nDeck
  for i,dat in ipairs(deck) do
    local nCards,url=dat[1],dat[2]
    Wait.time(function()
      WebRequest.get(url,function(c)
        local t=JSONdecode(c.text)
        if t.object~='card'then
          if url:find('&') then
            WebRequest.get(url:gsub('&.+',''),function(c)setCard(c,qTbl,nCards)end)
          else
            WebRequest.get('https://api.scryfall.com/cards/named?fuzzy=blankcard',function(c)setCard(c,qTbl,nCards)end)
          end
        else
          setCard(c,qTbl,nCards)
        end
      end)
    end,i*Tick*2)
  end
end

local DeckSites={
  frogtown=function(a)
    return a:gsub('#',''),function(wr,qTbl)
      local st=wr.text:find("<script>")
      local en=wr.text:find("</script>")
      local txt=wr.text:sub(st,en)
      st=txt:find('{')
      en=findClosingBracket(txt,st)
      txt=txt:sub(st,en)

      local keyID=txt:match('"keyCard":"(.-)"')
      local deckName=txt:match('"name":"(.-)"')
      qTbl.full=deckName

      -- pcall(function()
        local sst=txt:find('"sideboard":%[')+12
        local sen=txt:find(']',sst)
        local side=txt:sub(sst,sen)
        local nSideIDs=0
        local sideIDs={}
        local st,en=0,0
        local keepGoing=true
        while keepGoing do
          st=side:find('"',en+1)
          if st==nil then keepGoing=false break end
          en=side:find('"',st+1)
          if en==nil then keepGoing=false break end
          local cardID=side:sub(st+1,en-1)
          if not(sideIDs[cardID]) then
            sideIDs[cardID]=1
            nSideIDs=nSideIDs+1
          else
            sideIDs[cardID]=sideIDs[cardID]+1
          end
        end

        if nSideIDs>0 then
          local sideboard=''
          local sDone=0
          local nDelay=0
          for cardID,nCards in pairs(sideIDs) do
            nDelay=nDelay+1
            Wait.time(function()
              WebRequest.get('https://api.scryfall.com/cards/'..cardID,
                function(c)
                  cardName=c.text:match('"name":"(.-)"')
                  sideboard=sideboard..nCards..' '..cardName..'\n'
                  sDone=sDone+1
                end)
            end,nDelay*Tick*2)
          end
          Wait.condition(function()
            Player[qTbl.color].broadcast(deckName..' sideboard found and pasted into notebook.\nType [i]scryfall deck[/i] into chat to spawn it.')
            uNotebook(deckName,sideboard)
          end,function() return sDone==nSideIDs end,30)
        end
      -- end)

      local mst=txt:find('"mainboard":%[')+12
      local men=txt:find(']',mst)
      local main=txt:sub(mst,men)
      local mainIDs={}
      local st,en=0,0
      local keepGoing=true
      qTbl.deck=0
      while keepGoing do
        st=main:find('"',en+1)
        if st==nil then keepGoing=false break end
        en=main:find('"',st+1)
        if en==nil then keepGoing=false break end
        local cardID=main:sub(st+1,en-1)
        if not(mainIDs[cardID]) then
          mainIDs[cardID]=1
        else
          mainIDs[cardID]=mainIDs[cardID]+1
        end
      end
      qTbl.deck=0
      for cardID,nCards in pairs(mainIDs) do
        qTbl.deck=qTbl.deck+nCards
        Wait.time(function()
          WebRequest.get('https://api.scryfall.com/cards/'..cardID,
            function(c)
              setCard(c,qTbl,nCards)
            end)
        end,qTbl.deck*Tick*2)
      end

    end
  end,

  moxfield=function(a)
    local urlSuffix = a:match("moxfield%.com/decks/(.*)")
    local deckID = urlSuffix:match("([^%s%?/$]*)")
    local url = "https://api.moxfield.com/v2/decks/all/" .. deckID .. "/"
    return url,function(wr,qTbl)
      local deckName = wr.text:match('"name":"(.-)","description"'):gsub("\\u(%x%x%x%x)",function (x) return string.char(tonumber(x,16)) end)
      qTbl.full=deckName
      local startInd=1
      local endInd
      local keepGoing=true
      local cards={}
      n=0
      while keepGoing do
        n=n+1
        startInd=wr.text:find('{"quantity":',startInd)
        if startInd==nil then keepGoing=false break end
        endInd=findClosingBracket(wr.text,startInd)
        if endInd==nil then keepGoing=false break end
        local cardSnip = wr.text:sub(startInd,endInd)
        card={
          quantity=cardSnip:match('"quantity":(%d+)'),
          boardType=cardSnip:match('"boardType":"(%a+)"'),
          scryfall_id=cardSnip:match('"scryfall_id":"(.-)"'),
          name=cardSnip:match('"name":"(.-)"'):gsub("\\u(%x%x%x%x)",function (x) return string.char(tonumber(x,16)) end),
        }
        table.insert(cards,card)
        startInd=endInd+1
      end
      local sideboard=''
      qTbl.deck=0
      for i,card in ipairs(cards) do
        if card.boardType=='sideboard' or card.boardType=='maybeboard' then
          sideboard=sideboard..card.quantity..' '..card.name..'\n'
        else
          -- for i=1,card.quantity do
            qTbl.deck=qTbl.deck+card.quantity
            Wait.time(function()
              WebRequest.get('https://api.scryfall.com/cards/'..card.scryfall_id,
                function(c)setCard(c,qTbl,card.quantity)end)end,qTbl.deck*Tick*2)
          -- end
        end
      end
      if sideboard~='' then
        Player[qTbl.color].broadcast(deckName..' sideboard and maybeboard found and pasted into notebook.\nType [i]scryfall deck[/i] into chat to spawn it.')
        uNotebook(deckName,sideboard)
      end
    end
  end,

  deckstats=function(a)return a:gsub('%?cb=%d.+','')..'?include_comments=1&export_txt=1',spawnDeck end,
  pastebin=function(a)return a:gsub('com/','com/raw/'),spawnDeck end,
  deckbox=function(a)return a..'/export',function(r,qTbl)
    local wr={url=r.url}
    wr.text=r.text:match('%Wbody%W(.+)%W%Wbody%W'):gsub('<br.?>','\n')
    spawnDeck(wr,qTbl)end
  end,
  mtgdecks=function(a)return a..'/dec',spawnDeck end,
  -- scryfall=function(a)return'https://api.scryfall.com'..a:match('(/decks/.*)')..'/export/text',spawnDeck end,
  -- scryfall=function(a)setCSV=7 return'https://api.scryfall.com'..a:match('(/decks/.*)')..'/export/csv',spawnCSV end,
  scryfall=function(a)
    local deckID = a:match('/decks/(.*)'):gsub('?.+','')
    local url = 'https://api.scryfall.com/decks/' .. deckID .. '/export/json'
    return url,function(wr,qTbl)
      local deckName = wr.text:match('"name": "(.-)"')
      qTbl.full=deckName
      local st=1
      local en=1
      local keepGoing=true
      local sideboard=''
      qTbl.deck=0
      while keepGoing do
        st=string.find(wr.text,'{%s-"object": "deck_entry"',st)
        if st==nil then keepGoing=false break end
        en=findClosingBracket(wr.text,st)
        if en==nil then keepGoing=false break end
        local cardSnip = wr.text:sub(st,en)
        st=en+1
        if not(cardSnip:match('"card_digest": null')) then
          local section = cardSnip:match('"section": "(%a+)"')
          local digestSt=cardSnip:find('"card_digest": {')+15
          local digestEn=findClosingBracket(cardSnip,digestSt)
          local card_digest = cardSnip:sub(digestSt,digestEn)
          local count = cardSnip:match('"count": (%d+)')
          local scryfallID = card_digest:match('"id": "(.-)"')
          local name = card_digest:match('"name": "(.-)"')
          -- local setCode = card_digest:match('"set": "(.-)"')
          -- local collectorNum = card_digest:match('"collector_number": "(%d+)"')
          if section=='maybeboard' or section=='outside' or section=='sideboard' then
            sideboard=sideboard..count..' '..name..'\n'
          else
            -- for i=1,count do
              qTbl.deck=qTbl.deck+count
              Wait.time(function()
                WebRequest.get('https://api.scryfall.com/cards/'..scryfallID,
                  function(wr)
                    for i=1,count do
                      Card(JSONdecode(wr.text),qTbl)
                    end
                  end)
              end, qTbl.deck*Tick*2)
            -- end
          end
        end
      end
      if sideboard~='' then
        Player[qTbl.color].broadcast(deckName..' sideboard and maybeboard found and pasted into notebook.\nType [i]scryfall deck[/i] into chat to spawn it.')
        uNotebook(deckName,sideboard)
      end
    end
  end,
  tappedout=function(a)if a:find('/lists/')then setCSV=3 else setCSV=4 end
    return a:gsub('.cb=%d+','')..'?fmt=csv',spawnCSV end,
--A function which returns a url and function which handels that url's output
  mtggoldfish=function(a)
    if a:find('/archetype/')then return a,function(wr,qTbl)Player[qTbl.color].broadcast('This is an Archtype!\nPlease spawn a user-made deck.',{0.9,0.1,0.1})endLoop()end
    elseif a:find('/deck/')then return a:gsub('/deck/','/deck/download/'):gsub('#.+',''),spawnDeck
    else return a,function(wr,qTbl)Player[qTbl.color].broadcast('This MTGgoldfish url is malformated.')end end end,
  archidekt=function(a)
    url = 'https://archidekt.com/api/decks/'..a:match('/(%d+)')..'/small/?format=json'
    return url,function(wr,qTbl)

      local keepGoing=true
      local categories={}
      local catSt=wr.text:find('"categories":%[{"id"')
      catSt=catSt+13
      local catEn=findClosingBracket(wr.text,catSt)
      local categoriesSnip=wr.text:sub(catSt,catEn)
      local st,en=0,0
      n=0
      while keepGoing do
        st=categoriesSnip:find('{',en)
        if st==nil then keepGoing=false break end
        en=categoriesSnip:find('}',st)
        if en==nil then keepGoing=false break end
        local name=categoriesSnip:sub(st,en):match('"name":"(.-)"')
        local include=categoriesSnip:sub(st,en):match('"includedInDeck":(.-),')
        categories[name]=include~='false'
      end

      local startInd=1
      local endInd
      local keepGoing=true
      local cards={}
      n=0
      while keepGoing do
        n=n+1
        startInd=wr.text:find('{"card":',startInd)
        if startInd==nil then keepGoing=false break end
        endInd=findClosingBracket(wr.text,startInd)
        if endInd==nil then keepGoing=false break end
        local cardSnip = wr.text:sub(startInd,endInd)
        card={
          quantity=cardSnip:match('"quantity":(%d+)'),
          name=cardSnip:match('"name":"(.-)"'):gsub("\\u(%x%x%x%x)",function (x) return string.char(tonumber(x,16)) end),
          scryfall_id=cardSnip:match('"uid":"(.-)"'),
          category=cardSnip:match('"categories":%["(.-)"')
        }
        table.insert(cards,card)
        startInd=endInd+1
      end
      local deckName
      local rm = wr.text:sub(endInd,-1)
      while rm:find('"name":') do
        ind=rm:find('"name":')
        deckName=rm:match('"name":"(.-)"')
        qTbl.full=deckName
        rm=rm:sub(ind+6,-1)
      end
      qTbl.deck=0
      local board=''
      for _,card in pairs(cards) do
        if card.category~=nil and not(categories[card.category]) then
          board=board..card.quantity..' '..card.name..'\n'
        else
          -- for i=1,card.quantity do
            qTbl.deck=qTbl.deck+card.quantity
            Wait.time(function()
              WebRequest.get('https://api.scryfall.com/cards/'..card.scryfall_id,function(c) setCard(c,qTbl,card.quantity) end)
            end,qTbl.deck*Tick*2)
          -- end
        end
      end
      if board~='' then
        Player[qTbl.color].broadcast(deckName..' sideboard and maybeboard found and pasted into notebook.\nType [i]scryfall deck[/i] into chat to spawn it.')
        uNotebook(deckName,board)
      end
    end
  end,
  cubetutor=function(a)return a,function(wr,qTbl)
    local cube,html={},wr.text:sub(100000)
    html:gsub('class="cardPreview ([^>]*>[^<]*)<',function(b)
        local s,c=b:match('cloudfront.net/([^/]+)/[^>]+>(.+)')
        if s then s=s:gsub('_.+','')
          if s:len()>3 and s:find('DDA...')then s=s:sub(4)end
        else c=b:match('>(.+)');s='pgru' end
        table.insert(cube,'https://api.scryfall.com/cards/named?fuzzy='..c..'&set='..s)
        return''end)
    qTbl.deck=#cube
    for i,u in ipairs(cube)do
      Wait.time(function()
          WebRequest.get(u,function(c)
              local t=JSONdecode(c.text)
              if t.object~='card' then
                WebRequest.get(u:gsub('&.+',''),function(c)setCard(c,qTbl,1)end)
              else setCard(c,qTbl,1)end end)end,i*Tick*2)
    end end end,
  cubecobra=function(a)return a:gsub('/cube/(%w+)/','download/csv'),function(wr,qTbl)
    local cube,list={},wr.text:gsub('[^\r\n]+','',1)
    if not qTbl.image or type(qTbl.image)~='table'then qTbl.image={}end
    for line in list:gmatch('([^\r\n]+)')do
      local tbl,n,l={},0,line:gsub('.-"','',2)
      log(line)
      table.insert(tbl,line:match('"([^"]+)"'))
      for csv in l:gmatch('(,.-),')do log(csv)
        if csv:len()==1 then table.insert(tbl,false)
        else table.insert(tbl,csv:gsub('"',''))end end
      if n<10 then n=n+1 log(tbl)end
      --if tbl[12]:find('http')then qTbl.image[n]=tbl[12]:match('"([^"]+)')end
      local b='https://api.scryfall.com/cards/'..tbl[5]..'/'..tbl[6]
      table.insert(cube,b)
    end
    qTbl.deck=#cube
    for i,url in ipairs(cube)do
      Wait.time(function()
        WebRequest.get(url,function(c)setCard(c,qTbl,1)end)
      end,i*Tick*2)
    end
  end
end}

--------------------------------------------------------------------------------
---- Booster pack generation ----
--------------------------------------------------------------------------------
local apiSet='http://api.scryfall.com/cards/random?q=is:booster+s:'
function rarity(m,r,u)
  if math.random(1,m or 36)==1 then return'r:mythic'
  elseif math.random(1,r or 8)==1 then return'r:rare'
  elseif math.random(1,u or 4)==1 then return'r:uncommon'
  else return'r:common'end end
function typeCo(p,t)local n=math.random(#p-1,#p)for i=13,#p do if n==i then p[i]=p[i]..'+'..t else p[i]=p[i]..'+-('..t..')'end end return p end

local Booster=setmetatable({
  dom=function(p)return typeCo(p,'t:legendary')end,
  war=function(p)return typeCo(p,'t:planeswalker')end,
  znr=function(p)return typeCo(p,'t:land+(is:spell+or+pathway)')end,
  tsp='tsb',mb1='fmb1',mh2='h1r',bfz='exp',ogw='exp',kld='mps',aer='mps',akh='mp2',hou='mp2',stx='sta'
},{__call=function(t,set,n)
  local pack,u={},apiSet..set..'+'
  u=u:gsub('%+s:%(','+(')
  if not n and t[set]and type(t[set])=='function'then
    return t[set](t(set,true))
  else
    for c in('wubrg'):gmatch('.')do table.insert(pack,u..'r:common+c>='..c)end
    for i=1,6 do table.insert(pack,u..'r:common+-t:basic')end
    --masterpiece math
    if not n and((t[set]and math.random(1,144)==1)or('tsp mb1 mh2'):find(set))then
      pack[#pack]=apiSet..t[set]end
    for i=1,3 do table.insert(pack,u..'r:uncommon')end
    table.insert(pack,u..rarity(8,1))
    return pack
  end
end})

--ReplacementSlot
function rSlot(p,s,a,b)for i,v in pairs(p)do if i~=6 then p[i]=v..a else p[i]=apiSet..s..'+'..rarity()..b end end return p end

--Weird Boosters
Booster['stx']=function()
  local pack,u={},apiSet..'stx+'
  -- 1 mystical archive card  (Uncommon, Rare, or Mythic Rare, 50% chance japanese)
  if math.random(2)==1 then table.insert(pack,'http://api.scryfall.com/cards/random?q=set:sta+r>common+lang:en')
  else table.insert(pack,'http://api.scryfall.com/cards/random?q=set:sta+r>common+lang:ja') end
  table.insert(pack,u..'t:lesson+-r:u')             -- 1 lesson card (Common, Rare, or Mythic Rare)
  table.insert(pack,u..rarity(8,1))                 -- 1 rare (7/8 chance) or mythic rare (1/8 chance)
  for i=1,3 do table.insert(pack,u..'r:u') end      -- 3 uncommons
  for _,c in pairs({'w','u','b','r','g'}) do table.insert(pack,u..'r:c+c:'..c) end              -- 8 commons
  for i=1,3 do table.insert(pack,u..'r:c+-t:basic') end
  if math.random(3)==1 then table.insert(pack,u) else table.insert(pack,u..'r:c+-t:basic') end  -- 33% chance foil of any rarity (66% chance another common)
  return pack
end
Booster['2xm']=function(p)p[11]=p[#p]for i=9,10 do p[i]=apiSet..'2xm'..'+'..rarity()end return p end
for s in('isd dka soi emn'):gmatch('%S+')do
  Booster[s]=function(p)return rSlot(p,s,'+-is:transform','+is:transform')end end
for s in('mid'):gmatch('%S+')do--Crimson Moon
  Booster[s]=function(p)local n=math.random(#p-1,#p)for i,v in pairs(p)do if i==6 or i==n then p[i]=p[i]..'+is:transform'else p[i]=p[i]..'+-is:transform'end end return p end end
for s in('cns cn2'):gmatch('%S+')do
  Booster[s]=function(p)return rSlot(p,s,'+-wm:conspiracy','+wm:conspiracy')end end
for s in('rav gpt dis rtr gtc dgm grn rna'):gmatch('%S+')do
  Booster[s]=function(p)return rSlot(p,s,'+-t:land','+t:land+-t:basic')end end
for s in('ice all csp mh1 khm'):gmatch('%S+')do
  Booster[s]=function(p)p[6]=apiSet..s..'+t:basic+t:snow'return p end end

--Custom Booster Packs
Booster.STANDARD=function(qTbl)
  local pack,u={},'http://api.scryfall.com/cards/random?q=f:standard+'
  for c in ('wubrg'):gmatch('.')do
    table.insert(pack,u..'r:common+c:'..c)end
  for i=1,5 do table.insert(pack,u..'r:common+-t:basic')end
  for i=1,3 do table.insert(pack,u..'r:uncommon')end
  table.insert(pack,u..rarity(8,1))
  table.insert(pack,u..'t:basic')
  table.insert(pack,u:sub(1,39)..'(set:tafr+or+set:tstx+or+set:tkhm+or+set:tznr+or+set:sznr+or+set:tm21+or+set:tiko+or+set:tthb+or+set:teld)')
  for i=#pack-1,#pack do
    if math.random(1,2)==1 then
      pack[i]=u..'(border:borderless+or+frame:showcase+or+frame:extendedart+or+set:plist+or+set:sta)'
    end end
  return pack end
Booster.CONSPIRACY=function(qTbl)--wubrgCCCCCTUUURT
  local p=Booster('(s:cns+or+s:cn2)')
  local z=p[#p]:gsub('r:%S+',rarity(9,6,3))
  table.insert(p,z)
  p[6]=p[math.random(11,12)]
  for i,s in pairs(p)do
    if i==6 or i==#p then
      p[i]=p[i]..'+wm:conspiracy'
    else p[i]=p[i]..'+-wm:conspiracy'end end
  return p end
Booster.INNISTRAD=function(qTbl)--wubrgDCCCCUUUDRD
  local p=Booster('(s:isd+or+s:dka+or+s:avr+or+s:soi+or+s:emn+or+s:mid)')
  local z=p[#p]:gsub('r:%S+',rarity(8,1))
  table.insert(p,z)
  p[11]=p[12]
  for i,s in pairs(p)do
    if i==6 or i==#p or i==#p-2 then
      p[i]=p[i]..'+is:transform'
    else p[i]=p[i]..'+-is:transform'end end
  return p end
Booster.RAVNICA=function(qTbl)--wubrgLmmmCCUUURL
  local l,p='t:land+-t:basic',Booster('(s:rav+or+s:gpt+or+s:dis+or+s:rtr+or+s:gtc+or+s:dgm+or+s:grn+or+s:rna)')
  table.insert(p,p[#p])
  for i=7,9 do p[i]=p[6]..'+id>=2'end
  for i,s in pairs(p)do
    if i==6 or i==#p then
      p[i]=p[i]:gsub('r:%S+',rarity(9,6,3))..'+'..l
    else p[i]=p[i]..'+-'..l end end
  return p end

function spawnPack(qTbl,pack)
  qTbl.deck=#pack
  qTbl.mode='Deck'
  qTbl.rot='facedown'
  log(pack)
  for i,u in pairs(pack)do
    Wait.time(function()WebRequest.get(u,function(wr)
          setCard(wr,qTbl,1,false)end)end,i*Tick)end
end
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

--[[Importer Data Structure]]
Importer=setmetatable({
  --Variables
  request={},
  --Functions
  Search=function(qTbl)
    if reloading==true then return end
    qTbl.name=encodeString(qTbl.name)
    WebRequest.get('https://api.scryfall.com/cards/search?q='..qTbl.name,
      function(wr)spawnList(wr,qTbl)end)
  end,

  Back=function(qTbl)
    if reloading==true then return end
    if qTbl.target then
      qTbl.url=qTbl.target.getJSON():match('BackURL": "([^"]*)"')
    end
    Back[qTbl.player]=qTbl.url
    Player[qTbl.color].broadcast('Card backs set to\n'..qTbl.url,{0.9,0.9,0.9})
    endLoop()
  end,

  Spawn=function(qTbl)
    if reloading==true then return end
    -- qTbl.name=encodeString(qTbl.name)
    qTbl.name=qTbl.name:gsub('%W','')
    if qTbl.oracleid==nil then
      WebRequest.get('https://api.scryfall.com/cards/named?fuzzy='..qTbl.name,function(wr)
        local obj=JSONdecode(wr.text)
        if obj.object=='card' and obj.type_line:match('Token')then
          WebRequest.get('https://api.scryfall.com/cards/search?unique=card&q=t%3Atoken+-is%3Adfc+prefer%3Anewest+is%3Ahires+'..qTbl.name,
            function(wr) spawnList(wr,qTbl) end)
          return false
        else
          setCard(wr,qTbl,1)
        end
      end)
    else
      WebRequest.get('https://api.scryfall.com/cards/search?q=lang%3Aen+prefer%3Anewest+oracleid%3A'..qTbl.oracleid,
        function(wr) spawnList(wr,qTbl) end)
      return false
    end
  end,

  Token=function(qTbl)
    if reloading==true then return end

    if qTbl.target and qTbl.target.script_state and qTbl.target.script_state:match('{"object":"list","total_cards":') then
      tokenDat=JSONdecode(qTbl.target.script_state)
      qTbl.deck=#tokenDat.data
      for _,tdat in pairs(tokenDat.data) do
        Card(tdat,qTbl)
      end
      return
    end

    qTbl.name=qTbl.name:gsub('%W','')
    WebRequest.get('https://api.scryfall.com/cards/search?q='..qTbl.name,function(wr)
    -- WebRequest.get('http://api.scryfall.com/cards/named?fuzzy='..qTbl.name,function(wr)
      local st=wr.text:find('{"object":"card"')
      local en=findClosingBracket(wr.text,st)
      local json
      if st~=nil and en~=nil then
        json=JSONdecode(wr.text:sub(st,en))
      end
      if json~=nil and json.all_parts then
        qTbl.deck=0 --#json.all_parts-1
        for _,v in ipairs(json.all_parts) do
          if v.component == 'token' or v.name:lower():match('emblem') then
            if json.id~=v.id then
              qTbl.deck=qTbl.deck+1
              WebRequest.get(v.uri,function(wr)setCard(wr,qTbl,1,false)end)
            end
          end
        end
      elseif json~=nil and json.object=='card' then
        local oracle=json.oracle_text
        if json.card_faces then
          oracle=''
          for _,f in ipairs(json.card_faces)do
            oracle=oracle..json.name:gsub('"','\'')..'\n'..setOracle(f)
          end
        end
        parseForToken(oracle,qTbl)
      elseif qTbl.target then
        local o=qTbl.target.getDescription():lower()
        if o:find('create') and (o:find('token') or o:find('emblem')) then
          parseForToken(o,qTbl)
        else
          Player[qTbl.color].broadcast('No tokens found',{0.9,0.9,0.9})
          endLoop()
        end
      else
        Player[qTbl.color].broadcast('No tokens found',{0.9,0.9,0.9})
        endLoop()
      end
    end)
  end,

  Print=function(qTbl)
    if reloading==true then return end
    -- qTbl.name=encodeString(qTbl.name)
    qTbl.name=qTbl.name:gsub('%W','')
    local url='https://api.scryfall.com/cards/search?unique=prints&q='
    local url0='https://api.scryfall.com/cards/named?fuzzy='
    if('plains island swamp mountain forest'):find(qTbl.name)then
      --url=url:gsub('prints','art')end
      Wait.frames(function()
        broadcastToColor('Please do NOT try to print basic lands\nThere are so many, it *WILL* crash TTS. '..
          'If you would like a specific basic specify that in your decklist or specify the set within a search, '..
          'e.g. by typing\n        [i]scryfall search forest set=[b]KHM[/b][/i]',qTbl.color,{0.7,0.7,0.7})
      end,1)
      endLoop()
    else
      if qTbl.oracleid==nil then
        WebRequest.get(url0..qTbl.name,function(wr)
          local cardName=nil
          pcall(function() cardName=wr.text:match('"name":"(.-)"'):gsub('%W','') end)
          if cardName~=nil then
            WebRequest.get(url..'!'..cardName,function(wr)spawnList(wr,qTbl)end)
          else
            WebRequest.get(url..qTbl.name,function(wr)spawnList(wr,qTbl)end)
          end
        end)

      else
        WebRequest.get(url..'oracleid%3A'..qTbl.oracleid,function(wr)spawnList(wr,qTbl)end)
      end
    end
  end,

  Legalities=function(qTbl)
    if reloading==true then return end
    -- qTbl.name=encodeString(qTbl.name)
    qTbl.name=qTbl.name:gsub('%W','')
    WebRequest.get('http://api.scryfall.com/cards/named?fuzzy='..qTbl.name,function(wr)
      if wr.error then
        printToColor('Network error: '..(wr.error or 'unknown'),qTbl.color,{0.8,0,0})
        endLoop()
        return
      end
      if wr.text:match('"object": "error"') then
        printToColor(wr.text:match('"details": "(.-)"'),qTbl.color,{0.8,0,0})
        endLoop()
      else
        local cardName=wr.text:match('"name":"(.-)"')
        if cardName == nil then
          printToColor('Could not parse card name from response',qTbl.color,{0.8,0,0})
          endLoop()
          return
        end
        printToAll('\n[i]'..cardName..'[/i] format legality:')
        printToAll('----------------------')
        local ok, legalities = pcall(JSONdecode, wr.text:match('"legalities":({[^}]+})'))
        if not ok or legalities == nil then
          printToColor('Could not parse legalities',qTbl.color,{0.8,0,0})
          endLoop()
          return
        end
        for f,l in pairs(legalities)do
          if l:match('not') then
            printToAll(f..': [ff0000]'..l:gsub('_',' ')..'[-]')
          else
            printToAll(f..': [008000]'..l:gsub('_',' ')..'[-]')
          end
        end
        printToAll('----------------------')
        endLoop()
      end
    end)
  end,

  Legal=function(qTbl)
    if reloading==true then return end
    -- qTbl.name=encodeString(qTbl.name)
    qTbl.name=qTbl.name:gsub('%W','')
    WebRequest.get('http://api.scryfall.com/cards/named?fuzzy='..qTbl.name,function(wr)
      if wr.error then
        printToColor('Network error: '..(wr.error or 'unknown'),qTbl.color,{0.8,0,0})
        endLoop()
        return
      end
      if wr.text:match('"object": "error"') then
        printToColor(wr.text:match('"details": "(.-)"'),qTbl.color,{0.8,0,0})
        endLoop()
      else
        local cardName=wr.text:match('"name":"(.-)"')
        if cardName == nil then
          printToColor('Could not parse card name from response',qTbl.color,{0.8,0,0})
          endLoop()
          return
        end
        printToAll('\n[i]'..cardName..'[/i] format legality:')
        printToAll('----------------------')
        local ok, legalities = pcall(JSONdecode, wr.text:match('"legalities":({[^}]+})'))
        if not ok or legalities == nil then
          printToColor('Could not parse legalities',qTbl.color,{0.8,0,0})
          endLoop()
          return
        end
        for f,l in pairs(legalities)do
          if l:match('not') then
            printToAll(f..': [ff0000]'..l:gsub('_',' ')..'[-]')
          else
            printToAll(f..': [008000]'..l:gsub('_',' ')..'[-]')
          end
        end
        printToAll('----------------------')
        endLoop()
      end
    end)
  end,

  Text=function(qTbl)
    if reloading==true then return end
    -- qTbl.name=encodeString(qTbl.name)
    qTbl.name=qTbl.name:gsub('%W','')
    WebRequest.get('https://api.scryfall.com/cards/named?format=text&fuzzy='..qTbl.name,function(wr)
        if wr.error then
          printToColor('Network error: '..(wr.error or 'unknown'),qTbl.color,{0.8,0,0})
          endLoop()
          return
        end
        if qTbl.target then qTbl.target.setDescription(wr.text)
        else broadcastToAll(wr.text)end
        endLoop()end)end,

  Rules=function(qTbl)
    if reloading==true then return end
    -- qTbl.name=encodeString(qTbl.name)
    qTbl.name=qTbl.name:gsub('%W','')
    WebRequest.get('https://api.scryfall.com/cards/named?fuzzy='..qTbl.name,function(wr)
      if wr.error then
        broadcastToColor('Network error: '..(wr.error or 'unknown'),qTbl.color,{0.8,0,0})
        endLoop()
        return
      end
      local ok, cardDat = pcall(JSONdecode, wr.text)
      if not ok or cardDat == nil then
        broadcastToColor('Could not parse card data',qTbl.color,{0.8,0,0})
        endLoop()
        return
      end
      if cardDat.object=="error" then
        broadcastToColor(cardDat.details,qTbl.color,{0.9,0.9,0.9})
        endLoop()
      elseif cardDat.object=="card" then
        WebRequest.get(cardDat.rulings_uri,function(wr)
          if wr.error then
            broadcastToColor('Network error fetching rulings: '..(wr.error or 'unknown'),qTbl.color,{0.8,0,0})
            endLoop()
            return
          end
          local ok2, data = pcall(JSONdecode, wr.text)
          if not ok2 or data == nil then
            broadcastToColor('Could not parse rulings data',qTbl.color,{0.8,0,0})
            endLoop()
            return
          end
          local text='[00cc88]'
          if data.object=='list' then
            data=data.data
          end
          if data~=nil and data[1] then
            for _,v in pairs(data) do
              text=text..v.published_at..'[-]\n[ff7700]'..v.comment..'[-][00cc88]\n'
            end
          else
            text='No Rulings'
          end
          if text:len()>1000 then
            uNotebook(cardDat.name,text)
            broadcastToAll('Rulings for [i]'..cardDat.name..'[/i] are too long!\nThey have been pasted into the Notebook',{0.9,0.9,0.9})
          -- elseif qTbl.target then
            -- qTbl.target.setDescription(text)
          else
            broadcastToAll('Rulings for [i]'..cardDat.name..'[/i]:\n'..text,{0.9,0.9,0.9})
          end
          endLoop()
        end)
      end
    end)
  end,

  Mystery=function(qTbl)
    if reloading==true then return end
    local t,url={},'http://api.scryfall.com/cards/random?q=set:mb1+'
    for _,r in pairs({'common','uncommon'})do
      for _,c in pairs({'w','u','b','r','g'})do
        table.insert(t,url..('r:%s+c:%s+id:%s'):format(r,c,c))
      end
    end
    table.insert(t,url..'c:c+-r:rare+-r:mythic')
    table.insert(t,url..'c:m+-r:rare+-r:mythic')
    table.insert(t,url..'(r:rare+or+r:mythic)+frame:2015')
    table.insert(t,url..'(r:rare+or+r:mythic)+-frame:2015')

    local fSlot={'http://api.scryfall.com/cards/random?q=set:cmb1','http://api.scryfall.com/cards/random?q=set:fmb1'}
    qTbl.url='Mystery Booster'
    if qTbl.name:find('playtest')then
      qTbl.url='Playtest Booster'
      table.insert(t,fSlot[1])
    elseif qTbl.name:find('both')then
      table.insert(t,fSlot[math.random(1,2)])
    else table.insert(t,fSlot[2])end

    qTbl.deck=#t
    qTbl.mode='Deck'
    for i,u in pairs(t)do
      Wait.time(function()WebRequest.get(u,function(wr)
            setCard(wr,qTbl,1,false)end)end,i*Tick)end
    end,

  Booster=function(qTbl)
    if reloading==true then return end
    qTbl.url='Booster '..qTbl.name
    if Booster[qTbl.name:upper()]then
      spawnPack(qTbl,Booster[qTbl.name:upper()](qTbl))
    elseif #qTbl.name<5 then
      if qTbl.name==''then qTbl.name='ori'end
      WebRequest.get('https://api.scryfall.com/sets/'..qTbl.name,function(w)
        local j=JSON.decode(w.text)
        if j.object=='set'then
          qTbl.url='Booster '..j.name
          spawnPack(qTbl,Booster(qTbl.name))
      else Player[qTbl.color].broadcast(j.details,{1,0,0})endLoop()end end)
    elseif qTbl.name:find('%W')then
      Player[qTbl.color].broadcast('Attempting custom Booster:\n '..qTbl.name)
      if qTbl.name:find('^%(')then else
        qTbl.name='('..qTbl.name..')'end
      spawnPack(qTbl,Booster(qTbl.name))
    else Player[qTbl.color].broadcast('No Booster found to make')endLoop()end end,


  Random=function(qTbl)
    if reloading==true then return end
    local url,q1='https://api.scryfall.com/cards/random','?q=prefer:newest+is:hires+'
    if qTbl.name:find('q=') then
      url=url..qTbl.full:match('%s(%S+)')
    else
      for _,tbl in ipairs({{w='c%3Aw',u='c%3Au',b='c%3Ab',r='c%3Ar',g='c%3Ag'},
          {i='t%3Ainstant',s='t%3Asorcery',e='t%3Aenchantment',c='t%3Acreature',a='t%3Aartifact',l='t%3Aland',p='t%Aplaneswalker'}}) do
        local t,q2=0,''
        for k,m in pairs(tbl) do
          if string.match(qTbl.name:lower(),k) then
            if t==1 then q2='('..q2 end
            if t>0 then
              if string.match('wubrg',k) then
                q2=q2..'+'
              else
                q2=q2..'or+'
              end
            end
            t,q2=t+1,q2..m..'+'
          end
        end
        if t>1 then q2=q2..')+'end
        q1=q1..q2
      end
      local tst,cmc=qTbl.full:match('([=<>]+)(%d+)')
      if tst then q1=q1..'cmc'..tst..cmc end
      if q1~='?q='then
        url=url..(q1..' '):gsub('%+ ',''):gsub(' ','')
      end
    end
    uLog(url,qTbl.color..' Importer '..qTbl.full)
    local n=tonumber(qTbl.full:match('%s(%d+)'))
    if n then
      qTbl.deck=n
      for i=1,n do
        Wait.time(function() WebRequest.get(url,function(wr)setCard(wr,qTbl,1)end)end,i*Tick)
      end
    else
      WebRequest.get(url,function(wr)setCard(wr,qTbl,1)end)
    end
  end,

  Quality=function(qTbl)
    if reloading==true then return end
    if('small normal large art_crop border_crop'):find(qTbl.name) then
      Quality[qTbl.player]=qTbl.name
      Player[qTbl.color].broadcast('Card import quality set to '..qTbl.name,qTbl.color)
    end
    endLoop()
  end,

  Deck=function(qTbl)
    if reloading==true then return end
    if qTbl.url then
      if qTbl.url:match('%.png') or qTbl.url:match('%.jpe?g') then
        return false
      end
      for k,v in pairs(DeckSites) do
        if qTbl.url:find(k)then
          qTbl.mode='Deck'
          local url,deckFunction=v(qTbl.url)
          WebRequest.get(url,function(wr) deckFunction(wr,qTbl)end)
          return true end end
    elseif qTbl.mode=='Deck'then
      local d=getNotebookTabs();d=d[#d]
      if not(d.body:match('%d+ %w+')) then
        Player[qTbl.color].broadcast('Notebook tab [i]'..d.title..'[/i] does not contain card data in proper format',{0.7,0.7,0.7})
        endLoop()
        return
      end
      spawnDeck({text=d.body,url='Notebook '..d.title..d.color},qTbl)
    end
    return false
  end,

  },{
  __call=function(t,qTbl)
    if reloading==true then return end
    if qTbl then
      log(qTbl,'Importer Request '..qTbl.color)
      qTbl.text=newText(qTbl.color,qTbl.position,Player[qTbl.color].steam_name..'\n'..qTbl.full)   --pieHere, txt rotation
      table.insert(t.request,qTbl)
    end
    --Main Logic
    if t.request[13] and qTbl then
      Player[qTbl.color].broadcast('Reached queue limit: clearing previous requests.')
      endLoop()
      restart()
    elseif qTbl and t.request[2]then
      local msg='Queueing request '..#t.request
      if t.request[4]then msg=msg..'. Queue auto clears after the 13th request!'
      elseif t.request[3]then msg=msg..'. Type [i]scryfall clear queue[/i] into chat to force-quit the queue!'end
      Player[qTbl.color].broadcast(msg)
    elseif t.request[1]then
      local tbl=t.request[1]
      --If URL is not Deck list then
      --Custom Image Replace
      if tbl.url and tbl.mode~='Back' then
        if not t.Deck(tbl) then
          Card.image=tbl.url
          t.Spawn(tbl)
        end
      elseif t[tbl.mode] then
        t[tbl.mode](tbl)
      else
        t.Spawn(tbl)
      end--Attempt to Spawn
    elseif qTbl then
      broadcastToAll('Something went wrong please contact Pie.\nImporter did not get a mode. MAIN LOGIC')
    end
  end})

MODES=''
for k,v in pairs(Importer)do
  if not('request'):find(k) then
    MODES=MODES..' '..k
  end
end

--[[Functions used everywhere else]]
local Usage=[[%s
[b][0077ff]Scryfall[/b] [ff7700][i]cardname[/i]
[ffffff][sup]Spawns that card[/sup]
[b][0077ff]Scryfall[/b] [ff7700][i]URL[/i]
[ffffff][sup]Spawn that deck list or image
[b]Supported:[/b] [i]archidekt cubetutor cubecobra deckstats
                   deckbox frogtown moxfield mtggoldfish
                   scryfall tappedout pastebin[/i][/sup]
[b][0077ff]Scryfall[/b] [ff7700]deck[-]
[ffffff][sup]Spawn deck from newest Notebook tab[/sup]
[b][0077ff]Scryfall[/b] [ff7700][i]URL cardname[/i]
[ffffff][sup]Spawns [i]cardname[/i] with [i]URL[/i] image as it face[/sup]
[b][0077ff]Scryfall[/b] [ff7700]back [i]URL[/i]
[ffffff][sup]Makes card backs [i]URL[/i] image[/sup]
[b][0077ff]Scryfall[/b] [ff7700]clear back
[ffffff][sup]Resets cardbacks to default[/sup]
[b][0077ff]Scryfall[/b] [ff7700]clear queue
[ffffff][sup]Resets the importer and clears the queue if stuck[/sup]
[b][0077ff]Scryfall[/b] [ff7700]print [i]cardname[/i]
[ffffff][sup]Spawns various printings of cardname[/sup]
[b][0077ff]Scryfall[/b] [ff7700]text [i]cardname[/i]
[ffffff][sup]Prints oracle text of cardname[/sup]
[b][0077ff]Scryfall[/b] [ff7700]legal [i]cardname[/i]
[ffffff][sup]Prints legalities of cardname[/sup]
[b][0077ff]Scryfall[/b] [ff7700]rules [i]cardname[/i]
[ffffff][sup]Prints rulings of cardname[/sup]
[b][0077ff]Scryfall[/b] [ff7700]search [i]syntax[/i]
[ffffff][sup]Spawns all cards matching that search[/sup]
[b][0077ff]Scryfall[/b] [ff7700]random ?q=[i]syntax quantity[/i]
[ffffff][sup]Spawns quantity of random cards using search syntax[/sup]
[b][0077ff]Scryfall[/b] [ff7700]random [i]isecalpwubrg<>=# quantity[/i]
[ffffff][sup]'[i]Scryfall random ri=2[/i]' Spawns a red instant with CMC=2[/sup]
[b][0077ff]Scryfall[/b] [ff7700]quality [i]mode[/i]
[ffffff][sup]Changes the quality of the image
[i]small normal large art_crop border_crop[/i][/sup]
[b][0077ff]Scryfall[/b] [ff7700]help
[ffffff][sup]Displays this text in chat[/sup] ]]
function endLoop()if Importer.request[1]then Importer.request[1].text()table.remove(Importer.request,1)end Importer()end
function delay(fN,tbl)local timerParams={function_name=fN,identifier=fN..'Timer'}
  if type(tbl)=='table'then timerParams.parameters=tbl end
  if type(tbl)=='number'then timerParams.delay=tbl*Tick
  else timerParams.delay=1.5 end
  Timer.destroy(timerParams.identifier)
  Timer.create(timerParams)
end
function uLog(a,b)if Test then log(a,b)end end
function uNotebook(t,b,c)local p={index=-1,title=t,body=b or'',color=c or'Grey'}
  for i,v in ipairs(getNotebookTabs())do if v.title==p.title then p.index=i end end
  if p.index<0 then addNotebookTab(p)else editNotebookTab(p)end return p.index end
function uVersion(wr)
  local v=wr.text:match('mod_name,version=\'Card Importer\',(%d+%p%d+)')
  log('GITHUB Version '..v)
  if v then v=tonumber(v) else v=version end
  local s='\nLatest Version '..self.getName()
  if version>v or Test then Test,s=true,'\n[fff600]Experimental Version of Importer Module'
  elseif version<v then s='\n[77ff00]Update Ready:'..v..' Attempting Update[-]\n'..wr.url end
  Usage=Usage..s
  broadcastToAll(s,{1,0,1})
  if s:find(' Attempting Update')then
    self.setLuaScript(wr.text)
    self.reload()
  else
    registerModule()
  end
end

--[[Tabletop Callbacks]]
function onSave()self.script_state=JSON.encode(Back)end

function onLoad(data)
  Wait.condition(registerModule,function() return Global.getVar('Encoder') ~= nil and true or false end)
  for _,o in pairs(getAllObjects())do
    if o and o.getName() and o.getName():find(mod_name) and o~=self then
      if version<o.getVar('version')then
        self.destruct()
      else
        o.destruct()
      end
      break
    end
  end

  -- WebRequest.get(GITURL,self,'uVersion')
  if data~=''then Back=JSONdecode(data)end
  Back=TBL.new(Back)
  self.createButton({label="+",click_function='registerModule',function_owner=self,position={0,0.2,-0.5},height=100,width=100,font_size=100,tooltip="Adds Oracle Look Up"})
  Usage=Usage:format(self.getName())
  -- uNotebook('SHelp',Usage)
  -- uNotebook('SData',self.script_state)
  local u=Usage:gsub('\n\n.*','\nFull capabilities listed in Notebook: SHelp')
  self.setDescription(u:gsub('[^\n]*\n','',1):gsub('%]  %[',']\n['))
  -- printToAll(u,{0.9,0.9,0.9})
  onChat('Scryfall clear back')end

local SMG,SMC='[b]Scryfall: [/b]',{0.5,1,0.8}
function onPlayerConnect(player)
  if player.steam_id==author then
    printToAll(SMG..'Welcome Amuzet, creator of me. The Card Importer!',SMC)
    player.broadcast("π says: Yo!")
  end
end
function onPlayerDisconnect(player)
  if player.steam_id==author then
    printToAll(SMG..'Goodbye Amuzet, take care of yur self buddy-o-pal!',SMC)
  end
end
local chatToggle=false
function onChat(msg,p)
  local firstWord=msg:match('%S+')
  if firstWord~=nil and firstWord:match('!?[Ss]?c?r?yfall?')then
    local a=msg:match(firstWord..' (.*)')or false
    if a:lower()=='hide' and p.admin then
      chatToggle=not chatToggle
      if chatToggle then msg='supressing' else msg='showing'end
      broadcastToAll('Importer now '..msg..' chat messages with Importer in them.\nToggle this with "Importer Hide"',SMC)
    elseif a:lower()=='help' then
      p.print(Usage,{0.9,0.9,0.9})return false
    elseif a:lower()=='promote me' and p.steam_id==author then
      p.promote()
    elseif a:lower()=='clear queue'then
      version=version-1
      restart()
    elseif a:lower()=='clear back'then
      if p~=nil then
        Player[p.color].broadcast('Cardback reset to default',p.color)
      end
      self.script_state='{"76561198237455552":"https://i.imgur.com/FhwK9CX.jpg","76561198041801580":"https://earthsky.org/upl/2015/01/pillars-of-creation-2151.jpg","76561198052971595":"http://cloud-3.steamusercontent.com/ugc/1653343413892121432/2F5D3759EEB5109D019E2C318819DEF399CD69F9/","76561198053151808":"http://cloud-3.steamusercontent.com/ugc/1289668517476690629/0D8EB10F5D7351435C31352F013538B4701668D5/","76561197984192849":"https://i.imgur.com/JygQFRA.png","76561197975480678":"http://cloud-3.steamusercontent.com/ugc/772861785996967901/6E85CE1D18660E60849EF5CEE08E818F7400A63D/","76561198000043097":"https://i.imgur.com/rfQsgTL.png","76561198025014348":"https://i.imgur.com/pPnIKhy.png","76561198045241564":"http://i.imgur.com/P7qYTcI.png","76561198045776458":"https://media2.giphy.com/media/QhThCFpjJX8Y0/giphy.mp4","76561198069287630":"http://i.imgur.com/OCOGzLH.jpg","76561198079063165":"https://external-preview.redd.it/QPaqxNBqLVUmR6OZTPpsdGd4MNuCMv91wky1SZdxqUc.png?s=006bfa2facd944596ff35301819a9517e6451084","76561198005479600":"https://images-na.ssl-images-amazon.com/images/I/61AGZ37D7eL._SL1039_.jpg","a":"Dummy"}'
      Back=TBL.new('http://cloud-3.steamusercontent.com/ugc/1647720103762682461/35EF6E87970E2A5D6581E7D96A99F8A575B7A15F/',JSONdecode(self.script_state))
    elseif a then
      local tbl={position=p.getPointerPosition(),player=p.steam_id,color=p.color,url=a:match('(http%S+)'),mode=a:gsub('(http%S+)',''):match('(%S+)'),name=a:gsub('(http%S+)',''),full=a}
      if tbl.color=='Grey' then
        tbl.position={0,2,0}
      end
      if tbl.mode then
        for k,v in pairs(Importer) do
          if tbl.mode:lower()==k:lower() and type(v)=='function' then
            tbl.mode,tbl.name=k,tbl.name:lower():gsub(k:lower(),'',1)
            break
          end
        end
      end
      if tbl.name:len()<1 then
        tbl.name='blank card'
      else
        --pieHere, allow using spaces instead of + when doing search syntax
        if tbl.name:sub(1,1)==' ' then
          tbl.name=tbl.name:sub(2,-1)
        end
      end
      Importer(tbl)
      if chatToggle then uLog(msg,p.steam_name)return false end
    end
  end
end

function encodeString(str)
	local output, t = string.gsub(unencodeString(str),"[^%w]",encodeChar)
	return output
end
function encodeChar(chr)
	return string.format("%%%X",string.byte(chr))
end
function unencodeString(str)
  return str:gsub('%%(%x%x)',function (x) return string.char(tonumber(x,16)) end)
end

--[[Card Encoder]]
pID=mod_name
function registerModule()
  enc=Global.getVar('Encoder')
  if enc then
    properties = {
  		propID = pID,
  		name = pID,
  		values = {},
  		funcOwner = self,
  		tags='tool',
  		activateFunc ='toggleMenu'
		}
		enc.call("APIregisterProperty",properties)
    buttons={'Respawn','Oracle','Rulings','Emblems & Tokens','Printings','Set Sleeve','Reverse Card'}
    function eEmblemsTokens(o,p)ENC(o,p,'Token')end
    function eOracle(o,p)ENC(o,p,'Text')end
    function eRulings(o,p)ENC(o,p,'Rules')end
    function ePrintings(o,p)ENC(o,p,'Print')end
    function eRespawn(o,p)ENC(o,p,'Spawn')end
    function eSetSleeve(o,p)ENC(o,p,'Back')end
    function eReverseCard(o,p)ENC(o,p)spawnObjectJSON({json=o.getJSON():gsub('BackURL','FaceURL'):gsub('FaceURL','BackURL',1)})end
  end
end

function ENC(o,p,m)
  enc.call('APIrebuildButtons',{obj=o})
  if m then
    if o.getName()=='' and m~='Back' then
      Player[p].broadcast('Card has no name!',{1,0,1})
    else
      local oracleid=nil
      if o.memo~=nil and o.memo~='' then
        oracleid=o.memo
      end
      Importer({position=o.getPosition()+o.getTransformForward():scale(-3.2)+vector(0,0.025,0),
                target=o,
                player=Player[p].steam_id,
                color=p,
                name=encodeString(o.getName():gsub('\n.*','')),
                oracleid=oracleid,
                mode=m,
                full='Card Encoder '..m,
              })
    end
  end
end

function toggleMenu(o)
  enc=Global.getVar('Encoder')
  if enc then
    flip=enc.call("APIgetFlip",{obj=o})
    for i,v in ipairs(buttons) do
      Button(o,v,flip)
    end
    Button:reset()
  end
end

Button=setmetatable({
  label='UNDEFINED',
  click_function='eOracle',
  function_owner=self,
  height=300,
  width=1650,
  font_size=180,
  scale={0.5,1,0.5},
  position={0,0.28,-1.265},
  rotation={0,0,90},
  color={0.1,0.1,0.1,1},
  font_color={1,1,1,1},
  reset=function(t) t.label='UNDEFINED'; t.position={0,0.28,-1.265} end
  },
  {__call=function(t,o,l,f)
      local inc=0.32
      local i=0
      t.label=l
      t.click_function='e'..l:gsub('%s',''):gsub('&','')
      t.position={0,0.28*f,t.position[3]+inc}
      t.rotation[3]=90-90*f
      o.createButton(t)
    end
})
--EOF

--------------------------------------------------------------------------------
-- pie's manual "JSONdecode" for scryfall's "object":"card"
--------------------------------------------------------------------------------

normal_card_keys={
  'object',
  'id',
  'oracle_id',
  'name',
  'lang',
  'layout',
  'image_status',
  'image_uris',
  'mana_cost',
  'cmc',
  'type_line',
  'oracle_text',
  'loyalty',
  'power',
  'toughness',
  'loyalty',
  'legalities',
  'set',
  'rulings_uri',
  'prints_search_uri',
  'collector_number'
}

image_uris_keys={    -- "image_uris":{
  'small',
  'normal',
  'large',
  'png',
  'art_crop',
  'border_crop',
}

legalities_keys={    -- "legalities":{
  'standard',
  'future',
  'historic',
  'gladiator',
  'pioneer',
  'modern',
  'legacy',
  'pauper',
  'vintage',
  'penny',
  'commander',
  'brawl',
  'duel',
  'oldschool',
  'premodern',
}

related_card_keys={     -- "all_parts":[{"object":"related_card",
  'id',
  'component',
  'name',
  'type_line',
  'uri',
}

card_face_keys={        -- "card_faces":[{"object":"card_face",
  'name',
  'mana_cost',
  'cmc',
  'type_line',
  'oracle_text',
  'power',
  'toughness',
  'loyalty',
  'image_uris',
}

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
function JSONdecode(txt)
  local txtBeginning = txt:sub(1,16)
  local jsonType = txtBeginning:match('{"object":"(%w+)"')

  -- not scryfall? use normal JSON.decode
  if not(jsonType=='card' or jsonType=='list') then
    return JSON.decode(txt)
  end

  ------------------------------------------------------------------------------
  -- parse list: extract each card, and parse it separately
  -- used when one wants to decode a whole list
  if jsonType=='list' then
    local txtBeginning = txt:sub(1,80)
    local nCards=txtBeginning:match('"total_cards":(%d+)')
    if nCards==nil then
      return JSON.decode(txt)
    end
    local cardStart=0
    local cardEnd=0
    local cardDats = {}
    for i=1,nCards do     -- could insert max number cards to parse here
      cardStart=string.find(txt,'{"object":"card"',cardEnd+1)
      cardEnd = findClosingBracket(txt,cardStart)
      local cardDat = JSONdecode(txt:sub(cardStart,cardEnd))
      table.insert(cardDats,cardDat)
    end
    local dat = {object="list",total_cards=nCards,data=cardDats}    --ignoring has_more...
    return dat
  end

  ------------------------------------------------------------------------------
  -- parse card

  txt=txt:gsub('}',',}')    -- comma helps parsing last element in an array

  local cardDat={}
  local all_parts_i=string.find(txt,'"all_parts":')
  local card_faces_i=string.find(txt,'"card_faces":')

  -- if all_parts exist
  if all_parts_i~=nil then
    local st=string.find(txt,'%[',all_parts_i)
    local en=findClosingBracket(txt,st)
    local all_parts_txt = txt:sub(all_parts_i,en)
    local all_parts={}
    -- remove all_parts snip from the main text
    txt=txt:sub(1,all_parts_i-1)..txt:sub(en+2,-1)
    -- parse all_parts_txt for each related_card
    st=1
    local cardN=0
    while st~=nil do
      st=string.find(all_parts_txt,'{"object":"related_card"',st)
      if st~=nil then
        cardN=cardN+1
        en=findClosingBracket(all_parts_txt,st)
        local related_card_txt=all_parts_txt:sub(st,en)
        st=en
        local s,e=1,1
        local related_card={}
        for i,key in ipairs(related_card_keys) do
          val,s=getKeyValue(related_card_txt,key,s)
          related_card[key]=val
        end
        table.insert(all_parts,related_card)
        if cardN>100 then break end   -- avoid inf loop if something goes strange
      end
      cardDat.all_parts=all_parts
    end
  end

  -- if card_faces exist
  if card_faces_i~=nil then
    local st=string.find(txt,'%[',card_faces_i)
    local en=findClosingBracket(txt,st)
    local card_faces_txt = txt:sub(card_faces_i,en)
    local card_faces={}
    -- remove card_faces snip from the main text
    txt=txt:sub(1,card_faces_i-1)..txt:sub(en+2,-1)

    -- parse card_faces_txt for each card_face
    st=1
    local cardN=0
    while st~=nil do
      st=string.find(card_faces_txt,'{"object":"card_face"',st)
      if st~=nil then
        cardN=cardN+1
        en=findClosingBracket(card_faces_txt,st)
        local card_face_txt=card_faces_txt:sub(st,en)
        st=en
        local s,e=1,1
        local card_face={}
        for i,key in ipairs(card_face_keys) do
          val,s=getKeyValue(card_face_txt,key,s)
          card_face[key]=val
        end
        table.insert(card_faces,card_face)
        if cardN>4 then break end   -- avoid inf loop if something goes strange
      end
      cardDat.card_faces=card_faces
    end
  end

  -- normal card (or what's left of it after removing card_faces and all_parts)
  st=1
  for i,key in ipairs(normal_card_keys) do
    val,st=getKeyValue(txt,key,st)
    cardDat[key]=val
  end

  return cardDat
end

--------------------------------------------------------------------------------
-- returns data for one card at a time from a scryfall's "object":"list"
function getNextCardDatFromList(txt,startHere)

  if startHere==nil then
    startHere=1
  end

  local cardStart=string.find(txt,'{"object":"card"',startHere)
  if cardStart==nil then
    -- print('error: no more cards in list')
    startHere=nil
    return nil,nil,nil
  end

  local cardEnd = findClosingBracket(txt,cardStart)
  if cardEnd==nil then
    -- print('error: no more cards in list')
    startHere=nil
    return nil,nil,nil
  end

  -- startHere is not a local variable, so it's possible to just do:
  -- getNextCardFromList(txt) and it will keep giving the next card or nil if there's no more
  startHere=cardEnd+1

  local cardDat = JSONdecode(txt:sub(cardStart,cardEnd))

  return cardDat,cardStart,cardEnd
end

--------------------------------------------------------------------------------
function findClosingBracket(txt,st)   -- find paired {} or []
  if st==nil then return nil end
  local ob,cb='{','}'
  local pattern='[{}]'
  if txt:sub(st,st)=='[' then
    ob,cb='[',']'
    pattern='[%[%]]'
  end
  local txti=st
  local nopen=1
  while nopen>0 do
    txti=string.find(txt,pattern,txti+1)
    if txt:sub(txti,txti)==ob then
      nopen=nopen+1
    elseif txt:sub(txti,txti)==cb then
      nopen=nopen-1
    end
  end
  return txti
end

--------------------------------------------------------------------------------
function getKeyValue(txt,key,st)
  local str='"'..key..'":'
  local st=string.find(txt,str,st)
  local en=nil
  local value=nil
  if st~=nil then
    if key=='image_uris' then     -- special case for scryfall's image_uris table
      value={}
      local s=st
      for i,k in ipairs(image_uris_keys) do
        local val,s=getKeyValue(txt,k,s)
        value[k]=val
      end
      en=s
    elseif txt:sub(st+#str,st+#str)~='"' then      -- not a string
      en=string.find(txt,',"',st+#str+1)
      value=tonumber(txt:sub(st+#str,en-1))
    else                                           -- a string
      en=string.find(txt,'",',st+#str+1)
      value=txt:sub(st+#str+1,en-1):gsub('\\"','"'):gsub('\\n','\n'):gsub("\\u(%x%x%x%x)",function (x) return string.char(tonumber(x,16)) end)
    end
  end
  if type(value)=='string' then
    value=value:gsub(',}','}')    -- get rid of the previously inserted comma
  end
  return value,en
end


cardScript=[[
function onLoad()
  local enc=Global.getVar('Encoder')
  if enc==nil then
    self.createButton({
      click_function='spawnTokens',
      function_owner=self,
      label='T',
      tooltip='spawn token',
      position={0.77,0.28,-1.05},
      scale={0.5,0.5,0.5},
      width=300,
      height=300,
      font_size=250,
      color={0.1,0.1,0.1,0.75},
      font_color={1,1,1}
    })
  end
end
function spawnTokens()
  local jsonTxt=self.script_state
  if not(jsonTxt:find('"object":"list"')) then return end
  local json=JSON.decode(jsonTxt)
  local cardBackURL=self.getCustomObject().back
  local cPos=self.getPosition()+self.getTransformForward():scale(-3.2)
  local cRot=self.getRotation()
  for n,cardDat in ipairs(json.data) do
    local imagesuffix=''
    if cardDat.image_status~='highres_scan' then      -- cache buster for low quality images
      imagesuffix='?'..tostring(os.date("%x")):gsub('/', '')
    end
    local faceAddress,backAddress,cardName,cardDesc,backName,backDesc
    local backDat=nil
    if cardDat.image_uris then
      faceAddress=cardDat.image_uris.large:gsub('%?.*','')..imagesuffix
      cardName=cardDat.name:gsub('"','')..'\n'..cardDat.type_line..' '..cardDat.cmc..'CMC'
      cardDesc=setOracle(cardDat)
    elseif cardDat.card_faces then
      cardName=cardDat.card_faces[1].name:gsub('"','')..'\n'..cardDat.card_faces[1].type_line..' '..cardDat.cmc..'CMC DFC'
      cardDesc=setOracle(cardDat.card_faces[1])
      faceAddress=cardDat.card_faces[1].image_uris.large:gsub('%?.*','')..imagesuffix
      backAddress=cardDat.card_faces[2].image_uris.large:gsub('%?.*','')..imagesuffix
      if faceAddress:find('/back/') and backAddress:find('/front/') then
        local temp=faceAddress;faceAddress=backAddress;backAddress=temp
      end
      backName=cardDat.card_faces[2].name:gsub('"','')..'\n'..cardDat.card_faces[2].type_line..' '..cardDat.cmc..'CMC DFC'
      backDesc=setOracle(cardDat.card_faces[2])
      backDat={
        Transform={posX=0,posY=0,posZ=0,rotX=0,rotY=0,rotZ=0,scaleX=1,scaleY=1,scaleZ=1},
        Name="Card",
        Nickname=backName,
        Description=backDesc,
        Memo=cardDat.oracle_id,
        CardID=(n+10)*100,
        CustomDeck={[n+10]={FaceURL=backAddress,BackURL=cardBackURL,NumWidth=1,NumHeight=1,Type=0,BackIsHidden=true,UniqueBack=false}},
      }
    end
    local cardDat={
      Transform={posX=0,posY=0,posZ=0,rotX=0,rotY=0,rotZ=0,scaleX=1,scaleY=1,scaleZ=1},
      Name="Card",
      Nickname=cardName,
      Description=cardDesc,
      Memo=cardDat.oracle_id,
      CardID=n*100,
      CustomDeck={[n]={FaceURL=faceAddress,BackURL=cardBackURL,NumWidth=1,NumHeight=1,Type=0,BackIsHidden=true,UniqueBack=false}},
    }
    if backDat then
      cardDat.States={[2]=backDat}
    end
    spawnObjectData({data=cardDat,position=cPos,rotation=cRot})
  end
end
function setOracle(cardDat)
  local n='\n[b]'
  if cardDat.power then
    n=n..cardDat.power..'/'..cardDat.toughness
  elseif cardDat.loyalty then
    n=n..tostring(cardDat.loyalty)
  else
    n=false
  end
  return cardDat.oracle_text..(n and n..'[/b]'or'')
end
]]