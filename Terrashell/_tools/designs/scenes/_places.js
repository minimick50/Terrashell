// Shared helpers for the "places" group (sections I and J).
import * as L from '../lib.js';
import { mergeVertices } from 'three/addons/utils/BufferGeometryUtils.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;
export { L, THREE, M, box, cyl, rr, rand, pick };

// ---------- scene ----------
export function start({ seed = 1, exposure = 0.8, bloom = [0.45, 0.45, 0.9], key = 1.9, fillI = 0.45, amb = 0.14, size = 40, warm = 0xffd9a8, fill = 0x6688cc, fov = 30, bg = 0x06070b } = {}) {
  L.seed(seed);
  const p = new URLSearchParams(location.search);
  const W = +(p.get('w') || 1600), H = +(p.get('h') || 1300);
  const S = L.setup({ width: W, height: H, fov, exposure, bloom, bg });
  const sun = L.lights(S.scene, { key, size, amb, fillI, warm, fill });
  stars(S.scene);
  return { ...S, sun, W, H };
}
export function stars(scene, n = 500) {
  const pos = [];
  for (let i = 0; i < n; i++) { const v = new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize().multiplyScalar(rr(500, 900)); pos.push(v.x, v.y, v.z); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: 0x8890a0, size: 1.2, sizeAttenuation: false })));
}
export function finish(S) { S.render(); L.done(); }

// ---------- 3D value noise ----------
function h3(x, y, z) {
  let h = (x * 374761393 + y * 668265263 + z * 1440662683) | 0;
  h = Math.imul(h ^ (h >>> 13), 1274126177); h ^= h >>> 16;
  return (h >>> 0) / 4294967296;
}
export function vn3(x, y, z) {
  const xi = Math.floor(x), yi = Math.floor(y), zi = Math.floor(z);
  const xf = x - xi, yf = y - yi, zf = z - zi;
  const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf), w = zf * zf * (3 - 2 * zf);
  const l = (a, b, t) => a + (b - a) * t;
  const c = (dx, dy, dz) => h3(xi + dx, yi + dy, zi + dz);
  return l(l(l(c(0, 0, 0), c(1, 0, 0), u), l(c(0, 1, 0), c(1, 1, 0), u), v), l(l(c(0, 0, 1), c(1, 0, 1), u), l(c(0, 1, 1), c(1, 1, 1), u), v), w);
}
export function fbm3(x, y, z, oct = 5) {
  let s = 0, a = 0.5, f = 1;
  for (let i = 0; i < oct; i++) { s += a * vn3(x * f + i * 17.3, y * f, z * f); f *= 2.03; a *= 0.5; }
  return s;
}
export function ridged3(x, y, z, oct = 4) {
  let s = 0, a = 0.5, f = 1;
  for (let i = 0; i < oct; i++) { s += a * (1 - Math.abs(vn3(x * f + 5.1 * i, y * f, z * f) * 2 - 1)); f *= 2.1; a *= 0.5; }
  return s;
}

// ---------- canvas helpers ----------
export function ctex(w, h, draw, { rep = [1, 1], srgb = true } = {}) {
  const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; return t;
}
export function noisePx(g, w, h, base, amt, sc, oct = 5, tint = [1, 1, 1]) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    // tileable-ish: blend 4 offsets
    const n = L.fbm(x * sc, y * sc, oct) - 0.5, i = (y * w + x) * 4;
    img.data[i] = base[0] + n * amt * tint[0]; img.data[i + 1] = base[1] + n * amt * tint[1]; img.data[i + 2] = base[2] + n * amt * tint[2]; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
function crackLines(g, w, h, n, col, lw = [0.6, 1.8], steps = 7, len = 18) {
  for (let i = 0; i < n; i++) {
    g.strokeStyle = col; g.lineWidth = rr(...lw); let x = rand() * w, y = rand() * h; let a = rand() * 6.28;
    g.beginPath(); g.moveTo(x, y);
    for (let j = 0; j < steps; j++) { a += rr(-0.9, 0.9); x += Math.cos(a) * rr(len * 0.4, len); y += Math.sin(a) * rr(len * 0.4, len); g.lineTo(x, y); }
    g.stroke();
  }
}
// grayscale detail maps (height) used by detailMat (triplanar)
const dCache = {};
export const detail = {
  rock: () => dCache.rock || (dCache.rock = ctex(512, 512, (g, w, h) => {
    noisePx(g, w, h, [128, 128, 128], 150, 0.025, 6);
    for (let i = 0; i < 260; i++) { const x = rand() * w, y = rand() * h, r = rr(2, 10); const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, 'rgba(0,0,0,0.55)'); gr.addColorStop(0.7, 'rgba(0,0,0,0.2)'); gr.addColorStop(0.85, 'rgba(255,255,255,0.25)'); gr.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = gr; g.fillRect(x - r, y - r, 2 * r, 2 * r); }
    crackLines(g, w, h, 60, 'rgba(0,0,0,0.6)', [0.8, 2.2], 8, 22);
    for (let i = 0; i < 1500; i++) { g.fillStyle = `rgba(${rand() < 0.5 ? '0,0,0' : '255,255,255'},${rr(0.1, 0.35)})`; g.fillRect(rand() * w, rand() * h, rr(1, 3), rr(1, 3)); }
  }, { srgb: false })),
  ice: () => dCache.ice || (dCache.ice = ctex(512, 512, (g, w, h) => {
    noisePx(g, w, h, [150, 150, 150], 70, 0.012, 4);
    crackLines(g, w, h, 70, 'rgba(255,255,255,0.7)', [0.5, 1.5], 6, 30);
    crackLines(g, w, h, 30, 'rgba(0,0,0,0.5)', [0.8, 2], 5, 40);
    for (let i = 0; i < 900; i++) { g.fillStyle = `rgba(255,255,255,${rr(0.2, 0.6)})`; g.fillRect(rand() * w, rand() * h, rr(1, 2), rr(1, 2)); }
  }, { srgb: false })),
  masonry: () => dCache.mas || (dCache.mas = ctex(512, 512, (g, w, h) => {
    noisePx(g, w, h, [150, 150, 150], 80, 0.05, 4);
    const rowH = 32;
    for (let y = 0; y < h; y += rowH) {
      g.fillStyle = 'rgba(0,0,0,0.75)'; g.fillRect(0, y, w, 3);
      for (let x = ((y / rowH) % 2) * 32 + rr(-6, 6); x < w; x += rr(48, 80)) g.fillRect(x, y, 3, rowH);
      g.fillStyle = 'rgba(255,255,255,0.18)'; g.fillRect(0, y + 3, w, 2);
    }
    crackLines(g, w, h, 30, 'rgba(0,0,0,0.5)', [0.6, 1.4], 5, 14);
    for (let i = 0; i < 80; i++) { const x = rand() * w, y = rand() * h, r = rr(3, 12); g.fillStyle = 'rgba(0,0,0,0.25)'; g.beginPath(); g.arc(x, y, r, 0, 7); g.fill(); }
  }, { srgb: false })),
  bark: () => dCache.bark || (dCache.bark = ctex(256, 512, (g, w, h) => {
    noisePx(g, w, h, [130, 130, 130], 90, 0.04, 4);
    for (let i = 0; i < 90; i++) { g.strokeStyle = `rgba(0,0,0,${rr(0.4, 0.8)})`; g.lineWidth = rr(1.5, 4); let x = rand() * w, y = 0; g.beginPath(); g.moveTo(x, y); while (y < h) { y += rr(10, 30); x += rr(-5, 5); g.lineTo(x, y); } g.stroke(); }
    for (let i = 0; i < 60; i++) { g.strokeStyle = 'rgba(255,255,255,0.2)'; g.lineWidth = 1; const x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); g.lineTo(x + rr(-2, 2), y + rr(10, 40)); g.stroke(); }
  }, { srgb: false })),
  panels: () => dCache.pan || (dCache.pan = ctex(512, 512, (g, w, h) => {
    noisePx(g, w, h, [150, 150, 150], 40, 0.03, 4);
    for (let i = 0; i < 40; i++) { const x = Math.floor(rand() * 8) * 64, y = Math.floor(rand() * 8) * 64; g.fillStyle = `rgba(${rand() < 0.5 ? '0,0,0' : '255,255,255'},0.12)`; g.fillRect(x, y, 64 * (1 + Math.floor(rand() * 2)), 64); }
    g.fillStyle = 'rgba(0,0,0,0.8)';
    for (let x = 0; x < w; x += 64) g.fillRect(x, 0, 2, h);
    for (let y = 0; y < h; y += 64) g.fillRect(0, y, w, 2);
    g.fillStyle = 'rgba(255,255,255,0.6)';
    for (let x = 0; x < w; x += 64) for (let y = 0; y < h; y += 64) for (const [dx, dy] of [[6, 6], [58, 6], [6, 58], [58, 58], [32, 6], [32, 58]]) { g.beginPath(); g.arc(x + dx, y + dy, 1.6, 0, 7); g.fill(); }
  }, { srgb: false })),
};

// MeshStandardMaterial + triplanar detail (colour modulation + bump), object-space
export function detailMat(opts, { tex = detail.rock(), scale = 0.5, bump = 1.0, mixAmt = 0.55 } = {}) {
  const m = new THREE.MeshStandardMaterial(opts);
  m.onBeforeCompile = (sh) => {
    sh.uniforms.dTex = { value: tex }; sh.uniforms.dScale = { value: scale }; sh.uniforms.dBump = { value: bump }; sh.uniforms.dMix = { value: mixAmt };
    sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 vOP; varying vec3 vON;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvOP = position; vON = normal;');
    sh.fragmentShader = sh.fragmentShader.replace('#include <common>', `#include <common>
varying vec3 vOP; varying vec3 vON; uniform sampler2D dTex; uniform float dScale; uniform float dBump; uniform float dMix;
float triH(vec3 p, vec3 n){ vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x+w.y+w.z+1e-5);
  return texture2D(dTex, p.zy*dScale).r*w.x + texture2D(dTex, p.xz*dScale).r*w.y + texture2D(dTex, p.xy*dScale).r*w.z; }
vec3 perturbN2(vec3 surf_pos, vec3 surf_norm, vec2 dHdxy, float faceDir) {
  vec3 vSigmaX = normalize(dFdx(surf_pos)); vec3 vSigmaY = normalize(dFdy(surf_pos)); vec3 vN = surf_norm;
  vec3 R1 = cross(vSigmaY, vN); vec3 R2 = cross(vN, vSigmaX); float fDet = dot(vSigmaX, R1) * faceDir;
  vec3 vGrad = sign(fDet) * (dHdxy.x * R1 + dHdxy.y * R2); return normalize(abs(fDet) * surf_norm - vGrad); }`)
      .replace('#include <color_fragment>', `#include <color_fragment>
float dH = triH(vOP, normalize(vON));
diffuseColor.rgb *= mix(1.0, 0.4 + dH*1.2, dMix);`)
      .replace('#include <normal_fragment_maps>', `#include <normal_fragment_maps>
{ vec2 dHdxy = vec2(dFdx(dH), dFdy(dH)) * dBump; normal = perturbN2(-vViewPosition, normal, dHdxy, faceDirection); }`);
  };
  m.customProgramCacheKey = () => 'detailMat';
  return m;
}

// ---------- rock / asteroid geometry ----------
// returns indexed, smooth geometry with vertex colours. colorFn(p(unit dir), h(displacement), out[3])
export function rockGeo(r, { detail: det = 5, seed = 1, rough = 0.28, freq = 1.4, ridge = 0.0, craters = 0, craterSize = [0.15, 0.4], stretch = [1, 1, 1], flatTop = null, bottomDepth = null, colorFn = null, dispFn = null, taper = 0, fine = 0, terrace = 0 } = {}) {
  let g = new THREE.IcosahedronGeometry(1, det > 0 ? Math.round(Math.pow(2, det)) : 0);
  g.deleteAttribute('uv'); g.deleteAttribute('normal');
  g = mergeVertices(g);
  const pos = g.attributes.position;
  const o = seed * 13.7;
  const cr = [];
  for (let i = 0; i < craters; i++) cr.push({ d: new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize(), s: rr(...craterSize), k: rr(0.5, 1) });
  const col = new Float32Array(pos.count * 3), hs = new Float32Array(pos.count);
  const v = new THREE.Vector3(), out = [0, 0, 0];
  for (let i = 0; i < pos.count; i++) {
    v.fromBufferAttribute(pos, i).normalize();
    let h = (fbm3(v.x * freq + o, v.y * freq, v.z * freq, 6) - 0.5) * 2 * rough;
    if (fine) h += (fbm3(v.x * freq * 6 + o, v.y * freq * 6, v.z * freq * 6, 3) - 0.5) * 2 * fine + (ridged3(v.x * freq * 3 - o, v.y * freq * 3, v.z * freq * 3, 2) - 0.5) * fine;
    if (ridge) h += (ridged3(v.x * freq * 1.7 + o, v.y * freq * 1.7, v.z * freq * 1.7) - 0.5) * ridge;
    for (const c of cr) {
      const d = Math.acos(Math.min(1, v.dot(c.d))) / c.s;
      if (d < 1) h += c.k * c.s * 0.8 * (Math.pow(d, 4) - 1);
      h += c.k * c.s * 0.25 * Math.exp(-Math.pow((d - 1) / 0.18, 2));
    }
    if (terrace) { const k = 14; h = h * (1 - terrace) + (Math.floor(h * k) + Math.pow((h * k) % 1, 4)) / k * terrace; }
    if (dispFn) h = dispFn(v, h);
    hs[i] = h;
    let x = v.x * (1 + h) * stretch[0], y = v.y * (1 + h) * stretch[1], z = v.z * (1 + h) * stretch[2];
    if (flatTop !== null && y > flatTop) y = flatTop + (y - flatTop) * 0.05;
    if (bottomDepth !== null && y < 0) y *= bottomDepth;
    pos.setXYZ(i, x * r, y * r, z * r);
    if (taper && y < 0) { const k = 1 + Math.max(-1, y / (bottomDepth || 1)) * taper; x *= k; z *= k; }
    if (colorFn) { colorFn(v, h, out, x, y, z); col[i * 3] = Math.pow(Math.max(0, out[0]), 2.2); col[i * 3 + 1] = Math.pow(Math.max(0, out[1]), 2.2); col[i * 3 + 2] = Math.pow(Math.max(0, out[2]), 2.2); }
    else { const n = fbm3(v.x * 4 + o, v.y * 4, v.z * 4, 4); col[i * 3] = 0.12 + n * 0.12; col[i * 3 + 1] = 0.11 + n * 0.11; col[i * 3 + 2] = 0.1 + n * 0.1; }
  }
  g.setAttribute('color', new THREE.BufferAttribute(col, 3));
  g.computeVertexNormals();
  g.userData.h = hs;
  return g;
}
// subset of faces where all 3 vertices pass mask(i), pushed along normal by off
export function faceSubset(geo, mask, off = 0, scaleAbout = null) {
  const g = geo.clone();
  const idx = geo.index.array, out = [];
  for (let f = 0; f < idx.length; f += 3) {
    const a = idx[f], b = idx[f + 1], c = idx[f + 2];
    if (mask(a) && mask(b) && mask(c)) out.push(a, b, c);
  }
  g.setIndex(out);
  if (off) {
    const p = g.attributes.position, n = g.attributes.normal;
    for (let i = 0; i < p.count; i++) p.setXYZ(i, p.getX(i) + n.getX(i) * off, p.getY(i) + n.getY(i) * off, p.getZ(i) + n.getZ(i) * off);
  }
  return g;
}
export function rockMat(extra = {}, d = {}) {
  return detailMat({ vertexColors: true, roughness: 0.92, metalness: 0.02, ...extra }, { tex: detail.rock(), scale: 0.9, bump: 5.0, mixAmt: 0.6, ...d });
}
export function rockMesh(r, opts = {}, matExtra = {}, d = {}) {
  const me = new THREE.Mesh(rockGeo(r, opts), rockMat(matExtra, d));
  me.castShadow = me.receiveShadow = true; return me;
}
// layered strata palette (bands by height)
export function strataColors(pal = [[0.5, 0.4, 0.3], [0.36, 0.28, 0.22], [0.62, 0.52, 0.4], [0.3, 0.26, 0.24], [0.48, 0.34, 0.24]], o = 0, freq = 7) {
  return (v, h, out, x, y, z) => {
    const n = fbm3(v.x * 2.5 + o, v.y * 2.5, v.z * 2.5, 3);
    const b = (y * freq + n * 2.2 + 50) ; const i = Math.floor(b) % pal.length, f = b - Math.floor(b);
    const c0 = pal[i], c1 = pal[(i + 1) % pal.length]; const t = f > 0.85 ? (f - 0.85) / 0.15 : 0;
    const dk = Math.max(0, Math.min(1, -h * 4)) * 0.5, sp = 0.85 + fbm3(v.x * 12, v.y * 12, v.z * 12, 2) * 0.3;
    for (let k = 0; k < 3; k++) out[k] = (c0[k] * (1 - t) + c1[k] * t) * (1 - dk) * sp;
    if (f < 0.04) for (let k = 0; k < 3; k++) out[k] *= 0.55;
  };
}
// default rock palette
export function rockColors(base = [0.42, 0.37, 0.33], alt = [0.55, 0.47, 0.38], dark = [0.22, 0.19, 0.17], o = 0) {
  return (v, h, out) => {
    const n = fbm3(v.x * 3 + o, v.y * 3, v.z * 3, 4), s = Math.sin(v.y * 9 + n * 5) * 0.5 + 0.5;
    const t = Math.min(1, Math.max(0, n * 1.6 - 0.3));
    for (let k = 0; k < 3; k++) out[k] = (base[k] * (1 - t) + alt[k] * t) * (0.8 + s * 0.3);
    const dk = Math.max(0, Math.min(1, -h * 3));
    for (let k = 0; k < 3; k++) out[k] = out[k] * (1 - dk) + dark[k] * dk;
  };
}

// wavy great-circle veins: returns fn(v) -> 0..1 strength (1 on the vein)
export function veinField(n = 4, width = 0.05, seed = 1, warp = 0.25) {
  const planes = []; for (let i = 0; i < n; i++) planes.push(new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize());
  return (v) => {
    let m = 0;
    for (let i = 0; i < n; i++) {
      const w = (fbm3(v.x * 3 + i * 7 + seed, v.y * 3, v.z * 3, 3) - 0.5) * warp;
      const d = Math.abs(v.dot(planes[i]) + w) / (width * (0.7 + 0.6 * fbm3(v.x * 5 - i, v.y * 5 + seed, v.z * 5, 2)));
      m = Math.max(m, Math.exp(-d * d));
    }
    return m;
  };
}
// ---------- glass ----------
export function glassMat({ tint = 0x9cc8e8, rim = 0xe0f0ff, a0 = 0.035, ra = 0.5, spec = 1.0, k = 1, frost = 0, frostCol = 0xdde8f4, iridAmt = 0.25, lightDir = [-0.45, 0.7, 0.55], side = THREE.FrontSide } = {}) {
  return new THREE.ShaderMaterial({
    uniforms: {
      tint: { value: new THREE.Color(tint) }, rim: { value: new THREE.Color(rim) }, a0: { value: a0 * k }, ra: { value: ra * k }, spec: { value: spec * k },
      frost: { value: frost }, frostCol: { value: new THREE.Color(frostCol) }, irid: { value: iridAmt }, lDir: { value: new THREE.Vector3(...lightDir).normalize() },
    },
    vertexShader: `varying vec3 vN; varying vec3 vW; varying vec3 vP;
void main(){ vP = position; vec4 w = modelMatrix*vec4(position,1.0); vW = w.xyz; vN = normalize(mat3(modelMatrix)*normal); gl_Position = projectionMatrix*viewMatrix*w; }`,
    fragmentShader: `uniform vec3 tint; uniform vec3 rim; uniform float a0; uniform float ra; uniform float spec; uniform float frost; uniform vec3 frostCol; uniform float irid; uniform vec3 lDir;
varying vec3 vN; varying vec3 vW; varying vec3 vP;
float hsh(vec2 p){ return fract(sin(dot(p, vec2(12.9898,78.233)))*43758.5453); }
void main(){
  vec3 V = normalize(cameraPosition - vW); vec3 N = normalize(vN); if(!gl_FrontFacing) N = -N;
  float ndv = clamp(abs(dot(N,V)),0.0,1.0);
  float f = pow(1.0-ndv, 2.6);
  vec3 R = reflect(-V, N);
  float s1 = pow(max(dot(R, lDir),0.0), 700.0)*0.9;
  float s2 = pow(max(dot(R, normalize(vec3(0.75,0.35,0.6))),0.0), 22.0)*0.22;
  float s3 = smoothstep(0.92,0.97, dot(R, normalize(vec3(-0.2,0.9,0.4)))) * 0.18;
  vec3 ir = 0.5+0.5*cos(6.2831*(vec3(0.0,0.33,0.67) + f*1.6 + 0.15));
  vec3 col = mix(tint, rim, f) * (0.25 + 1.0*f) + ir*f*irid;
  float a = a0 + ra*f;
  float fr = 0.0;
  if (frost > 0.0) { vec3 p = normalize(vP); float n = hsh(floor(vW.xz*14.0)) * 0.35 + 0.65; fr = frost * smoothstep(0.55, 0.0, p.y + 0.15) * n; }
  col = mix(col, frostCol*0.8, fr); a = a + fr*0.6;
  col += vec3(1.0,0.97,0.9)*(s1 + s2 + s3)*spec; a += (s1 + s2 + s3)*spec;
  gl_FragColor = vec4(col, clamp(a,0.0,0.95));
}`,
    transparent: true, depthWrite: false, side,
  });
}
// glass shell from a geometry: back faces then front faces
export function glassShell(geo, opts = {}) {
  const g = new THREE.Group();
  const back = new THREE.Mesh(geo, glassMat({ ...opts, k: (opts.k || 1) * 0.55, side: THREE.BackSide })); back.renderOrder = 10;
  const front = new THREE.Mesh(geo, glassMat({ ...opts, side: THREE.FrontSide })); front.renderOrder = 11;
  g.add(back, front); return g;
}

// ---------- Terrashell ----------
// ground (city floor) is at y=0, of radius groundR. Glass dome = sphere of radius R centred at y=-c.
export function terrashell({ R = 12, cut = 0.32, ground = 'grass', base = 'metal', baseDepth = 0.9, lights = true, glass = {}, rimColor = 0x6a5038, portholes = true } = {}) {
  const g = new THREE.Group();
  const c = R * cut, gr = Math.sqrt(R * R - c * c);
  const th = Math.acos(c / R);
  const sg = new THREE.SphereGeometry(R, 96, 64, 0, Math.PI * 2, 0, th); sg.translate(0, -c, 0);
  const shell = glassShell(sg, glass); g.add(shell);
  // floor
  let floorM;
  if (ground === 'grass') floorM = grassMat();
  else if (ground === 'snow') floorM = snowMat();
  else if (ground === 'dirt') floorM = M.dirt();
  else if (ground === 'bone') floorM = new THREE.MeshStandardMaterial({ map: L.tex.paving([8, 8]), color: 0xb8b0a0, roughness: 0.9 });
  else floorM = M.paving();
  const fl = new THREE.Mesh(new THREE.CircleGeometry(gr, 96), floorM); fl.rotation.x = -Math.PI / 2; fl.position.y = 0.0; fl.receiveShadow = true; g.add(fl);
  // brass ring base: lip, riveted band, portholes
  const brass = M.brass(), dm = M.darkMetal();
  const lip = new THREE.Mesh(new THREE.TorusGeometry(gr + 0.05, Math.max(0.18, R * 0.022), 10, 128), brass); lip.rotation.x = Math.PI / 2; lip.position.y = 0.02; g.add(lip);
  const bandH = Math.max(0.8, R * 0.09);
  const bandMat = new THREE.MeshStandardMaterial({ map: L.tex.metal([Math.round(gr * 2), 1], [92, 70, 48]), roughness: 0.5, metalness: 0.65, color: 0xd0a070 });
  const band = new THREE.Mesh(new THREE.CylinderGeometry(gr + 0.12, gr + 0.02, bandH, 128, 1, true), bandMat); band.position.y = -bandH / 2; g.add(band);
  const lip2 = new THREE.Mesh(new THREE.TorusGeometry(gr + 0.1, Math.max(0.12, R * 0.014), 8, 128), dm); lip2.rotation.x = Math.PI / 2; lip2.position.y = -bandH; g.add(lip2);
  // rivets + portholes + lights
  const nR = Math.round(gr * 5);
  const rivG = new THREE.SphereGeometry(Math.max(0.05, R * 0.006), 6, 4);
  const rivI = new THREE.InstancedMesh(rivG, brass, nR * 2); const mtx = new THREE.Matrix4(); let ri = 0;
  for (let i = 0; i < nR; i++) for (const y of [-bandH * 0.15, -bandH * 0.85]) { const a = i / nR * Math.PI * 2; mtx.makeTranslation(Math.cos(a) * (gr + 0.12), y, Math.sin(a) * (gr + 0.12)); rivI.setMatrixAt(ri++, mtx); }
  g.add(rivI);
  if (portholes) {
    const nP = Math.round(gr * 1.4);
    const pm = M.lampGlow(0xffc070);
    for (let i = 0; i < nP; i++) {
      const a = (i + 0.5) / nP * Math.PI * 2;
      const ph = cyl(R * 0.018 + 0.06, R * 0.018 + 0.06, 0.06, rand() < 0.75 ? pm : M.black(), 10, Math.cos(a) * (gr + 0.14), -bandH * 0.5, Math.sin(a) * (gr + 0.14));
      ph.rotation.z = Math.PI / 2; ph.rotation.y = -a; g.add(ph);
      const fr = new THREE.Mesh(new THREE.TorusGeometry(R * 0.018 + 0.08, 0.03, 6, 14), brass); fr.position.copy(ph.position); fr.lookAt(fr.position.clone().multiplyScalar(2)); g.add(fr);
    }
  }
  // underside
  const under = new THREE.Group(); under.position.y = -bandH; g.add(under);
  if (base === 'metal') {
    const fm = L.facadeMaps(Math.round(gr * 5), 1, [60, 48, 40], 0.55, 'tsrim' + R);
    const rimMat = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.2, roughness: 0.8 });
    const d1 = R * 0.12 * baseDepth;
    under.add(new THREE.Mesh(new THREE.CylinderGeometry(gr + 0.02, gr * 0.86, d1, 96, 1, true), rimMat)); under.children.at(-1).position.y = -d1 / 2;
    const plate = detailMat({ color: 0x5a4a3e, roughness: 0.6, metalness: 0.55 }, { tex: detail.panels(), scale: 0.25, bump: 0.6, mixAmt: 0.45 });
    const lat = [];
    for (let i = 0; i <= 12; i++) { const t = i / 12; lat.push(new THREE.Vector2(gr * 0.86 * (1 - Math.pow(t, 1.6)) + 0.3, -d1 - t * R * 0.42 * baseDepth)); }
    under.add(new THREE.Mesh(new THREE.LatheGeometry(lat, 64), plate));
    // ribs + pipes
    for (let i = 0; i < 12; i++) {
      const a = i / 12 * Math.PI * 2;
      const p1 = new THREE.Vector3(Math.cos(a) * gr * 0.86, -d1, Math.sin(a) * gr * 0.86), p2 = new THREE.Vector3(Math.cos(a) * 0.8, -d1 - R * 0.42 * baseDepth, Math.sin(a) * 0.8);
      under.add(L.beamBetween(p1, p2, R * 0.025, i % 2 ? brass : dm));
    }
    under.add(cyl(R * 0.07, R * 0.02, R * 0.12, M.lampGlow(0x90b8ff), 16, 0, -d1 - R * 0.45 * baseDepth, 0));
  } else if (base === 'rock') {
    const rg = rockGeo(gr * 0.93, { detail: 5, seed: R, rough: 0.14, freq: 3.0, ridge: 0.3, flatTop: 0, bottomDepth: baseDepth * 0.8, taper: 0.8, colorFn: strataColors(undefined, R, 9) });
    const rk = new THREE.Mesh(rg, rockMat()); rk.position.y = 0; under.add(rk);
  }
  if (lights) for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2 + 0.2; under.add(cyl(0.08, 0.08, 0.12, M.lampGlow(i % 2 ? 0xff5030 : 0x8fc8e8), 6, Math.cos(a) * (gr + 0.2), -0.05, Math.sin(a) * (gr + 0.2))); }
  L.shadowAll(under); band.receiveShadow = true;
  shell.traverse(o => { o.castShadow = false; o.receiveShadow = false; });
  return { g, groundR: gr, R, c, bandH, shell, floor: fl, under };
}

// ---------- ground materials ----------
let _grass, _snow;
export function grassMat() {
  if (_grass) return _grass;
  const t = ctex(512, 512, (g, w, h) => {
    noisePx(g, w, h, [70, 92, 40], 70, 0.02, 5, [1, 1.1, 0.6]);
    for (let i = 0; i < 9000; i++) { const x = rand() * w, y = rand() * h; g.strokeStyle = `rgba(${pick(['110,140,60', '60,84,30', '140,150,70', '40,60,24'])},${rr(0.35, 0.8)})`; g.lineWidth = 1; g.beginPath(); g.moveTo(x, y); g.lineTo(x + rr(-2, 2), y - rr(3, 7)); g.stroke(); }
    for (let i = 0; i < 40; i++) { const x = rand() * w, y = rand() * h, r = rr(8, 30); const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, 'rgba(90,70,40,0.35)'); gr.addColorStop(1, 'rgba(0,0,0,0)'); g.fillStyle = gr; g.fillRect(x - r, y - r, 2 * r, 2 * r); }
  }, { rep: [6, 6] });
  _grass = new THREE.MeshStandardMaterial({ map: t, roughness: 0.95, color: 0xffffff });
  return _grass;
}
export function snowMat() {
  if (_snow) return _snow;
  const t = ctex(256, 256, (g, w, h) => {
    noisePx(g, w, h, [190, 200, 214], 40, 0.03, 5);
    for (let i = 0; i < 600; i++) { g.fillStyle = `rgba(${rand() < 0.5 ? '255,255,255' : '150,170,200'},${rr(0.2, 0.6)})`; g.fillRect(rand() * w, rand() * h, rr(1, 2), rr(1, 2)); }
  }, { rep: [8, 8] });
  _snow = new THREE.MeshStandardMaterial({ map: t, roughness: 0.9, color: 0xe4eaf2 });
  return _snow;
}
// grass tufts (instanced blades) scattered in a disc, avoiding fn(x,z)=false
export function grassTufts(R, n = 5000, ok = () => true, y = 0) {
  const geo = new THREE.ConeGeometry(0.035, 0.32, 3); geo.translate(0, 0.16, 0);
  const m = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.9 });
  const im = new THREE.InstancedMesh(geo, m, n); const mtx = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), s = new THREE.Vector3(), p = new THREE.Vector3();
  const col = new THREE.Color(); let k = 0;
  for (let i = 0; i < n * 3 && k < n; i++) {
    const a = rand() * Math.PI * 2, r = Math.sqrt(rand()) * R; const x = Math.cos(a) * r, z = Math.sin(a) * r;
    if (!ok(x, z)) continue;
    e.set(rr(-0.35, 0.35), rand() * 6, rr(-0.35, 0.35)); q.setFromEuler(e); const sc = rr(0.6, 1.4); s.set(sc, sc * rr(0.7, 1.4), sc); p.set(x, y, z);
    mtx.compose(p, q, s); im.setMatrixAt(k, mtx); col.setHSL(rr(0.2, 0.27), rr(0.45, 0.65), rr(0.1, 0.22)); im.setColorAt(k, col); k++;
  }
  im.count = k; im.receiveShadow = true; return im;
}

// ---------- trees ----------
let _leafTex;
function leafTex() {
  if (_leafTex) return _leafTex;
  _leafTex = ctex(64, 64, (g, w, h) => {
    g.clearRect(0, 0, w, h);
    g.fillStyle = '#fff'; g.beginPath(); g.moveTo(32, 2); g.bezierCurveTo(58, 18, 52, 48, 32, 62); g.bezierCurveTo(12, 48, 6, 18, 32, 2); g.fill();
    g.strokeStyle = 'rgba(120,120,120,0.9)'; g.lineWidth = 2; g.beginPath(); g.moveTo(32, 4); g.lineTo(32, 60); g.stroke();
    g.lineWidth = 1; for (let y = 14; y < 54; y += 8) { g.beginPath(); g.moveTo(32, y); g.lineTo(18, y - 6); g.moveTo(32, y); g.lineTo(46, y - 6); g.stroke(); }
  });
  return _leafTex;
}
// branchy tree. returns group. size ~ height
export function tree({ h = 4, trunkR = 0.25, levels = 3, spread = 0.9, leaves = 220, leafSize = 0.22, hue = [0.22, 0.3], sat = [0.35, 0.6], lum = [0.18, 0.34], clumpR = 0.75, twist = 0, barkCol = 0x6a5038, leafLimit = 20000, autumn = 0 } = {}) {
  const g = new THREE.Group();
  const bark = detailMat({ color: barkCol, roughness: 0.95 }, { tex: detail.bark(), scale: 1.6, bump: 1.6, mixAmt: 0.6 });
  const tips = [];
  function branch(p0, dir, len, r, lvl) {
    // segmented bendy limb
    const segs = 4; let p = p0.clone(); let d = dir.clone();
    for (let s = 0; s < segs; s++) {
      const r0 = r * (1 - s / segs * 0.45), r1 = r * (1 - (s + 1) / segs * 0.45);
      d.add(new THREE.Vector3(rr(-0.18, 0.18), rr(-0.05, 0.12), rr(-0.18, 0.18))).normalize();
      const p2 = p.clone().addScaledVector(d, len / segs);
      const c = new THREE.Mesh(new THREE.CylinderGeometry(r1, r0, len / segs * 1.04, 8), bark);
      c.position.copy(p).add(p2).multiplyScalar(0.5); c.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), d.clone().normalize()); g.add(c);
      const j = new THREE.Mesh(new THREE.SphereGeometry(r1 * 1.02, 8, 6), bark); j.position.copy(p2); g.add(j);
      if (lvl < levels && s >= 1 && rand() < (lvl === 0 ? 0.5 : 0.35)) {
        const nd = d.clone().add(new THREE.Vector3(rr(-1, 1), rr(0.1, 0.5), rr(-1, 1)).multiplyScalar(spread)).normalize();
        branch(p2, nd, len * rr(0.45, 0.6), r1 * 0.6, lvl + 1);
      }
      p = p2;
    }
    if (lvl < levels) {
      const n = lvl === 0 ? 4 : 3;
      for (let i = 0; i < n; i++) {
        const a = i / n * Math.PI * 2 + rand() + twist;
        const nd = d.clone().add(new THREE.Vector3(Math.cos(a), rr(0.2, 0.7), Math.sin(a)).multiplyScalar(spread)).normalize();
        branch(p, nd, len * rr(0.55, 0.75), r * 0.55, lvl + 1);
      }
    } else tips.push(p.clone());
  }
  // roots
  for (let i = 0; i < 6; i++) {
    const a = i / 6 * Math.PI * 2 + rr(-0.3, 0.3);
    const rt = new THREE.Mesh(new THREE.ConeGeometry(trunkR * 0.5, trunkR * 2.6, 7), bark);
    rt.position.set(Math.cos(a) * trunkR * 1.0, trunkR * 0.35, Math.sin(a) * trunkR * 1.0); rt.rotation.set(0, -a, 0); rt.rotateZ(-1.05); g.add(rt);
  }
  branch(new THREE.Vector3(0, 0, 0), new THREE.Vector3(0, 1, 0), h * 0.55, trunkR, 0);
  // leaves: instanced cards clustered around tips
  const total = Math.min(leafLimit, tips.length * leaves);
  const lg = new THREE.PlaneGeometry(leafSize, leafSize * 1.3);
  const lm = new THREE.MeshStandardMaterial({ map: leafTex(), alphaTest: 0.5, side: THREE.DoubleSide, roughness: 0.7, color: 0xffffff });
  const im = new THREE.InstancedMesh(lg, lm, total);
  const mtx = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), s = new THREE.Vector3(1, 1, 1), p = new THREE.Vector3(); const col = new THREE.Color();
  let k = 0;
  const per = Math.floor(total / Math.max(1, tips.length));
  for (const t of tips) {
    const cr = clumpR * rr(0.8, 1.25);
    for (let i = 0; i < per; i++) {
      const v = new THREE.Vector3(rr(-1, 1), rr(-0.6, 1), rr(-1, 1)); if (v.length() > 1) { i--; continue; }
      const outer = Math.pow(v.length(), 0.5);
      p.copy(t).addScaledVector(v, cr); p.y += cr * 0.3;
      e.set(rand() * 6, rand() * 6, rand() * 6); q.setFromEuler(e); const sc = rr(0.7, 1.2); s.set(sc, sc, sc);
      mtx.compose(p, q, s); im.setMatrixAt(k, mtx);
      const top = Math.max(0, Math.min(1, (v.y + 0.6) / 1.6));
      const au = rand() < autumn ? 1 : 0;
      col.setHSL(au ? rr(0.05, 0.11) : rr(...hue), rr(...sat), rr(...lum) * (0.6 + top * 0.6 + outer * 0.2)); im.setColorAt(k, col); k++;
    }
  }
  im.count = k; im.castShadow = true; im.receiveShadow = true; g.add(im);
  g.traverse(o => { if (o.isMesh && o !== im) { o.castShadow = true; o.receiveShadow = true; } });
  g.userData.tips = tips;
  return g;
}

// ---------- glows ----------
let _glowT;
export function glowSprite(color = 0xffc070, size = 1, opacity = 0.8) {
  _glowT = _glowT || ctex(128, 128, (g, w, h) => { const gr = g.createRadialGradient(64, 64, 0, 64, 64, 64); gr.addColorStop(0, 'rgba(255,255,255,1)'); gr.addColorStop(0.2, 'rgba(255,255,255,0.5)'); gr.addColorStop(0.5, 'rgba(255,255,255,0.12)'); gr.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = gr; g.fillRect(0, 0, w, h); });
  const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: _glowT, color, transparent: true, opacity, depthWrite: false, blending: THREE.AdditiveBlending }));
  s.scale.set(size, size, 1); return s;
}
export function lamp(color = 0xffc070, r = 0.08) { return new THREE.Mesh(new THREE.SphereGeometry(r, 10, 8), M.lampGlow(color)); }

// ---------- necromancer faction kit ("the Ossuary Choir") ----------
// pale carved stone + bone, verdigris bronze, sickly green soul-light
export const NECRO = { green: 0x7dffa0, greenDim: 0x3fae68 };
let _stone, _bone, _verd, _slate;
export function necroStone() { return _stone || (_stone = detailMat({ color: 0xb8ae98, roughness: 0.92 }, { tex: detail.masonry(), scale: 0.55, bump: 1.6, mixAmt: 0.5 })); }
export function necroStoneRaw() { return _bone || (_bone = detailMat({ color: 0xcfc4ac, roughness: 0.85 }, { tex: detail.rock(), scale: 0.9, bump: 0.9, mixAmt: 0.4 })); }
export function verdigris() { return _verd || (_verd = detailMat({ color: 0x4f8a76, roughness: 0.6, metalness: 0.55 }, { tex: detail.rock(), scale: 1.5, bump: 0.5, mixAmt: 0.5 })); }
export function slate() {
  if (_slate) return _slate;
  const t = ctex(128, 128, (g, w, h) => { noisePx(g, w, h, [52, 50, 58], 40, 0.08, 3); g.fillStyle = 'rgba(10,10,14,0.85)'; for (let y = 0; y < h; y += 10) { g.fillRect(0, y, w, 2); for (let x = (y / 10 % 2) * 6; x < w; x += 12) g.fillRect(x, y, 1.5, 10); } }, { rep: [2, 2] });
  return (_slate = new THREE.MeshStandardMaterial({ map: t, roughness: 0.7, metalness: 0.2 }));
}
export function gothicFacade(cols, rows, lit = 0.7, key = '', blue = false) {
  const w = cols * 32, h = rows * 48;
  const c1 = document.createElement('canvas'); c1.width = w; c1.height = h; const c2 = document.createElement('canvas'); c2.width = w; c2.height = h;
  const g = c1.getContext('2d'), e = c2.getContext('2d');
  noisePx(g, w, h, [176, 166, 146], 50, 0.06, 4);
  for (let y = 0; y < h; y += 12) { g.fillStyle = 'rgba(40,30,20,0.35)'; g.fillRect(0, y, w, 1.5); for (let x = (y / 12 % 2) * 10; x < w; x += 20) g.fillRect(x, y, 1.5, 12); }
  e.fillStyle = '#000'; e.fillRect(0, 0, w, h);
  for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
    const x = c * 32 + 9, y = r * 48 + 10, ww = 14, hh = 28;
    const arch = (ctx) => { ctx.beginPath(); ctx.moveTo(x, y + hh); ctx.lineTo(x, y + 7); ctx.quadraticCurveTo(x, y, x + ww / 2, y - 4); ctx.quadraticCurveTo(x + ww, y, x + ww, y + 7); ctx.lineTo(x + ww, y + hh); ctx.closePath(); };
    g.fillStyle = 'rgb(30,26,22)'; g.save(); g.translate(0, 0); arch(g); g.lineWidth = 5; g.strokeStyle = 'rgb(120,110,90)'; g.stroke(); g.restore();
    const isLit = rand() < lit; const colr = blue ? `rgb(${Math.floor(rr(120, 170))},${Math.floor(rr(200, 230))},255)` : `rgb(${Math.floor(rr(90, 150))},255,${Math.floor(rr(140, 180))})`;
    g.fillStyle = isLit ? colr : 'rgb(24,28,26)'; arch(g); g.fill();
    if (isLit) { e.fillStyle = colr; arch(e); e.fill(); }
    for (const ctx of [g, e]) { ctx.fillStyle = 'rgb(20,18,16)'; ctx.fillRect(x + ww / 2 - 1, y - 2, 2, hh + 2); ctx.fillRect(x, y + 12, ww, 2); }
    g.fillStyle = 'rgba(200,190,170,0.8)'; g.fillRect(x - 3, y + hh, ww + 6, 3);
  }
  const t1 = new THREE.CanvasTexture(c1), t2 = new THREE.CanvasTexture(c2); t1.colorSpace = t2.colorSpace = THREE.SRGBColorSpace; t1.anisotropy = 8;
  return new THREE.MeshStandardMaterial({ map: t1, emissiveMap: t2, emissive: 0xffffff, emissiveIntensity: 1.1, roughness: 0.9 });
}
// crypt-house: stone box, gothic windows, steep slate roof, bone finials
export function necroHouse({ w = 2, h = 2.4, d = 2, lit = 0.7, spire = false, blue = false } = {}) {
  const g = new THREE.Group();
  const cw = Math.max(1, Math.round(w / 0.8)), cd = Math.max(1, Math.round(d / 0.8)), rows = Math.max(1, Math.round(h / 1.2));
  const fw = gothicFacade(cw, rows, lit, '', blue), fd = gothicFacade(cd, rows, lit, '', blue);
  const plain = necroStone();
  const b = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), [fd, fd, plain, plain, fw, fw]); b.position.y = h / 2; g.add(b);
  g.add(box(w + 0.16, 0.35, d + 0.16, necroStoneRaw(), 0, 0.17, 0));
  g.add(box(w + 0.14, 0.14, d + 0.14, necroStoneRaw(), 0, h, 0));
  // buttresses
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) { const bt = box(0.22, h * 0.85, 0.22, necroStoneRaw(), sx * (w / 2 + 0.05), h * 0.42, sz * (d / 2 + 0.05)); g.add(bt); g.add(new THREE.Mesh(new THREE.ConeGeometry(0.14, 0.5, 4), necroStoneRaw())).children.at(-1).position.set(sx * (w / 2 + 0.05), h * 0.85 + 0.25, sz * (d / 2 + 0.05)); }
  // steep roof
  const rh = Math.min(Math.max(w, d) * 0.9, d * 0.8);
  const sh = new THREE.Shape(); sh.moveTo(-d / 2 - 0.12, 0); sh.lineTo(d / 2 + 0.12, 0); sh.lineTo(0, rh); sh.closePath();
  const rg = new THREE.ExtrudeGeometry(sh, { depth: w + 0.2, bevelEnabled: false }); rg.translate(0, 0, -(w + 0.2) / 2); rg.rotateY(Math.PI / 2);
  const roof = new THREE.Mesh(rg, slate()); roof.position.y = h + 0.07; g.add(roof);
  // gable end bone finials + green lantern over the door
  for (const sx of [-1, 1]) { const f = new THREE.Mesh(new THREE.ConeGeometry(0.06, 0.5, 6), necroStoneRaw()); f.position.set(sx * (w / 2 + 0.1), h + rh + 0.2, 0); g.add(f); }
  g.add(box(0.5, 0.9, 0.06, M.black(), 0, 0.45 + 0.17, d / 2 + 0.03));
  const ln = lamp(NECRO.green, 0.07); ln.position.set(0, 1.25, d / 2 + 0.15); g.add(ln);
  if (spire) {
    const t = box(w * 0.4, h * 0.9, w * 0.4, plain, 0, h + h * 0.45, 0); g.add(t);
    const sp = new THREE.Mesh(new THREE.ConeGeometry(w * 0.32, h * 1.4, 4), slate()); sp.position.y = h * 1.9 + h * 0.7; sp.rotation.y = Math.PI / 4; g.add(sp);
    const sl = lamp(NECRO.green, 0.1); sl.position.y = h * 1.65; sl.position.z = w * 0.21; g.add(sl);
  }
  return L.shadowAll(g);
}
// tall ossuary tower with skull-ring niches
export function ossuaryTower(h = 7, r = 1.0) {
  const g = new THREE.Group();
  const st = necroStone(), raw = necroStoneRaw();
  g.add(cyl(r * 1.25, r * 1.4, 0.5, raw, 12, 0, 0.25, 0));
  const t = cyl(r * 0.85, r, h, st, 12, 0, h / 2 + 0.5, 0); g.add(t);
  for (let y = 1.5; y < h; y += 1.6) {
    g.add(cyl(r * 1.02, r * 1.02, 0.14, raw, 12, 0, y + 0.5, 0));
    for (let i = 0; i < 6; i++) {
      const a = i / 6 * Math.PI * 2 + y; const rad = r * (1 - (y / h) * 0.15);
      const sk = new THREE.Mesh(new THREE.SphereGeometry(0.11, 8, 6), new THREE.MeshStandardMaterial({ color: 0xe8dcc0, roughness: 0.6 }));
      sk.position.set(Math.cos(a) * rad, y + 0.85, Math.sin(a) * rad); sk.scale.set(1, 1.1, 1); g.add(sk);
      const eye = lamp(NECRO.green, 0.025); eye.position.set(Math.cos(a) * (rad + 0.09), y + 0.87, Math.sin(a) * (rad + 0.09)); g.add(eye);
    }
  }
  const cap = cyl(r * 1.15, r * 0.9, 0.5, raw, 12, 0, h + 0.75, 0); g.add(cap);
  const sp = new THREE.Mesh(new THREE.ConeGeometry(r * 0.8, h * 0.55, 8), slate()); sp.position.y = h + 1 + h * 0.275; g.add(sp);
  const orb = lamp(NECRO.green, 0.22); orb.position.y = h + 1.15 + h * 0.55 + 0.25; g.add(orb);
  const gl = glowSprite(NECRO.green, 1.6, 0.6); gl.position.copy(orb.position); g.add(gl);
  return L.shadowAll(g);
}
// carved ribbed arch (bone-like stone)
export function boneArch(p1, p2, h, r = 0.18, segs = 10, m = null) {
  m = m || necroStoneRaw();
  const g = new THREE.Group(); const mid = p1.clone().add(p2).multiplyScalar(0.5);
  const pts = []; for (let i = 0; i <= segs; i++) { const t = i / segs; const p = p1.clone().lerp(p2, t); p.y += Math.sin(t * Math.PI) * h; pts.push(p); }
  for (let i = 0; i < segs; i++) {
    const rad = r * (1 - Math.sin(i / segs * Math.PI) * 0.35);
    g.add(L.beamBetween(pts[i], pts[i + 1], rad * 2, m));
    const k = new THREE.Mesh(new THREE.SphereGeometry(rad * 1.35, 8, 6), m); k.position.copy(pts[i + 1]); g.add(k);
  }
  return L.shadowAll(g);
}

// glyph band texture (emissive) for necro bronze rings
let _glyph;
export function glyphMat(color = NECRO.green) {
  if (!_glyph) _glyph = ctex(512, 32, (g, w, h) => {
    g.fillStyle = '#000'; g.fillRect(0, 0, w, h); g.strokeStyle = '#fff'; g.lineWidth = 2;
    for (let x = 6; x < w - 10; x += 16) {
      g.beginPath(); const k = Math.floor(rand() * 5);
      if (k === 0) { g.moveTo(x, 6); g.lineTo(x + 8, 26); g.lineTo(x + 8, 6); }
      else if (k === 1) { g.arc(x + 5, 16, 6, 0, 5); g.moveTo(x + 5, 4); g.lineTo(x + 5, 28); }
      else if (k === 2) { g.moveTo(x, 26); g.lineTo(x + 5, 6); g.lineTo(x + 10, 26); g.moveTo(x + 2, 18); g.lineTo(x + 8, 18); }
      else if (k === 3) { g.moveTo(x, 6); g.lineTo(x + 10, 6); g.moveTo(x + 5, 6); g.lineTo(x + 5, 26); g.moveTo(x, 26); g.lineTo(x + 10, 26); }
      else { g.moveTo(x, 16); g.lineTo(x + 10, 16); g.moveTo(x + 5, 6); g.lineTo(x + 2, 26); g.moveTo(x + 5, 6); g.lineTo(x + 8, 26); }
      g.stroke();
    }
  }, { rep: [3, 1] });
  return new THREE.MeshStandardMaterial({ color: 0x3f6e5e, metalness: 0.6, roughness: 0.5, emissive: color, emissiveMap: _glyph, emissiveIntensity: 1.6 });
}
export function robed(col = 0x2a2430) {
  const p = L.person({ hat: 'hair' });
  p.traverse(o => { if (o.isMesh && o.material && o.material.color && o.material !== undefined) { const c = o.material.color.getHex(); if (!SKIN.includes(c)) o.material = M.cloth(col); } });
  // hood
  const hood = new THREE.Mesh(new THREE.ConeGeometry(0.14, 0.3, 8), M.cloth(col)); hood.position.y = 1.12 / 1; p.add(hood);
  const robe = cyl(0.12, 0.24, 0.7, M.cloth(col), 8, 0, 0.35, 0); p.add(robe);
  return L.shadowAll(p);
}
const SKIN = [0xe0b090, 0xc08a60, 0x8a5a3a, 0x5a3a24, 0xf0c8a8];
// fill a ground disc with a necromancer town
export function necroTown(parent, gr, { houses = 9, tower = true, graves = 30, people = 10, seed = 5, R = null, c = 0 } = {}) {
  L.seed(seed);
  const domeH = (r) => R ? Math.sqrt(Math.max(0, R * R - r * r)) - c : 99;
  const occ = [];
  const free = (x, z, r) => occ.every(([a, b, c]) => Math.hypot(x - a, z - b) > r + c);
  if (tower) { const th = R ? Math.min(gr * 0.75, (domeH(gr * 0.15) - 1.6) / 1.56) : gr * 0.75; const t = ossuaryTower(th, gr * 0.1); parent.add(t); occ.push([0, 0, gr * 0.18]); }
  // paved cross paths
  const pm = new THREE.MeshStandardMaterial({ map: L.tex.paving([1, 6]), color: 0x8a8478, roughness: 0.9 });
  for (const a of [0, Math.PI / 2]) { const p = box(gr * 1.9, 0.03, 0.7, pm, 0, 0.015, 0); p.rotation.y = a; p.receiveShadow = true; parent.add(p); }
  for (let i = 0, tries = 0; i < houses && tries < 900; tries++) {
    const a = rand() * Math.PI * 2, r = rr(gr * 0.35, gr * 0.82);
    const x = Math.cos(a) * r, z = Math.sin(a) * r; const sc = Math.min(gr / 7, 1); const w = rr(1.1, 1.8) * sc, d = rr(1.1, 1.6) * sc;
    if (Math.abs(x) < 0.6 + w / 2 || Math.abs(z) < 0.6 + w / 2) continue;
    if (!free(x, z, Math.max(w, d) * 0.75) || Math.hypot(x, z) + Math.max(w, d) * 0.7 > gr - 0.3) continue;
    const hgt = rr(1.3, 2.2) * sc, spire = gr > 8 && rand() < 0.25;
    const topY = hgt + Math.max(w, d) * 0.9 + 0.3 + (spire ? hgt * 2.3 : 0);
    if (topY > domeH(Math.hypot(x, z) + Math.max(w, d) * 0.6) - 0.15) continue;
    const hh = necroHouse({ w, h: hgt, d, lit: 0.75, spire });
    hh.position.set(x, 0, z); hh.rotation.y = -a + Math.PI / 2; parent.add(hh); occ.push([x, z, Math.max(w, d) * 0.75]); i++;
  }
  // graveyard headstones
  const gs = necroStoneRaw();
  for (let i = 0, tries = 0; i < graves && tries < 400; tries++) {
    const a = rand() * Math.PI * 2, r = rr(gr * 0.25, gr * 0.85); const x = Math.cos(a) * r, z = Math.sin(a) * r;
    if (Math.abs(x) < 0.5 || Math.abs(z) < 0.5 || !free(x, z, 0.15) || r > gr - 0.4) continue;
    const s = box(0.18, rr(0.25, 0.4), 0.06, gs, x, 0.15, z); s.rotation.y = rr(-0.2, 0.2) + (x > 0 ? 0 : Math.PI); s.rotation.z = rr(-0.12, 0.12); s.castShadow = true; parent.add(s);
    if (rand() < 0.3) { const c = box(0.05, 0.3, 0.05, gs, x, 0.45, z); parent.add(c); parent.add(box(0.2, 0.05, 0.05, gs, x, 0.5, z)); }
    occ.push([x, z, 0.15]); i++;
  }
  // lantern posts
  for (let i = 0; i < 10; i++) {
    const a = i / 10 * Math.PI * 2 + 0.3, r = gr * 0.55; const x = Math.cos(a) * r, z = Math.sin(a) * r;
    parent.add(cyl(0.03, 0.05, 1.1, M.darkMetal(), 6, x, 0.55, z)); const l = lamp(NECRO.green, 0.07); l.position.set(x, 1.15, z); parent.add(l);
  }
  for (let i = 0; i < people; i++) {
    const a = rand() * 6.28, r = rr(0.8, gr * 0.8); const x = Math.cos(a) * r, z = Math.sin(a) * r; if (!free(x, z, 0.3)) continue;
    const p = robed(pick([0x2a2430, 0x3a2a2a, 0x1e2a26, 0x4a4038])); p.position.set(x, 0, z); p.rotation.y = rand() * 6; parent.add(p);
  }
}

// vein tubes that follow the rock surface along a wavy arc. returns array of TubeGeometry
export function surfaceVeins(geo, { n = 4, arc = [1.5, 3.2], radius = 0.05, sink = 0.35, warp = 0.18, seedOff = 0, branches = 0, smooth = 0 } = {}) {
  const pa = geo.attributes.position; const cnt = pa.count;
  const dirs = new Float32Array(cnt * 3), lens = new Float32Array(cnt); const t = new THREE.Vector3();
  for (let i = 0; i < cnt; i++) { t.fromBufferAttribute(pa, i); lens[i] = t.length(); t.normalize(); dirs[i * 3] = t.x; dirs[i * 3 + 1] = t.y; dirs[i * 3 + 2] = t.z; }
  const surf = (d) => { let best = -2, bi = 0; for (let i = 0; i < cnt; i += 2) { const dd = dirs[i * 3] * d.x + dirs[i * 3 + 1] * d.y + dirs[i * 3 + 2] * d.z; if (dd > best) { best = dd; bi = i; } } return new THREE.Vector3().fromBufferAttribute(pa, bi); };
  const out = [];
  const mk = (axis, a0, len, rad) => {
    const u = new THREE.Vector3(1, 0, 0); if (Math.abs(axis.x) > 0.9) u.set(0, 1, 0); u.cross(axis).normalize(); const w = new THREE.Vector3().crossVectors(axis, u);
    const pts = []; const steps = Math.max(8, Math.round(len * 22));
    for (let k = 0; k <= steps; k++) {
      const a = a0 + len * k / steps; const d = u.clone().multiplyScalar(Math.cos(a)).addScaledVector(w, Math.sin(a));
      d.addScaledVector(axis, (fbm3(d.x * 3 + seedOff, d.y * 3, d.z * 3, 3) - 0.5) * warp * 2).normalize();
      const p = surf(d); p.addScaledVector(p.clone().normalize(), -rad * sink); pts.push(p);
    }
    for (let it = 0; it < smooth; it++) for (let k = 1; k < pts.length - 1; k++) pts[k] = pts[k - 1].clone().add(pts[k]).add(pts[k]).add(pts[k + 1]).multiplyScalar(0.25);
    const curve = new THREE.CatmullRomCurve3(pts);
    const tg = new THREE.TubeGeometry(curve, steps * 2, rad, 6, false);
    // taper ends
    const tp = tg.attributes.position; const segs = steps * 2, rs = 7;
    for (let s = 0; s <= segs; s++) { const f = Math.min(1, Math.min(s, segs - s) / (segs * 0.2)); const c = curve.getPointAt(s / segs); for (let r = 0; r < rs; r++) { const i = s * rs + r; t.fromBufferAttribute(tp, i).sub(c).multiplyScalar(0.25 + 0.75 * f).add(c); tp.setXYZ(i, t.x, t.y, t.z); } }
    tg.computeVertexNormals(); out.push(tg);
    return pts;
  };
  for (let i = 0; i < n; i++) {
    const axis = new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize();
    const a0 = rand() * 6.28, len = rr(...arc);
    mk(axis, a0, len, radius * rr(0.7, 1.3));
    for (let b = 0; b < branches; b++) { const ax2 = axis.clone().add(new THREE.Vector3(rr(-0.6, 0.6), rr(-0.6, 0.6), rr(-0.6, 0.6))).normalize(); mk(ax2, a0 + len * rand(), rr(0.4, 1.0), radius * 0.6); }
  }
  return out;
}
