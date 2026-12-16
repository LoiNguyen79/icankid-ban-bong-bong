// Họa tiết vector của màn chính và màn chơi, dùng chung cho năm bối cảnh.
// Bản vẽ chỉ chứa các lớp phong cảnh. Không cần bộ chữ hay ảnh màn hình.
const { Path2D } = require('@napi-rs/canvas')
module.exports = function motifs(c, seed = 826442) {
const pi=Math.PI, tau=pi*2, deg=pi/180;
const brand={blue:"#0058A4",pink:"#E13B8E",green:"#8DC540",gold:"#FBB315"}, gold=brand.gold, ink="#103569";
let state=seed;
function rnd(){state=(Math.imul(state,1664525)+1013904223)>>>0;return state/4294967296}
function T(x,y,s=1,a=0,fn,sy=s){c.save();c.translate(x,y);c.rotate(a*deg);c.scale(s,sy);fn();c.restore()}
function mirror(fn){for (let i of [-1,1]) T(0,0,i,0,()=>fn(i),1)}
function g(x1,y1,x2,y2,stops){let z=c.createLinearGradient(x1,y1,x2,y2); for(let [a,b] of stops)z.addColorStop(a,b);return z}
function radial(x,y,r,color,out){const f=c.createRadialGradient(x,y,0,x,y,r);f.addColorStop(0,color);f.addColorStop(1,out);return f}
function paint(p,f,l,w=1){if(f){c.fillStyle=f;c.fill(p)}if(l){c.lineWidth=w;c.strokeStyle=l;c.stroke(p)}}
function d(p,f,l,w){paint(new Path2D(p),f,l,w)}
function line(p,f,w=1){d(p,null,f,w)}
function oval(x,y,rx,ry,f,a=0,stroke=null,w=1){let p=new Path2D();p.ellipse(x,y,rx,ry,a*deg,0,tau);paint(p,f,stroke,w)}
function dot(x,y,r,f,l,w){oval(x,y,r,r,f,0,l,w)}
function box(x,y,w,h,r,f,l,sw){let p=new Path2D;p.roundRect(x,y,w,h,r);paint(p,f,l,sw)}
function clip(p,fn){c.save();c.clip(typeof p=='string'?new Path2D(p):p);fn();c.restore()}
function alpha(a,fn){c.save();c.globalAlpha*=a;fn();c.restore()}
function spark(x,y,r,col,a=0,thin=0.76){T(x,y,r,a,()=>d("M0 -1 C.13 -.26 .21 -.16 .84 0 C.21 .14 .14 .25 0 1 C-.15 .26 -.2 .15 -.84 0 C-.23 -.14 -.13 -.26 0 -1Z",col),r/thin)}
function firework(x,y,r,cols,opacity=1,n=19){alpha(opacity,()=>T(x,y,r,0,()=>{
  for(let i=0;i<n;i++){let ang=(i/n)*360 + rnd()*4,l=.68+.27*rnd(),co=cols[i%cols.length];
    T(0,0,1,ang,()=>{let ks=.15+rnd()*.15;
      let p=new Path2D;p.moveTo(0,-ks);p.bezierCurveTo(-.02,-ks-.11,-.03,-l+.1,-.01,-l);p.bezierCurveTo(.00,-l-.047,.055,-l-.029,.036,-l+.018);p.quadraticCurveTo(0,-l+.15,0,-ks);paint(p,co);
      if(i%3!==1)dot(.01,-l-.115,rnd()*.016+.017,co);
      if(i%3===1)T(0,0,1,8,()=>{dot(-.01,-l-.12,.022,co);dot(-.01,-l-.22,.012,co)});
      if(i%2===0)T(0,0,1,9,()=>line("M0 -.14 Q-.02 -.25 .01 -.47",cols[0],.022));
    })}spark(0,0,.135,cols[0],10); 
}))}
function wind(x,y,s,col,flip=1){T(x,y,s*flip,0,()=>{
 d("M-70 65 C-60 53 -31 46 -5 56 C3 26 28 11 58 20 C80 -22 145 -20 155 27 C180 10 209 23 216 43 Q253 39 272 59 Q275 63 265 63 L206 63 Q202 76 188 76 H-60Z",col);
 d("M133 96 h81 q9 0 9 5 t-9 5 h-81 q-9 0 -9 -5 t9 -5 M235 95 h20 q7 0 7 5 t-7 5 h-20 q-7 0 -7 -5 t7 -5",col)
},s)}
function bloom(x,y,s,a=0,v=0){
 const pal=[
 ["#E13B8E","#FF76A7","#FF9FBC","#D72F72","#FFE999"],
 ["#f25b91","#FFA1BC","#FFD0D2","#F54E81","#FFE687"],
 ["#BC326E","#ED4383","#FF6896","#BD255E","#FFD765"],
 ["#DE6195","#FFD4DD","#FFEEF0","#FF84A2","#FFD065"]][v];
 T(x,y,s,a,()=>{
 for(let i=0;i<5;i++)T(0,0,1,i*72,()=>{
   d("M-1 1 C-9 -2 -20 -15 -14 -25 Q-10 -32 -5 -31 Q0 -28 1 -26 Q10 -36 15 -26 C20 -16 10 -4 1 1Z",pal[0]);
   d("M0 1 C-6 -1 -18 -15 -13 -25 Q-9 -32 -5 -31 Q0 -28 1 -26 Q10 -36 15 -26 C20 -16 10 -4 0 1Z",pal[1]);
   d("M1 -26 Q11 -36 15 -26 C19 -17 8 -7 2 -4 Q10 -18 1 -26Z",pal[2]);
   d("M0 3 Q-8 -4 -8 -14 L-3 -10 L-1 -18 L2 -10 L7 -15 Q6 -5 0 3Z",pal[3]);
 });
 dot(0,0,5.5,pal[3]);
 for(let i=0;i<8;i++)T(0,0,1,i*45,()=>{line("M0 0 Q-1 -4 0 -10",pal[4],1.1);dot(0,-10-(i%2)*2,1.9,pal[4])});
 dot(0,0,3.9,"#FFBD25"); dot(-1,-1,1.75,"#FFF4A5");
 })
}
function leaf(x,y,s,a=0){T(x,y,s,a,()=>{
 d("M0 0 C-15 -7 -8 -28 2 -33 Q19 -10 0 0Z","#429775");
 d("M0 0 Q3 -13 2 -33 Q17 -11 0 0Z",brand.green);
})}
function bud(x,y,s,a){T(x,y,s,a,()=>{d("M0 2 Q-15 -10 -7 -19 Q1 -27 7 -14 Q10 -5 0 2Z","#F3518D");d("M-3 -18 Q1 -26 6 -15 Q10 -6 1 -3 Q2 -14 -3 -18","#FF9EBB");d("M0 5 L-8 -7 L0 -3 L7 -7Z","#763958")})}
function petal(x,y,s,a){T(x,y,s,a,()=>{d("M0 -12 Q15 -11 10 1 Q6 10 -7 11 Q-15 -5 -5 -12 L-2 -8Z","#FF7BA8");d("M-7 11 Q8 2 0 -12 Q14 -10 10 1 Q6 10 -7 11Z","#FFA0BB")})}
function spray(x,y,s,flip=1,rot=0){
 T(x,y,s*flip,rot,()=>{
   d("M-71 -7 C-26 2 -4 34 49 33 Q91 32 116 22 C139 11 167 19 188 23 Q142 16 118 30 Q86 46 54 49 Q11 51 -15 37 L-70 28Z","#613452");
   d("M-14 26 C10 36 52 44 93 33 Q57 53 -1 46Z","#432951");
   d("M43 40 Q81 21 93 -17 Q92 9 64 41Z M73 38 Q111 30 133 55 Q152 72 170 69 Q151 78 130 60 Q116 45 91 47Z M131 22 Q152 6 157 -6 Q157 6 141 23Z M48 41 Q27 63 35 93 L30 113 Q26 100 27 85 Q19 60 34 39Z M30 81 Q57 83 83 104 Q43 84 30 89Z","#653450");
   leaf(13,53,1.02,203);leaf(77,24,.97,-13);leaf(89,31,.87,48);leaf(97,43,.9,123);
   leaf(141,61,.75,67);leaf(148,20,.8,59);leaf(39,85,.72,138);
   bud(166,70,.85,95);bud(187,23,.78,109);bud(93,-10,.77,28);bud(82,104,.9,129);
   bloom(8,19,1.17,-13,2);bloom(117,27,.66,18,1);bloom(54,77,.68,12,2);
   bloom(48,35,1.12,18,0);bloom(84,43,.53,33,3);bloom(16,80,.82,61,1);
   bloom(147,10,.54,34,0);bloom(125,57,.54,0,0);bloom(1,121,.53,-13,2);
 },s)
}
function lantern(x,y,s,wire=135,a=0,faint=false){
 T(x,y,s,a,()=>{
 if(wire>0){line('M0 '+(-wire)+' V-48',"#B06155",2.9);line('M-1 '+(-wire)+' V-48',"#FFB44C",.8)}
 // upper knot, golden fittings
 dot(0,-57,6,"#FF9E25");box(-22,-54,44,12,4,"#B64222");box(-19,-55,38,7,3,"#FFC43F");
 box(-18,43,36,13,3,"#C87424");box(-21,44,42,8,3,"#FFCE53");
 line("M0 51 V75","#FDC852",3.4);
 d("M0 68 Q-9 70 -9 89 L-12 109 Q0 116 11 110 L9 86 Q9 70 0 68Z","#EA3050");
 d("M-2 72 Q-6 91 -5 111 L2 113 Q5 86 3 73Z","#FF6950");box(-8,71,16,7,3,"#FFB32C");
 dot(0,63,6,"#FF8F2B");dot(-1.3,61,3,"#FFDB79");
 d("M-15 -48 C-65 -43 -63 36 -20 46 Q-4 51 20 46 C63 36 65 -43 15 -48Z","#CD2348");
 d("M-11 -48 C-49 -40 -48 42 -12 47 Q-1 49 12 47 C48 42 49 -40 11 -48Z","#FF443D");
 d("M-6 -48 C-26 -24 -22 33 -7 47 Q0 49 7 47 C22 33 26 -24 6 -48Z","#FF6737");
 d("M-9 -47 C-18 -39 -21 -12 -21 0 Q-21 -39 -13 -47Z M11 -47 Q23 -29 21 0 Q20 -30 14 -47Z","#FC9B3E");
 line("M-33 -40 Q0 -47 33 -40 M-33 39 Q0 46 33 39","#FFC758",3.1);
 line("M-32 -27 Q-38 -20 -38 -6","#FF9B69",4.3);
 if(!faint){T(0,0,1,45,()=>box(-13.5,-13.5,27,27,5,"#F73239","#FFBD39",2.4));bloom(0,0,.41,15,1)}
 },s)
}
function clouds(){
 d("M0 1265 Q39 1250 75 1292 Q140 1269 168 1334 Q239 1328 271 1408 Q341 1399 396 1456 Q495 1399 551 1427 Q587 1374 657 1372 Q689 1328 749 1341 C775 1287 833 1257 900 1283 L900 1600 H0Z","#1084BE");
 d("M0 1344 Q46 1321 84 1376 C120 1337 193 1368 198 1412 Q240 1400 276 1439 C352 1413 374 1486 443 1485 Q600 1493 649 1418 Q694 1356 757 1383 C782 1345 828 1357 838 1363 Q868 1325 900 1329 V1600 H0Z","#37AAD3");
 d("M0 1400 C45 1367 100 1402 110 1430 C163 1384 242 1444 232 1490 Q277 1453 340 1506 Q376 1485 407 1509 C470 1562 527 1462 598 1501 Q627 1448 694 1452 Q685 1410 722 1390 C770 1361 827 1417 790 1455 C771 1474 744 1455 756 1435 Q764 1426 773 1434 Q763 1429 763 1443 C775 1465 803 1424 772 1407 C720 1381 698 1452 754 1477 C796 1497 855 1437 855 1401 Q878 1388 900 1385 V1600 H0Z","#80DCE8");
 d("M0 1456 Q57 1448 109 1498 Q149 1461 198 1506 Q238 1482 284 1512 C331 1542 323 1601 278 1594 C239 1588 241 1546 266 1549 Q285 1553 279 1568 Q275 1556 265 1561 C245 1571 281 1597 296 1566 Q301 1524 241 1524 C203 1524 181 1570 207 1600 H0Z","#BBF2F0");
 d("M144 1600 Q156 1565 196 1568 Q225 1485 320 1550 Q375 1513 430 1561 Q477 1542 527 1567 Q600 1475 694 1513 C706 1476 780 1461 808 1499 Q840 1440 900 1458 V1600Z","#B9F1F0");
 d("M150 1600 Q151 1569 191 1566 Q212 1527 249 1535 Q290 1540 288 1574 C286 1599 249 1597 252 1575 Q254 1561 268 1569 C262 1568 257 1575 262 1579 C280 1587 287 1550 253 1547 C224 1544 206 1570 221 1600Z M534 1600 C565 1529 659 1517 678 1566 Q714 1562 735 1600Z","#E0FBEE");
 d("M0 1338 Q56 1312 90 1366 C139 1329 193 1361 198 1412 Q192 1378 145 1371 C117 1367 94 1393 116 1415 C138 1430 153 1401 131 1396 C144 1389 168 1412 142 1429 Q97 1447 87 1384 Q54 1338 0 1346Z M838 1363 Q863 1313 900 1323 V1335 Q871 1334 838 1363Z","#68C8E5");
 
}
  return {rnd, T, g, radial, paint, d, line, oval, dot, box, clip, alpha, spark, firework, wind, bloom, leaf, bud, petal, spray, lantern, clouds}
}
