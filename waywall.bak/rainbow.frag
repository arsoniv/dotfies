precision highp float;

varying vec2 f_src_pos;
varying vec4 f_src_rgba; // unused
varying vec4 f_dst_rgba;

uniform sampler2D u_texture;
uniform float u_time; // use float instead of vec1

void main() {

    float alpha = texture2D(u_texture, f_src_pos).a;

    float r = 0.5 + 0.5 * sin(u_time * 5.0);
    float g = 0.5 + 0.5 * sin(u_time * 7.0 + 1.0);
    float b = 0.5 + 0.5 * sin(u_time * 3.0 + 2.0);

    gl_FragColor = vec4(r, g, b, alpha);
}

