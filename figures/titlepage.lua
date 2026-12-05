-- Title page artwork, computed in Lua and written to the page as raw PDF path operators (units: bp,
-- origin at the centre of the artwork; the TeX side positions it with a canvas transformation).
--   * background: the (2,8,8) triangle tiling of the Poincare disk (barycentric subdivision of the {8,8}
--     tiling by regular octagons, fundamental domains of genus-2 surfaces), two-tone, no edges drawn;
--   * foreground: fibres of the Hopf fibration S^3 -> S^2, stereographically projected to R^3 from
--     (0,0,0,1) and seen through a pinhole camera: those over a circle of latitude (a torus leaving the
--     page, carrying a flat tiling) and those over a wavy circle (a Hopf torus); each fibre is a filled
--     ribbon whose width varies continuously with depth, brightness varies with depth and with
--     distance from the view axis.
local pi, cos, sin, sqrt, exp, atan2 = math.pi, math.cos, math.sin, math.sqrt, math.exp, math.atan
local fmt = string.format
local BP = 72/2.54          -- bp per cm
local PT = 72/72.27         -- bp per pt
TP = {}

---------------------------------------------------------------- hyperbolic tiling
local function abs2(z) return z[1]^2 + z[2]^2 end
local function reflector(a, b)
  local det = a[1]*b[2] - a[2]*b[1]
  if math.abs(det) < 1e-12 then
    local ux, uy = b[1]-a[1], b[2]-a[2]; local n = sqrt(ux*ux+uy*uy); ux, uy = ux/n, uy/n
    return function(z) local d = z[1]*ux + z[2]*uy; return {2*d*ux - z[1], 2*d*uy - z[2]} end, nil
  end
  local ra, rb = (abs2(a)+1)/2, (abs2(b)+1)/2
  local cx, cy = (ra*b[2] - rb*a[2])/det, (a[1]*rb - b[1]*ra)/det
  local R2 = cx*cx + cy*cy - 1
  return function(z) local dx, dy = z[1]-cx, z[2]-cy; local d2 = dx*dx+dy*dy; return {cx + R2*dx/d2, cy + R2*dy/d2} end, {cx, cy, sqrt(R2)}
end
local function arcpoints(a, b, circ, n, pts)
  if not circ then for i = 1, n do local t = i/n; pts[#pts+1] = {a[1]+(b[1]-a[1])*t, a[2]+(b[2]-a[2])*t} end; return end
  local cx, cy, R = circ[1], circ[2], circ[3]
  local t1, t2 = atan2(a[2]-cy, a[1]-cx), atan2(b[2]-cy, b[1]-cx)
  local d = t2 - t1
  while d > pi do d = d - 2*pi end
  while d < -pi do d = d + 2*pi end
  for i = 1, n do local t = t1 + d*i/n; pts[#pts+1] = {cx + R*cos(t), cy + R*sin(t)} end
end

-- the lighting is a ring: dark in the middle (behind the busy core of the fibration), rising between
-- radii dark and bright (cm), and fading again at the boundary of the disk
function TP.tiling(R0cm, dark, bright)
  local R0 = R0cm*BP
  local P, Q = 8, 8
  local r = sqrt(cos(pi/P + pi/Q)/cos(pi/P - pi/Q))
  local v1, v0 = {r*cos(pi/P), r*sin(pi/P)}, {r*cos(-pi/P), r*sin(-pi/P)}
  local _, c0 = reflector(v0, v1)
  local tri0 = {pts = {{0,0}, {c0[1]-c0[3], 0}, v1}, par = 0}
  local function key(z) return fmt("%.5f,%.5f", z[1], z[2]) end
  local function cent(p) return {(p[1][1]+p[2][1]+p[3][1])/3, (p[1][2]+p[2][2]+p[3][2])/3} end
  local tris, seen = {tri0}, {[key(cent(tri0.pts))] = true}
  local i = 1
  while i <= #tris and #tris < 60000 do
    local t = tris[i]; i = i + 1
    for k = 1, 3 do
      local k2 = k % 3 + 1; local k3 = k2 % 3 + 1
      local a, b = t.pts[k], t.pts[k2]
      local refl = reflector(a, b)
      local c3 = refl(t.pts[k3])
      if abs2(c3) < 0.9994 then
        local np = {pts = {a, b, c3}, par = 1 - t.par}
        local ck = key(cent(np.pts))
        if not seen[ck] then seen[ck] = true; tris[#tris+1] = np end
      end
    end
  end
  local tones = {[0] = {26,34,62}, [1] = {12,16,30}}
  local out = {}
  for _, t in ipairs(tris) do
    local m = cent(t.pts)
    local d = R0cm*sqrt(abs2(m))
    local u = math.max(0, math.min(1, (d - dark)/(bright - dark)))
    local f = (1 - abs2(m))^0.55 * u*u*(3 - 2*u)
    local c = tones[t.par]
    local rr, gg, bb = c[1]*f/255, c[2]*f/255, c[3]*f/255
    local pts = {}
    local a, b, c3 = t.pts[1], t.pts[2], t.pts[3]
    pts[1] = a
    local _, ca = reflector(a, b); arcpoints(a, b, ca, 8, pts)
    local _, cb = reflector(b, c3); arcpoints(b, c3, cb, 8, pts)
    local _, cc = reflector(c3, a); arcpoints(c3, a, cc, 8, pts)
    local s = {fmt("%.4f %.4f %.4f rg %.4f %.4f %.4f RG 0.35 w", rr, gg, bb, rr, gg, bb)}
    s[#s+1] = fmt("%.2f %.2f m", R0*pts[1][1], R0*pts[1][2])
    for j = 2, #pts do s[#s+1] = fmt("%.2f %.2f l", R0*pts[j][1], R0*pts[j][2]) end
    s[#s+1] = "h B"
    out[#out+1] = table.concat(s, " ")
  end
  return out
end

---------------------------------------------------------------- Hopf fibration
local cam = {alpha = math.rad(38), beta = math.rad(40), D = 18.0, scale = 2.2}
local function view(p)
  local x, y, z = p[1], p[2], p[3]
  local x1 = cos(cam.beta)*x - sin(cam.beta)*y
  local y1 = sin(cam.beta)*x + cos(cam.beta)*y
  local depth = cos(cam.alpha)*y1 - sin(cam.alpha)*z
  local up    = sin(cam.alpha)*y1 + cos(cam.alpha)*z
  local s = cam.D/(cam.D + depth)
  return cam.scale*BP*s*x1, cam.scale*BP*s*up, depth, s
end
local function fiberpoint(eta, delta, psi)
  local x1, x2 = cos(eta)*cos(psi+delta), cos(eta)*sin(psi+delta)
  local x3, x4 = sin(eta)*cos(psi), sin(eta)*sin(psi)
  local d = 1 - x4
  return {x1/d, x2/d, x3/d}
end
local DMIN, DMAX = -5.1, 5.1
-- brightness falloff shared by the fibres and the flat tiling: haze along the line of sight (t, and
-- the perspective factor sc) times a fade across it (distance l from the view axis, radius fade)
local function falloff(X, Y, dp, sc, fade)
  local l = sqrt(X^2 + Y^2)/(cam.scale*BP*sc)
  local t = math.max(0, math.min(1, (DMAX - dp)/(DMAX - DMIN)))
  return math.min(1, (0.3 + 0.7*t^1.2)*sc*exp(-(l/fade)^2)), t
end
local LAYERS = {{k = 6.0, op = 0.05}, {k = 2.4, op = 0.16}, {k = 1.0, op = 1.0}}
-- The outer torus lies over the circle of latitude eta = ETA_OUT, fixed by the flat tiling,
-- tan(eta) = 8*sqrt3/5.  Inside it, the Hopf torus (Pinkall) over a wavy circle on the base S^2, going
-- once around the axis with its latitude oscillating three times between +-15 deg:
--   latitude = A sin(3 phi),  azimuth phi in [0, 2 pi),
-- embedded with 3-fold symmetry about the axis.  Base points: polar angle 2*eta = pi/2 - latitude,
-- azimuth delta = phi.  Its fibres go once through amber, ivory, pale blue around the axis.
local ETA_OUT = math.atan(sqrt(3)*8/5)
local WAVE_K, WAVE_A, WAVE_N = 3, math.rad(15), 96
local function wavebase(k)
  local phi = 2*pi*k/WAVE_N
  return (pi/2 - WAVE_A*sin(WAVE_K*phi))/2, phi
end
local function wavergb(k)
  local amber, ivory, blue = {245,172,72}, {238,228,205}, {120,185,245}
  local c = cos(2*pi*k/WAVE_N)
  local b, t = (c >= 0) and amber or blue, math.abs(c)
  return {ivory[1]+(b[1]-ivory[1])*t, ivory[2]+(b[2]-ivory[2])*t, ivory[3]+(b[3]-ivory[3])*t}
end
local FAMILIES = {
  {eta = ETA_OUT, n = 40, rgb = {195,150,235}, w = 0.30, fade = 3.2, samples = 1440, per = 8},  -- outer torus, leaves the page
  {n = WAVE_N, base = wavebase, rgbf = wavergb, w = 0.24, fade = 6.3, samples = 720, per = 8},  -- Hopf torus
}
-- A family is drawn as n fibres; fibre kf lies over the base point with Hopf coordinates
-- fam.base(kf) = eta, delta if given (any sequence of base points), else over the circle of latitude
-- eta at equally spaced delta.  fam.rgbf(kf), if given, colours fibre kf.  TP.FAMILIES may be replaced
-- before TP.hopf() is called (variants of the picture).
TP.FAMILIES, TP.fiberpoint, TP.cam = FAMILIES, fiberpoint, cam

function TP.hopf()
  -- layers[1..3]: glow layers of arcs on the far side (mean depth >= 0), layers[4..6]: near side
  local layers = {{}, {}, {}, {}, {}, {}}
  for _, fam in ipairs(TP.FAMILIES) do
    for kf = 0, fam.n-1 do
      local eta, delta = fam.eta, 2*pi*kf/fam.n + 0.11
      if fam.base then eta, delta = fam.base(kf) end
      local rgb = fam.rgbf and fam.rgbf(kf) or fam.rgb
      local S, K = fam.samples, fam.per
      local P = {}
      for s = 0, S do
        local p3 = fiberpoint(eta, delta, 2*pi*s/S)
        local X, Y, dp, sc = view(p3)
        local f, t = falloff(X, Y, dp, sc, fam.fade)
        P[s] = {X, Y, f, fam.w*sc^2*(0.55 + 0.75*t), dp}
      end
      local N = {}
      for s = 0, S do
        local a, b = P[(s-1) % S], P[(s+1) % S]
        local dx, dy = b[1]-a[1], b[2]-a[2]; local n = sqrt(dx*dx+dy*dy); if n < 1e-9 then n = 1 end
        N[s] = {-dy/n, dx/n}
      end
      -- split the fibre into arcs of at most K samples, ending an arc early once its brightness has
      -- drifted by more than 0.6 of an 8-bit level in the brightest channel, so that neighbouring arcs
      -- differ by less than one level and no steps are visible
      local cmax = math.max(rgb[1], rgb[2], rgb[3])
      local arcs, s0 = {}, 0
      while s0 < S do
        local s1 = s0 + 1
        while s1 < S and s1 - s0 < K and math.abs(P[s1+1][3] - P[s0][3])*cmax < 0.6 do s1 = s1 + 1 end
        arcs[#arcs+1] = {s0, s1}; s0 = s1
      end
      for _, arc in ipairs(arcs) do
        local s0, s1 = arc[1], arc[2]
        local f = 0
        for s = s0, s1 do f = f + P[s][3] end
        f = f/(s1 - s0 + 1)
        local dm = 0
        for s = s0, s1 do dm = dm + P[s][5] end
        local side = (dm < 0) and 3 or 0
        if f > 0.006 then
          local c = fmt("%.4f %.4f %.4f rg", rgb[1]*f/255, rgb[2]*f/255, rgb[3]*f/255)
          for li, L in ipairs(LAYERS) do
            local L1, R1 = {}, {}
            for s = s0, s1 do
              local h = 0.5*L.k*P[s][4]*PT
              L1[#L1+1] = {P[s][1] + h*N[s][1], P[s][2] + h*N[s][2]}
              R1[#R1+1] = {P[s][1] - h*N[s][1], P[s][2] - h*N[s][2]}
            end
            local s = {c, fmt("%.3f %.3f m", L1[1][1], L1[1][2])}
            for j = 2, #L1 do s[#s+1] = fmt("%.3f %.3f l", L1[j][1], L1[j][2]) end
            for j = #R1, 1, -1 do s[#s+1] = fmt("%.3f %.3f l", R1[j][1], R1[j][2]) end
            s[#s+1] = "h f"
            local lay = layers[li + side]; lay[#lay+1] = table.concat(s, " ")
          end
        end
      end
    end
  end
  return layers
end

-- write a list of PDF operator strings as literals, in chunks
function TP.emit(list)
  local chunk = {}
  for i, s in ipairs(list) do
    chunk[#chunk+1] = s
    if #chunk == 400 or i == #list then
      tex.sprint("\\pdfextension literal{" .. table.concat(chunk, "\n") .. "}")
      chunk = {}
    end
  end
end

---------------------------------------------------------------- veil: near side of the outer torus
-- fade by height on the page: 0 above Y0, 1 below Y1 (cm in artwork coordinates; the artwork origin is
-- 0.9cm below the page centre)
TP.Y0, TP.Y1 = 0.9, -2.6
local function yfade(Y)
  local u = math.max(0, math.min(1, (TP.Y0*BP - Y)/((TP.Y0 - TP.Y1)*BP))); return u*u*(3 - 2*u)
end
-- The outer torus |z1| = cos(eta) is cut into a fine quad mesh in its flat coordinates (delta, psi).
-- Opacity grows smoothly with closeness to the viewer; it is quantised into nested bins
-- {alpha >= a_k}, each filled once as a single path (all quads oriented counterclockwise, nonzero rule,
-- so overlaps and shared edges are filled once and show no seams), stacked with a constant opacity o.
function TP.veil(eta, d0, d1, amax, NB, N1, N2)
  local bins = {}
  for k = 1, NB do bins[k] = {} end
  local grid = {}
  for i = 0, N1 do
    grid[i] = {}
    for j = 0, N2 do
      local X, Y, dp = view(fiberpoint(eta, 2*pi*i/N1 + 0.11, 2*pi*j/N2))
      local u = math.max(0, math.min(1, (d0 - dp)/(d0 - d1)))
      grid[i][j] = {X, Y, amax*u*u*(3 - 2*u)*yfade(Y)}
    end
  end
  for i = 0, N1-1 do for j = 0, N2-1 do
    local q = {grid[i][j], grid[i+1][j], grid[i+1][j+1], grid[i][j+1]}
    local a = (q[1][3] + q[2][3] + q[3][3] + q[4][3])/4
    local kmax = math.floor(a/amax*NB + 0.5)
    if kmax > 0 then
      local area = 0
      for m = 1, 4 do local p, r = q[m], q[m % 4 + 1]; area = area + p[1]*r[2] - r[1]*p[2] end
      if area < 0 then q = {q[4], q[3], q[2], q[1]} end
      local s = fmt("%.2f %.2f m %.2f %.2f l %.2f %.2f l %.2f %.2f l h", q[1][1], q[1][2], q[2][1], q[2][2],
                    q[3][1], q[3][2], q[4][1], q[4][2])
      for k = 1, kmax do local b = bins[k]; b[#b+1] = s end
    end
  end end
  local o = 1 - (1 - amax)^(1/NB)
  return {bins = bins, o = o}
end

function TP.emitveil(V, rgb)
  for k = 1, #V.bins do
    local b = V.bins[k]
    if #b > 0 then
      tex.sprint(fmt("\\begin{scope}[fill opacity=%.4f]", V.o))
      tex.sprint("\\pdfextension literal{" .. fmt("%.4f %.4f %.4f rg\n", rgb[1], rgb[2], rgb[3])
                 .. table.concat(b, "\n") .. "\nf}\\end{scope}")
    end
  end
end

---------------------------------------------------------------- flat tiling on the outer torus
-- The torus |z1| = cos(eta) in S^3 is flat: in the coordinates u = cos(eta)*phi1, v = sin(eta)*phi2
-- (phi1, phi2 the arguments of z1, z2) it is R^2 modulo the rectangular lattice spanned by
-- (2 pi cos eta, 0) and (0, 2 pi sin eta).  With tan(eta) = sqrt3*m/n this lattice is a sublattice of
-- the hexagonal lattice of spacing a = 2 pi cos(eta)/n, so the (2,3,6) triangle tiling (the alcoves
-- of the affine Weyl group of G2: equilateral triangles cut into six by their medians) closes up on
-- the torus.  Stereographic projection is conformal, so the tiles keep their angles in R^3.
-- Only the light tiles of the two-tone (parity) colouring are drawn, in screen blend mode; light tiles
-- meet only at vertices, so no seams can appear.
TP.FLAT_N, TP.FLAT_M = 5, 8
TP.ETA_OUT = math.atan(sqrt(3)*TP.FLAT_M/TP.FLAT_N)
-- Tiles are shown on the whole lower half z < 0 of the torus, fading out over 0 > z > -zf, with the
-- brightness falloff of the fibres (radius fade) times gin, and fading out on the back side, where the
-- tiles grow large, between depths dfar[1] and dfar[2]; no back-face culling (the surface is
-- seen through itself, like the fibres).
function TP.flat(k, rgb, E, gin, zf, fade, dfar)
  local eta = TP.ETA_OUT
  local n, m = TP.FLAT_N*k, TP.FLAT_M*k
  local a = 2*pi*cos(eta)/n
  local function proj(u, v)
    local p2 = v/sin(eta); local p1 = u/cos(eta)
    return view(fiberpoint(eta, p1 - p2, p2))
  end
  local function camxyz(u, v)
    local X, Y, dp, sc = proj(u, v); local k = cam.scale*BP*sc
    return {X/k, Y/k, dp}
  end
  local L = {-0.45, 0.55, -0.70}; do local n = sqrt(L[1]^2+L[2]^2+L[3]^2); L = {L[1]/n, L[2]/n, L[3]/n} end
  local function shade(u, v)
    local h = 1e-3
    local p, pu, pv = camxyz(u, v), camxyz(u+h, v), camxyz(u, v+h)
    local a1 = {pu[1]-p[1], pu[2]-p[2], pu[3]-p[3]}; local a2 = {pv[1]-p[1], pv[2]-p[2], pv[3]-p[3]}
    local nx, ny, nz = a1[2]*a2[3]-a1[3]*a2[2], a1[3]*a2[1]-a1[1]*a2[3], a1[1]*a2[2]-a1[2]*a2[1]
    local nn = sqrt(nx*nx+ny*ny+nz*nz); nx, ny, nz = nx/nn, ny/nn, nz/nn
    if nz > 0 then nx, ny, nz = -nx, -ny, -nz end          -- face the camera (camera at negative depth)
    return math.max(0, nx*L[1] + ny*L[2] + nz*L[3])
  end
  local function lat(i, j) return {a*(i + j/2), a*j*sqrt(3)/2} end
  local tris = {}
  for j = 0, 2*m-1 do for i = 0, n-1 do
    tris[#tris+1] = {lat(i,j), lat(i+1,j), lat(i,j+1)}
    tris[#tris+1] = {lat(i+1,j), lat(i+1,j+1), lat(i,j+1)}
  end end
  local out = {}
  for _, T in ipairs(tris) do
    local C = {(T[1][1]+T[2][1]+T[3][1])/3, (T[1][2]+T[2][2]+T[3][2])/3}
    for e = 1, 3 do
      local V, W = T[e], T[e % 3 + 1]
      local M = {(V[1]+W[1])/2, (V[2]+W[2])/2}
      for _, small in ipairs({{V, M, C}, {M, W, C}}) do
        local A, B, Cc = small[1], small[2], small[3]
        -- parity: (vertex of T, midpoint, centroid) positively oriented in the (u,v) plane
        local vtx = (small[1] == V) and A or B
        local o = (B[1]-A[1])*(Cc[2]-A[2]) - (Cc[1]-A[1])*(B[2]-A[2])
        local light = (vtx == A) == (o > 0)
        if light then
          local pts = {}
          for _, seg in ipairs({{A, B}, {B, Cc}, {Cc, A}}) do
            for q = 0, E-1 do
              local s = q/E
              local X, Y = proj(seg[1][1] + s*(seg[2][1]-seg[1][1]), seg[1][2] + s*(seg[2][2]-seg[1][2]))
              pts[#pts+1] = {X, Y}
            end
          end
          local function sstep(x0, x1, x) local t = math.max(0, math.min(1, (x - x0)/(x1 - x0))); return t*t*(3 - 2*t) end
          local uc, vc = (A[1]+B[1]+Cc[1])/3, (A[2]+B[2]+Cc[2])/3
          local p2 = vc/sin(eta); local q = fiberpoint(eta, uc/cos(eta) - p2, p2)
          local X, Y, dp, sc = view(q)
          local w = gin*sstep(0, -zf, q[3])*sstep(dfar[2], dfar[1], dp)*falloff(X, Y, dp, sc, fade)
          local col = rgb
          if w > 0.01 then
            local s = {fmt("%.4f %.4f %.4f rg %.2f %.2f m", col[1]*w/255, col[2]*w/255, col[3]*w/255, pts[1][1], pts[1][2])}
            for q = 2, #pts do s[#s+1] = fmt("%.2f %.2f l", pts[q][1], pts[q][2]) end
            s[#s+1] = "h f"
            out[#out+1] = table.concat(s, " ")
          end
        end
      end
    end
  end
  return out
end
