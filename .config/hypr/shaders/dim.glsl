#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 pixel = texture(tex, v_texcoord);
    fragColor = vec4(pixel.rgb * 0.3, pixel.a);
}
