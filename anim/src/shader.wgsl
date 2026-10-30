@group(0) @binding(0)
var<uniform> theta: f32;

struct VertexOutput {
    @builtin(position) position: vec4f,
    @location(1) color: vec3f,
};

@vertex
fn vs_main(@location(0) position: vec3f, @location(1) color: vec3f) -> VertexOutput {
    let s = sin(theta);
    let c = cos(theta);
    
    let rotated = vec3f(
        c * position.x - s * position.z,
        position.y,
        s * position.x + c * position.z,

    );
    let tilt = theta * 0.2;

    let ct = cos(tilt);
    let st = sin(tilt);

    let tilted = vec3f(
        rotated.x,
        ct * rotated.y - st * rotated.z,
        st * rotated.y + ct * rotated.z,
    );
    var result: VertexOutput;
    result.position = vec4f(tilted.xy, tilted.z * 0.5 + 0.5, 1.0);
    result.color = color;
    return result;
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    return vec4(in.color, 1.0);
}