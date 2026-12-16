// Bộ từ vựng Tết. Chạy bằng Node.js với sharp, không cần font hay tệp ảnh ngoài.
const path = require('node:path'),
  fs = require('node:fs/promises'),
  sharp = require('sharp')
const out = path.resolve(__dirname, '../../out/tu-mau')
const cream = '#FFF5DC',
  gold = '#FFBD1B',
  light = '#FFE28B',
  ivory = '#FFF9D9'
const P = (fill, d) => '<path fill="' + fill + '" d="' + d + '"/>'
const L = (c, w, d) =>
  '<path d="' +
  d +
  '" fill="none" stroke="' +
  c +
  '" stroke-width="' +
  w +
  '" stroke-linecap="round" stroke-linejoin="round"/>'
const E = (x, y, rx, ry, c) =>
  '<ellipse cx="' + x + '" cy="' + y + '" rx="' + rx + '" ry="' + ry + '" fill="' + c + '"/>'
const C = (x, y, r, c) => E(x, y, r, r, c)
const R = (x, y, w, h, r, c) =>
  '<rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="' + r + '" fill="' + c + '"/>'
const G = (t, s) => '<g transform="' + t + '">' + s + '</g>'
const at = (x, y, k, a, s) => G('translate(' + x + ' ' + y + ') rotate(' + a + ') scale(' + k + ')', s)
const flip = (s) => G('translate(512 0) scale(-1 1)', s)
const both = (s) => s + flip(s)
const rep = (n, fn) => Array.from({ length: n }, (_, i) => fn(i)).join('')
const star = (x, y, k, c, a = 0) =>
  at(x, y, k, a, P(c, 'M0 -28 C3 -8 5 -4 22 0 C5 3 3 8 0 28 C-3 8 -5 4 -22 0 C-5 -4 -3 -8 0 -28Z'))
function sprig(x, y, k, a, pair = 0) {
  const [base, hi, inner] = [
    ['#FF74A2', '#FF97B4', '#DB286E'],
    ['#FFACC2', '#FFC4CF', '#F44C87'],
    ['#ED3B80', '#FF5B92', '#B41959'],
    ['#FFCDDA', '#FFE0DF', '#FF779C'],
  ][pair]
  const petals = rep(5, (i) =>
    G(
      'rotate(' + i * 72 + ')',
      P(
        base,
        'M0 6 Q-40 -9 -31 -39 C-30 -45 -25 -54 -15 -59 Q-6 -64 0 -55 Q6 -64 16 -59 C35 -51 40 -24 19 -7 Q10 1 0 6Z',
      ) +
        P(hi, 'M-29 -29 C-33 -48 -14 -67 -3 -57 L2 -51 C-11 -56 -25 -43 -29 -29Z') +
        P(inner, 'M0 6 Q-14 -6 -15 -27 L-6 -20 L0 -38 L6 -22 L14 -28 Q14 -6 0 6Z'),
    ),
  )
  return at(
    x,
    y,
    k,
    a,
    petals +
      rep(10, (i) =>
        G(
          'rotate(' + (36 * i + 9) + ')',
          L('#FFE88B', 2.8, 'M0 0L0 -' + (i % 2 ? 21 : 28)) + C(0, i % 2 ? -21 : -28, 3.7, '#FFF29D'),
        ),
      ) +
      C(0, 0, 11, '#FFAC13') +
      C(-1, -1, 6, '#FFF39F'),
  )
}
function gift() {
  let box =
    R(77, 197, 358, 261, 36, '#C1245C') +
    R(77, 185, 358, 257, 34, '#DE3588') +
    P('#F65081', 'M77 217 Q77 189 109 189 H405 Q388 294 267 354 Q188 393 77 403Z') +
    C(129, 291, 15, '#FF94AB') +
    C(173, 394, 14, '#FF94AB') +
    C(373, 319, 14, '#FF87A6') +
    C(406, 381, 13, '#FF87A6') +
    P('#C72461', 'M77 213H435V249L77 257Z') +
    R(215, 206, 83, 251, 4, '#F3930B') +
    R(215, 214, 83, 228, 1, '#FFCE22') +
    L('#FFE36B', 14, 'M233 258 V397')
  let bow = both(
    P('#E17C11', 'M257 152 C193 39 145 2 94 44 C53 77 76 162 213 175 L251 173Z') +
      P(gold, 'M254 146 C201 59 140 -1 95 41 C43 90 96 159 221 166L249 159Z') +
      P('#E48112', 'M225 152 Q124 134 115 97 C106 54 171 95 225 152Z') +
      L('#FFE77A', 13, 'M107 62Q145 27 205 110'),
  )
  let lid =
    R(52, 160, 408, 91, 22, '#D82455') +
    R(52, 149, 408, 82, 22, '#FF5066') +
    R(75, 163, 62, 15, 8, '#FFADB1') +
    R(208, 148, 96, 105, 9, '#F9A611') +
    R(208, 144, 96, 89, 7, '#FFDF4D') +
    R(213, 117, 86, 65, 24, '#FFC427') +
    R(224, 121, 63, 23, 12, '#FFF090')
  return G('rotate(-7 256 256)', box + bow + lid)
}
function lantern() {
  let tassel =
    P('#EA273C', 'M234 381 Q227 445 215 482 Q255 503 297 482 Q285 444 278 381Z') +
    P('#FF6342', 'M246 388 Q241 455 238 490 Q251 494 261 492 L259 389Z') +
    P('#B51838', 'M275 394 Q287 456 297 482 L282 488Z') +
    R(231, 371, 50, 27, 12, '#FFB421') +
    R(237, 375, 24, 8, 4, '#FFE47F') +
    R(251, 331, 10, 42, 4, '#FC8E12') +
    C(256, 357, 19, '#FF811D') +
    C(251, 350, 10, '#FFE581')
  let caps =
    L('#EE891E', 10, 'M237 38V19 A19 19 0 0 1 275 19V38') +
    C(256, 36, 23, '#FFAD16') +
    R(183, 40, 146, 38, 15, '#CB5610') +
    R(190, 36, 132, 24, 11, '#FFC330') +
    R(204, 39, 49, 8, 4, '#FFE485') +
    R(184, 302, 144, 36, 14, '#CF611C') +
    R(177, 296, 158, 31, 13, '#FFC532')
  let globe =
    P(
      '#C91D40',
      'M256 54 C131 54 73 95 73 187 C73 279 143 319 256 319 C369 319 439 279 439 187 C439 95 381 54 256 54Z',
    ) +
    E(256, 187, 138, 132, '#FF4344') +
    E(256, 185, 71, 132, '#FF6A32') +
    both(P('#FFA138', 'M218 64 Q177 115 187 210 Q180 113 205 65Z')) +
    L('#FF9662', 13, 'M141 111Q120 135 120 175') +
    both(L('#FFCA44', 10, 'M256 62 Q167 62 130 78 M256 309 Q173 309 143 297')) +
    G('rotate(45 256 188)', R(204, 136, 104, 104, 21, '#FFD455') + R(212, 144, 88, 88, 14, '#EE3142')) +
    sprig(256, 188, 0.73, 4, 1)
  return G('rotate(4 256 220)', tassel + caps + globe)
}
function peach() {
  const leaf = (x, y, s, a) =>
    at(
      x,
      y,
      s,
      a,
      P('#379664', 'M0 0Q23 -51 92 -33 Q59 19 0 0Z') + P('#91C83B', 'M0 0 Q41 -4 92 -33 Q59 19 0 0Z'),
    )
  const bud = (x, y, s, a) =>
    at(
      x,
      y,
      s,
      a,
      P('#7A3358', 'M-5 12L-21 -10 L-2 -36 L22 -17 L5 10Z') +
        P('#EF3E7F', 'M0 0 C-38 -9 -23 -56 1 -62 Q29 -55 24 -29 Q21 -9 0 0Z') +
        P('#FF9CB8', 'M-9 -7 Q-18 -42 5 -51 L1 -62 Q-37 -44 -9 -7Z'),
    )
  return (
    P(
      '#64334C',
      'M41 451 Q79 395 151 347 Q160 270 151 218 Q178 259 172 330 Q225 300 288 229 Q307 207 324 159 L358 143 Q354 184 316 230 Q373 222 452 249 Q369 237 297 254 Q259 313 184 369 Q260 358 306 380 Q219 371 166 391 Q111 430 87 471 Q83 478 70 474 L42 461Q37 458 41 451Z',
    ) +
    P('#90405E', 'M44 450 Q78 398 156 348 Q278 271 329 173 Q296 276 170 361 Q98 407 64 456Z') +
    P(
      '#713554',
      'M302 213 Q369 111 459 89 Q417 102 378 146 Q388 107 391 51 Q398 91 391 111 Q415 89 456 81 L465 89 Q383 123 331 218Z M174 321 Q161 252 95 196 Q150 231 162 254 L153 151 Q175 190 170 256 L187 317Z M275 252 Q245 182 268 89 Q254 193 294 235Z M172 370 Q283 381 347 337 Q321 376 196 390Z M333 242 Q417 246 458 296 Q392 248 330 257Z',
    ) +
    leaf(158, 325, 1.1, -147) +
    leaf(180, 285, 0.84, -37) +
    leaf(164, 244, 0.83, -119) +
    leaf(257, 207, 0.94, -104) +
    leaf(312, 193, 1.16, -64) +
    leaf(373, 149, 1.02, 5) +
    leaf(367, 244, 0.98, 18) +
    leaf(278, 378, 0.95, 25) +
    leaf(224, 375, 1, 95) +
    bud(93, 199, 0.83, -53) +
    bud(154, 162, 0.89, -13) +
    bud(268, 100, 0.75, 20) +
    bud(394, 74, 0.82, -4) +
    bud(435, 94, 0.91, 64) +
    bud(444, 286, 0.78, 123) +
    bud(341, 344, 0.83, 48) +
    sprig(352, 144, 1.02, 21, 0) +
    sprig(359, 244, 1.22, -16, 1) +
    sprig(137, 242, 1.01, -18, 2) +
    sprig(243, 221, 1.36, 9, 0) +
    sprig(251, 368, 1.08, 31, 1) +
    sprig(149, 341, 1.48, -11, 0)
  )
}
function burst(x, y, k, angle, colors, n = 15) {
  const rays = rep(n, (i) => {
    const r = [131, 103, 124, 110, 123, 96, 125][i % 7],
      c = colors[i % colors.length],
      w = (i % 3 === 1 ? 6.6 : 8.3) / Math.max(0.68, k)
    return G(
      'rotate(' + (i * 360) / n + ')',
      P(
        c,
        'M0 -17 Q-5 -59 ' +
          -w +
          ' -' +
          (r - 8) +
          ' C' +
          (-w - 1) +
          ' -' +
          (r + 8) +
          ' ' +
          (w + 2) +
          ' -' +
          (r + 8) +
          ' ' +
          w +
          ' -' +
          (r - 8) +
          ' Q4 -54 0 -17Z',
      ) +
        (i % 3 === 0 ? C(0, -r - 18, 6.1, c) : '') +
        (i % 3 === 2 && k < 0.8
          ? ''
          : G(
              'rotate(' + 180 / n + ')',
              P(colors[(i + 2) % colors.length], 'M0 -27 Q-4 -40 -5 -66 C-6 -77 6 -77 5 -65Z'),
            )),
    )
  })
  return at(x, y, k, angle, rays + star(0, 0, 1.48, colors[0]) + star(0, 0, 0.58, '#FFF095'))
}
const sunset = ['#FFAB10', '#FF5C39', '#FFB30D', '#F53971', '#FF8532', '#E52F6C']
const ocean = ['#0AC5AA', '#069DDD', '#16C5EE', '#02B3A9', '#328FE4']
const sakura = ['#FF4680', '#A151CC', '#FF6182', '#EF2F64', '#794AD7']
function fireworks() {
  return (
    burst(160, 161, 1.04, -8, sunset, 15) +
    burst(394, 267, 0.84, 10, ocean, 13) +
    burst(203, 404, 0.742, -4, sakura, 12) +
    star(363, 82, 1.16, '#ED417E') +
    star(427, 104, 0.57, '#FFAD18') +
    star(75, 335, 0.84, '#FF9C15') +
    star(355, 428, 0.94, '#FF9E10') +
    star(68, 422, 0.59, '#0ABBA8') +
    star(472, 157, 0.61, '#7753DF') +
    C(319, 49, 6, '#FEB115') +
    C(56, 378, 7, '#F84668') +
    C(396, 411, 7, '#FF6A43') +
    C(453, 377, 5, '#02BBAD')
  )
}
function lucky() {
  const money = G(
    'translate(0 -12) rotate(7 256 165)',
    R(132, 40, 248, 257, 17, '#209672') +
      R(140, 38, 232, 249, 14, '#62D686') +
      P('#B2ED91', 'M155 76Q180 76 180 53H332Q332 76 357 76V245H155Z') +
      L('#39B679', 7, 'M155 159V77 Q180 76 180 54H332Q332 77 357 77V163') +
      E(256, 150, 62, 70, '#39B679') +
      E(256, 148, 48, 55, '#67D789') +
      P('#FFF2A9', 'M256 105L268 128L294 132L275 151L280 177L256 165L232 177L237 151L218 132L245 128Z') +
      both(C(178, 112, 10, '#37B476')),
  )
  return G(
    'rotate(-8 256 274)',
    R(94, 155, 324, 323, 34, '#DE6411') +
      R(94, 145, 324, 322, 33, '#FFBC21') +
      P('#CC1937', 'M103 173Q103 156 127 156H385 Q409 156 409 173V419H103Z') +
      money +
      P('#FF4840', 'M103 171 Q184 203 256 253 L348 305 L390 456 H130 Q103 456 103 430Z') +
      P('#E82336', 'M409 171 Q328 203 256 253 L118 451 Q123 457 138 457 H379 Q409 457 409 429Z') +
      P('#CA1935', 'M103 421L236 298Q256 280 276 298L409 421V440Q405 458 381 458H132Q103 458 103 427Z') +
      P('#F93938', 'M103 441L237 310Q256 292 275 310L409 440Q404 459 382 459H130Q108 459 103 441Z') +
      L('#FFBE29', 8, 'M104 173 Q184 203 256 253 Q328 203 408 173') +
      L('#FFBE29', 6, 'M119 421 L181 363 M393 421 L331 363') +
      L('#FF9270', 9, 'M121 206 V270') +
      C(256, 301, 81, '#C91A34') +
      C(256, 291, 80, '#FFBC11') +
      C(256, 291, 68, '#F69110') +
      C(256, 294, 63, '#FFCD28') +
      L('#FFF195', 8, 'M199 265Q212 233 246 229') +
      G('rotate(45 256 293)', R(223, 260, 66, 66, 11, '#FFF1A6') + R(233, 270, 46, 46, 5, '#E85719')) +
      both(star(153, 303, 0.55, '#FFE689') + C(184, 395, 5, '#FFBF3B')) +
      star(256, 413, 0.66, '#FFCB3C'),
  )
}
function cake() {
  const candle = (x, y, c, c2) =>
    at(
      x,
      y,
      1,
      0,
      R(-19, 0, 38, 106, 9, c) +
        R(-15, 0, 26, 103, 8, c2) +
        P(
          '#FFFBEB',
          'M-19 20L19 3V19L-19 36Z M-19 54L19 37V53L-19 70Z M-19 88L19 71V87L-15 102Q-19 101 -19 98Z',
        ) +
        L('#914639', 5, 'M0 0V-18') +
        P('#FF7021', 'M0 -9C-38 -12 -28 -47 -7 -72Q3 -88 10 -69C14 -58 30 -41 24 -26Q19 -9 0 -9Z') +
        P('#FFCA1A', 'M0 -10C-20 -12 -27 -32 -6 -59Q1 -72 5 -55C7 -42 20 -39 17 -25Q13 -10 0 -10Z') +
        P('#FFF6AE', 'M0 -10Q-19 -12 -4 -37Q0 -45 5 -30 Q18 -11 0 -10Z'),
    )
  const berry = (x, y, a) =>
    at(
      x,
      y,
      1,
      a,
      P('#D82343', 'M0 -41C-22 -43 -42 -6 -38 19C-34 48 35 48 38 17C42 -5 20 -39 0 -41Z') +
        P('#FF4345', 'M0 -41Q-27 -38 -37 8Q-36 28 -8 28C26 29 38 14 29 -13Q15 -40 0 -41Z') +
        L('#FF9D84', 9, 'M-19 -6Q-18 -14 -9 -21') +
        E(6, -19, 3, 5, light) +
        E(19, -1, 3, 5, light) +
        E(-4, 3, 3, 5, light) +
        E(-20, 13, 3, 5, light) +
        E(9, 18, 3, 5, light),
    )
  const swirl = (x, y, k) =>
    at(
      x,
      y,
      k,
      0,
      P('#FFC683', 'M-37 7Q-45 39 0 39Q48 39 38 8Z') +
        P('#FFF9DD', 'M-38 14C-38 -8 -8 -14 -12 -33Q-8 -45 4 -34C6 -21 41 -17 37 13Q36 31 0 31Q-37 30 -38 14Z') +
        P('#FFE7B6', 'M0 -33Q30 8 -15 28Q37 19 17 -17Z'),
    )
  return (
    E(256, 418, 226, 64, '#087BAC') +
    E(256, 408, 226, 60, '#1DBDCA') +
    E(256, 403, 210, 51, '#83E8E1') +
    P('#EB6A38', 'M63 238H449V399C449 480 63 480 63 399Z') +
    P('#FFAB45', 'M63 235H449V387C449 466 63 466 63 387Z') +
    P('#FFD666', 'M63 241H391V408Q302 468 103 422Q63 410 63 387Z') +
    P('#FFF2CE', 'M63 297C63 369 449 369 449 297V352C449 429 63 429 63 352Z') +
    P('#F04369', 'M63 315C63 391 449 391 449 315V338C449 419 63 419 63 338Z') +
    P(
      '#EE7C47',
      'M63 237V300Q88 314 109 299Q124 292 130 319C140 364 185 343 183 315Q185 293 208 305Q229 326 252 307Q268 295 279 318C295 378 345 352 344 318Q345 292 363 297Q395 311 405 287Q412 271 422 286Q448 301 449 278V237Z',
    ) +
    P(
      '#FF8194',
      'M54 232V272C54 304 84 311 103 289Q121 270 130 308C139 352 184 337 183 302Q185 280 208 293Q230 312 252 295Q268 282 279 305C295 365 345 339 344 305Q345 279 363 285Q395 299 405 275Q412 259 422 274Q453 297 458 262V228Z',
    ) +
    E(256, 231, 202, 65, '#FFACB5') +
    E(256, 222, 200, 61, '#FFD59E') +
    E(256, 225, 200, 58, '#FFEACF') +
    candle(161, 125, '#029F9F', '#34D4C1') +
    candle(351, 125, '#7850D3', '#AD7CFF') +
    candle(256, 89, '#ED3765', '#FF6883') +
    swirl(87, 223, 0.83) +
    swirl(425, 223, 0.83) +
    berry(142, 229, -15) +
    berry(370, 229, 15) +
    swirl(197, 241, 0.95) +
    swirl(315, 241, 0.95) +
    berry(256, 243, 7) +
    L('#FFCCC2', 10, 'M146 305Q150 325 162 318 M295 311Q298 325 310 325') +
    L('#FFFACF', 7, 'M202 317L212 324M379 306L387 300') +
    star(72, 138, 0.8, gold) +
    star(442, 105, 0.62, '#FFA625')
  )
}
async function icon(name, art, longEdge) {
  const svg =
    '<svg xmlns="http://www.w3.org/2000/svg" width="2400" height="2400" viewBox="-44 -44 600 600">' +
    art +
    '</svg>'
  const cropped = await sharp(Buffer.from(svg))
    .trim({ threshold: 1, background: '#00000000' })
    .png()
    .toBuffer({ resolveWithObject: true })
  const { width: w, height: h, trimOffsetLeft: l, trimOffsetTop: t } = cropped.info
  if (l >= -4 || t >= -4 || w - l >= 2396 || h - t >= 2396) throw Error(name + ' chạm giới hạn vùng vẽ')
  const picture = await sharp(cropped.data)
    .resize(longEdge, longEdge, { fit: 'inside', kernel: 'lanczos3' })
    .png()
    .toBuffer({ resolveWithObject: true })
  const left = Math.round((512 - picture.info.width) / 2),
    top = Math.round((512 - picture.info.height) / 2)
  const png = await sharp({ create: { width: 512, height: 512, channels: 4, background: '#00000000' } })
    .composite([{ input: picture.data, left, top }])
    .png({ compressionLevel: 9 })
    .toBuffer()
  await fs.writeFile(path.join(out, name + '.png'), png)
  console.log(name, picture.info.width, picture.info.height)
  return png
}
async function sheet(files, size, bg, target) {
  const sprites = await Promise.all(
    files.map(async (input, i) => ({
      input: size === 512 ? input : await sharp(input).resize(size, size).png().toBuffer(),
      left: (i % 5) * size,
      top: Math.floor(i / 5) * size,
    })),
  )
  await sharp({ create: { width: size * 5, height: size * 2, channels: 3, background: bg } })
    .composite(sprites)
    .removeAlpha()
    .png({ compressionLevel: 9 })
    .toFile(target)
}
async function draw() {
  await fs.mkdir(out, { recursive: true })
  const tasks = [
    ['gift', gift, 436],
    ['cake', cake, 446],
    ['party', party, 461],
    ['family', family, 455],
    ['lantern', lantern, 452],
    ['fireworks', fireworks, 466],
    ['lion-dance', lion, 458],
    ['lucky-money', lucky, 442],
    ['peach-blossom', peach, 453],
    ['happy-new-year', greeting, 468],
  ]
  const files = []
  for (const [name, fn, d] of tasks) {
    const png = await icon(name, fn(), d)
    files.push(png)
  }
  await sheet(files, 512, cream, path.join(out, 'sheet.png'))
  if (process.argv.includes('--proof')) {
    await sheet(files, 260, cream, path.join(__dirname, 'thu.png'))
    await sheet(files, 100, cream, path.join(__dirname, 'nho.png'))
    await sheet(files, 100, '#103367', path.join(__dirname, 'xanh.png'))
  }
}

// Các nhân vật dùng cùng nét mắt và tỉ lệ mặt. Tọa độ gốc ở giữa khuôn mặt.
const skin = '#FFCD94',
  skin2 = '#FFA16C',
  nose = '#F6895C',
  cherry = '#FF8179'
const hair = '#422438',
  hairmid = '#5B3041',
  highlight = '#794151',
  eye = '#302139'
const ruby = '#F13A43'
function mirror(s) {
  return s + G('scale(-1 1)', s)
}
function face(type, smile = 'open', gaze = 'bright') {
  const adult = ['dad', 'mom'].includes(type),
    girl = ['girl', 'buns', 'mom', 'pony'].includes(type)
  const head =
    mirror(E(-79, 12, 19, 22, skin2) + E(-81, 9, 16, 20, skin) + E(-84, 12, 9, 11, '#FF996F')) +
    P(skin2, 'M-80 -10 C-80 -58 -54 -81 0 -81 C56 -81 80 -53 80 -10 C80 41 54 75 0 75 C-56 75 -80 43 -80 -10Z') +
    P(skin, 'M-79 -8 C-79 -55 -48 -75 0 -75 C61 -75 76 -46 76 -8 C76 42 43 68 -2 68 C-50 68 -79 38 -79 -8Z')
  const eyeOpen =
    E(-35, 10, 10.5, 15.4, eye) +
    E(-35, 17, 7.3, 5, '#643747') +
    C(-38, 5, 4.3, 'white') +
    C(-31, 14, 1.9, 'white') +
    (girl ? L(eye, 4.7, 'M-43 6Q-49 5 -51 0') : '')
  const eyeShut = L(eye, 7.5, 'M-48 12 Q-37 -6 -24 10')
  const eyes =
    gaze === 'happy' ? mirror(eyeShut) : gaze === 'wink' ? eyeShut + G('scale(-1 1)', eyeOpen) : mirror(eyeOpen)
  const specs =
    type === 'dad'
      ? mirror(
          L(
            '#233650',
            5.6,
            'M-6 4Q-5 -12 -18 -12 H-47Q-61 -12 -61 4 V11Q-61 29 -44 29H-25Q-6 29 -6 12Z M-61 3L-75 -2',
          ) + L('#233650', 5.5, 'M-6 3Q-4 1 0 1'),
        )
      : ''
  const mouth =
    smile === 'smile'
      ? L('#A1392B', 5.2, 'M-18 37 Q-2 55 18 37')
      : P('#8B2631', 'M-22 34 Q-25 28 -17 30 Q0 35 18 30 Q26 28 22 36 C16 62 -15 65 -22 34Z') +
        P('#FF6974', 'M-14 49 Q-4 37 13 48 Q0 63 -14 49Z') +
        P('#FFFEF3', 'M-16 31Q1 34 17 31L14 36Q1 41 -14 36Z')
  const detail =
    mirror(E(-55, 30, 13, 7.5, cherry) + L(hairmid, adult ? 6 : 5, 'M-47 -15 Q-39 -22 -29 -19')) +
    P(nose, 'M-4 20Q-2 15 2 16Q8 20 4 22Q-3 25 -4 20Z') +
    eyes +
    specs +
    mouth
  let front = ''
  if (type === 'boy' || type === 'tuft') {
    front =
      P(
        hair,
        'M-77 13Q-80 -6 -87 -2Q-101 -38 -83 -62L-99 -65Q-94 -80 -60 -82Q-71 -95 -62 -108Q-53 -98 -30 -99Q7 -118 32 -102Q55 -103 58 -84Q99 -70 88 -8Q77 -7 74 13Q66 7 61 -14Q44 -19 33 -44Q8 -22 -17 -26L-9 -40Q-29 -26 -57 -28Q-58 0 -77 13Z',
      ) +
      P(
        hairmid,
        'M-87 -16Q-98 -43 -75 -64L-91 -68Q-79 -77 -48 -76Q-62 -89 -60 -98Q-49 -89 -25 -94Q15 -112 30 -94Q53 -95 50 -78Q84 -77 86 -30Q72 -54 56 -52Q53 -43 60 -33Q39 -42 36 -60Q21 -40 0 -36L10 -52Q-12 -38 -40 -41Q-55 -45 -65 -33Q-74 -15 -87 -16Z',
      ) +
      L(highlight, 9, 'M-53 -58Q-35 -56 -14 -68 M1 -75L7 -77')
    if (type === 'tuft') front = G('scale(-1 1)', front)
  } else if (type === 'dad') {
    front =
      P(
        hair,
        'M-76 8L-87 -6 Q-105 -59 -72 -77 Q-65 -109 -7 -111 Q20 -123 52 -112 Q47 -105 41 -102Q78 -104 88 -87Q80 -77 68 -77 Q100 -49 84 -4L74 9L67 -16Q55 -31 57 -48Q43 -44 30 -60Q7 -34 -59 -40L-65 -12Z',
      ) +
      P(
        '#543248',
        'M-85 -19 Q-93 -58 -62 -71 Q-54 -102 -4 -103 Q18 -114 38 -109L26 -99Q49 -100 75 -89Q52 -72 31 -75 Q15 -53 -36 -53 Q-74 -56 -85 -19Z',
      ) +
      L('#714055', 9, 'M-48 -73Q-24 -73 -4 -84')
  } else if (type === 'mom' || type === 'pony') {
    front =
      P(
        hair,
        'M-78 21 C-88 6 -105 -58 -61 -84 Q-26 -116 19 -100 Q81 -100 89 -42 Q97 -2 75 19 Q74 -20 44 -34 Q27 -42 17 -61 Q-5 -31 -45 -27 Q-77 -24 -78 21Z',
      ) +
      P(
        hairmid,
        'M-88 -19Q-92 -70 -47 -89Q-8 -110 20 -94Q-5 -46 -49 -43Q-76 -40 -88 -19Z M23 -92Q84 -91 82 -26Q69 -52 48 -57Q31 -66 23 -92Z',
      ) +
      L(highlight, 9, 'M-58 -63 Q-28 -66 -15 -81')
  } else {
    front =
      P(
        hair,
        'M-78 17 Q-99 -20 -84 -56 Q-67 -102 -8 -102 Q74 -106 86 -49 Q96 -8 76 18Q73 -8 62 -29Q36 -25 12 -46L15 -28 Q-24 -22 -44 -33L-38 -26Q-56 -21 -66 -27Q-69 6 -78 17Z',
      ) +
      P(
        hairmid,
        'M-87 -30 Q-80 -101 -4 -96 Q64 -98 82 -46 Q49 -37 6 -64L8 -43Q-30 -39 -50 -56L-44 -43Q-70 -39 -87 -30Z',
      ) +
      L(highlight, 9, 'M-56 -62 Q-43 -76 -24 -77 M-10 -78L-5 -78')
  }
  return head + detail + front + (type === 'mom' ? mirror(C(-82, 29, 7, '#FFB318') + C(-84, 27, 3, ivory)) : '')
}
function hairBack(type) {
  if (type === 'mom')
    return (
      P(
        hair,
        'M-92 -22C-92 -121 67 -141 88 -47Q92 -30 96 27Q98 66 116 79Q118 128 46 138H-50Q-104 124 -110 85Q-92 57 -92 -22Z',
      ) + P(hairmid, 'M85 -23Q90 76 108 81Q96 99 80 97Q97 92 85 72Q72 49 85 -23Z')
    )
  if (type === 'girl')
    return mirror(
      P(hair, 'M-64 -32Q-117 -42 -111 12Q-109 39 -123 50Q-90 68 -70 36Q-54 20 -64 -32Z') +
        P(hairmid, 'M-75 -22 Q-114 -21 -104 19Q-82 2 -75 -22Z') +
        C(-83, -20, 16, '#F04C70') +
        C(-82, -24, 10, '#FFB523'),
    )
  if (type === 'buns')
    return mirror(
      C(-71, -64, 36, hair) +
        C(-78, -70, 26, hairmid) +
        L(highlight, 7, 'M-93 -74Q-88 -89 -74 -88') +
        C(-66, -48, 22, '#FFB718'),
    )
  if (type === 'pony')
    return (
      P(hair, 'M-73 -56 C-139 -82 -148 6 -110 28Q-89 42 -121 53 Q-93 80 -70 42Q-55 11 -75 -10L-55 -38Z') +
      C(-81, -48, 19, '#FF4B79')
    )
  return ''
}
function portrait(type, x, y, k, a, smile, gaze, accessory = '') {
  return at(x, y, k, a, hairBack(type) + face(type, smile, gaze) + accessory)
}
function neck() {
  return R(-23, 42, 46, 47, 18, skin2) + E(0, 77, 21, 13, skin)
}
function tee(c, shade, detail = '') {
  return (
    P(shade, 'M-94 145Q-91 86 -37 72L-20 66H20L40 72Q91 86 94 145Q4 175 -94 145Z') +
    P(c, 'M-91 137Q-83 82 -28 70L-18 68H21Q77 85 80 141 Q-12 162 -91 137Z') +
    P(cream, 'M-35 71 Q0 64 35 71 C30 114 -30 114 -35 71Z') +
    neck() +
    detail
  )
}
function hat(x, y, k, a, kind) {
  const [c, d, h] = kind === 0 ? ['#0ACCB4', '#009990', '#FFF7C7'] : ['#FF5476', '#E02662', '#FFEA6C']
  return at(
    x,
    y,
    k,
    a,
    P(d, 'M-61 3Q-67 0 -63 -10L-8 -126Q0 -141 8 -126L62 -10Q68 1 56 5Q-4 16 -61 3Z') +
      P(c, 'M-62 -9L-6 -129Q0 -136 4 -124L43 -9Q2 1 -62 -9Z') +
      P(h, 'M-45 -49L-34 -72L31 -77L40 -58Z M-62 -11L-53 -32L47 -40L55 -22Z') +
      R(-68, -11, 136, 21, 11, '#FFA811') +
      R(-65, -12, 128, 14, 7, '#FFDC43') +
      C(0, -123, 20, '#F59D0D') +
      C(-3, -127, 17, '#FFD126') +
      C(-9, -132, 6, '#FFF59A'),
  )
}
function balloon(x, y, k, a, base, light, shade) {
  return at(
    x,
    y,
    k,
    a,
    P(shade, 'M-3 76L-14 93Q-19 103 0 100L10 100Q18 100 12 90L5 76Z') +
      P(shade, 'M0 -87C89 -87 92 47 9 81Q0 85 -10 81C-92 46 -88 -87 0 -87Z') +
      E(-6, -12, 59, 73, base) +
      P(light, 'M-54 -25Q-43 -88 10 -80Q38 -74 41 -52Q-22 -68 -54 -25Z') +
      L('#FFFBE7', 10, 'M-45 -25Q-42 -42 -29 -51') +
      C(-46, -9, 5, '#FFFBE7'),
  )
}
function motif(x, y, k, c) {
  return at(
    x,
    y,
    k,
    0,
    P(
      c,
      'M-4 -31Q0 -38 5 -30L13 -13L32 -10Q40 -9 34 -2L20 12L23 30Q24 38 16 34L0 25L-17 34Q-25 38 -23 30L-20 12L-34 -2Q-40 -10 -32 -11L-13 -13Z',
    ),
  )
}
function party() {
  const strings = L('#85648F', 5, 'M59 231 Q26 299 51 372 M454 211Q484 282 474 368 M259 162Q232 220 258 311')
  const balloons =
    balloon(62, 156, 0.93, -17, '#FF4980', '#FF83AA', '#D72667') +
    balloon(449, 145, 0.92, 16, '#0CBED9', '#6CE3F5', '#0F8FD2') +
    balloon(256, 97, 0.86, 0, '#FFBA13', '#FFE55A', '#FB8219')
  const front =
    at(
      150,
      302,
      1.04,
      -4,
      tee(
        '#FFB719',
        '#ED770E',
        P('#F78A10', 'M-49 77L-33 71Q-17 108 -19 151L-42 151Z M49 77L33 71Q17 108 19 151L42 151Z') +
          P('#1893DF', 'M-51 76L-33 70L-28 109H28L33 70L51 76L48 153Q-1 168 -48 153Z') +
          mirror(C(-39, 119, 6, '#FFDE45')) +
          R(-17, 123, 34, 25, 9, '#0871C5'),
      ),
    ) + at(356, 305, 1.04, 4, tee('#9763E9', '#6942CB', motif(0, 125, 0.68, '#FFE466')))
  const boy = portrait('boy', 151, 304, 1.055, -5, 'open', 'happy', hat(-1, -72, 1, -6, 0))
  const girl = portrait('girl', 356, 306, 1.04, 5, 'open', 'bright', hat(1, -72, 1, 4, 1))
  const confetti =
    star(94, 48, 0.72, '#F95178') +
    star(406, 52, 0.87, '#F7A10F') +
    G('rotate(23 169 58)', R(161, 42, 14, 32, 5, '#12B094')) +
    G('rotate(-27 334 39)', R(327, 34, 14, 28, 4, '#9956DD')) +
    star(254, 215, 0.64, '#FF942F') +
    C(33, 48, 7, '#FFB914') +
    C(473, 39, 7, '#F85369')
  const grip =
    E(46, 393, 21, 31, skin2) +
    R(27, 368, 37, 48, 16, skin) +
    L(skin2, 3.8, 'M29 384H45M29 397H42') +
    L(skin, 14, 'M56 378L61 399') +
    L('#997399', 4, 'M45 417Q54 438 39 459')
  return (
    strings +
    balloons +
    confetti +
    both(L(skin2, 31, 'M91 420Q59 437 47 392')) +
    front +
    grip +
    flip(grip) +
    boy +
    girl
  )
}
function family() {
  const parent = (x, y, a, c, b, gender) =>
    at(
      x,
      y,
      1.16,
      a,
      P(b, 'M-98 187 Q-113 99 -63 81L-24 61H26L72 82 Q110 93 98 187 Q0 286 -98 187Z') +
        P(c, 'M-94 183 Q-100 94 -53 78L-28 63H30L70 82Q103 100 92 178Z') +
        (gender === 'dad'
          ? P('#ACF1F4', 'M-31 60L-59 79L-34 117L0 90L33 117L56 77L29 60Z') +
            L('#14A4AC', 5, 'M0 90V176') +
            C(8, 129, 4, ivory)
          : P('#FEF4DD', 'M-45 74C-49 101 -13 119 0 97C16 120 51 98 45 74L22 65H-22Z')) +
        neck() +
        face(gender, 'smile', 'bright'),
    )
  const adults =
    at(367, 162, 1.14, 7, hairBack('mom')) +
    parent(145, 148, -6, '#14BFB4', '#009A9E', 'dad') +
    parent(368, 160, 7, '#F8557F', '#E73869', 'mom')
  const arms =
    both(P(skin2, 'M13 338Q8 412 102 451L126 413L67 331Z') + P(skin, 'M18 340Q17 405 107 444L129 410L67 331Z')) +
    P('#0AA2A4', 'M107 239Q13 243 9 354Q26 370 69 369L108 307Z') +
    flip(P('#E23468', 'M107 239Q13 243 9 354Q26 370 69 369L108 307Z'))
  const boy = at(
    161,
    336,
    0.998,
    -4,
    tee(
      '#238CEA',
      '#1362BD',
      L('#A7E8FF', 12, 'M-68 118Q-3 134 65 117') + L('#A7E8FF', 10, 'M-57 141Q-3 152 57 142'),
    ),
  )
  const girl = at(354, 342, 0.957, 5, tee('#FFBC1D', '#EB840F', sprig(0, 125, 0.4, 0, 3)))
  const hands = both(
    at(
      99,
      430,
      1.02,
      23,
      R(-23, -17, 52, 39, 18, skin2) +
        R(-23, -19, 53, 35, 18, skin) +
        L(skin2, 3, 'M11 16V5 M-2 16V7') +
        L(skin, 15, 'M1 -18L21 -24'),
    ),
  )
  return (
    adults +
    E(256, 380, 105, 48, '#D83B67') +
    arms +
    boy +
    girl +
    hands +
    portrait('tuft', 161, 336, 0.998, -4, 'open', 'bright') +
    portrait('buns', 354, 342, 0.957, 5, 'open', 'happy', sprig(69, -59, 0.36, 12, 1))
  )
}
function wave() {
  return (
    P(
      skin2,
      'M-19 33Q-30 26 -34 2 L-43 -23Q-46 -33 -37 -34Q-30 -35 -21 -14L-28 -46Q-30 -55 -22 -57Q-14 -59 -11 -45L-6 -25L-6 -57Q-6 -66 3 -64Q10 -63 10 -54L10 -25L18 -46Q21 -54 29 -50Q36 -47 30 -34L25 -11Q35 -28 44 -20Q50 -14 39 -2L23 27Q15 42 14 48L-16 45Z',
    ) +
    P(
      skin,
      'M-19 27Q-30 19 -30 0L-42 -25Q-44 -33 -37 -34Q-30 -35 -21 -14L-28 -46Q-30 -55 -22 -57Q-14 -59 -11 -45L-6 -25L-6 -57Q-6 -66 3 -64Q10 -63 10 -54L10 -25L18 -46Q21 -54 29 -50Q36 -47 30 -34L23 -6Q35 -27 43 -19Q48 -15 36 -2L20 21Q9 36 -15 33Z',
    ) +
    L('#EB8B61', 4, 'M24 -7Q9 -4 7 12')
  )
}
function greeting() {
  const sky =
    burst(254, 103, 0.78, 3, sunset, 13) +
    burst(67, 147, 0.52, 14, ocean, 10) +
    burst(445, 149, 0.52, 4, sakura, 10) +
    star(147, 52, 0.85, '#FFB61B') +
    star(367, 61, 0.75, '#02AEAD') +
    star(27, 54, 0.45, '#FF4762') +
    C(431, 42, 7, '#FFB320')
  const aoDai = (x, y, a, c, b, trim) =>
    at(
      x,
      y,
      1.01,
      a,
      P(b, 'M-95 158Q-91 88 -38 72L-25 61H23L43 76Q86 90 94 158Q-3 183 -95 158Z') +
        P(c, 'M-83 157Q-82 93 -35 72L-25 61H23L41 76Q79 97 76 164Q-14 181 -83 157Z') +
        R(-30, 57, 60, 29, 8, b) +
        L(trim, 5, 'M-24 76Q3 88 31 79M-20 80Q-7 106 38 111L43 166') +
        C(16, 105, 5, trim) +
        C(39, 130, 5, trim) +
        sprig(-23, 133, 0.43, -9, 1),
    )
  const arm = (c, b) =>
    P(b, 'M124 397Q78 392 59 332L5 346Q13 443 78 466L123 458Z') +
    P(c, 'M116 406Q68 391 58 342L12 354Q22 435 88 452Z') +
    G('rotate(-13 34 342)', R(3, 333, 62, 18, 6, '#FFBB14') + R(6, 333, 53, 6, 3, '#FFE588'))
  const motion = both(L('#F79C1C', 6, 'M-6 244Q-3 226 10 215 M10 245Q12 235 21 231'))
  return (
    sky +
    motion +
    arm(ruby, '#C61F3D') +
    flip(arm('#0CBBAA', '#038D99')) +
    both(at(20, 304, 0.9, -16, wave())) +
    aoDai(157, 317, -5, ruby, '#C61F3D', '#FFDC65') +
    aoDai(355, 316, 4, '#0CBBAA', '#038D99', '#FFE36C') +
    portrait(
      'buns',
      154,
      316,
      0.975,
      -5,
      'open',
      'happy',
      sprig(-70, -55, 0.46, 5, 0) + sprig(-47, -76, 0.25, 0, 1),
    ) +
    portrait('boy', 356, 315, 1.006, 4, 'open', 'bright')
  )
}

// Đầu lân nhấc cao, để lộ mặt, tay cầm và thế chân của em bé.
function lion() {
  const red = '#F13134',
    red2 = '#C51939',
    orange = '#FF761A',
    yellow = '#FFC323',
    fur = '#FFF6CC',
    fur2 = '#FFD164',
    teal = '#02B9AA',
    ink = '#263046'
  const cloth =
    P(red2, 'M170 174Q117 180 86 239Q65 304 12 292Q-12 381 89 376Q134 415 216 361L232 211Z') +
    P(red, 'M171 188Q127 173 92 251Q67 310 7 296Q0 348 56 364Q118 386 172 323Z') +
    P(orange, 'M150 219Q86 320 39 320Q69 346 117 314L92 345Q146 340 173 277L155 288Z') +
    L(yellow, 14, 'M131 217Q85 330 15 314') +
    L(yellow, 10, 'M150 264Q96 379 21 332') +
    [
      [16, 302],
      [19, 328],
      [31, 349],
      [56, 364],
      [84, 369],
      [111, 367],
      [136, 356],
      [155, 338],
      [166, 314],
    ]
      .map(([x, y]) => C(x, y + 6, 17, fur2) + C(x, y, 16, fur))
      .join('') +
    P('#A31E3B', 'M166 204Q215 269 369 180L371 320Q332 355 271 360Q197 345 120 361Q163 287 166 204Z')
  const foot = (x, y, k, a) =>
    at(
      x,
      y,
      k,
      a,
      P('#192B4D', 'M-31 -18Q-67 -16 -63 9C-61 24 29 20 34 13Q41 8 35 -19L1 -32Z') +
        L('#3E5F92', 7, 'M-43 -4Q-39 -9 -27 -9') +
        P(yellow, 'M-63 6Q-12 15 37 2Q42 15 30 18Q-19 27 -57 17Q-65 14 -63 6Z'),
    )
  const legs =
    foot(136, 481, 0.93, -8) +
    G('translate(517 0) scale(-1 1)', foot(121, 468, 1, -8)) +
    P(
      red2,
      'M190 380Q169 398 132 417Q110 432 119 471L178 470Q185 441 249 431L273 421Q322 424 351 467L418 450Q409 391 322 378L279 373Z',
    ) +
    P(
      red,
      'M190 379L282 375L298 398Q221 430 190 424Q180 443 161 452L121 448Q120 424 154 413Z M274 379Q367 362 412 436L351 454Q330 406 274 408Z',
    ) +
    P(orange, 'M139 421L195 401L174 420L205 415L141 446L159 426Z M322 391L365 402L350 403L397 428L367 431Z') +
    G('rotate(5 152 455)', R(111, 440, 78, 27, 10, yellow) + R(112, 452, 76, 9, 4, fur)) +
    G('rotate(-16 381 449)', R(341, 435, 81, 26, 10, yellow) + R(342, 446, 79, 9, 4, fur))

  const arm =
    P(red2, 'M222 348L193 389Q106 358 131 267L173 259Q170 308 222 348Z') +
    P(red, 'M212 339L183 375Q119 346 132 268L170 266Q157 302 212 339Z') +
    G('rotate(-11 152 283)', R(125, 268, 55, 30, 7, yellow) + R(125, 289, 55, 7, 3, '#FFF09C'))
  const body =
    arm +
    flip(arm) +
    P(red2, 'M199 332Q254 298 310 332L326 402Q245 427 183 398Z') +
    P(red, 'M209 323H293L313 390Q236 402 194 382Z') +
    L(yellow, 5, 'M256 340L256 386 M237 364H275 M237 379H275') +
    G(
      'rotate(-3 256 391)',
      R(187, 386, 136, 21, 9, yellow) + R(244, 382, 28, 28, 7, '#FF9026') + C(258, 396, 8, fur),
    ) +
    P(yellow, 'M212 395Q185 402 162 385Q157 400 173 408L163 416Q197 427 212 395Z')
  const kid = portrait('tuft', 254, 292, 0.756, 1, 'open', 'bright')
  const ear = at(
    -143,
    -54,
    1,
    -29,
    P(red2, 'M0 59 C-52 45 -65 -27 -34 -69Q-24 -86 -4 -77C43 -56 65 -16 37 36Z') +
      P(yellow, 'M-6 39Q-55 -1 -32 -65Q-27 -76 -13 -69Q40 -41 34 14Z') +
      P(red, 'M-6 31Q-43 -6 -26 -56Q19 -38 21 6Z') +
      P('#FF9877', 'M-15 19Q-29 -1 -21 -36Q3 -24 6 11Z'),
  )
  const forehead =
    P(
      red2,
      'M-164 83Q-201 53 -172 -14C-160 -87 -107 -121 -49 -118L0 -125L47 -118C122 -120 191 -51 175 23Q201 60 153 106L94 84Q1 48 -89 88L-137 122Z',
    ) +
    E(0, -6, 167, 109, red) +
    mirror(
      P(orange, 'M-164 31Q-170 -91 -47 -104L-27 -36L0 -24L-53 47Z') +
        P(yellow, 'M-119 -70Q-106 -107 -44 -108Q-31 -70 -7 -60L-8 -27Q-46 -45 -58 -80Q-91 -82 -119 -70Z'),
    ) +
    P('#F78B13', 'M-24 -105Q-44 -133 0 -160Q42 -139 24 -108L0 -87Z') +
    P(yellow, 'M-14 -114Q-27 -136 0 -153Q19 -132 9 -110Z') +
    mirror(E(-31, -113, 27, 14, red2) + E(-35, -121, 23, 14, red)) +
    C(0, -85, 46, red2) +
    C(0, -89, 42, yellow) +
    C(0, -89, 32, fur) +
    C(0, -89, 25, teal) +
    C(0, -89, 16, '#1182AB') +
    star(0, -89, 0.51, '#BFFFF0', 10)
  const eyePiece = at(
    -86,
    -5,
    1,
    -10,
    E(0, 5, 69, 66, red2) +
      E(0, 0, 68, 65, yellow) +
      E(0, 1, 59, 57, red) +
      E(2, 2, 53, 51, '#FFFFE8') +
      C(9, 5, 42, ink) +
      C(10, 8, 34, '#0AAEB7') +
      C(11, 5, 27, '#122442') +
      C(0, -8, 13, 'white') +
      C(23, 10, 6, '#ECFFFF') +
      P(
        fur2,
        'M-72 -14Q-80 -36 -65 -50Q-62 -74 -35 -74Q-10 -94 9 -79Q34 -82 43 -63Q59 -58 60 -30Q58 -14 45 -17Q12 -64 -43 -32L-60 -12Z',
      ) +
      P(
        fur,
        'M-73 -22Q-85 -46 -63 -58Q-58 -79 -35 -76Q-10 -96 8 -82Q26 -86 40 -70Q58 -66 56 -42Q56 -31 45 -28Q29 -50 8 -50Q-5 -58 -21 -48Q-47 -47 -54 -28Q-65 -12 -73 -22Z',
      ),
  )
  const beard = mirror(
    P(red2, 'M0 57Q-54 66 -99 74Q-131 76 -161 56L-174 107Q-161 142 -120 153Q-92 129 -50 115L-13 104L0 107Z') +
      P(red, 'M-166 98Q-156 132 -125 139Q-105 125 -76 112L-150 80Z') +
      P(yellow, 'M-158 109Q-147 129 -128 131L-116 117Q-137 123 -158 109Z') +
      P(
        fur2,
        'M0 48Q-34 73 -76 63L-128 55Q-154 38 -174 57Q-195 71 -181 89Q-192 111 -161 119Q-146 144 -121 122Q-94 127 -84 113Q-63 121 -49 109Q-23 113 0 96Z',
      ) +
      P(
        fur,
        'M0 42Q-34 62 -76 57L-128 48Q-158 32 -177 50Q-198 65 -181 80Q-190 105 -158 110Q-148 131 -122 111Q-99 117 -87 103Q-73 113 -56 101Q-28 107 0 87Z',
      ) +
      L('#FFBC40', 7, 'M-148 65Q-165 60 -166 76Q-165 94 -140 90') +
      P('#FFFBDE', 'M-76 90Q-67 134 -54 128Q-36 122 -35 89Z'),
  )
  const nosePart =
    mirror(
      P(yellow, 'M-2 23Q-42 16 -63 31Q-85 64 -121 66Q-136 66 -148 52C-140 91 -72 98 -22 75L0 68Z') +
        P(teal, 'M-4 46Q-16 26 -49 42Q-82 79 -125 73 Q-89 99 -22 71L0 63Z'),
    ) +
    P(red2, 'M-57 36C-49 7 -22 3 0 16C24 3 49 7 57 36C65 67 28 80 0 77C-29 80 -63 67 -57 36Z') +
    E(0, 40, 53, 31, red) +
    mirror(
      E(-25, 36, 27, 23, '#FF4C3B') +
        P('#971630', 'M-8 49Q-16 28 -31 37Q-44 47 -27 52Q-26 43 -17 48Z') +
        L('#FF9C68', 6, 'M-40 29Q-35 20 -24 22'),
    ) +
    P('#FFC427', 'M-19 -22L0 -42L19 -22L0 4Z') +
    C(0, -21, 8, red)
  const mask = at(266, 144, 1.04, 4, mirror(ear) + forehead + mirror(eyePiece) + beard + nosePart)
  const grip = at(
    151,
    266,
    1,
    -11,
    E(0, -4, 22, 20, skin2) +
      R(-19, -27, 38, 37, 14, skin) +
      L(skin2, 3, 'M-7 -26V-14M5 -26V-14') +
      L(skin, 14, 'M15 -10L25 -20'),
  )
  return cloth + legs + body + kid + mask + grip + flip(grip)
}

draw().catch((e) => {
  console.error(e)
  process.exitCode = 1
})
