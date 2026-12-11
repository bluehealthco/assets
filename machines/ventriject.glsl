// VENTRIJECT: flat rounded-rectangle pebble with sculpted top.
// Units: half-length 1 (x), base at y = 0. +z = front long side, -x = end with the head icon.
const vec2 B = vec2(1.0, 0.58);
const float RC = 0.30;        // plan corner radius
const float H = 0.30;         // height at the edge
const float RT = 0.11;        // top fillet
const float RB = 0.07;        // bottom fillet

float topY(vec2 xz){ vec2 u = xz / B; return H + 0.035 * (1.0 - clamp(0.6 * u.x * u.x + u.y * u.y, 0.0, 1.0)); }
float rhoPlan(vec3 p){ return sdRoundRect(p.xz, B, RC); }
float shell(vec3 p){ return sdProfile(rhoPlan(p), p.y, 0.0, topY(p.xz), RB, RT); }
float scoop(vec3 p, float sx){          // shallow dish at each end, running out over the end
  vec3 c = vec3(sx * 0.80, topY(vec2(sx * 0.80, 0.0)) + 0.46, 0.0);
  return length((p - c) / vec3(1.0, 1.0, 1.2)) - 0.5;
}
float valley(vec3 p, float sz){         // long shallow sweep along each long side (bow-tie top)
  vec3 c = vec3(0.0, H + 0.86, sz * 0.66);
  return length((p - c) / vec3(2.1, 1.0, 1.0)) - 0.9;
}
float cuts(vec3 p){ return min(min(scoop(p, -1.0), scoop(p, 1.0)), min(valley(p, -1.0), valley(p, 1.0))); }

float smax(float a, float b, float k){ float h = max(k - abs(a - b), 0.0) / k; return max(a, b) + h * h * k * 0.25; }
float map(vec3 p){ return smax(shell(p), -cuts(p), 0.05); }
float partId(vec3 p){ return 1.0; }

// head-in-profile icon (faces +x), icon units; v points to the back (-z)
const int HN = 73;
const vec2 HEAD[HN] = vec2[HN](
  vec2(-0.300, -1.000), vec2(-0.307, -0.937), vec2(-0.316, -0.845), vec2(-0.332, -0.746), vec2(-0.360, -0.660), vec2(-0.405, -0.596),
  vec2(-0.463, -0.541), vec2(-0.524, -0.486), vec2(-0.580, -0.420), vec2(-0.633, -0.340), vec2(-0.687, -0.251), vec2(-0.733, -0.157),
  vec2(-0.760, -0.060), vec2(-0.766, 0.043), vec2(-0.756, 0.152), vec2(-0.733, 0.261), vec2(-0.700, 0.360), vec2(-0.655, 0.451),
  vec2(-0.599, 0.536), vec2(-0.533, 0.614), vec2(-0.460, 0.680), vec2(-0.378, 0.736), vec2(-0.286, 0.784), vec2(-0.191, 0.819),
  vec2(-0.100, 0.840), vec2(-0.011, 0.844), vec2(0.079, 0.834), vec2(0.164, 0.811), vec2(0.240, 0.780), vec2(0.307, 0.737),
  vec2(0.366, 0.682), vec2(0.418, 0.622), vec2(0.460, 0.560), vec2(0.491, 0.495), vec2(0.513, 0.425), vec2(0.527, 0.357),
  vec2(0.540, 0.300), vec2(0.545, 0.259), vec2(0.544, 0.229), vec2(0.545, 0.199), vec2(0.560, 0.160), vec2(0.602, 0.104),
  vec2(0.661, 0.037), vec2(0.715, -0.028), vec2(0.740, -0.080), vec2(0.719, -0.113), vec2(0.669, -0.135), vec2(0.614, -0.154),
  vec2(0.580, -0.180), vec2(0.579, -0.216), vec2(0.594, -0.258), vec2(0.613, -0.300), vec2(0.620, -0.340), vec2(0.608, -0.376),
  vec2(0.586, -0.411), vec2(0.563, -0.445), vec2(0.550, -0.480), vec2(0.555, -0.515), vec2(0.571, -0.551), vec2(0.584, -0.586),
  vec2(0.580, -0.620), vec2(0.556, -0.654), vec2(0.518, -0.688), vec2(0.471, -0.718), vec2(0.420, -0.740), vec2(0.358, -0.747),
  vec2(0.285, -0.742), vec2(0.215, -0.742), vec2(0.160, -0.760), vec2(0.125, -0.810), vec2(0.104, -0.881), vec2(0.090, -0.952),
  vec2(0.080, -1.000));
float headDist(vec2 u){ float d = 1e9; for (int i = 0; i < HN - 1; i++) d = min(d, sdSegment(u, HEAD[i], HEAD[i + 1])); return d; }

float featureInk(vec3 p, float id, float w){
  float s = shell(p), c = cuts(p);
  float ink = 0.0;
  // rims of the scoops and valleys, on the top face only: open sweeps like the real part
  float rim = lineAA(s + c, w);
  ink = max(ink, rhoPlan(p) < -RT ? rim : 0.0);
  // tangent line where the top fillet starts
  float l1 = lineAA(rhoPlan(p) + RT, w);
  ink = max(ink, p.y > 0.15 ? l1 : 0.0);
  // parting line on the side
  ink = max(ink, lineAA(p.y - 0.10, w));
  // printed marks: head icon in the left scoop, arc in the right one
  float l2 = lineAA(headDist(vec2(p.x + 0.76, -p.z) / 0.14), w);
  ink = max(ink, (p.x < -0.5 && p.y > 0.2) ? l2 : 0.0);
  float l3 = lineAA(length(vec2((p.x - 0.88) / 0.12, p.z / 0.15)) - 1.0, w);
  ink = max(ink, (p.x > 0.5 && p.x < 0.88 && p.y > 0.2) ? l3 : 0.0);
  return ink;
}
