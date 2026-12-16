// Chạy node design/src/nen/ve.cjs với @napi-rs/canvas và sharp.
const fs = require('node:fs')
const path = require('node:path')
const {createCanvas} = require('@napi-rs/canvas')
const sharp = require('sharp')
const motifs = require('./hoa-tiet.cjs')
const W=1080, H=2400, S=3, side=140, foot=2160
const out = path.resolve(__dirname, '../../out/nen')
const check = path.resolve(__dirname, '../../../build/nen')
const skies = {
  home:   ['#0A2051','#0E2C66','#103A79','#0E4486','#0C4D90','#105B9C'],
  listen: ['#161F58','#232E70','#2C377D','#393F88','#474A94','#7357A0'],
  read:   ['#101943','#172356','#202D65','#273774','#343F82','#514F8D'],
  spell:  ['#071B4B','#092963','#0B3576','#0C4185','#0B4B91','#075DA1'],
  mix:    ['#032B46','#043D55','#054A62','#07566D','#0B617A','#0D7A8D'],
}
function sky(colors) {
  const bg = Buffer.alloc(W*H*3)
  const stops = [0,.22,.48,.73,.9,1]
  const rgb = colors.map(hex => Array.from(Buffer.from(hex.slice(1),'hex')))
  for (let y=0,i=0;y<H;y++) {
    const v=y/H
    while(v>stops[i+1])i++
    const k=(v-stops[i])/(stops[i+1]-stops[i])
    const color = Buffer.from(rgb[i].map((a,j)=>Math.round(a+(rgb[i+1][j]-a)*k)))
    bg.fill(color,y*W*3,(y+1)*W*3)
  }
  return bg
}
function compose(c,name) {
  const {rnd,T,g,radial,d,line,oval,dot,box,clip,alpha,spark,firework,wind,bloom,leaf,bud,petal,spray,clouds} =
    motifs(c,705721+Object.keys(skies).indexOf(name)*25309)
  const warm=['#FFC458','#FC8678','#FFE9A1'], pink=['#F58AD6','#FFADA3','#AF89ED']
  const blue=['#60DAE9','#54AECF','#BAD8FF'], aqua=['#56EFDD','#65C3F8','#C4F7ED']
  const gold='#FFE69B', ice='#CCF8FF'
  function edge(right,fn) {T(right?W:0,0,right?-1:1,0,fn,1)}
  function both(fn) {edge(false,()=>fn(0));edge(true,()=>fn(1))}
  function dust(n,highlight=gold) {
    for(let i=0;i<n;i++){
      const x=rnd()*130, y=rnd()*2220, r=.52+rnd()**1.5*2.3
      alpha(.22+.52*rnd(),()=>dot(x,y,r,[ice,'#A4DEFF','#FFF3BF','#77C6F4'][i%4]))
    }
    for(let y=38+rnd()*60;y<2200;y+=105+rnd()*180) {
      const x=12+rnd()*112
      alpha(.66+.34*rnd(),()=>spark(x,y,3+rnd()*5.5,rnd()>.3?highlight:ice,0,.68))
    }
  }
  function drift(tip,y,s,color,a=1) {
    alpha(a,()=>T(tip,y,s,0,()=>wind(-273,0,1,color)))
  }
  // Ghép từng đèn trên lớp riêng để thân, tua và hoa văn cùng chìm vào nền.
  function lamp(x,y,k,length,angle,opacity,detail=true) {
    const w=124,h=190,canvas=createCanvas(w*S,h*S), p=canvas.getContext('2d')
    p.scale(S,S);p.lineCap='round';p.lineJoin='round'
    motifs(p).lantern(w/2,68,1,0,0,!detail)
    T(x,y,k,angle,()=>{
      if(length>0)alpha(opacity*.86,()=>{
        line('M0 -59 V-'+(length/k),'#FFBD68',2.3)
        line('M-1 -59 V-'+(length/k),'#FFDB8E',.55)
      })
      alpha(opacity,()=>c.drawImage(canvas,-w/2,-68,w,h))
    })
  }
  function falling(points,a=1) {
    for(const [x,y,k,angle] of points)alpha(a,()=>petal(x,y,k,angle))
  }
  function cloudBase(height=247,reflection=false) {
    const ky=height/338
    T(reflection?W:0,H-1600*ky,(reflection?-1:1)*W/900,0,clouds,ky)
  }
  function crown(right) {
    if(!right){
      spray(-22,5,.772,1,-7)
      bud(48,89,.71,157);leaf(26,106,.77,146)
      bloom(4,109,.73,7,0);bloom(30,88,.54,41,1)
      bloom(70,3,.61,15,2);bloom(106,14,.45,39,1)
    }else{
      spray(-31,6,.807,1,3)
      bud(1,115,.87,141);leaf(9,92,.72,169)
      bloom(8,99,.63,15,2);bloom(41,2,.82,33,1)
      bloom(88,13,.59,29,0)
    }
  }
  function feet(right) {
    T(0,H,1,0,()=>{
      d('M-10 25 C4 -30 33 -48 25 -94 Q44 -66 18 -25 Q41 -44 75 -42 C43 -39 17 -16 11 10Z','#603450')
      leaf(32,-55,1.17,25);leaf(65,-35,.94,65);bud(25,-87,.83,-6)
      spray(-50,-43,.91,1,-22)
      bloom(15,-69,.86,6,0);bloom(59,-17,.66,15,1);bloom(8,-9,1.05,29,2)
      bloom(91,-48,.44,31,3)
      if(right){bloom(37,-100,.55,8,1);bloom(5,-116,.65,33,0)}
    })
  }
  function home() {
    both(i=>{
      dust(67)
      if(!i) {
        firework(18,459,104,warm,.78,21);firework(95,355,36,blue,.59,14)
        firework(-29,932,147,blue,.49,21);firework(64,1411,67,pink,.62,17)
        firework(-29,1898,147,pink,.5,21);firework(71,2027,50,warm,.66,15)
        drift(120,656,.68,'#215195',.83);drift(78,1080,.56,'#2561A4',.8)
        drift(121,1656,.76,'#1D61A8',.86);drift(89,2057,.64,'#1669AC')
        lamp(66,207,.94,253,-3,.40)
        falling([[116,123,.54,35],[43,317,.68,47],[82,779,.53,-26],[22,1199,.52,68],
          [107,1536,.68,49],[47,1580,.37,-7],[93,2132,.55,50]],.9)
      }else {
        firework(19,403,104,pink,.79,19);firework(85,539,44,blue,.53,14)
        firework(21,814,99,aqua,.58,18);firework(-28,1326,150,warm,.52,21)
        drift(117,610,.7,'#224A89',.95);drift(93,986,.67,'#225798',.8)
        firework(57,1745,76,blue,.58,17);firework(12,2079,102,pink,.54,19)
        drift(121,1477,.69,'#2061A6',.82);drift(80,1924,.59,'#1668AE')
        lamp(63,190,.89,227,-5,.38)
        falling([[123,98,.41,-16],[20,333,.49,73],[77,713,.6,23],[29,1147,.62,48],
          [85,1598,.45,-28],[105,1903,.7,41],[42,1983,.41,-21]],.88)
      }
      crown(i)
    })
    cloudBase(253)
    both(i=>{
      feet(i)
      falling([[122,i?2258:2282,.64,55],[56,i?2194:2226,.52,-25]])
    })
  }
  // Bối cảnh riêng
  // Nhánh đào vươn lên, hai tầng hoa có độ đậm khác nhau.
  function twig(x,y,k,a,style=0) {
    T(x,y,k,a,()=>{
      d('M-25 16 Q18 4 26 -27 C29 -44 27 -58 49 -83 Q66 -102 73 -138 Q79 -153 94 -164 Q78 -146 78 -124 Q75 -94 51 -68 Q40 -52 39 -32 Q37 -2 -12 32Z','#512950')
      d('M-21 23 Q31 3 34 -35 C38 -61 50 -68 60 -83 Q41 -53 41 -32 Q39 -4 -12 33Z','#34224C')
      d('M32 -37 Q38 -73 20 -93 Q33 -83 36 -69 Q38 -106 21 -121 Q44 -105 40 -61Z M52 -82 Q79 -96 102 -83 Q85 -88 75 -83 Q62 -80 47 -68Z M68 -119 Q61 -140 52 -147 Q64 -143 69 -132 L73 -111Z M12 -1 Q49 -21 69 -11 C84 -5 103 -16 115 -32 Q104 -9 83 -6 Q61 -9 51 -5 Q25 0 4 18Z','#683450')
      d('M76 -87 Q96 -99 106 -111 Q103 -98 87 -88Z M54 -10 Q66 -31 62 -46 Q74 -27 61 -8Z M32 -77 Q11 -96 4 -95 Q21 -98 37 -83Z','#693655')
      for(const [u,v,t,q] of [[36,-26,.87,56],[51,-78,.84,-38],[78,-80,.72,99],[28,-109,.67,-29],
        [64,-117,.65,-35],[77,-132,.61,66],[79,-9,.7,128],[17,-5,.94,196]])leaf(u,v,t,q)
      for(const [u,v,t,q] of [[87,-157,.76,37],[23,-117,.79,-27],[104,-109,.75,53],
        [112,-29,.68,44],[62,-44,.64,-9],[53,-147,.58,-45],[14,-89,.57,-56]])bud(u,v,t,q)
      for(const [u,v,t,q,b] of [[13,-41,.77,22,2],[68,-105,.47,12,1],[29,-80,.66,34,style?1:0],
        [73,-130,.48,26,0],[85,-86,.55,11,style?2:1],[53,-64,.59,54,3],[56,-10,.55,1,2],
        [87,-15,.43,31,1],[12,-5,1.06,-8,style?0:1],[41,-28,.73,12,0],[7,-99,.5,7,0]])bloom(u,v,t,q,b)
    })
  }
  function grove(x,y,k,palette) {
    const [wood,shade,base,lit,fleck]=palette
    T(x,y,k,0,()=>{
      d('M-14 5 Q-4 -15 -8 -60 Q-42 -75 -54 -108 Q-34 -78 -8 -75 Q-3 -110 -18 -132 Q5 -119 3 -89 Q21 -93 46 -130 Q28 -91 5 -78 Q4 -28 15 -19 L20 5Z',wood)
      d('M-69 -91 C-96 -92 -94 -121 -74 -128 Q-76 -156 -50 -153 C-40 -183 -13 -175 0 -169 Q35 -198 56 -160 Q85 -162 78 -133 C102 -123 92 -97 73 -98 Q64 -73 40 -83 Q25 -63 1 -80 Q-21 -67 -41 -88 Q-61 -78 -69 -91Z',shade)
      d('M-81 -101 Q-96 -123 -71 -131 Q-70 -156 -45 -151 Q-38 -180 -7 -170 Q19 -192 43 -166 Q80 -169 74 -139 Q97 -130 81 -109 Q69 -103 54 -111 Q45 -92 24 -98 Q5 -83 -9 -99 Q-28 -93 -43 -107 Q-58 -97 -64 -105Z',base)
      d('M-73 -132 Q-69 -151 -48 -148 Q-42 -180 -9 -170 Q17 -194 45 -165 Q62 -167 67 -153 Q48 -159 32 -144 Q9 -155 -3 -135 Q-27 -148 -39 -128 Q-57 -139 -73 -132Z',lit)
      for(let j=0;j<22;j++){
        const a=rnd()*6.28,r=Math.sqrt(rnd()),u=Math.cos(a)*67*r,v=-132+Math.sin(a)*36*r
        T(u,v,.36+.7*rnd(),a*58,()=>{
          for(let z=0;z<5;z++)T(0,0,1,72*z,()=>oval(0,-2.6,2.3,2.9,fleck))
        })
      }
    })
  }
  function listen() {
    const back=['#494685','#565095','#615AA4','#7364AE','#8673BD']
    const middle=['#393775','#634382','#885494','#AC68A2','#DC8AB7']
    const near=['#292664','#593575','#904288','#BF559A','#E683BB']
    both(i=>{
      dust(97,'#FFD8AF')
      drift(114,i?318:402,.7,'#51519F',.47)
      drift(93,i?801:1015,.72,'#6464AC',.42)
      drift(106,i?1407:1282,.63,'#7071C1',.28)
      drift(76,i?1732:1587,.48,'#A575BF',.34)
      if(!i){
        alpha(.3,()=>spray(-35,304,.77,1,-21))
        alpha(.46,()=>twig(-39,960,.92,4,1))
        alpha(.37,()=>spray(-42,1447,.84,1,8))
        T(0,0,1,0,()=>twig(-14,-8,1.02,-6,1),-1)
        spray(-41,14,.87,1,11)
        twig(-14,713,1.02,6)
        twig(-16,1244,.88,9,1)
        twig(-31,1896,1.29,-2,1)
      }else{
        alpha(.42,()=>twig(-11,411,.87,1))
        alpha(.4,()=>spray(-51,891,.88,1,-3))
        alpha(.33,()=>twig(-39,1492,1.04,6,1))
        spray(-11,33,.73,1,-15)
        T(0,0,1,0,()=>twig(-38,-62,1.17,-8),-1)
        twig(-36,594,1.21,5,1)
        twig(-7,1123,.92,3)
        twig(-22,1670,1.14,0)
        twig(-22,2022,.86,11,1)
      }
      for(let j=0;j<21;j++) {
        const x=9+rnd()*115,y=106+j*98+rnd()*69
        alpha(.49+rnd()*.49,()=>petal(x,y,.32+rnd()*.48,-55+rnd()*164))
        if(j%4===1)alpha(.63,()=>petal(x*.73,y+29,.3,68))
      }
    })
    d('M0 2200 Q94 2162 249 2223 T559 2236 T890 2210 Q991 2190 1080 2175 V2400 H0Z','#565298')
    for(let x=5;x<1150;x+=60+rnd()*28)grove(x,2287+Math.sin(x*.013)*16,.33+rnd()*.21,back)
    d('M0 2250 Q154 2210 335 2270 T697 2266 Q871 2198 1080 2259 V2400 H0Z','#43447F')
    for(const [x,y,k] of [[38,2263,.99],[170,2300,.65],[273,2303,.62],[342,2315,.38],[745,2307,.49],[833,2288,.62],[944,2306,.78],[1062,2256,1.1]])grove(x,y,k,middle)
    d('M0 2256 Q107 2236 284 2291 Q524 2350 758 2281 Q946 2224 1080 2258 V2400 H0Z','#322F70')
    d('M0 2292 Q146 2255 309 2311 T657 2332 Q867 2268 1080 2288 V2400 H0Z','#4D4389')
    d('M0 2350 Q94 2303 261 2343 Q451 2388 651 2357 T1080 2325 V2400 H0Z','#302D68')
    both(i=>{
      grove(-4,i?2251:2241,1.45,near);grove(137,i?2345:2340,.93,near)
      for(let j=0;j<31;j++) {
        const x=rnd()*516,y=2320+Math.min(x*.12,48)+rnd()*60
        alpha(.48+rnd()*.49,()=>petal(x,y,.17+rnd()*.27,50+rnd()*64))
      }
      for(let j=0;j<13;j++) {
        const x=j*25,y=2324+Math.min(x*.23,70)+rnd()*12
        leaf(x,y,1+rnd()*.58,-36+rnd()*91)
        bloom(x,y+6,.45+rnd()*.46,rnd()*71,[0,1,2,0,3][(j+i)%5])
      }
      twig(-36,2195,1.22,3,i);twig(-14,2338,1.16,-3,1-i)
      spray(-14,2343,1.12,1,-14)
      for(let j=0;j<8;j++)spark(35+j*47,2250+rnd()*122,2+rnd()*4,'#FFE0AC')
    })
  }
  // Diềm mái ngói, con sơn, cửa chấn song và đèn treo dưới đầu đao.
  function eave(y,k,variant=0) {
    T(0,y,k,0,()=>{
      const tile=variant?'#34649A':'#2C5289',hi=variant?'#5E93AC':'#5484B3'
      const red=variant?'#65345E':'#78395A',wood='#482447',deep='#171F4D'
      const trim=variant?'#BC756A':'#D78863'
      d('M-120 5 H56 V247 H-120Z','#352450')
      box(-45,43,95,188,0,red)
      box(-29,65,63,136,0,'#492951')
      box(-36,75,64,121,1,g(0,75,0,196,[[0,'#AD5568'],[.45,'#EF976F'],[1,'#B96075']]))
      for(let j=-30;j<31;j+=14)box(j,75,3,125,1,wood)
      for(let j=82;j<193;j+=32) {
        line('M-39 '+j+'H28',wood,3.5)
        line('M-39 '+(j+8)+'H28',wood,1.8)
      }
      box(34,45,20,195,1,'#46244E');box(36,45,12,191,1,'#9B4056')
      box(43,62,3,167,1,'#BE5457');box(32,61,25,6,2,trim)
      box(-96,190,160,12,1,wood);box(-96,190,160,4,1,trim)
      box(-96,206,151,42,1,red)
      d('M-72 36 H95 L69 48 H-72Z',wood)
      d('M-68 38 H93 Q76 44 65 50 H-69Z','#AB5158')
      box(-65,44,137,7,2,'#603155')
      box(-65,51,133,3,1,trim)
      d('M30 26 H91 L88 42 H77 V49 H67 V60 H55 L50 51 H41Z','#542649')
      d('M47 41 H84 L78 46 H69 L65 53 H58 V47 H47Z','#BC5959')
      d('M-124 -108 C-41 -106 -16 -77 19 -49 Q64 -11 104 -24 Q103 -11 126 -20 Q108 29 56 40 Q-32 44 -110 32Z',deep)
      d('M-119 -111 C-40 -108 -15 -82 23 -54 Q62 -22 104 -27 Q110 -18 124 -26 C95 21 33 20 -112 1Z',tile)
      clip('M-119 -111 C-40 -108 -15 -82 23 -54 Q62 -22 104 -27 Q110 -18 124 -26 C95 21 33 20 -112 1Z',()=>{for(let j=-6;j<6;j++){
        const x=j*17,xt=j*9-38,t=Math.max(0,Math.min(1,(x+54)/147))
        const sy=-84+Math.max(0,xt+57)*.49
        const by=8+9*t-16*t*t
        line('M'+xt+' '+sy+' Q'+(xt+27)+' '+(sy*.33)+' '+x+' '+by,'#203965',6.5)
        line('M'+xt+' '+(sy-1)+' Q'+(xt+29)+' '+(sy*.33-2)+' '+(x+2)+' '+(by-2),hi,2)
      }})
      d('M-123 -117 C-44 -116 -20 -90 26 -57 C53 -37 89 -22 107 -40 Q109 -24 97 -20 Q58 -15 17 -48 C-30 -89 -61 -95 -123 -97Z','#183263')
      line('M-107 -113 C-29 -108 -14 -82 25 -55 Q75 -17 103 -34',hi,4.5)
      d('M-105 0 C-3 7 76 19 109 -21 L126 -29 Q114 24 49 31 Q-4 36 -105 23Z',deep)
      d('M-105 13 C8 24 77 30 115 -10 Q93 29 37 35 Q-31 36 -105 28Z',red)
      line('M-95 21 C29 35 91 31 117 -12',trim,3.5)
      line('M-105 5 C-12 13 86 35 120 -25','#48699B',7)
      for(let j=0;j<=15;j++){
        const t=j/15,q=1-t
        const x=-75*q*q+2*q*t*86+t*t*119
        const u=8*q*q+2*q*t*40-t*t*23
        dot(x,u,5.6,deep);dot(x,u-1,4.2,tile);dot(x+1,u-2,2,hi)
      }
      d('M94 4 Q119 -11 115 -45 Q127 -43 128 -31 Q131 -12 106 2Z','#223C6B')
      d('M99 3 Q120 -10 119 -35 Q132 -24 114 -5 Q108 1 99 3Z',hi)
      line('M106 -2 Q121 -12 122 -27',trim,2.5)
      if(variant)line('M-70 55 H50','#BB6D65',2)
    })
    lamp(94*k,y+88*k,.55*k,90*k,-4,.43)
  }
  function littleHall(x,y,s,level,dark,roof,light) {
    T(x,y,s,0,()=>{
      box(-42,-level*40,84,level*40+12,1,dark)
      for(let j=0;j<level;j++){
        const r=1-j*.145
        T(0,-40*j,r,0,()=>{
          box(-44,-43,88,51,0,dark)
          for(let h=-2;h<3;h++)box(h*15-3,-30,6,19,2,light)
          d('M-78 -56 Q-47 -44 -19 -71 Q-11 -80 0 -86 Q15 -71 36 -60 Q58 -49 78 -56 Q65 -35 46 -34 H-46 Q-70 -38 -78 -56Z',roof)
          line('M-74 -51 Q0 -34 74 -51',dark,3.5)
          if(j===level-1){line('M0 -83 V-99',roof,3);dot(0,-99,3,roof)}
        })
      }
    })
  }
  function read() {
    both(i=>{
      dust(81,'#FFD992')
      drift(107,i?372:324,.66,'#384478',.74)
      drift(99,i?914:1004,.59,'#424D85',.61)
      drift(89,i?1496:1307,.57,'#545893',.57)
      drift(123,i?1651:1777,.74,'#525E9A',.61)
      lamp(94,i?137:192,.59,261,i?-2:3,.36)
      lamp(30,i?235:97,.93,287,i?3:-4,.44)
      lamp(12,i?79:275,.39,298,0,.26,false)
      const b=i?665:519
      eave(b,.93,i)
      drift(122,b+165,.86,i?'#2E3971':'#303D76')
      drift(76,b+214,.71,i?'#29346B':'#25336B')
      if(i) {
        lamp(32,1175,.5,278,1,.34)
        lamp(91,1092,.37,207,-4,.25,false)
        eave(1356,.84,0)
        drift(124,1494,.82,'#39467F');drift(91,1532,.82,'#33427B')
      }else{
        lamp(89,903,.41,182,-4,.33)
        eave(1246,1,1)
        drift(125,1412,.92,'#34417B');drift(91,1463,.76,'#303D77')
      }
      for(let j=0;j<8;j++) {
        const x=5+rnd()*100,y=20+rnd()*1674
        alpha(.45+rnd()*.37,()=>petal(x,y,.32+rnd()*.19,rnd()*72))
      }
      const y=i?1868:1781
      littleHall(4,y+291,.72,3,'#373572','#302F65','#906284')
      eave(y,.85,1-i)
      eave(y+200,1,i)
      if(!i)eave(y+403,.9,0)
    })
    d('M0 2214 Q150 2156 306 2220 T601 2228 Q735 2208 855 2220 Q996 2232 1080 2190 V2400 H0Z','#444582')
    for(let j=0;j<16;j++){
      const x=18+71*j,y=2308+Math.sin(j*.79)*14
      littleHall(x,y,.47+rnd()*.19,j%4===1?3:1,'#383873','#36356B','#AA728B')
    }
    d('M0 2258 Q222 2265 399 2317 Q547 2352 722 2296 Q946 2248 1080 2283 V2400 H0Z','#313269')
    for(const [x,y,k,h] of [[78,2361,1.11,2],[188,2345,.82,3],[298,2356,.85,1],[403,2350,.78,1],[518,2367,.74,2],[620,2360,.7,1],[712,2362,.77,1],[834,2356,.95,3],[986,2364,1.16,2]])littleHall(x,y,k,h,'#2B285B','#232552','#C47B7C')
    d('M-10 2313 Q216 2317 415 2350 T819 2342 Q965 2313 1090 2324 V2405 H-10Z','#1E224D')
    both(i=>{
      eave(2292,.99,1-i)
      T(0,0,1,0,()=>{
        line('M78 2320 Q313 2412 540 2350','#643D62',2)
        for(let j=0;j<9;j++){
          const t=(j+.7)/9,q=1-t,x=78*q*q+626*q*t+540*t*t,y=2320*q*q+2*2412*q*t+2350*t*t
          lamp(x,y+15,.18+(1-t)*.08,16,0,j%2?.49:.6,false)
        }
      })
    })
  }
  // Chùm pháo hai tầng, đầu tia tròn và hạt tàn nhỏ dần.
  function chrysanthemum(x,y,r,pal,strength,n) {
    T(x,y,r/100,0,()=>{
      alpha(strength,()=>{
        for(let j=0;j<n;j++){
          const a=(360*j/n)+rnd()*4, w=2.2+rnd()*1.1, length=74+rnd()*23, color=pal[j%3]
          T(0,0,1,a,()=>{
            T(0,0,w/3,0,()=>d('M0 -17 Q-6 -48 -4 -83 C-3 -90 4 -90 3 -83 Q-1 -52 0 -17Z',color),length/90)
            dot(-1,-length-4-rnd()*2,1.4+rnd()*1.4,color)
            if(j%3!==2)dot(0,-length-11-rnd()*2,.8+rnd()*.7,color)
            if(j%2===0)T(0,0,1,180/n,()=>{
              line('M0 -20 Q-2 -42 1 -64',pal[(j+2)%3],1.55)
              dot(1,-72,1.8,pal[(j+2)%3])
            })
          })
        }
        for(let j=0;j<11;j++)T(0,0,1,j*360/11,()=>{
          T(0,0,1,0,()=>d('M0 -9 Q-3 -22 -2 -35 Q0 -39 2 -35Z',pal[2]),.7+rnd()*.45)
        })
        spark(0,0,11,pal[2],12,.9)
      })
    })
  }
  function comet(x,y,scale,angle,col,opacity) {
    alpha(opacity,()=>T(x,y,scale,angle,()=>{
      d('M-36 138 C-7 87 6 53 -2 3 Q0 -4 3 3 C11 58 -7 92 -36 138Z',col)
      spark(0,0,9,col,6,.73)
      for(let j=0;j<14;j++) {
        const y=9+rnd()*116,x=7-y*y*.0022
        dot(x+rnd()*23-12,y,.7+rnd()*1.5,col)
      }
    }))
  }
  function spell() {
    const red=['#FF8569','#FFB557','#FFF2A0'], violet=['#AB88FF','#EE84E6','#FFCCDE']
    const skyBlue=['#54C9FF','#60E2E7','#CEEEFF']
    both(i=>{
      dust(122)
      if(!i) {
        firework(91,31,39,blue,.59,14)
        chrysanthemum(14,173,106,red,.89,23)
        firework(86,293,42,pink,.85,13)
        comet(47,344,.84,-7,'#FFB978',.72)
        firework(-26,578,146,blue,.63,19)
        chrysanthemum(83,706,39,warm,.7,15)
        drift(105,742,.58,'#215194',.65)
        comet(109,856,.77,17,'#9EEAFF',.65)
        chrysanthemum(21,1044,103,violet,.82,22)
        firework(85,933,45,aqua,.56,14)
        firework(-14,1293,128,red,.71,22)
        comet(61,1411,1.08,3,'#FFD183',.76)
        drift(112,1527,.7,'#1B5FA7',.83)
        firework(74,1634,56,pink,.73,14)
        chrysanthemum(-23,1770,140,skyBlue,.71,25)
        firework(94,1912,36,warm,.72,14)
        comet(34,1911,.82,-13,'#81ECF5',.77)
        chrysanthemum(18,2120,102,red,.83,23)
      } else {
        firework(-18,69,134,pink,.76,21)
        comet(80,182,.75,17,'#99DDF6',.71)
        firework(30,364,94,skyBlue,.75,18)
        chrysanthemum(90,478,39,violet,.75,14)
        chrysanthemum(-14,639,135,warm,.93,25)
        comet(48,776,1.03,-15,'#FFEBA1',.7)
        drift(109,897,.56,'#215198',.76)
        firework(62,989,64,red,.7,17)
        chrysanthemum(-11,1147,123,aqua,.7,23)
        firework(91,1270,38,violet,.81,13)
        comet(77,1351,.68,9,'#DAAFF7',.75)
        firework(-13,1529,129,pink,.83,21)
        firework(85,1650,42,blue,.76,15)
        drift(105,1705,.73,'#195A9D',.73)
        chrysanthemum(27,1883,95,red,.82,23)
        firework(90,2006,36,aqua,.83,12)
        comet(26,2028,.81,-17,'#70DCF4',.82)
        firework(-12,2182,138,pink,.67,20)
      }
    })
    const rays=[[182,2260,77,blue],[354,2287,65,pink],[530,2263,82,warm],[712,2266,56,aqua],[867,2270,91,red]]
    for(const [x,y,k,colors] of rays)firework(x,y,k,colors,.68,17)
    d('M0 2163 Q37 2148 82 2189 Q143 2167 175 2230 Q247 2222 259 2277 Q337 2251 367 2294 Q441 2267 475 2310 Q569 2267 621 2292 Q653 2246 727 2257 Q757 2213 835 2228 Q872 2185 926 2196 Q969 2141 1080 2157 V2400 H0Z','#1669AD')
    cloudBase(179,true)
    for(let j=0;j<17;j++){
      const x=33+j*61+rnd()*39,y=2204+rnd()*127
      spark(x,y,3+rnd()*5,j%3?gold:ice,0,.7)
    }
  }
  // Đám mây nhìn ngang với viền lượn và lõi xoắn ốc.
  function scroll(x,y,s,pal,reverse=false,stretch=1) {
    const [shade,body,face,hi]=pal
    T(x,y,s,0,()=>{
      d('M-96 -59 Q-49 -89 -8 -70 Q32 -87 53 -58 Q89 -66 99 -36 Q118 -37 128 -20 Q132 -12 118 -10 Q82 -9 78 14 Q70 41 38 36 Q23 63 -5 58 Q-36 83 -99 68Z',shade)
      d('M-87 -23 Q-53 -55 -26 -42 Q-3 -76 28 -55 C50 -65 77 -54 85 -36 Q118 -39 119 -14 C91 -18 79 11 53 15 C31 19 21 7 5 28 Q-8 51 -25 42 Q-53 62 -87 50Z',body)
      d('M-86 -13 Q-47 -38 -28 -23 Q-9 -49 20 -40 C53 -64 94 -41 90 -10 C87 22 43 26 39 1 C36 -17 60 -25 65 -9 Q59 -17 53 -10 C45 3 68 10 75 -6 C86 -29 49 -48 28 -25 Q8 3 -8 5 Q-56 1 -86 27Z',face)
      d('M-78 30 Q-43 -4 -17 -2 Q1 -26 20 -16 Q35 -8 28 8 Q38 3 38 -8 Q30 -35 -1 -28 Q-22 -24 -32 -13 Q-60 -17 -78 0Z',hi)
      d('M-76 25 C-48 3 -18 9 -12 24 C-1 51 33 44 49 24 C21 45 8 25 1 16 Q-22 -19 -76 7Z',face)
      d('M84 -34 Q111 -32 117 -16 Q101 -23 93 -18Z',face)
      line('M50 -5 Q54 5 63 2',hi,2.5)
      d('M18 -40 Q39 -57 62 -46 C73 -42 79 -36 82 -28 Q53 -57 20 -35Z',hi)
    },s*stretch*(reverse?-1:1))
  }
  function silk(x,y,k,pal,flip=false) {
    const [shade,body,face,hi]=pal
    T(x,y,k,0,()=>{
      d('M-75 -2 Q-37 -18 7 -15 Q34 -47 68 -16 Q86 -26 99 -9 Q118 -9 135 -4 Q139 0 130 3 C102 5 96 40 59 24 C34 36 2 6 -21 21 Q-51 47 -75 29Z',shade)
      d('M-67 4 Q-36 -12 -7 -8 Q31 -42 61 -15 Q81 3 105 -3 C77 26 40 13 28 6 Q-2 -5 -20 13 Q-38 29 -67 21Z',body)
      d('M-49 5 Q-19 -15 2 -7 C41 -48 80 8 49 16 C34 20 29 4 40 0 Q35 7 42 8 C55 10 53 -7 40 -9 C13 -14 10 16 -14 20 Q-2 8 -5 3 Q-32 -1 -49 5Z',face)
      d('M60 -8 C86 5 96 -12 123 -4 Q100 -6 88 4 Q74 11 60 -8Z',hi)
      line('M53 32 H85 M95 32 H102',body,3.5)
    },flip?-k:k)
  }
  function mix() {
    const mist=['#0A5069','#125C73','#216D82','#287D8C']
    const blueMist=['#0C6178','#14738C','#228399','#2C91A2']
    const jade=['#0C7082','#168E9C','#38B0B6','#6CCEC7']
    const light=['#158699','#26A7B1','#62D3D2','#99E8D9']
    const pale=['#28A4B4','#4CC3C6','#91E6DC','#BDF8E9']
    both(i=>{
      dust(114,'#FFF1B4')
      if(!i) {
        scroll(-34,65,1.25,mist,false,1.31)
        silk(-8,161,.79,blueMist)
        drift(96,341,.67,'#0A5269')
        scroll(-5,509,1.06,blueMist)
        silk(-38,564,1.04,jade,true)
        silk(-4,754,.66,mist)
        drift(126,908,.81,'#0E6176')
        scroll(-27,1040,1.24,jade,false,1.16)
        scroll(-21,1132,.87,blueMist,true)
        silk(-11,1342,1.03,blueMist)
        scroll(-7,1496,.8,jade)
        drift(99,1601,.68,'#126F85')
        scroll(-30,1801,1.28,light,true,1.1)
        silk(-21,1869,1.07,jade)
        drift(82,1978,.54,'#148598')
        scroll(-3,2109,1.02,jade,false,1.31)
      } else {
        silk(1,58,.7,mist,true)
        scroll(-12,236,1.12,blueMist,true,1.17)
        silk(-23,308,1.06,mist)
        drift(84,519,.59,'#10546B')
        silk(-4,688,.92,blueMist)
        scroll(-18,784,1.14,jade,true,1.04)
        drift(119,968,.7,'#105F72')
        silk(-19,1157,.98,blueMist,true)
        scroll(-19,1248,1.19,jade,false,1.08)
        drift(76,1411,.63,'#126D82')
        silk(-6,1587,.82,blueMist)
        scroll(-4,1657,1.07,jade,true)
        drift(126,1798,.82,'#127588')
        scroll(-37,1968,1.31,jade)
        silk(-7,2038,.95,light,true)
        scroll(-9,2164,.96,light,false,1.3)
      }
      for(let j=0;j<8;j++){
        const x=17+rnd()*102,y=38+j*271+rnd()*145
        spark(x,y,4+rnd()*5,j%3?'#A6F6E9':'#FFEDAF',0,.68)
        if(j%3===1)spark(x-11,y+16,2.9,'#B0F5E3')
      }
    })
    d('M-20 2097 Q46 2087 99 2178 C177 2156 227 2186 253 2216 Q298 2197 343 2221 Q396 2186 459 2229 Q528 2197 606 2235 Q688 2170 744 2203 Q797 2159 875 2182 Q910 2161 961 2174 Q1027 2094 1100 2109 V2400 H-20Z','#107B90')
    d('M-12 2160 Q39 2129 124 2207 Q202 2165 285 2251 Q323 2239 370 2258 Q428 2229 475 2262 Q574 2241 638 2273 Q732 2192 791 2237 Q831 2195 910 2221 C935 2162 1014 2151 1092 2178 L1092 2410 H-12Z','#1998A7')
    d('M-23 2189 Q50 2151 115 2243 C174 2193 261 2218 281 2274 Q374 2259 401 2305 Q465 2271 534 2313 Q615 2261 685 2307 Q719 2252 779 2266 Q836 2210 884 2258 Q948 2185 1004 2214 Q1053 2180 1096 2204 V2400 H-23Z','#42B9BE')
    T(230,2274,1.02,2,()=>{
      d('M-200 24 Q-139 -52 -74 -15 Q-39 -65 12 -58 C81 -55 94 15 47 31 C9 42 -5 5 9 -11 Q20 -21 32 -15 C15 -12 14 11 33 11 C59 11 61 -32 15 -37 C-21 -41 -48 4 -49 38 Q-107 11 -162 52Z','#7FDDD5')
      d('M3 -55 C59 -60 82 6 45 22 C70 1 53 -51 3 -55Z','#ABEFE0')
    })
    T(874,2253,-.94,-4,()=>{
      d('M-147 22 Q-85 -62 -23 -19 C26 -79 113 -39 85 11 C71 38 25 24 39 -6 Q50 -15 57 -8 Q43 -4 51 6 C72 21 87 -27 39 -24 Q4 -23 -2 17 Q-62 -13 -104 52Z','#85E1D9')
    },.94)
    d('M-20 2268 Q40 2218 96 2260 Q159 2233 197 2290 Q300 2271 347 2316 C422 2270 468 2321 514 2339 Q604 2290 696 2327 Q743 2267 814 2290 Q862 2230 940 2268 Q1014 2206 1100 2262 V2400 H-20Z','#7FDCD6')
    d('M-28 2305 Q65 2281 123 2331 Q211 2273 302 2350 Q380 2307 451 2362 Q545 2318 624 2368 Q700 2330 737 2349 Q792 2309 856 2332 Q947 2268 1016 2322 L1100 2300 V2407 H-28Z','#AFF1E3')
    d('M-20 2352 C60 2294 126 2325 135 2367 C140 2396 112 2404 99 2392 Q88 2378 102 2372 C95 2382 111 2389 114 2374 C116 2354 84 2344 61 2357 Q32 2370 17 2402 H-20Z M251 2401 Q294 2348 344 2375 Q388 2355 444 2401Z M643 2402 Q679 2352 740 2377 Q785 2320 846 2363 Q904 2336 948 2402Z M934 2401 Q1003 2320 1093 2348 V2403Z','#D6FAEA')
    both(i=>{
      scroll(-27,i?2287:2223,1.3,light,!!i)
      silk(-28,i?2360:2301,1.15,pale)
      for(let j=0;j<7;j++)spark(12+73*j+rnd()*38,2201+rnd()*161,3+rnd()*5,'#FFEEAC')
    })
  }
  const draw={home,listen,read,spell,mix}
  draw[name]()
}
async function render(name) {
  const art=createCanvas(W*S,H*S), c=art.getContext('2d')
  c.scale(S,S);c.lineCap='round';c.lineJoin='round'
  compose(c,name)
  const overlay=await sharp(art.toBuffer('image/png')).resize(W,H,{kernel:'lanczos3'}).raw().toBuffer()
  let a0=H,x0=0,y0=0,n=0
  for(let y=0;y<foot;y++)for(let x=side;x<W-side;x++) {
    if(!overlay[4*(y*W+x)+3])continue
    n++;a0=Math.min(a0,y)
    const inset=Math.min(x,W-1-x)
    if(inset>x0){x0=inset;y0=y}
  }
  if(n)console.warn(name,{stray:n,firstY:a0,worstInset:x0,atY:y0})
  const png=await sharp(sky(skies[name]),{raw:{width:W,height:H,channels:3}})
    .composite([{input:overlay,raw:{width:W,height:H,channels:4}}]).png().toBuffer()
  const file=path.join(out,name+'.png')
  const info=await sharp(png).removeAlpha().toColourspace('srgb').png({compressionLevel:9,adaptiveFiltering:true}).toFile(file)
  console.log(name,info.width,info.height,info.channels,info.size)
  await sharp(file).resize(360,800).png().toFile(path.join(check,name+'.png'))
}
async function main() {
  fs.mkdirSync(out,{recursive:true});fs.mkdirSync(check,{recursive:true})
  const names=process.argv.length>2?process.argv.slice(2):Object.keys(skies)
  for(const n of names)await render(n)
  if(Object.keys(skies).every(n=>fs.existsSync(path.join(check,n+'.png')))) {
    const images=Object.keys(skies).map((n,i)=>({input:path.join(check,n+'.png'),left:i*368,top:0}))
    await sharp({create:{width:1832,height:800,channels:3,background:'#09112B'}})
      .composite(images).png().toFile(path.join(check,'bo-nen.png'))
  }
}
main().catch(e=>{console.error(e);process.exitCode=1})
