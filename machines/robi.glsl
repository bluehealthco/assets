// ROBI smart body tape measure.
// Units: plan half-width 1, base at y = 0. +z = front (tape-slot face), -x = USB-C face.
const float N = 3.0;          // squircle exponent of the plan
const float HT = 0.52;        // housing top
const float CA = 0.90;        // cap plan half-width (housing ledge shows around it)
const float CEDGE = 0.70;     // cap top at its edge
const float CDOME = 0.07;     // extra dome height at the centre
const float CRT = 0.11;       // cap top fillet radius
const vec2 BTN1 = vec2(-0.42, 0.06);
const vec2 BTN2 = vec2(0.42, 0.06);
const float BR = 0.15;        // button radius
const float BUP = 0.024;      // button rise above the cap

float squircleNorm(vec2 q){ q = abs(q); return pow(pow(q.x, N) + pow(q.y, N), 1.0 / N); }
float aH(float y){ float u = (y - 0.26) / 0.30; return 1.0 - 0.035 * u * u; }   // side bulge
float capTop(vec2 xz){ float s = clamp(squircleNorm(xz) / CA, 0.0, 1.0); return CEDGE + CDOME * (1.0 - s * s); }

float housingRaw(vec3 p){ return sdProfile(squircleNorm(p.xz) - aH(p.y), p.y, 0.0, HT, 0.24, 0.05); }
float winFoot(vec3 p){ return sdRoundRect(vec2(p.x + 0.50, p.y - 0.27), vec2(0.15, 0.165), 0.03); }
float usbFoot(vec3 p){ return length(vec2(max(abs(p.z) - 0.05, 0.0), p.y - 0.17)) - 0.027; }

float housing(vec3 p){
  float h = housingRaw(p);
  float win = max(max(winFoot(p), -h - 0.028), -p.z);   // tape window: shallow pocket on the front
  float usb = max(max(usbFoot(p), -h - 0.05), p.x);     // USB-C port on the left face
  return max(h, -min(win, usb));
}
float cap(vec3 p){ return sdProfile(squircleNorm(p.xz) - CA, p.y, HT - 0.06, capTop(p.xz), 0.0, CRT); }
float button(vec3 p, vec2 c){
  float d2 = length(p.xz - c) - BR;
  float dy = p.y - (capTop(c) + BUP);
  const float r = 0.012;
  vec2 q = vec2(d2, dy) + r;
  return max(length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r, CEDGE - 0.05 - p.y);
}
float tab(vec3 p){
  // tape-end tab standing proud of the surface at the front-left corner
  vec2 n = vec2(-0.578, 0.817), t = vec2(0.817, 0.578);
  vec2 q = p.xz - vec2(-0.740, 0.885);
  return sdBox(vec3(dot(q, t), p.y - 0.27, dot(q, n)), vec3(0.042, 0.20, 0.055), 0.03);
}

float map(vec3 p){
  float d = min(housing(p), cap(p));
  d = min(d, min(button(p, BTN1), button(p, BTN2)));
  return min(d, tab(p));
}
float partId(vec3 p){
  float h = housing(p), c = cap(p), b = min(button(p, BTN1), button(p, BTN2)), t = tab(p);
  float m = min(min(h, c), min(b, t));
  return m == h ? 1.0 : (m == c ? 2.0 : (m == b ? 3.0 : 4.0));
}

float featureInk(vec3 p, float id, float w){
  bool onHousing = id == 1.0, onCap = id == 2.0, onBtn = id == 3.0;
  float ink = 0.0;
  // cap: tangent line where the top fillet meets the dome
  float l1 = lineAA(squircleNorm(p.xz) - CA + CRT, w);
  ink = max(ink, (onCap && p.y > capTop(p.xz) - 0.5 * CRT) ? l1 : 0.0);
  // housing: parting line just below the ledge
  float l2 = lineAA(p.y - 0.465, w);
  ink = max(ink, (onHousing && winFoot(p) > 0.004) ? l2 : 0.0);
  // buttons: top-face edge and power icon
  vec2 c = length(p.xz - BTN1) < length(p.xz - BTN2) ? BTN1 : BTN2;
  vec2 q = p.xz - c;
  float l3 = lineAA(length(q) - (BR - 0.014), w);
  float l4 = lineAA(length(q) - 0.056, w);
  float l5 = lineAA(sdSegment(q, vec2(0.0, -0.012), vec2(0.0, -0.085)), w);
  float ang = dot(normalize(q + 1e-6), vec2(0.0, -1.0));
  bool onBtnTop = onBtn && p.y > capTop(c) + BUP - 0.006;
  ink = max(ink, onBtnTop ? max(l3, max(ang < 0.72 ? l4 : 0.0, l5)) : 0.0);
  // USB-C: tongue outline on the pocket floor
  float l6 = lineAA(usbFoot(p) + 0.012, w);
  ink = max(ink, (onHousing && p.x < -0.8 && usbFoot(p) < 0.0) ? l6 : 0.0);
  return ink;
}
