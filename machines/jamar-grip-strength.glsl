// JAMAR hydraulic hand dynamometer, upright as it is held: gauge on top, grips below it.
// Units: 1 = spacing between the two grip-post axes; base at y = 0.
// +z = front: the dial and the grip posts face +z. x runs across the handle (the label sides).
// Local z (q.z) starts at the back of the body; ZC puts the turntable axis mid-plan.
const float ZC = 0.48;
const float YL = 0.105, YU = 1.105;   // lower and upper post axes
const float RB = 0.100;               // boss radius
const float ZBU = 0.29, ZBL = 0.33;   // boss fronts (collars start), upper and lower
const float CL = 0.09;                // collar length
const float YG = YU + 0.40, RG = 0.265; // gauge centre height and radius
const float ZH0 = 0.015, ZH1 = 0.205, ZB1 = 0.250; // gauge housing back/front, bezel front
const float ZSU = 0.545, ZSL = 0.610; // end of the plain sleeve on each post
const float RP = 0.088;               // ring pitch on the posts
const float TT = 0.0175;              // movable-handle tab half-thickness

vec3 lp(vec3 p){ return vec3(p.x, p.y, p.z + ZC); }

float smin(float a, float b, float k){ float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
// sharp-edged solid of revolution about the z axis: a = (radius, z)
float cylZ(vec2 a, float r, float z0, float z1){
  vec2 d = vec2(a.x - r, abs(a.y - 0.5 * (z0 + z1)) - 0.5 * (z1 - z0));
  return min(max(d.x, d.y), 0.0) + length(max(d, 0.0));
}
float extrudeX(float d2, float x, float hw, float r){   // 2D profile in yz, width 2hw in x, edges rounded r
  vec2 w = vec2(d2, abs(x) - hw) + r;
  return length(max(w, 0.0)) + min(max(w.x, w.y), 0.0) - r;
}
float sdHexY(vec3 p, float apo, float hh){   // hexagonal prism along y
  const vec3 k = vec3(-0.8660254, 0.5, 0.57735);
  vec2 q = abs(p.xz);
  q -= 2.0 * min(dot(k.xy, q), 0.0) * k.xy;
  vec2 d = vec2(length(q - vec2(clamp(q.x, -k.z * apo, k.z * apo), apo)) * sign(q.y - apo), abs(p.y) - hh);
  return min(max(d.x, d.y), 0.0) + length(max(d, 0.0));
}

// ---- fixed handle: two bosses joined by an S-curved beam ----
// side profile of the beam, v = 0 at the lower post axis and 1 at the upper; kept inside the
// bosses' flat back and front so the blend never pokes through their fillets
float zBack(float v){ return 0.03 + 0.075 * sin(3.14159 * v); }
float zFront(float v){ return mix(ZBL, ZBU, v) - 0.02 - 0.065 * sin(3.14159 * v); }
float boss(vec3 q, float y, float z1){ return sdProfile(length(q.xy - vec2(0.0, y)) - RB, q.z, 0.0, z1, 0.03, 0.0); }
float beam(vec3 q){
  float v = clamp(q.y - YL, 0.0, 1.0);
  float d2 = 0.95 * max(zBack(v) - q.z, q.z - zFront(v));
  d2 = max(d2, max(YL - 0.05 - q.y, q.y - YU - 0.05));
  return extrudeX(d2, q.x, 0.08, 0.034);
}
float body(vec3 q){ return smin(min(boss(q, YU, ZBU), boss(q, YL, ZBL)), beam(q), 0.05); }

// ---- white collars and chrome posts ----
float collar(vec3 q, float y, float z0){   // short cone, narrowing towards the post
  vec2 a = vec2(length(q.xy - vec2(0.0, y)), q.z);
  float r = mix(0.096, 0.086, clamp((a.y - z0) / CL, 0.0, 1.0));
  return cylZ(a, r, z0, z0 + CL);
}
float post(vec3 q, float y, float z0, float zs){
  vec2 a = vec2(length(q.xy - vec2(0.0, y)), q.z);
  float d = cylZ(a, 0.058, z0 - 0.01, zs);                  // plain sleeve
  d = min(d, cylZ(a, 0.040, zs - 0.01, zs + 4.0 * RP + 0.03)); // core between the rings
  for (int k = 0; k < 4; k++){
    float c = zs + 0.03 + float(k) * RP;
    d = min(d, cylZ(a, 0.062, c - 0.021, c + 0.021));
  }
  float c = zs + 0.03 + 4.0 * RP;                           // end cap
  return min(d, cylZ(a, 0.060, c - 0.024, c + 0.026));
}
float collars(vec3 q){ return min(collar(q, YU, ZBU), collar(q, YL, ZBL)); }
float posts(vec3 q){ return min(post(q, YU, ZBU + CL, ZSU), post(q, YL, ZBL + CL, ZSL)); }

// ---- movable handle: a C-bar between two flat tabs that sit on the posts ----
const int CN = 37;
const vec3 CBAR[CN] = vec3[CN](
  vec3(0.625, 0.930, 0.028), vec3(0.615, 0.918, 0.028), vec3(0.599, 0.901, 0.029), vec3(0.580, 0.885, 0.030),
  vec3(0.556, 0.872, 0.031), vec3(0.527, 0.859, 0.032), vec3(0.500, 0.845, 0.034), vec3(0.475, 0.829, 0.036),
  vec3(0.451, 0.811, 0.038), vec3(0.430, 0.790, 0.040), vec3(0.412, 0.764, 0.042), vec3(0.397, 0.734, 0.044),
  vec3(0.385, 0.700, 0.046), vec3(0.375, 0.663, 0.048), vec3(0.367, 0.622, 0.049), vec3(0.362, 0.580, 0.050),
  vec3(0.359, 0.537, 0.050), vec3(0.359, 0.494, 0.050), vec3(0.360, 0.450, 0.050), vec3(0.362, 0.406, 0.049),
  vec3(0.365, 0.361, 0.048), vec3(0.370, 0.320, 0.047), vec3(0.377, 0.281, 0.045), vec3(0.387, 0.246, 0.044),
  vec3(0.400, 0.215, 0.042), vec3(0.417, 0.191, 0.041), vec3(0.437, 0.171, 0.040), vec3(0.460, 0.155, 0.040),
  vec3(0.488, 0.142, 0.040), vec3(0.519, 0.132, 0.040), vec3(0.550, 0.125, 0.040), vec3(0.581, 0.120, 0.040),
  vec3(0.613, 0.117, 0.039), vec3(0.640, 0.115, 0.039), vec3(0.661, 0.113, 0.039), vec3(0.679, 0.111, 0.038),
  vec3(0.690, 0.110, 0.038));
float cbar2(vec2 zy){   // 2D distance in (z, y) to the variable-radius centreline
  vec2 u = vec2(zy.x, zy.y - YL);
  float d = 1e9;
  for (int i = 0; i < CN - 1; i++){
    vec2 a = CBAR[i].xy, b = CBAR[i + 1].xy, pa = u - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    d = min(d, length(pa - ba * h) - mix(CBAR[i].z, CBAR[i + 1].z, h));
  }
  return d;
}
float tab(vec3 q, float y, float z, float lo, float hi){
  float d2 = sdRoundRect(vec2(q.x, q.y - y - 0.5 * (hi - lo)), vec2(0.10, 0.5 * (hi + lo)), 0.035);
  vec2 w = vec2(d2, abs(q.z - z) - TT);
  return min(max(w.x, w.y), 0.0) + length(max(w, 0.0));
}
float handle(vec3 q){
  float t = min(tab(q, YU, 0.625, 0.10, 0.085), tab(q, YL, 0.690, 0.10, 0.10));
  // bounding box around the C-bar before the segment loop
  vec3 c = vec3(0.0, YL + 0.50, 0.52), h = vec3(0.09, 0.50, 0.23);
  vec3 e = abs(q - c) - h;
  float bb = length(max(e, 0.0)) + min(max(e.x, max(e.y, e.z)), 0.0);
  float bar = bb > 0.05 ? bb : extrudeX(cbar2(q.zy), q.x, 0.07, 0.025);
  return smin(t, bar, 0.025);
}

// ---- gauge: black housing, chrome bezel, domed crystal, reset knob, hex fitting ----
float housing(vec3 q){ return sdProfile(length(q.xy - vec2(0.0, YG)) - RG, q.z, ZH0, ZH1, 0.03, 0.0); }
float bezel(vec3 q){ return cylZ(vec2(length(q.xy - vec2(0.0, YG)), q.z), RG + 0.004, ZH1, ZB1); }
float crystal(vec3 q){
  const float a = RG - 0.022, h = 0.022;
  const float R = (a * a + h * h) / (2.0 * h);
  float s = length(vec3(q.xy - vec2(0.0, YG), q.z - (ZB1 + h - R))) - R;
  return max(s, ZB1 - 0.005 - q.z);
}
float knob(vec3 q){ return cylZ(vec2(length(q.xy - vec2(0.0, YG)), q.z), 0.034, ZB1, ZB1 + 0.062); }
float fitting(vec3 q){ return sdHexY(q - vec3(0.0, 0.5 * (YU + RB + YG - RG), 0.11), 0.034, 0.5 * (YG - RG - YU - RB) + 0.012); }

float gaugeAll(vec3 q){ return min(min(housing(q), bezel(q)), min(crystal(q), knob(q))); }

float map(vec3 p){
  vec3 q = lp(p);
  float d = min(body(q), collars(q));
  d = min(d, posts(q));
  d = min(d, handle(q));
  d = min(d, gaugeAll(q));
  return min(d, fitting(q));
}
// 1 body, 2 collars, 3 posts, 4 movable handle, 5 gauge housing, 6 bezel, 7 crystal, 8 knob, 9 fitting
float partId(vec3 p){
  vec3 q = lp(p);
  float ds[9] = float[9](body(q), collars(q), posts(q), handle(q), housing(q), bezel(q), crystal(q), knob(q), fitting(q));
  float m = 1e9, id = 0.0;
  for (int i = 0; i < 9; i++) if (ds[i] < m){ m = ds[i]; id = float(i + 1); }
  return id;
}

float featureInk(vec3 p, float id, float w){
  vec3 q = lp(p);
  float ink = 0.0;
  // back faces of the bosses and the gauge: where the flat back meets its fillet
  float l1 = lineAA(length(q.xy - vec2(0.0, YU)) - (RB - 0.03), w);
  float l2 = lineAA(length(q.xy - vec2(0.0, YL)) - (RB - 0.03), w);
  float l3 = lineAA(length(q.xy - vec2(0.0, YG)) - (RG - 0.03), w);
  ink = max(ink, (id == 1.0 && q.z < 0.01) ? max(l1, l2) : 0.0);
  ink = max(ink, (id == 5.0 && q.z < ZH0 + 0.01) ? l3 : 0.0);
  // beam sides: parting seam just behind the front face, from collar to collar
  float v = clamp(q.y - YL, 0.0, 1.0);
  float l4 = lineAA(q.z - (zFront(v) - 0.035), w);
  ink = max(ink, (id == 1.0 && abs(q.x) > 0.05 && q.y > YL + 0.09 && q.y < YU - 0.09) ? l4 : 0.0);
  // dial under the crystal: two scale arcs with ticks, and the needle resting on zero
  vec2 g = q.xy - vec2(0.0, YG);
  float r = length(g);
  float th = atan(g.x, g.y);                       // clockwise from 12 o'clock
  const float A = 2.35619;                         // scale runs from -135° to +135°
  float inArc = abs(th) < A ? 1.0 : 0.0;
  float a1 = lineAA(r - 0.195, w) * inArc;
  float a2 = lineAA(r - 0.125, w) * inArc;
  float s1 = A / 4.5, k1 = clamp(floor((th + A) / s1 + 0.5), 0.0, 9.0);
  float t1 = -A + k1 * s1;
  vec2 d1 = vec2(sin(t1), cos(t1));
  float tk1 = lineAA(sdSegment(g, d1 * 0.195, d1 * 0.228), w);
  float s2 = A / 5.0, k2 = clamp(floor((th + A) / s2 + 0.5), 0.0, 10.0);
  float t2 = -A + k2 * s2;
  vec2 d2 = vec2(sin(t2), cos(t2));
  float tk2 = lineAA(sdSegment(g, d2 * 0.125, d2 * 0.100), w);
  vec2 nd = vec2(sin(-A), cos(-A));
  float nl = lineAA(sdSegment(g, -nd * 0.045, nd * 0.180), w);
  float dial = max(max(a1, a2), max(max(tk1, tk2), nl));
  ink = max(ink, id == 7.0 ? dial : 0.0);
  return ink;
}
