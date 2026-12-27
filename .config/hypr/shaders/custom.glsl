#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 pixel = texture(tex, v_texcoord);

    vec3 contrasted = max((pixel.rgb - 0.5) * 1.03 + 0.5, 0.0);

    float luma = dot(contrasted, vec3(0.2126, 0.7152, 0.0722));
    vec3 saturated = mix(vec3(luma), contrasted, 1.30);

    fragColor = vec4(saturated, pixel.a);
}
