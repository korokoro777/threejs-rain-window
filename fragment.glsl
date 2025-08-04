uniform sampler2D uTexture;
uniform vec2 uResolution;
uniform float uTime;
uniform vec2 uDrawPositions[10];
uniform float uDrawTimes[10];
uniform int uDrawCount;
varying vec2 vUv;

float N(vec2 p) {
    p = fract(p*vec2(123.34,345.45));
    p +=dot(p, p+34.345);
    return fract(p.x * p.y);
}
vec3 N13(float p) {
   vec3 p3 = fract(vec3(p) * vec3(.1031,.11369,.13787));
   p3 += dot(p3, p3.yzx + 19.19);
   return fract(vec3((p3.x + p3.y)*p3.z, (p3.x+p3.z)*p3.y, (p3.y+p3.z)*p3.x));
}
// float StaticDrops(vec2 vUv, float t) {
//     vec2 uv = (vUv * 2.0 - 1.0) * vec2(uResolution.x / uResolution.y, 1.0);
//     uv *= 30.0; 
//     vec2 id = floor(uv);
//     uv = fract(uv) - 0.5;
//     vec3 n = N13(id.x*107.45+id.y*3543.654);
//     vec2 p = (n.xy - 0.5) ;
//     float d = length(uv - p);
    
//     float fade = smoothstep(0.025, 1.0, fract(t + n.z));
//     float c = smoothstep(0.2, 0.0, d) * fract(n.z * 10.0) * fade;
//     return c;
// }
vec3 Layer(vec2 vUv, float t){
    vec2 uv = (vUv * 2.0 - 1.0) * vec2(uResolution.x / uResolution.y, 1.0);
    float s = 3.0;
    vec2 aspect = vec2(2.0, 1.0);
    uv = uv * s * aspect;
    uv.y += t*0.25;
    vec2 gv = fract(uv) - 0.5;
    vec2 id = floor(uv);
    float n = N(id);
    t += n * 6.2831;

    float w = vUv.y*10.0;
    float x = (n-0.5)*0.8;
    x +=(0.4-abs(x))* sin(w)*pow(sin(w),3.0);
    float y = -sin(t+sin(t+sin(t)*0.5))*0.45;
    y -= (gv.x-x)*(gv.x-x);

    vec2 dropPos = (gv - vec2(x, y)) / aspect;
    float drop = smoothstep(0.05, 0.03, length(dropPos));

    vec2 trailPos = (gv-vec2(x, t*0.25)) / aspect;
    trailPos.y = (fract(trailPos.y*8.0)-0.5)/8.0;
    float trail = smoothstep(0.03, 0.01, length(trailPos));
    float fogTrail = smoothstep(-0.05, 0.05, dropPos.y);
    fogTrail*= smoothstep(0.5, y, gv.y);
    trail*=fogTrail;
    fogTrail*= smoothstep(0.05, 0.04, abs(dropPos.x));

    vec2 offs =dropPos * drop + trailPos * trail ;
    return vec3(offs,fogTrail);
}

void main() {
   float distortion = 1.0;
    float st = 2.0;
    float t =  mod( uTime * st, 100.0);
  
    // float sDrops =StaticDrops(vUv, t);

    vec3 drops = Layer(vUv,t);
    drops +=Layer(vUv * 1.23 + 3.45, t);
    drops +=Layer(vUv * 2.34 - 6.78, t);
   
    drops +=Layer(vUv * 3.45 - 1.23, t);
  
   // drops.z = sDrops + drops.z;
  
    float mipLevel = 4.0;
    float fogTime = 8.0;
    float aspectRatio = uResolution.x / uResolution.y;
    vec2 scaledUv = vec2(vUv.x * aspectRatio, vUv.y);
    float dynamicThreshold = (uResolution.x >= 900.0) ? 0.3 : 0.2;
    for (int i = 0; i < uDrawCount; i++) {
        vec2 scaledDrawPos = vec2(uDrawPositions[i].x * aspectRatio, uDrawPositions[i].y);
        float distance = length(scaledUv - scaledDrawPos) + N(scaledUv)*0.04;
        if (distance < dynamicThreshold) {
            float timeSinceClick = uTime - uDrawTimes[i];
            float localMipLevel = min(6.4, (timeSinceClick / fogTime) * 6.4);
            mipLevel = min(mipLevel, localMipLevel);
        }
    }
    float blar = mipLevel * (1.0 - drops.z);

    float windowAspect = uResolution.x / uResolution.y;
    float textureAspect = 1.0;
    vec2 uv0 = vUv;
    if (windowAspect > textureAspect) {
        uv0.y *= textureAspect / windowAspect;
        uv0.y -= (textureAspect / windowAspect - 1.0) * 0.5;
    } else {
        uv0.x *=  windowAspect / textureAspect;
        uv0.x -= ( windowAspect / textureAspect - 1.0) * 0.5;
    }

    vec4 textureColor =  textureLod(uTexture, uv0+drops.xy * distortion, blar);
  //  textureColor .a *= 0.7;
    gl_FragColor = textureColor;
}